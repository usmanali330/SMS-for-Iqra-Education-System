[Setup]
AppId={{BF2A2A97-5087-473B-B73C-1D71B494A6A1}
AppName=School Management System
AppVersion=1.0.0
AppPublisher=Usman Digital Hub
DefaultDirName={autopf}\SchoolManagementSystem
DefaultGroupName=School Management System
OutputDir=installer_output
OutputBaseFilename=SchoolMS_Offline_Setup
Compression=lzma
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\school_management_system.exe

[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion
Source: "redist\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autodesktop}\School Management System"; Filename: "{app}\school_management_system.exe"
Name: "{group}\School Management System"; Filename: "{app}\school_management_system.exe"

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Visual C++ runtime..."; Flags: waituntilterminated; Check: not IsVCRedistInstalled
Filename: "{app}\school_management_system.exe"; Description: "Launch the app"; Flags: nowait postinstall skipifsilent

[Code]
function IsVCRedistInstalled: Boolean;
var
  Version: String;
begin
  Result := RegQueryStringValue(HKLM64,
    'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Version', Version);
end;
