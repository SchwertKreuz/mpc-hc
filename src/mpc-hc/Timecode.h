/*
 * (C) 2026 see Authors.txt
 *
 * This file is part of MPC-HC.
 *
 * MPC-HC is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 3 of the License, or
 * (at your option) any later version.
 *
 * MPC-HC is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#pragma once

#include <algorithm>
#include <cmath>

// Numbers the frames the way editing software does: HH:MM:SS:FF, or HH:MM:SS;FF with drop-frame
// numbering. That one skips 2 frame numbers (4 at 59.94 fps) at the start of every minute, except
// every tenth minute, so that the timecode keeps up with the clock.
struct TimecodeNumbering {
    LONGLONG nTimebase = 0; // frame numbers per second
    bool bDropFrame = false;

    // Frame numbers skipped at the start of a minute
    LONGLONG Dropped() const { return bDropFrame ? nTimebase / 15 : 0; }
    LONGLONG FramesPerDay() const { return 24 * (3600 * nTimebase - 54 * Dropped()); }

    CString Format(LONGLONG n) const {
        if (const LONGLONG drop = Dropped()) {
            const LONGLONG perMinute = 60 * nTimebase - drop;
            const LONGLONG perTenMinutes = 600 * nTimebase - 9 * drop;
            const LONGLONG m = n % perTenMinutes;
            n += 9 * drop * (n / perTenMinutes) + (m >= drop ? drop * ((m - drop) / perMinute) : 0);
        }
        const LONGLONG secs = n / nTimebase;
        CString str;
        str.Format(_T("%02I64d:%02I64d:%02I64d%c%02I64d"), secs / 3600, secs / 60 % 60, secs % 60,
                   bDropFrame ? _T(';') : _T(':'), n % nTimebase);
        return str;
    }

    // Accepts separators or digits only, both can leave out the leading parts: 1:05 and 105 are
    // 1 second and 5 frames. A skipped number gives the next frame that exists.
    bool Parse(CString str, LONGLONG& n) const {
        str.Trim();
        LONGLONG part[4] = {}; // from hours to frames
        int count = 1, digits = 0;
        bool separated = false;
        LONGLONG value = 0;
        for (int i = 0; i < str.GetLength(); i++) {
            WCHAR c = str[i];
            if (c >= 0xFF01 && c <= 0xFF5E) {
                c -= 0xFEE0; // full-width character
            }
            if (c >= L'0' && c <= L'9') {
                if (++digits > 8) {
                    return false;
                }
                value = value * 10 + (c - L'0');
            } else if ((c == L':' || c == L';' || c == L'.' || c == L',') && digits > 0 && count < 4) {
                std::copy(part + 1, part + 4, part);
                part[3] = value;
                value = 0;
                digits = 0;
                count++;
                separated = true;
            } else {
                return false;
            }
        }
        if (digits == 0 || nTimebase <= 0) {
            return false;
        }
        if (separated) {
            std::copy(part + 1, part + 4, part);
            part[3] = value;
        } else {
            for (int i = 3; i >= 0; i--, value /= 100) {
                part[i] = value % 100;
            }
        }
        if (part[0] > 99 || part[1] > 59 || part[2] > 59 || part[3] >= nTimebase) {
            return false;
        }

        const LONGLONG drop = Dropped();
        const LONGLONG minutes = part[0] * 60 + part[1];
        if (part[1] % 10 != 0 && part[2] == 0) {
            part[3] = std::max(part[3], drop);
        }
        n = (minutes * 60 + part[2]) * nTimebase + part[3] - drop * (minutes - minutes / 10);
        return true;
    }

    bool operator==(const TimecodeNumbering& o) const { return nTimebase == o.nTimebase && bDropFrame == o.bDropFrame; }
};

// Timecode of the first frame, as stored in the file. nTimebase is 0 when there is none.
struct TimecodeStart {
    TimecodeNumbering numbering;
    LONGLONG nFrame = 0;
};

// Timecode of the played video
struct Timecode {
    double dTimePerFrame = 0.0; // duration of a frame in 100ns units, 0 when there are no frames to count
    TimecodeNumbering numbering;
    LONGLONG nStart = 0; // number of the first frame

    Timecode() = default;
    Timecode(double dTimePerFrame, const TimecodeStart& start)
        : dTimePerFrame(dTimePerFrame) {
        if (!IsValid()) {
            return;
        }
        const double fps = 10000000.0 / dTimePerFrame;
        numbering.nTimebase = std::max(1LL, std::llround(fps));
        numbering.bDropFrame = numbering.nTimebase == 30 && std::abs(fps - 30.0) > 0.001;

        // Cameras can store a 29.97 fps timecode with 59.94 fps video, so two frames share a number.
        // Without a whole number of frames per number, the start can't be converted and isn't used.
        const LONGLONG startBase = start.numbering.nTimebase;
        if (startBase > 0 && numbering.nTimebase % startBase == 0) {
            numbering.bDropFrame = start.numbering.bDropFrame;
            nStart = start.nFrame * (numbering.nTimebase / startBase);
        }
    }

    bool IsValid() const { return dTimePerFrame > 0.0; }

    // Number of the frame shown at rt counted from the start of the file, i.e. the last frame that
    // starts at or before rt.
    // +1 (100ns): a frame start rounded down to 100ns still counts as that frame.
    LONGLONG FrameAt(REFERENCE_TIME rt) const {
        return rt > 0 ? (LONGLONG)floor((rt + 1) / dTimePerFrame) : 0;
    }

    // Timecode of frame n counted from the start of the file
    CString FormatPosition(LONGLONG n) const {
        return numbering.Format(nStart > 0 ? (nStart + n) % numbering.FramesPerDay() : n);
    }

    // Number of frames as a timecode, for the duration and the remaining time
    CString FormatLength(LONGLONG n) const { return numbering.Format(n); }

    // Start time of the frame with the given timecode
    bool ParsePosition(const CString& str, REFERENCE_TIME& rt) const {
        LONGLONG n;
        if (!IsValid() || !numbering.Parse(str, n)) {
            return false;
        }
        n -= nStart;
        if (n < 0) {
            n += numbering.FramesPerDay(); // after midnight
        }
        if (n < 0) {
            return false;
        }
        rt = (REFERENCE_TIME)floor(n * dTimePerFrame + 0.001);
        return true;
    }

    bool operator==(const Timecode& o) const {
        return dTimePerFrame == o.dTimePerFrame && numbering == o.numbering && nStart == o.nStart;
    }
    bool operator!=(const Timecode& o) const { return !(*this == o); }
};

// Reads the timecode track of a MOV, MP4 or MXF file
TimecodeStart ReadTimecodeStart(const CString& path);
