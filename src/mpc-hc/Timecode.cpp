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

#include "stdafx.h"
#include "Timecode.h"
#include "PathUtils.h"
#include "MediaInfo/MediaInfoDLL.h"

TimecodeStart ReadTimecodeStart(const CString& path)
{
    // Other containers have no timecode track. Skipping them avoids needless file access.
    CString file(path);
    const CString ext = PathUtils::FileExt(file).MakeLower();
    if (PathUtils::IsURL(file) || (ext != _T(".mov") && ext != _T(".mp4") && ext != _T(".m4v") && ext != _T(".mxf"))) {
        return {};
    }

    MediaInfoDLL::MediaInfo mi;
    if (!mi.IsReady()) {
        return {};
    }
    mi.Option(_T("ParseSpeed"), _T("0")); // the headers are enough
    if (mi.Open(file.GetString()) == 0) {
        return {};
    }

    const size_t count = mi.Count_Get(MediaInfoDLL::Stream_Other);
    for (size_t i = 0; i < count; i++) {
        const CString first = mi.Get(MediaInfoDLL::Stream_Other, i, _T("TimeCode_FirstFrame")).c_str();
        const double fps = _tstof(mi.Get(MediaInfoDLL::Stream_Other, i, _T("FrameRate")).c_str());
        if (first.IsEmpty() || !(fps >= 1.0 && fps < 1000.0)) {
            continue;
        }
        TimecodeStart start;
        start.numbering.nTimebase = std::llround(fps);
        start.numbering.bDropFrame = first.Find(_T(';')) >= 0 && start.numbering.nTimebase % 30 == 0;
        if (start.numbering.Parse(first, start.nFrame)) {
            return start;
        }
    }
    return {};
}
