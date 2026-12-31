#define AppVer "1.0.0"
#define Url "https://github.com/IRANSCORDI2112/TW3-Remastered-Setup"
[Setup]
AppId={{B1C8F2D4-6E0A-4B77-8D35-91F4C7A2E6D3}
AppName=TW3 Remastered Setup
AppVersion={#AppVer}
AppPublisher=IRANSCORDI2112
AppPublisherURL={#Url}
DefaultDirName={code:GetGameDir}
AppendDefaultDirName=no
DirExistsWarning=no
UsePreviousAppDir=no
DisableProgramGroupPage=yes
DisableDirPage=no
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=commandline
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
ArchiveExtraction=full
OutputDir=dist
OutputBaseFilename=TW3-Remastered-Setup-{#AppVer}
Compression=lzma2
SolidCompression=yes
UninstallFilesDir={app}\_TW3Setup
SetupLogging=yes
WizardStyle=modern

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Files]
Source: "presets\*.ini"; DestDir: "{app}\bin\x64_dx12"; Flags: ignoreversion
Source: "shaders\*.fx"; DestDir: "{app}\bin\x64_dx12\reshade-shaders\Shaders"; Flags: ignoreversion

[Run]
Filename: "{sys}\notepad.exe"; Parameters: """{app}\_TW3Setup\relatorio.txt"""; Description: "Abrir o relatório da instalação"; Flags: postinstall nowait skipifsilent

[Code]
var
  ChoicePage: TInputOptionWizardPage;
  ModsPage: TInputDirWizardPage;
  Report, Done: TStringList;
  Stamp: String;

function IsGame(Dir: String): Boolean;
begin
  Result := (Dir <> '') and FileExists(AddBackslash(Dir) + 'bin\x64_dx12\witcher3.exe');
end;

function GetGameDir(Param: String): String;
var
  Steam, P: String;
  Lines: TArrayOfString;
  I: Integer;
begin
  Result := 'C:\Program Files (x86)\Steam\steamapps\common\The Witcher 3';
  if RegQueryStringValue(HKLM32, 'SOFTWARE\Valve\Steam', 'InstallPath', Steam) then
  begin
    P := Steam + '\steamapps\common\The Witcher 3';
    if IsGame(P) then begin Result := P; Exit; end;
    if LoadStringsFromFile(Steam + '\steamapps\libraryfolders.vdf', Lines) then
      for I := 0 to GetArrayLength(Lines) - 1 do
        if Pos('"path"', Lines[I]) > 0 then
        begin
          P := Trim(Lines[I]);
          Delete(P, 1, 6);
          P := Trim(P);
          StringChangeEx(P, '"', '', True);
          StringChangeEx(P, '\\', '\', True);
          P := AddBackslash(P) + 'steamapps\common\The Witcher 3';
          if IsGame(P) then begin Result := P; Exit; end;
        end;
  end;
  if RegQueryStringValue(HKLM32, 'SOFTWARE\GOG.com\Games\1495134320', 'path', P) and IsGame(P) then
    Result := P;
end;

procedure OpenList(Sender: TObject);
var
  Code: Integer;
begin
  ShellExecAsOriginalUser('open', '{#Url}/blob/main/MODS.md', '', '', SW_SHOWNORMAL, ewNoWait, Code);
end;

procedure InitializeWizard;
var
  B: TNewButton;
begin
  ChoicePage := CreateInputOptionPage(wpSelectDir, 'O que instalar', 'Escolha o que este instalador deve fazer.', '', True, False);
  ChoicePage.Add('Somente os presets do ReShade (Frio, Suave e Skyrim)');
  ChoicePage.Add('Presets e os mods que já baixei das páginas oficiais');
  if ExpandConstant('{param:ModsDir|}') <> '' then ChoicePage.SelectedValueIndex := 1
  else ChoicePage.SelectedValueIndex := 0;
  ModsPage := CreateInputDirPage(ChoicePage.ID, 'Mods baixados', 'Onde estão os mods que você baixou?',
    'Escolha uma pasta só com os arquivos .zip, .7z ou .rar baixados das páginas oficiais.', False, '');
  ModsPage.Add('');
  ModsPage.Values[0] := ExpandConstant('{param:ModsDir|}');
  B := TNewButton.Create(ModsPage);
  B.Parent := ModsPage.Surface;
  B.Caption := 'Abrir a lista de mods com links';
  B.Top := ModsPage.Edits[0].Top + ModsPage.Edits[0].Height + ScaleY(16);
  B.Width := ScaleX(220);
  B.Height := ScaleY(25);
  B.OnClick := @OpenList;
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := (PageID = ModsPage.ID) and (ChoicePage.SelectedValueIndex = 0);
end;

function NextButtonClick(PageID: Integer): Boolean;
begin
  Result := True;
  if (PageID = ModsPage.ID) and (Trim(ModsPage.Values[0]) <> '') and not DirExists(ModsPage.Values[0]) then
  begin
    MsgBox('Essa pasta não existe.', mbError, MB_OK);
    Result := False;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Code: Integer;
begin
  Result := '';
  if not IsGame(ExpandConstant('{app}')) then
    Result := 'The Witcher 3 (DX12) não foi encontrado nesta pasta. Volte e escolha a pasta que contém "bin" e "content".'
  else if Exec(ExpandConstant('{cmd}'), '/C tasklist /FI "IMAGENAME eq witcher3.exe" | find /I "witcher3.exe"', '', SW_HIDE, ewWaitUntilTerminated, Code) and (Code = 0) then
    Result := 'Feche The Witcher 3 antes de instalar.';
end;

procedure ListDir(Dir: String; WantDirs: Boolean; List: TStringList);
var
  F: TFindRec;
begin
  if FindFirst(AddBackslash(Dir) + '*', F) then
  try
    repeat
      if (F.Name <> '.') and (F.Name <> '..') and (((F.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) = WantDirs) then
        List.Add(F.Name);
    until not FindNext(F);
  finally
    FindClose(F);
  end;
end;

function BackupPath(Rel: String): String;
begin
  Result := ExpandConstant('{app}\_TW3Setup\backup-') + Stamp + '\' + Rel;
end;

{ Moves one path into the game folder; whatever was there goes to the backup. }
function Place(Src, Rel: String): Boolean;
var
  Dst, Bak: String;
begin
  Result := False;
  Dst := ExpandConstant('{app}\') + Rel;
  if Done.IndexOf(Lowercase(Rel)) >= 0 then
  begin
    Report.Add('  IGNORADO (repetido nesta instalação): ' + Rel);
    Exit;
  end;
  if FileExists(Dst) or DirExists(Dst) then
  begin
    Bak := BackupPath(Rel);
    if (not ForceDirectories(ExtractFileDir(Bak))) or (not RenameFile(Dst, Bak)) then
    begin
      Report.Add('  ERRO ao fazer backup, nada alterado: ' + Rel);
      Exit;
    end;
  end;
  if ForceDirectories(ExtractFileDir(Dst)) and RenameFile(Src, Dst) then
  begin
    Done.Add(Lowercase(Rel));
    Result := True;
  end
  else
    Report.Add('  ERRO ao copiar: ' + Rel);
end;

function MergeBin(Src, Rel: String): Integer;
var
  L: TStringList;
  I: Integer;
begin
  Result := 0;
  L := TStringList.Create;
  try
    ListDir(Src, False, L);
    for I := 0 to L.Count - 1 do
      if CompareText(L[I], 'witcher3.exe') <> 0 then
        if Place(Src + '\' + L[I], Rel + '\' + L[I]) then
          Result := Result + 1;
    L.Clear;
    ListDir(Src, True, L);
    for I := 0 to L.Count - 1 do
      Result := Result + MergeBin(Src + '\' + L[I], Rel + '\' + L[I]);
  finally
    L.Free;
  end;
end;

function Scan(Dir: String): Integer;
var
  L: TStringList;
  I, N: Integer;
  P, Low: String;
begin
  Result := 0;
  L := TStringList.Create;
  try
    ListDir(Dir, True, L);
    for I := 0 to L.Count - 1 do
    begin
      P := Dir + '\' + L[I];
      Low := Lowercase(L[I]);
      if (Pos('mod', Low) = 1) and DirExists(P + '\content') then
      begin
        if Place(P, 'Mods\' + L[I]) then Report.Add('  instalado: Mods\' + L[I]);
        Result := Result + 1;
      end
      else if (Pos('dlc', Low) = 1) and DirExists(P + '\content') then
      begin
        if Place(P, 'DLC\' + L[I]) then Report.Add('  instalado: DLC\' + L[I]);
        Result := Result + 1;
      end
      else if (Low = 'bin') and (DirExists(P + '\x64_dx12') or DirExists(P + '\config')) then
      begin
        N := MergeBin(P, 'bin');
        Report.Add('  instalado: ' + IntToStr(N) + ' arquivo(s) em bin');
        Result := Result + 1;
      end
      else
        Result := Result + Scan(P);
    end;
  finally
    L.Free;
  end;
end;

procedure CheckExpected(Names: String);
var
  P: Integer;
  S: String;
  F: TFindRec;
begin
  while Names <> '' do
  begin
    P := Pos(',', Names);
    if P = 0 then begin S := Names; Names := ''; end
    else begin S := Copy(Names, 1, P - 1); Delete(Names, 1, P); end;
    if FindFirst(ExpandConstant('{app}\') + S, F) then FindClose(F)
    else Report.Add('  falta: ' + S);
  end;
end;

procedure InstallMods;
var
  L: TStringList;
  I, Found: Integer;
  Src, Tmp, Ext: String;
begin
  Src := RemoveBackslashUnlessRoot(Trim(ModsPage.Values[0]));
  if (ChoicePage.SelectedValueIndex = 0) or (Src = '') or not DirExists(Src) then
  begin
    Report.Add('Nenhuma pasta de mods escolhida: só os presets foram instalados.');
    Exit;
  end;
  Tmp := ExpandConstant('{app}\_TW3Setup\tmp');
  L := TStringList.Create;
  try
    ListDir(Src, False, L);
    L.Sort;
    for I := 0 to L.Count - 1 do
    begin
      Ext := Lowercase(ExtractFileExt(L[I]));
      if (Ext = '.zip') or (Ext = '.7z') or (Ext = '.rar') then
      begin
        Report.Add(L[I]);
        WizardForm.StatusLabel.Caption := 'Extraindo ' + L[I];
        DelTree(Tmp, True, True, True);
        Found := 0;
        try
          if not ForceDirectories(Tmp) then RaiseException('pasta temporária indisponível');
          ExtractArchive(AddBackslash(Src) + L[I], Tmp, '', True, nil);
          Found := Scan(Tmp);
          if Found = 0 then
            Report.Add('  NÃO RECONHECIDO: instale manualmente, conforme a página do mod.');
        except
          Report.Add('  ERRO: ' + GetExceptionMessage);
        end;
      end;
    end;
  finally
    DelTree(Tmp, True, True, True);
    L.Free;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  D: String;
begin
  if CurStep <> ssPostInstall then Exit;
  Stamp := GetDateTimeString('yyyymmdd-hhnnss', #0, #0);
  Report := TStringList.Create;
  Done := TStringList.Create;
  try
    Report.Add('TW3 Remastered Setup {#AppVer} - ' + Stamp);
    Report.Add('');
    InstallMods;
    Report.Add('');
    Report.Add('Itens da lista ainda ausentes:');
    CheckExpected('Mods\mod0000HairworkForAllCore,Mods\mod0000globallightingfix*,Mods\modbettervanillalightingchanges,Mods\mod00YenneferFace,Mods\modYenneferHairworks,Mods\modYenneferPeltHairworks,Mods\modBeardmosImmersiveWorld');
    CheckExpected('Mods\modBloodAndSteel,DLC\dlcBloodAndSteel,Mods\modBloodyAndDirty,Mods\modExpandedFinishersProject,Mods\modFogChannel,Mods\modGraphicsControl,Mods\modInkAndIron*,Mods\modLightRewrite,DLC\dlclightrewrite');
    CheckExpected('Mods\modNativeBridge,Mods\modStopScreaming,Mods\modstopyellingatroach,Mods\modTheBlackPatchProject,Mods\modW3LivingSky,DLC\dlcw3lsitems,Mods\modWhiteFrostImpactFreeze,Mods\modworthymonstertrophies');
    CheckExpected('Mods\modlonglose*,Mods\modzGeraltEyes,Mods\mod_FilterlessToussaint,Mods\mod_MeadowsRemastered,Mods\mod__GlowingMedallionEyes*,bin\x64_dx12\tw3se,bin\x64_dx12\W3CrashFix.asi,bin\x64_dx12\W3SoundCacheFix.asi,bin\x64_dx12\W3Wetness.addon64');
    D := ExpandConstant('{app}\bin\x64_dx12\');
    if not (FileExists(D + 'ReShade.ini') or FileExists(D + 'dxgi.dll') or FileExists(D + 'd3d12.dll')) then
      Report.Add('  falta: ReShade com suporte a add-ons (https://reshade.me)');
    Report.Add('');
    Report.Add('Lista com links: {#Url}/blob/main/MODS.md');
    ForceDirectories(ExpandConstant('{app}\_TW3Setup'));
    SaveStringsToUTF8File(ExpandConstant('{app}\_TW3Setup\relatorio.txt'), [Report.Text], False);
  finally
    Report.Free;
    Done.Free;
  end;
end;