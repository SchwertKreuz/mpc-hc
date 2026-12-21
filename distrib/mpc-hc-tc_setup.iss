; (C) 2009-2026 see Authors.txt
;
; This file is part of MPC-HC-TC, an unofficial fork of MPC-HC. It is based on
; mpc-hc_setup.iss of MPC-HC.
;
; MPC-HC-TC is free software; you can redistribute it and/or modify
; it under the terms of the GNU General Public License as published by
; the Free Software Foundation; either version 3 of the License, or
; (at your option) any later version.
;
; MPC-HC-TC is distributed in the hope that it will be useful,
; but WITHOUT ANY WARRANTY; without even the implied warranty of
; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
; GNU General Public License for more details.
;
; You should have received a copy of the GNU General Public License
; along with this program.  If not, see <http://www.gnu.org/licenses/>.

; 64-bit only. Nothing here may touch the files, settings or file associations
; of MPC-HC, which can be installed next to MPC-HC-TC. Its settings are only read,
; to copy them on a first install when the user asks for it.
; Requirements: Inno Setup 6.3.2 or newer, the player, the language dlls and
; mpciconlib.dll built in bin\mpc-hc_x64, and the 64-bit MediaInfo.dll of
; https://mediaarea.net/en/MediaInfo/Download/Windows in distrib\x64.

#if VER < EncodeVer(6,3,2)
  #error Update your Inno Setup version (6.3.2 or newer)
#endif

#include "..\include\mpc-hc_config.h"
#include "..\include\version.h"

; custom_messages.iss includes the translations
#define localize      = "true"
#define app_name      "MPC-HC-TC"
#define app_exe       "mpc-hc-tc64.exe"
#define bindir        "..\bin\mpc-hc_x64"
#define settings_root "Software\MPC-HC-TC"
#define settings_key  "Software\MPC-HC-TC\MPC-HC-TC"
#define mpchc_key     "Software\MPC-HC\MPC-HC"

#if MPC_VERSION_REV > 0
  #define app_ver     str(MPC_VERSION_MAJOR) + "." + str(MPC_VERSION_MINOR) + "." + str(MPC_VERSION_PATCH) + "." + str(MPC_VERSION_REV)
#else
  #define app_ver     str(MPC_VERSION_MAJOR) + "." + str(MPC_VERSION_MINOR) + "." + str(MPC_VERSION_PATCH)
#endif

#ifnexist bindir + "\" + app_exe
  #error Compile MPC-HC-TC first
#endif

#ifnexist "x64\MediaInfo.dll"
  #error Put the 64-bit MediaInfo.dll in distrib\x64 first
#endif


