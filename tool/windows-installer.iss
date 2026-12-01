#ifndef AppVersion
  #define AppVersion "0.2.1"
#endif
[Setup]
AppId={{AA35D392-2D53-4B02-AD06-A67466A31E14}
AppName=Prinxora
AppVersion={#AppVersion}
AppPublisher=Prince Gedeon GUEDJE
AppPublisherURL=https://princegedeon.github.io/
AppSupportURL=https://princegedeon.github.io/
VersionInfoCompany=Prince Gedeon GUEDJE
VersionInfoCopyright=Copyright (C) 2026 Prince Gedeon GUEDJE
DefaultDirName={localappdata}\Programs\Prinxora
DefaultGroupName=Prinxora
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\dist
OutputBaseFilename=Prinxora-{#AppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
DisableWelcomePage=no
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\prinxora.exe
CloseApplications=yes
RestartApplications=no
[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le bureau"; Flags: unchecked
[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{group}\Prinxora"; Filename: "{app}\prinxora.exe"; AppUserModelID: "io.github.princegedeon.prinxora"
Name: "{autodesktop}\Prinxora"; Filename: "{app}\prinxora.exe"; Tasks: desktopicon; AppUserModelID: "io.github.princegedeon.prinxora"
[Run]
Filename: "{app}\prinxora.exe"; Description: "Lancer Prinxora"; Flags: nowait postinstall skipifsilent

[Code]
procedure InitializeWizard;
begin
  WizardForm.WelcomeLabel2.Caption :=
    'Prinxora rassemble vos projets, vos objectifs et vos connaissances dans un espace local.' + #13#10 + #13#10 +
    'Auteur : Prince Gedeon GUEDJE' + #13#10 +
    'https://princegedeon.github.io/' + #13#10 + #13#10 +
    'Fermez la version ouverte de Prinxora avant de continuer. Vos donnees restent dans votre espace utilisateur.';
end;
