; SPDX-License-Identifier: GPL-3.0-or-later
; Compile on Windows with Inno Setup ISCC.exe and /DStageDir=... /DOutDir=...
#ifndef StageDir
  #error StageDir must be specified via /DStageDir=...
#endif
#ifndef OutDir
  #error OutDir must be specified via /DOutDir=...
#endif
#define ProductVersion "0.2.5"
[Setup]
AppId={{AC1B4052-597D-443B-B04C-BAA4093C94AD}
AppName=SeekNSee
AppVersion={#ProductVersion}
AppPublisher=SeekNSee scientific software contributors
AppPublisherURL=https://github.com/camachomf/SeekNSee
DefaultDirName={localappdata}\Programs\SeekNSee
DefaultGroupName=SeekNSee
OutputDir={#OutDir}
OutputBaseFilename=SeekNSee-0.2.5-Windows-x64-Setup
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
UninstallDisplayName=SeekNSee 0.2.5
LicenseFile={#StageDir}\LICENSE
SetupIconFile={#StageDir}\seeknsee.ico
WizardStyle=modern

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\SeekNSee"; Filename: "{app}\SeekNSee.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\seeknsee.ico"
Name: "{autodesktop}\SeekNSee"; Filename: "{app}\SeekNSee.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\seeknsee.ico"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Run]
Filename: "{app}\SeekNSee.cmd"; Description: "Launch SeekNSee"; Flags: nowait postinstall skipifsilent