[Setup]
AppId                     = {{036204D2-A70E-4A82-8FE7-9E42DAE1E4A6}
AppName                   = {#app_name}
AppVersion                = {#app_ver}
AppVerName                = {#app_name} {#app_ver}
AppPublisher              = {#app_name}
AppPublisherURL           = {#WEBSITE_URL}
AppSupportURL             = {#BUGS_URL}
AppCopyright              = {#MPC_COPYRIGHT_STR}
VersionInfoVersion        = {#app_ver}
UninstallDisplayIcon      = {app}\{#app_exe}
UninstallDisplayName      = {#app_name} {#app_ver} (64-bit)
OutputBaseFilename        = {#app_name}.{#app_ver}.x64
OutputDir                 = ..\bin
DefaultDirName            = {autopf}\{#app_name}
DefaultGroupName          = {#app_name}
LicenseFile               = ..\COPYING.txt
SetupIconFile             = ..\src\mpc-hc\res\icon.ico
WizardImageFile           = WizardImageFile.bmp
WizardSmallImageFile      = WizardSmallImageFile.bmp
Compression               = lzma2/ultra
InternalCompressLevel     = ultra
SolidCompression          = yes
AllowNoIcons              = yes
ShowTasksTreeLines        = yes
DisableDirPage            = auto
DisableProgramGroupPage   = auto
ArchitecturesAllowed      = x64compatible
ArchitecturesInstallIn64BitMode = x64compatible
MinVersion                = 6.1sp1
CloseApplications         = yes
SetupMutex                = mpchctc_setup_mutex
; HKCU and the desktop of the user are used on purpose, as by the MPC-HC installer
UsedUserAreasWarning      = no


[Languages]
Name: en;    MessagesFile: compiler:Default.isl
Name: ar;    MessagesFile: Languages\Arabic.isl
Name: be;    MessagesFile: Languages\Belarusian.isl
Name: bn;    MessagesFile: Languages\Bengali.islu
Name: bs_BA; MessagesFile: Languages\Bosnian.isl
Name: ca;    MessagesFile: compiler:Languages\Catalan.isl
Name: cs;    MessagesFile: compiler:Languages\Czech.isl
Name: da;    MessagesFile: compiler:Languages\Danish.isl
Name: de;    MessagesFile: compiler:Languages\German.isl
Name: en_GB; MessagesFile: Languages\EnglishBritish.isl
Name: es;    MessagesFile: compiler:Languages\Spanish.isl
Name: eu;    MessagesFile: Languages\Basque.isl
Name: fi;    MessagesFile: compiler:Languages\Finnish.isl
Name: fr;    MessagesFile: compiler:Languages\French.isl
Name: gl;    MessagesFile: Languages\Galician.isl
Name: he;    MessagesFile: compiler:Languages\Hebrew.isl
Name: hr;    MessagesFile: Languages\Croatian.isl
Name: hu;    MessagesFile: compiler:Languages\Hungarian.isl
Name: hy;    MessagesFile: compiler:Languages\Armenian.isl
Name: id;    MessagesFile: Languages\Indonesian.isl
Name: it;    MessagesFile: compiler:Languages\Italian.isl
Name: ja;    MessagesFile: compiler:Languages\Japanese.isl
Name: ko;    MessagesFile: Languages\Korean.isl
Name: lt;    MessagesFile: Languages\Lithuanian.isl
Name: ms_MY; MessagesFile: Languages\Malaysian.isl
Name: nl;    MessagesFile: compiler:Languages\Dutch.isl
Name: pl;    MessagesFile: compiler:Languages\Polish.isl
Name: pt_BR; MessagesFile: compiler:Languages\BrazilianPortuguese.isl
Name: pt_PT; MessagesFile: compiler:Languages\Portuguese.isl
Name: ro;    MessagesFile: Languages\Romanian.isl
Name: ru;    MessagesFile: compiler:Languages\Russian.isl
Name: sk;    MessagesFile: Languages\Slovak.isl
Name: sl;    MessagesFile: compiler:Languages\Slovenian.isl
Name: sv;    MessagesFile: Languages\Swedish.isl
Name: th_TH; MessagesFile: Languages\Thai.isl
Name: tt;    MessagesFile: Languages\Tatar.isl
Name: tr;    MessagesFile: compiler:Languages\Turkish.isl
Name: uk;    MessagesFile: compiler:Languages\Ukrainian.isl
Name: vi;    MessagesFile: Languages\Vietnamese.isl
Name: zh_CN; MessagesFile: Languages\ChineseSimplified.isl
Name: zh_TW; MessagesFile: Languages\ChineseTraditional.isl

#include "custom_messages.iss"

[CustomMessages]
tsk_CopySettings=Copy the settings of MPC-HC (without the history)
ja.tsk_CopySettings=MPC-HC の設定をコピーする（履歴は除く）


[Types]
Name: default;            Description: {cm:types_DefaultInstallation}
Name: custom;             Description: {cm:types_CustomInstallation};  Flags: iscustom


[Components]
Name: main;               Description: {#app_name} {#app_ver};         Types: default custom; Flags: fixed
Name: mpciconlib;         Description: {cm:comp_mpciconlib};           Types: default custom
Name: mpcresources;       Description: {cm:comp_mpcresources};         Types: default custom; Flags: disablenouninstallwarning


[Tasks]
Name: desktopicon;        Description: {cm:CreateDesktopIcon};         GroupDescription: {cm:AdditionalIcons}
Name: desktopicon\user;   Description: {cm:tsk_CurrentUser};           GroupDescription: {cm:AdditionalIcons}; Flags: exclusive
Name: desktopicon\common; Description: {cm:tsk_AllUsers};              GroupDescription: {cm:AdditionalIcons}; Flags: unchecked exclusive
Name: reset_settings;     Description: {cm:tsk_ResetSettings};         GroupDescription: {cm:tsk_Other};       Flags: checkedonce unchecked; Check: SettingsExist()
Name: copy_settings;      Description: {cm:tsk_CopySettings};          GroupDescription: {cm:tsk_Other};       Flags: unchecked; Check: CanCopySettings()


[Files]
Source: {#bindir}\{#app_exe};                   DestDir: {app};              Components: main;         Flags: ignoreversion
Source: {#bindir}\Lang\mpcresources.??.dll;     DestDir: {app}\Lang;         Components: mpcresources; Flags: ignoreversion
Source: {#bindir}\Lang\mpcresources.??_??.dll;  DestDir: {app}\Lang;         Components: mpcresources; Flags: ignoreversion
Source: {#bindir}\mpciconlib.dll;               DestDir: {app};              Components: mpciconlib;   Flags: ignoreversion
Source: {#bindir}\LAVFilters64\*.dll;           DestDir: {app}\LAVFilters64; Components: main;         Flags: ignoreversion
Source: {#bindir}\LAVFilters64\*.ax;            DestDir: {app}\LAVFilters64; Components: main;         Flags: ignoreversion
Source: {#bindir}\LAVFilters64\*.manifest;      DestDir: {app}\LAVFilters64; Components: main;         Flags: ignoreversion
Source: x64\d3dcompiler_47.dll;                 DestDir: {app};              Components: main;         Flags: ignoreversion; Check: not FileExists(ExpandConstant('{sys}\D3DCompiler_47.dll'))
Source: x64\MediaInfo.dll;                      DestDir: {app};              Components: main;         Flags: ignoreversion
Source: MediaInfo_License.html;                 DestDir: {app};              Components: main;         Flags: ignoreversion
Source: x64\d3dx9_43.dll;                       DestDir: {app};              Components: main;         Flags: ignoreversion
Source: ..\src\mpc-hc\res\shaders\dx9\*.hlsl;   DestDir: {app}\Shaders;      Components: main;         Flags: onlyifdoesntexist
Source: ..\src\mpc-hc\res\shaders\dx11\*.hlsl;  DestDir: {app}\Shaders11;    Components: main;         Flags: onlyifdoesntexist
Source: Toolbars\*.*;                           DestDir: {app}\Toolbars;     Components: main;         Flags: onlyifdoesntexist recursesubdirs
Source: ..\COPYING.txt;                         DestDir: {app};              Components: main;         Flags: ignoreversion
Source: ..\docs\Authors.txt;                    DestDir: {app};              Components: main;         Flags: ignoreversion
Source: ..\Readme.md;                           DestDir: {app};              Components: main;         Flags: ignoreversion


[Icons]
Name: {group}\{#app_name};                       Filename: {app}\{#app_exe}; WorkingDir: {app}
Name: {group}\{cm:UninstallProgram,{#app_name}}; Filename: {uninstallexe};   WorkingDir: {app}
Name: {commondesktop}\{#app_name};               Filename: {app}\{#app_exe}; WorkingDir: {app}; Tasks: desktopicon\common
Name: {userdesktop}\{#app_name};                 Filename: {app}\{#app_exe}; WorkingDir: {app}; Tasks: desktopicon\user


[Run]
Filename: {app}\{#app_exe}; Description: {cm:LaunchProgram,{#app_name}}; WorkingDir: {app}; Flags: nowait postinstall skipifsilent unchecked


[InstallDelete]
; FFmpeg dlls have the version in their name: remove those of the previous build
Type: files; Name: {app}\LAVFilters64\*-lav-*.dll
Type: files; Name: {userdesktop}\{#app_name}.lnk;   Check: not WizardIsTaskSelected('desktopicon\user') and IsUpgrade()
Type: files; Name: {commondesktop}\{#app_name}.lnk; Check: not WizardIsTaskSelected('desktopicon\common') and IsUpgrade()


[Code]
function IsUpgrade(): Boolean;
begin
  Result := WizardForm.PrevAppDir <> '';
end;


function SettingsExist(): Boolean;
begin
  Result := RegKeyExists(HKCU, '{#settings_key}') or FileExists(ExpandConstant('{app}\mpc-hc-tc64.ini'));
end;


// Settings of MPC-HC-TC are never overwritten with those of MPC-HC
function CanCopySettings(): Boolean;
begin
  Result := not SettingsExist() and RegKeyExists(HKCU, '{#mpchc_key}\Settings');
end;


procedure CopySettings();
var
  ResultCode: Integer;
begin
  if Exec(ExpandConstant('{sys}\reg.exe'), 'copy "HKCU\{#mpchc_key}" "HKCU\{#settings_key}" /s /f', '', SW_HIDE,
          ewWaitUntilTerminated, ResultCode) and (ResultCode = 0) then begin
    RegDeleteKeyIncludingSubkeys(HKCU, '{#settings_key}\MediaHistory');
    RegDeleteKeyIncludingSubkeys(HKCU, '{#settings_key}\PlaylistHistory');
    RegDeleteKeyIncludingSubkeys(HKCU, '{#settings_key}\Recent File List');
    RegDeleteKeyIncludingSubkeys(HKCU, '{#settings_key}\Recent Dub List');
    RegDeleteValue(HKCU, '{#settings_key}', 'ExePath');
  end else
    Log('Copying the settings of MPC-HC failed');
end;


function ShouldSkipPage(PageID: Integer): Boolean;
begin
  // Hide the license page when upgrading
  Result := IsUpgrade() and (PageID = wpLicense);
end;


function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  // Never install over MPC-HC: the files of both would get mixed up
  if FileExists(ExpandConstant('{app}\mpc-hc64.exe')) or FileExists(ExpandConstant('{app}\mpc-hc.exe')) then
    Result := 'MPC-HC is installed in this folder. Please choose another folder for {#app_name}.'
  else
    Result := '';
end;


procedure UnregisterFileTypes();
var
  ResultCode: Integer;
begin
  Exec(ExpandConstant('{app}\{#app_exe}'), '/unregall', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;


procedure DeleteSettings();
begin
  DeleteFile(ExpandConstant('{app}\mpc-hc-tc64.ini'));
  DeleteFile(ExpandConstant('{app}\mpc-hc-tc64.history.ini'));
  DelTree(ExpandConstant('{userappdata}\MPC-HC-TC\ShaderCache'), True, True, True);
  DeleteFile(ExpandConstant('{userappdata}\MPC-HC-TC\default.mpcpl'));
  RemoveDir(ExpandConstant('{userappdata}\MPC-HC-TC'));
  RegDeleteKeyIncludingSubkeys(HKCU, '{#settings_key}');
  RegDeleteKeyIfEmpty(HKCU, '{#settings_root}');
  RegDeleteKeyIncludingSubkeys(HKCU, 'Software\MPC-HC-TC Filters');
end;


procedure CurStepChanged(CurStep: TSetupStep);
var
  NewSettings: Boolean;
begin
  if CurStep = ssPostInstall then begin
    if WizardIsTaskSelected('reset_settings') then begin
      UnregisterFileTypes();
      DeleteSettings();
    end;

    if WizardIsTaskSelected('copy_settings') then
      CopySettings();

    // Start in the language of the installer, but keep the one of existing settings
    NewSettings := not SettingsExist();
    if NewSettings and WizardIsComponentSelected('mpcresources') then
      RegWriteDWordValue(HKCU, '{#settings_key}\Settings', 'InterfaceLanguage', StrToInt(ExpandConstant('{cm:langid}')));
  end;
end;


procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Msg: String;
begin
  if CurUninstallStep = usUninstall then begin
    UnregisterFileTypes();
    RegDeleteValue(HKLM, 'SOFTWARE\RegisteredApplications', '{#app_name}');
    RegDeleteKeyIncludingSubkeys(HKLM, 'SOFTWARE\Clients\Media\{#app_name}');

    if SettingsExist() then begin
      Msg := CustomMessage('msg_DeleteSettings');
      StringChangeEx(Msg, 'MPC-HC', '{#app_name}', True);
      if SuppressibleMsgBox(Msg, mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES then
        DeleteSettings();
    end;
  end;
end;
