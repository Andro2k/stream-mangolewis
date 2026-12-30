; Instalador de escenas Mangolewis 2027. Requiere Inno Setup 6.3 o superior.
; Guarda este archivo dentro de la carpeta 2027.

#ifndef Version
  #define Version "0.0.0-dev"
#endif

[Setup]
AppName=Mangolewis Escenas 2027
AppVersion=1.0
DefaultDirName={userdocs}\Stream\Mangolewis\2027
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=Output
OutputBaseFilename=Mangolewis-2027-Setup
Compression=lzma2
SolidCompression=yes
UsedUserAreasWarning=no

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Files]
; Recursos de las escenas
Source: "Masks\*"; DestDir: "{app}\Masks"; Flags: recursesubdirs ignoreversion
Source: "Scenes\*"; DestDir: "{app}\Scenes"; Flags: recursesubdirs ignoreversion
Source: "Transitions\*"; DestDir: "{app}\Transitions"; Flags: recursesubdirs ignoreversion
Source: "Wallpapers\*"; DestDir: "{app}\Wallpapers"; Flags: recursesubdirs ignoreversion
Source: "Mangolewis.template.json"; DestDir: "{app}"; Flags: ignoreversion

; Fuente. FontInstall debe ser el nombre real que muestra Windows al abrir el .ttf
Source: "Fonts\GeistPixel-Regular-VariableFont_ELSH.ttf"; DestDir: "{autofonts}"; FontInstall: "Geist Pixel"; Flags: onlyifdoesntexist uninsneveruninstall

; Plugin Source Clone (su propio instalador)
Source: "Plugins\source-clone-0.2.3-windows-installer.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

; BongoCat: descomprime antes el .rar en Plugins\BongoCat (con obs-plugins y data dentro)
Source: "Plugins\BongoCat\*"; DestDir: "{code:ObsDir}"; Flags: recursesubdirs ignoreversion uninsneveruninstall

[Run]
Filename: "{tmp}\source-clone-0.2.3-windows-installer.exe"; Parameters: "/SILENT"; StatusMsg: "Instalando Source Clone..."; Flags: waituntilterminated

[Code]
function ObsDir(Param: String): String;
begin
  if not RegQueryStringValue(HKLM32, 'SOFTWARE\OBS Studio', '', Result) then
    if not RegQueryStringValue(HKLM64, 'SOFTWARE\OBS Studio', '', Result) then
      Result := ExpandConstant('{commonpf64}\obs-studio');
end;

function InitializeSetup(): Boolean;
begin
  Result := MsgBox('Cierra OBS antes de continuar. Deseas seguir?',
                   mbConfirmation, MB_YESNO) = IDYES;
end;

procedure CrearColeccion();
var
  Lineas: TArrayOfString;
  I: Integer;
  Base, Carpeta, Destino: String;
begin
  Base := ExpandConstant('{app}');
  StringChangeEx(Base, '\', '/', True);
  Carpeta := ExpandConstant('{userappdata}\obs-studio\basic\scenes');
  Destino := Carpeta + '\Mangolewis2027.json';

  if not LoadStringsFromFile(ExpandConstant('{app}\Mangolewis.template.json'), Lineas) then
  begin
    MsgBox('No se pudo leer la plantilla.', mbError, MB_OK);
    Exit;
  end;

  for I := 0 to GetArrayLength(Lineas) - 1 do
    StringChangeEx(Lineas[I], '{{RUTA}}', Base, True);

  ForceDirectories(Carpeta);
  { No sobrescribe una coleccion que el usuario ya haya modificado }
  if FileExists(Destino) then
    CopyFile(Destino, Destino + '.respaldo', False);

  if not SaveStringsToUTF8FileWithoutBOM(Destino, Lineas, False) then
    MsgBox('No se pudo crear la coleccion de escenas.', mbError, MB_OK);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    CrearColeccion();
end;
