; Installer of the unofficial Windows build.
; ISCC /DAppName=... /DAppVersion=... /DSourceDir=... /DOutputDir=... OpenRSAT.iss

[Setup]
; Different from the official AppId: the two versions do not replace each other
AppId={{6E0B2A53-7C1D-4F7B-9A38-3D5C0C6B8E21}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=fdefilippo (unofficial build)
AppPublisherURL=https://github.com/fdefilippo/OpenRSAT
DefaultDirName={autopf}\{#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename={#AppName}-{#AppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\..\sources\OpenRSAT.ico
UninstallDisplayIcon={app}\{#AppName}.exe
LicenseFile={#SourceDir}\LICENSE.txt
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppName}.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppName}.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppName}.exe"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}\log"
Type: dirifempty; Name: "{app}"
