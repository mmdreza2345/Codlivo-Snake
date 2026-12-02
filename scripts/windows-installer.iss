#ifndef PackageVersion
  #error PackageVersion is required
#endif
#ifndef BundlePath
  #error BundlePath is required
#endif

[Setup]
AppId=org.codlivo.snake
AppName=Codlivo Snake
AppVersion={#PackageVersion}
AppPublisher=CODLIVO
AppCopyright=Copyright (C) 2026 CODLIVO
DefaultDirName={localappdata}\Programs\Codlivo Snake
DefaultGroupName=Codlivo Snake
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\codlivo-snake.exe
OutputBaseFilename=codlivo-snake-windows-x64-setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Files]
Source: "{#BundlePath}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Codlivo Snake"; Filename: "{app}\codlivo-snake.exe"; WorkingDir: "{app}"

[Run]
Filename: "{app}\codlivo-snake.exe"; Description: "Launch Codlivo Snake"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent
