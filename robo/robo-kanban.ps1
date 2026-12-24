# Robô Kanban — baixa do Matriz o 01 (Consulta OPs x Pedidos, tela 20069) e o 02 (Consulta de Pedidos Digitados,
# tela 05002, Somente Aprovados) em .txt, direto na pasta "Arquivos atualizados até hoje".
# Mapeado em 14/12/2026 no computador do Guilherme (Matriz maximizado, tela 2880x1800).
# As posições de clique são proporções da tela (valem em outra resolução se o Matriz estiver maximizado).
# Cada passo confere o título da janela; se algo não bater, o robô para e avisa (não sai clicando no escuro).

# Instalação: baixe pelo botão "🤖 Robô do Kanban" no Kanban do painel (instalar-robo-kanban.cmd), que baixa este arquivo e roda -Instalar.
# Em cada computador: -Mapear uma vez (você aponta com o mouse onde ficam os botões; fica salvo em pontos.json).
# Atualiza sozinho: a cada execução confere no site se há versão nova deste arquivo.
param([switch]$SemPerguntar, [switch]$Mapear, [switch]$Instalar, [switch]$JaAtualizado, [switch]$DoPainel, [switch]$Vigia, [switch]$Postal, [switch]$Faturamento, [switch]$MapearFaturamento, [switch]$Base, [string]$So, [switch]$Shopify, [long]$Desde, [long]$DesdePed, [long]$DesdeProd)   # -DoPainel: chamado pelo botão do painel (link robokanban:)
if ($MapearFaturamento) { $Mapear = $true }   # só os 2 pontos do Faturamento (usuário do Matriz com menu diferente)
$URL_ROBO = 'https://painel.dashuniformes.com.br/robo/robo-kanban.ps1'
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices; using System.Collections.Generic;
public class RK {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int x, int y, int d, int e);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int k);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern void keybd_event(byte k, byte s, int f, int e);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, int m, int w, int l);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  public static int Larg(IntPtr h) { RECT r; GetWindowRect(h, out r); return r.R - r.L; }
  public static uint Pid(IntPtr h) { uint p; GetWindowThreadProcessId(h, out p); return p; }
  public static List<KeyValuePair<IntPtr,string>> Todas(uint pid) {
    var L = new List<KeyValuePair<IntPtr,string>>();
    EnumWindows(delegate(IntPtr h, IntPtr p) { uint wp; GetWindowThreadProcessId(h, out wp);
      if (wp != pid) return true; var sb = new StringBuilder(512); GetWindowText(h, sb, 512);
      L.Add(new KeyValuePair<IntPtr,string>(h, sb.ToString())); return true; }, IntPtr.Zero);
    return L; }
  [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, IntPtr p);
  // controles de dentro de uma janela (a janela de filtro do Matriz tem listas e botões "de verdade", achados pelo nome)
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr p, EnumProc f, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, StringBuilder l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, string l);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, IntPtr l);
  public static List<IntPtr> Filhos(IntPtr p) { var L = new List<IntPtr>(); EnumChildWindows(p, delegate(IntPtr h, IntPtr x) { L.Add(h); return true; }, IntPtr.Zero); return L; }
  public static string Classe(IntPtr h) { var s = new StringBuilder(256); GetClassName(h, s, 256); return s.ToString(); }
  public static string Texto(IntPtr h) { var s = new StringBuilder(512); GetWindowText(h, s, 512); return s.ToString(); }
  // itens do menu do botão direito que está aberto (sem os traços separadores)
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindow(string c, string t);
  [DllImport("user32.dll")] static extern int GetMenuItemCount(IntPtr m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetMenuString(IntPtr m, uint i, StringBuilder s, int n, uint f);
  [DllImport("user32.dll")] static extern uint GetMenuState(IntPtr m, uint i, uint f);
  public static List<string> ItensDoMenu() { var L = new List<string>(); IntPtr w = FindWindow("#32768", null); if (w == IntPtr.Zero || !IsWindowVisible(w)) return L;
    IntPtr m = SendMessage(w, 0x01E1, IntPtr.Zero, IntPtr.Zero); int n = GetMenuItemCount(m);
    for (int i = 0; i < n; i++) { if ((GetMenuState(m, (uint)i, 0x400) & 0x800) != 0) continue; var s = new StringBuilder(300); GetMenuString(m, (uint)i, s, 299, 0x400); L.Add(s.ToString().Replace("&", "")); }
    return L; }
  public static int Num(IntPtr h, int m, int w) { return (int)(long)SendMessage(h, m, (IntPtr)w, IntPtr.Zero); }
  public static int Achar(IntPtr h, string t) { return (int)(long)SendMessage(h, 0x0158, (IntPtr)(-1), t); }   // CB_FINDSTRINGEXACT
  public static string ItemLista(IntPtr h, int i) { int n = Num(h, 0x018A, i); if (n < 0) return ""; var s = new StringBuilder(n + 2); SendMessage(h, 0x0189, (IntPtr)i, s); return s.ToString(); }
  public static void ClicarNo(IntPtr h) { RECT q; GetWindowRect(h, out q); SetCursorPos((q.L + q.R) / 2, (q.T + q.B) / 2); System.Threading.Thread.Sleep(150); mouse_event(2,0,0,0,0); mouse_event(4,0,0,0,0); }
  public static List<KeyValuePair<IntPtr,string>> Janelas(uint pid) {
    var L = new List<KeyValuePair<IntPtr,string>>();
    EnumWindows(delegate(IntPtr h, IntPtr p) {
      if (!IsWindowVisible(h)) return true; uint wp; GetWindowThreadProcessId(h, out wp);
      if (pid != 0 && wp != pid) return true;
      var sb = new StringBuilder(512); GetWindowText(h, sb, 512); var t = sb.ToString();
      if (t.Length > 0) L.Add(new KeyValuePair<IntPtr,string>(h, t)); return true; }, IntPtr.Zero);
    return L; }
}
"@
[void][RK]::SetProcessDPIAware()

# pasta dos arquivos: a "Arquivos atualizados até hoje" ao lado da pasta do robô (computador do Guilherme, OneDrive);
# nos outros computadores (robô instalado em Documentos\RoboKanban) fica dentro da própria pasta do robô
$PASTA = Join-Path (Split-Path $PSScriptRoot -Parent) 'Arquivos atualizados até hoje'
if (-not (Test-Path $PASTA)) { $PASTA = Join-Path $PSScriptRoot 'Arquivos atualizados até hoje'; New-Item -ItemType Directory -Force $PASTA | Out-Null }
$PONTOS = Join-Path $PSScriptRoot 'pontos.json'
$LOG = Join-Path $PSScriptRoot 'robo-kanban.log'
$COMPLETA = $Base -and -not $So; $PASSO0 = 0   # base completa: os relatórios da Base e, na sequência, os do Kanban
# andamento para o painel: robo-status.json na pasta dos arquivos (o botão "Atualizar Kanban" do painel lê e mostra na caixinha)
function Status($passo, $texto, [switch]$Fim, [switch]$Erro) {
  try { $o = [ordered]@{ passo = $passo + [int]$script:PASSO0; total = $(if ($COMPLETA) { 17 } else { 5 }); base = [bool]$COMPLETA; texto = $texto; fim = [bool]$Fim; erro = [bool]$Erro; painel = [bool]$DoPainel; at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }
        [IO.File]::WriteAllText((Join-Path $PASTA 'robo-status.json'), ($o | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)) } catch {} }
# link robokanban: — deixa o painel chamar o robô (registrado a cada execução, só para este usuário do Windows)
function RegistrarLink($arq) {
  try { $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"; $k = 'HKCU:\Software\Classes\robokanban'
    $cmd = "`"$ps`" -NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$arq`" -SemPerguntar -DoPainel"
    if ((Get-ItemProperty -Path "$k\shell\open\command" -ErrorAction SilentlyContinue).'(default)' -ne $cmd) {
      New-Item -Path "$k\shell\open\command" -Force | Out-Null
      Set-ItemProperty -Path $k -Name '(default)' -Value 'URL:Robô Kanban'; Set-ItemProperty -Path $k -Name 'URL Protocol' -Value ''
      Set-ItemProperty -Path "$k\shell\open\command" -Name '(default)' -Value $cmd } } catch {} }
# vigia: fica ligado escondido (liga com o Windows) e roda o robô quando o painel deixa o bilhete robo-pedido.json na pasta — não depende do navegador abrir programas
function LigarVigia($arq) {
  try { $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $ws = New-Object -ComObject WScript.Shell; $l = $ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Startup')) 'Robô Kanban - vigia.lnk'))
    $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$arq`" -Vigia"; $l.WindowStyle = 7; $l.Save()
    $vivo = $false; try { $m = [Threading.Mutex]::OpenExisting('Local\RoboKanbanVigia'); $m.Dispose(); $vivo = $true } catch {}
    if (-not $vivo) { Start-Process $ps -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$arq`"", '-Vigia' -WindowStyle Hidden } } catch {} }
function Log($t) { $l = (Get-Date -Format 'dd/MM HH:mm:ss') + '  ' + $t; try { Add-Content -Path $LOG -Value $l -Encoding UTF8 } catch {}; Write-Host $l }
# qualquer erro inesperado aparece numa mensagem (em vez de o robô sumir sem dizer nada)
trap { $m = "$_"; Log "ERRO: $m"; Status 0 "deu erro: $m" -Erro; [System.Windows.Forms.MessageBox]::Show("O robô deu erro:`n`n$m`n`nMande uma foto desta mensagem para o Guilherme.", 'Robô Kanban', 'OK', 'Error', 'Button1', 'DefaultDesktopOnly') | Out-Null; exit 1 }

# Shopify (08 pedidos e 19 produtos): acha os arquivos baixados, confere e copia para a pasta da base (o anterior vai para _anteriores).
# Quem baixa é a EtapaShopify (pelos e-mails) ou a própria pessoa, clicando no link.
$SHAV = @{}
function PegarShopify($down, [datetime]$desde) { Add-Type -AssemblyName System.IO.Compression.FileSystem; $o = [ordered]@{ at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }
  foreach ($q in @(@('pedidos', 'orders_export', '^"?Name"?,"?Email"?,.*Created at'), @('produtos', 'products_export', '^"?Handle"?,"?Title"?,'))) { $i = [ordered]@{ ok = $false; txt = '' }
    $f = Get-ChildItem -LiteralPath $down -File -Filter "$($q[1])*.zip" -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $desde -and $_.Length -gt 0 } | Sort-Object LastWriteTime | Select-Object -Last 1
    if ($f) { try { $z = [IO.Compression.ZipFile]::OpenRead($f.FullName)
          try { $e = $z.Entries | Where-Object { $_.Name -match '\.csv$' } | Select-Object -First 1; if (-not $e) { throw 'o zip não tem o CSV.' }; $sr = New-Object IO.StreamReader($e.Open(), [Text.Encoding]::UTF8); $cab = $sr.ReadLine(); $sr.Close() } finally { $z.Dispose() }
          if ($cab -notmatch $q[2]) { throw 'o arquivo não tem as colunas esperadas.' }
          $velhos = @(Get-ChildItem -LiteralPath $PASTA -File -Filter "$($q[1])*.zip"); $ult = $velhos | Sort-Object LastWriteTime | Select-Object -Last 1
          if (-not ($ult -and $ult.Length -eq $f.Length -and $ult.LastWriteTime -eq $f.LastWriteTime)) {
            if ($ult -and $f.Length -lt 0.7 * $ult.Length) { $script:SHAV[$q[0]] = 'bem menor que o anterior: confira se exportou tudo' } else { $script:SHAV.Remove($q[0]) }
            $ant = Join-Path $PASTA '_anteriores'; New-Item -ItemType Directory -Force $ant | Out-Null; $tmp = Join-Path $PASTA "$($q[1])_1.zip.tmp"; Copy-Item -LiteralPath $f.FullName $tmp -Force
            foreach ($v in $velhos) { Move-Item -LiteralPath $v.FullName (Join-Path $ant ($v.BaseName + ' (' + $v.LastWriteTime.ToString('yyyy-MM-dd-HH-mm-ss') + ').zip')) -Force }
            Move-Item -LiteralPath $tmp (Join-Path $PASTA "$($q[1])_1.zip") -Force; Log "Shopify: $($q[0]) copiado de Downloads ($($f.Name))" }
          if ($script:SHAV[$q[0]]) { $i.aviso = $script:SHAV[$q[0]] }; $i.ok = $true; $i.txt = $f.LastWriteTime.ToString('dd/MM HH:mm') } catch { $i.txt = $(if ($_.Exception.Message -match 'OpenRead') { 'ainda baixando, ou o arquivo veio com defeito' } else { $_.Exception.Message }) } }   # ainda baixando ou arquivo errado: tenta de novo na próxima volta
    $o[$q[0]] = $i }
  $o.msg = [string]$script:SHMSG; $o.erro = [bool]$script:SHERRO
  [IO.File]::WriteAllText((Join-Path $PASTA 'robo-shopify.json'), ($o | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)); return ($o.pedidos.ok -and $o.produtos.ok) }

# ---- modo vigia ----
if ($Vigia) {
  $mx = New-Object Threading.Mutex($false, 'Local\RoboKanbanVigia'); $livre = try { $mx.WaitOne(0) } catch [Threading.AbandonedMutexException] { $true }; if (-not $livre) { exit 0 }   # já tem um vigia ligado
  $ped = Join-Path $PASTA 'robo-pedido.json'; $hb = Join-Path $PASTA 'robo-vigia.json'; $ver = (Get-Item $PSCommandPath).LastWriteTime
  $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"; $proc = $null; $ultHb = [datetime]::MinValue; Log 'vigia ligado'
  while ($true) {
    try {
      $rodando = [bool]($proc -and -not $proc.HasExited)
      if (((Get-Date) - $ultHb).TotalSeconds -ge 15) { [IO.File]::WriteAllText($hb, ('{"at":' + [DateTimeOffset]::Now.ToUnixTimeMilliseconds() + ',"base":true,"rodando":' + $rodando.ToString().ToLower() + '}'), (New-Object Text.UTF8Encoding $false)); $ultHb = Get-Date }
      $pedSh = Join-Path $PASTA 'robo-pedido-shopify.json'
      if (-not $rodando -and (Test-Path $pedSh)) { $js = [IO.File]::ReadAllText($pedSh) | ConvertFrom-Json; $ds = [long]$js.desde; Remove-Item $pedSh -Force; Log 'vigia: buscando os arquivos do Shopify pelos e-mails'; $rodando = $true
        $proc = Start-Process $ps -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Minimized', '-File', "`"$PSCommandPath`"", '-Shopify', '-Desde', $ds, '-DesdePed', ([long]$js.pedidos), '-DesdeProd', ([long]$js.produtos), '-SemPerguntar', '-DoPainel', '-JaAtualizado' -PassThru }
      if (Test-Path $ped) { $ehBase = [IO.File]::ReadAllText($ped) -match '"tipo":"base"'; Remove-Item $ped -Force
        if (-not $rodando) { Log "vigia: pedido do painel$(if ($ehBase) { ' (base completa)' }), chamando o robô"; $av = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Minimized', '-File', "`"$PSCommandPath`"", '-SemPerguntar', '-DoPainel'); if ($ehBase) { $av += '-Base' }; $proc = Start-Process $ps -ArgumentList $av -PassThru } }
      if (-not $rodando -and (Get-Item $PSCommandPath).LastWriteTime -ne $ver) {   # o robô se atualizou pelo site: reinicia o vigia com a versão nova
        Log 'vigia: robô novo, reiniciando o vigia'; $mx.ReleaseMutex(); $mx.Dispose()
        Start-Process $ps -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$PSCommandPath`"", '-Vigia' -WindowStyle Hidden; exit 0 }
    } catch { try { Log ('vigia: ' + $_.Exception.Message) } catch {} }
    Start-Sleep -Milliseconds 1500 } }

# ---- instalação: Documentos\RoboKanban + atalhos na área de trabalho ----
if ($Instalar) {
  # instala em Documentos\RoboKanban; se o computador não deixar gravar lá (antivírus/OneDrive), usa a pasta do usuário (C:\Users\<nome>\RoboKanban)
  $alvo = $null
  foreach ($base in @([Environment]::GetFolderPath('MyDocuments'), $env:USERPROFILE)) {
    try { $dest = Join-Path $base 'RoboKanban'; New-Item -ItemType Directory -Force $dest -ErrorAction Stop | Out-Null
      $alvo = Join-Path $dest 'robo-kanban.ps1'
      if ($PSCommandPath -ne $alvo) { Copy-Item $PSCommandPath $alvo -Force -ErrorAction Stop }
      New-Item -ItemType Directory -Force (Join-Path $dest 'Arquivos atualizados até hoje') -ErrorAction Stop | Out-Null; break
    } catch { Log ('não consegui instalar em ' + $dest + ': ' + $_.Exception.Message); $alvo = $null } }
  if (-not $alvo) { [void][System.Windows.Forms.MessageBox]::Show("Não consegui gravar o robô nem em Documentos nem na pasta do usuário. O antivírus deste computador está bloqueando.`n`nMande uma foto desta mensagem para o Guilherme.", 'Robô Kanban', 'OK', 'Error'); exit 1 }
  try { Unblock-File $alvo } catch {}
  $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
  $ico = if (Test-Path 'C:\Sisfab_SQL\SisFab.exe') { 'C:\Sisfab_SQL\SisFab.exe,0' } else { "$ps,0" }
  $desk = [Environment]::GetFolderPath('Desktop'); $ws = New-Object -ComObject WScript.Shell
  foreach ($a in @(@('Atualizar Kanban', '-WindowStyle Minimized ', ''), @('Robô Kanban - mapear', '-WindowStyle Minimized ', ' -Mapear'))) {
    $l = $ws.CreateShortcut((Join-Path $desk ($a[0] + '.lnk')))
    $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass " + $a[1] + "-File `"$alvo`"" + $a[2]
    $l.WorkingDirectory = $dest; $l.IconLocation = $ico; $l.Save() }
  RegistrarLink $alvo; LigarVigia $alvo
  try { [IO.File]::WriteAllText((Join-Path $dest 'Arquivos atualizados até hoje\robo-status.json'), '{"passo":0,"texto":"instalado","fim":false,"erro":false,"painel":false,"at":0}', (New-Object Text.UTF8Encoding $false)) } catch {}   # o botão do painel reconhece que está instalado
  $jaMap = Test-Path (Join-Path $dest 'pontos.json')
  $r = [System.Windows.Forms.MessageBox]::Show("Robô instalado em $dest`n`nNa área de trabalho: 'Atualizar Kanban' e 'Robô Kanban - mapear'. No painel, use o botão 'Atualizar Kanban' do Kanban." + $(if ($jaMap) { "`n`nEste computador já foi mapeado antes. Quer mapear de novo?" } else { "`n`nAgora falta MAPEAR uma vez: abra o Matriz MAXIMIZADO, na tela inicial, e clique em OK." }), 'Robô Kanban', 'OKCancel', 'Information')
  if ($r -eq 'OK') { & $ps -NoProfile -ExecutionPolicy Bypass -File $alvo -Mapear }
  exit 0 }

# ---- -Postal: só as etiquetas do Portal Postal (atalho "login Portal Postal": uma vez em cada computador, espera o login por até 10 min) ----
# (a etapa roda no robô só onde esse login já foi feito alguma vez)
# ---- Portal Postal: etiquetas impressas (rastreio dos Correios) ----
# Abre uma janela do Chrome só do robô (pasta RoboKanban-navegador do usuário), que guarda o login do site; a senha é digitada pela pessoa, no próprio site,
# e nunca passa pelo robô. Baixa Etiquetas › Impressas (últimos 30 dias, Modelo CSV) em etiquetas_impressas.csv. Se falhar, avisa e o resto segue normal.
$PP_URL = 'https://cliente.portalpostal.com.br/etiquetas/impressas'
function PPChamar($c, $metodo, $params) {
  $c.id++; $id = $c.id; $txt = @{ id = $id; method = $metodo; params = $(if ($params) { $params } else { @{} }) } | ConvertTo-Json -Compress -Depth 6
  $by = [Text.Encoding]::UTF8.GetBytes($txt); $lim = New-Object Threading.CancellationTokenSource 30000
  [void]$c.ws.SendAsync((New-Object 'ArraySegment[byte]' -ArgumentList @(, $by)), 'Text', $true, $lim.Token).GetAwaiter().GetResult()
  $buf = New-Object byte[] 65536
  while ($true) {
    $ms = New-Object IO.MemoryStream
    do { $r = $c.ws.ReceiveAsync((New-Object 'ArraySegment[byte]' -ArgumentList @(, $buf)), $lim.Token).GetAwaiter().GetResult(); $ms.Write($buf, 0, $r.Count) } while (-not $r.EndOfMessage)
    $m = [Text.Encoding]::UTF8.GetString($ms.ToArray()) | ConvertFrom-Json
    if ($m.id -eq $id) { if ($m.error) { throw "navegador: $($m.error.message)" }; return $m.result } } }   # o resto são avisos do navegador
function PPJs($c, $js) { $r = PPChamar $c 'Runtime.evaluate' @{ expression = $js; returnByValue = $true; awaitPromise = $true }
  if ($r.exceptionDetails) { throw "página: $($r.exceptionDetails.exception.description)" }; return $r.result.value }
function PPEsperar($c, $js, $seg) { $fim = (Get-Date).AddSeconds($seg)
  while ((Get-Date) -lt $fim) { try { $v = PPJs $c $js; if ($v) { return $v } } catch { if ($c.ws.State -ne 'Open') { throw 'a janela do Portal Postal foi fechada.' } }; Start-Sleep -Milliseconds 500 }
  return $null }
function PortalPostal([int]$segLogin = 120) {
  $chr = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $chr) { throw 'o Chrome não está instalado neste computador.' }
  $perf = Join-Path $env:USERPROFILE 'RoboKanban-navegador'; $baixa = Join-Path $perf 'baixados'
  New-Item -ItemType Directory -Force $baixa | Out-Null; Get-ChildItem $baixa -File | Remove-Item -Force
  $pa = Join-Path $perf 'DevToolsActivePort'; if (Test-Path $pa) { Remove-Item $pa -Force -ErrorAction SilentlyContinue }
  Start-Process $chr -ArgumentList "--user-data-dir=`"$perf`"", '--remote-debugging-port=0', '--no-first-run', '--no-default-browser-check', '--disable-sync', '--window-size=1200,850', $PP_URL
  $c = @{ ws = $null; id = 0 }
  try {
    for ($n = 0; $n -lt 40 -and -not (Test-Path $pa); $n++) { Start-Sleep -Milliseconds 500 }
    if (-not (Test-Path $pa)) { throw 'a janela do robô não abriu (feche a janela antiga do Portal Postal, se houver, e tente de novo).' }
    $porta = [int]((Get-Content $pa)[0]); $alvo = $null
    for ($n = 0; $n -lt 20 -and -not $alvo; $n++) { Start-Sleep -Milliseconds 500; try { $alvo = @((Invoke-RestMethod "http://127.0.0.1:$porta/json" -TimeoutSec 5) | Where-Object { $_.type -eq 'page' -and $_.url -match 'portalpostal' })[0] } catch {} }
    if (-not $alvo) { throw 'não achei a página do Portal Postal na janela do robô.' }
    $c.ws = New-Object Net.WebSockets.ClientWebSocket
    [void]$c.ws.ConnectAsync([Uri]$alvo.webSocketDebuggerUrl, (New-Object Threading.CancellationTokenSource 15000).Token).GetAwaiter().GetResult()
    # 1) logado? (sem login o site leva para a tela com a senha)
    $tela = "(location.host==='cliente.portalpostal.com.br'&&/impressas/.test(location.pathname)&&/Etiquetas Impressas \/ /.test(document.body.innerText))?'ok':(document.querySelector('input[type=password]')?'login':(location.host==='cliente.portalpostal.com.br'&&document.body.innerText.length>300?'dentro':''))"
    $st = PPEsperar $c $tela 30
    if ($st -eq 'login') {
      Log 'Portal Postal: esperando a pessoa fazer o login'; Status 4 'O Portal Postal pediu login. Entre com usuário e senha na janela dele que está aberta (espero 2 minutos)…'
      [void](PPChamar $c 'Page.bringToFront' $null)
      if (-not (PPEsperar $c "location.host==='cliente.portalpostal.com.br'&&!document.querySelector('input[type=password]')&&document.body.innerText.length>300" $segLogin)) { throw 'o Portal Postal está pedindo login. Rode de novo e entre na janela dele.' }
      Start-Sleep -Seconds 2; $st = 'dentro' }
    if ($st -ne 'ok') { [void](PPChamar $c 'Page.navigate' @{ url = $PP_URL }); if ((PPEsperar $c "($tela)==='ok'" 30) -ne $true) { throw 'a tela Etiquetas › Impressas não abriu.' } }
    Start-Sleep -Seconds 1
    # 2) datas (últimos 30 dias) e Pesquisar
    $d1 = (Get-Date).AddDays(-30).ToString('dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture); $d2 = (Get-Date).ToString('dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture)
    $dt = PPJs $c "(function(){var L=[].slice.call(document.querySelectorAll('input[placeholder^=`"Data `"]'));if(L.length!==2)return 'campos de data: '+L.length;['$d1','$d2'].forEach(function(v,i){var e=L[i];e.focus();Object.getOwnPropertyDescriptor(HTMLInputElement.prototype,'value').set.call(e,v);e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}));e.blur();});return L.map(function(e){return e.value;}).join(' a ');})()"
    if ($dt -ne "$d1 a $d2") { throw "não consegui preencher as datas ($dt)." }
    $antes = PPJs $c "(document.body.innerText.match(/(\d[\d.]*) Etiquetas Impressas/)||[])[1]"
    $ok = PPJs $c "(function(){var b=[].slice.call(document.querySelectorAll('button')).filter(function(x){return /Pesquisar/.test(x.innerText);})[0];if(!b||b.disabled)return false;b.click();return true;})()"
    if (-not $ok) { throw 'não achei o botão Pesquisar.' }
    [void](PPEsperar $c "(document.body.innerText.match(/(\d[\d.]*) Etiquetas Impressas/)||[])[1]!=='$antes'" 20); Start-Sleep -Seconds 2
    $qt = [int]((PPJs $c "(document.body.innerText.match(/(\d[\d.]*) Etiquetas Impressas/)||[])[1]||'0'") -replace '\D', '')
    if ($qt -lt 1) { throw "a busca de $dt não trouxe etiquetas." }
    # 3) setinha para baixo › Modelo CSV, direto numa pasta do robô (sem janela de salvar)
    [void](PPChamar $c 'Browser.setDownloadBehavior' @{ behavior = 'allow'; downloadPath = $baixa })
    $ok = PPJs $c "(function(){var b=[].slice.call(document.querySelectorAll('button')).filter(function(x){return /Exportar Arquivo/.test(x.textContent)||/delete icon/.test(x.getAttribute('aria-label')||'');})[0];if(!b)return false;b.click();return true;})()"
    if (-not $ok) { throw 'não achei o botão de baixar.' }
    if (-not (PPEsperar $c "(function(){var i=[].slice.call(document.querySelectorAll('[role=menuitem],.mat-mdc-menu-item,.mat-menu-item')).filter(function(x){return /^\s*Modelo CSV\s*$/.test(x.innerText);})[0];if(!i)return false;i.click();return true;})()" 10)) { throw 'não achei o Modelo CSV na lista.' }
    $arq = $null
    for ($n = 0; $n -lt 60 -and -not $arq; $n++) { Start-Sleep -Milliseconds 500; $arq = Get-ChildItem $baixa -File | Where-Object { $_.Extension -ne '.crdownload' -and $_.Extension -ne '.tmp' -and $_.Length -gt 0 } | Select-Object -First 1 }
    if (-not $arq) { throw 'o arquivo não baixou.' }
    # 4) confere antes de trocar o arquivo da pasta
    $li = [IO.File]::ReadAllLines($arq.FullName, [Text.Encoding]::UTF8)
    if ($li[0] -notmatch 'OBJETO;' -or $li[0] -notmatch 'NF_PEDIDO') { throw 'o arquivo baixado não tem as colunas esperadas.' }
    $nl = @($li | Select-Object -Skip 1 | Where-Object { $_ -match '^"?[A-Z]{2}\d{9}[A-Z]{2}' }).Count
    if ($nl -lt $qt) { throw "o arquivo veio incompleto ($nl de $qt etiquetas)." }
    Move-Item $arq.FullName (Join-Path $PASTA 'etiquetas_impressas.csv') -Force
    Log "✓ etiquetas_impressas.csv salvo ($nl etiquetas, $dt)"; return $nl
  } finally {
    try { if ($c.ws -and $c.ws.State -eq 'Open') { [void](PPChamar $c 'Browser.close' $null) } } catch {} } }
function EtapaPostal([int]$segLogin = 120) {
  $o = [ordered]@{ ok = $true; txt = ''; at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }
  try { [void](PortalPostal $segLogin) } catch { $o.ok = $false; $o.txt = $_.Exception.Message; Log ('Portal Postal: ' + $o.txt) }
  try { [IO.File]::WriteAllText((Join-Path $PASTA 'robo-postal.json'), ($o | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)) } catch {}
  return $o }
if ($Postal) { $r = EtapaPostal 600; [void][System.Windows.Forms.MessageBox]::Show($(if ($r.ok) { 'Etiquetas do Portal Postal baixadas. O login ficou guardado na janela do robô.' } else { 'Portal Postal: ' + $r.txt }), 'Robô Kanban'); exit 0 }

# ---- atualiza sozinho pelo site (se não tiver internet, segue com a versão que tem) ----
if (-not $JaAtualizado -and -not $Mapear) {
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $tmp = Join-Path $env:TEMP 'robo-kanban-novo.ps1'
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 15 -Uri ($URL_ROBO + '?t=' + [DateTime]::Now.Ticks) -OutFile $tmp
    $novo = [IO.File]::ReadAllBytes($tmp); $atual = [IO.File]::ReadAllBytes($PSCommandPath)
    if ($novo.Length -gt 2000 -and [Text.Encoding]::UTF8.GetString($novo).Contains('URL_ROBO') -and -not [Linq.Enumerable]::SequenceEqual($novo, $atual)) {
      [IO.File]::WriteAllBytes($PSCommandPath, $novo); Log 'robô atualizado pelo site'
      $ar = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-JaAtualizado'); if ($SemPerguntar) { $ar += '-SemPerguntar' }; if ($DoPainel) { $ar += '-DoPainel' }; if ($Base) { $ar += '-Base' }; if ($So) { $ar += @('-So', $So) }
      Start-Process "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList $ar -WindowStyle Minimized; exit 0 } }
  catch { Log ('sem atualização pelo site: ' + $_.Exception.Message) } }
# atalho para o login do Portal Postal (uma vez por computador): aparece na área de trabalho enquanto as etiquetas não foram baixadas aqui
function AtalhoPostal($arq, $desk) {
  try { $lk = Join-Path $desk 'Robô Kanban - login Portal Postal.lnk'
    if ((Test-Path (Join-Path $env:USERPROFILE 'RoboKanban-navegador')) -and (Test-Path (Join-Path $PASTA 'etiquetas_impressas.csv'))) { return }   # já baixou alguma vez aqui: o login funcionou
    if (Test-Path $lk) { return }
    $ws = New-Object -ComObject WScript.Shell; $l = $ws.CreateShortcut($lk); $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$arq`" -Postal"; $l.WorkingDirectory = Split-Path $arq -Parent; $l.IconLocation = "$ps,0"; $l.Save() } catch { Log ('atalho do Portal Postal: ' + $_.Exception.Message) } }
function Aviso($texto, $icone) { [System.Windows.Forms.MessageBox]::Show($texto, 'Robô Kanban', 'OK', $icone, 'Button1', 'DefaultDesktopOnly') | Out-Null }   # DefaultDesktopOnly = na frente de tudo
function Foto { try { $b = New-Object System.Drawing.Bitmap $TELA.Width, $TELA.Height; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($TELA.X, $TELA.Y, 0, 0, $b.Size)
    $b.Save((Join-Path $PSScriptRoot 'robo-erro.png')); $g.Dispose(); $b.Dispose(); return $true } catch { return $false } }
$script:SUAVE = $false   # ligado nas etapas extras: a falha volta para a etapa, que avisa e segue
function Falha($t) {
  if ($script:SUAVE) { throw $t }
  Log "PAROU: $t"; Status 0 $t -Erro
  if (Foto) { $t += "`n`n(foto da tela salva em robo-erro.png, na pasta do robô)" }
  if (-not $DoPainel) { Aviso "O robô parou:`n`n$t`n`nNada foi apagado. Confira o Matriz e rode de novo." 'Warning' }   # pelo painel, o aviso aparece lá
  exit 1 }

# tela inteira (pixels de verdade); posições mapeadas numa referência de 1389 x 868
RegistrarLink $PSCommandPath; LigarVigia $PSCommandPath; AtalhoPostal $PSCommandPath ([Environment]::GetFolderPath('Desktop'))
if (-not $Mapear) { $RMX = New-Object Threading.Mutex($false, 'Local\RoboKanbanRobo'); $livre = try { $RMX.WaitOne(0) } catch [Threading.AbandonedMutexException] { $true }; if (-not $livre) { Log 'já tem um robô rodando; esta chamada foi ignorada'; exit 0 } }   # nunca dois robôs ao mesmo tempo (vigia + link)
$TELA = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
function P($x, $y) { @([int]($TELA.X + $x / 1389 * $TELA.Width), [int]($TELA.Y + $y / 868 * $TELA.Height)) }
$PT = @{
  listaConsultas = P 28 156    # 2º ícone da coluna da esquerda (tela inicial) — abre "Selecione o Registro"
  linha20069     = P 240 378   # linha "20069 Consulta OPs x Pedidos" na lista
  menuModulos    = P 28 216    # 3º ícone da coluna da esquerda (tela inicial) — mostra os módulos (Gerencial, Vendas…)
  vendas         = P 104 650   # módulo Vendas (tela inicial)
  pedDigitados   = P 320 382   # "Consulta de Pedidos Digitados" dentro de Vendas
  lupa           = P 1324 38   # lupa (pesquisar) das telas de consulta
  sair           = P 1370 38   # botão sair (seta) das telas de consulta
  grade          = P 500 300   # um ponto dentro da grade de resultado
  aprovacao      = P 678 367   # lista 'Aprovação do Pedido' (aba Filtros da 05002) — abre em 'Todos'
  opcoesAux      = P 1259 38   # setinha "Opções Auxiliares da Tela" (ao lado do ícone de lista) — menu com "Pesquisa Personalizada"
}
# posições mapeadas neste computador (-Mapear) valem mais que as do computador do Guilherme
if (Test-Path $PONTOS) { $pj = Get-Content $PONTOS -Raw -Encoding UTF8 | ConvertFrom-Json
  if (-not $Mapear -and (-not $pj.menuModulos -or -not $pj.opcoesAux)) { Falha 'O mapeamento deste computador é antigo (agora o robô também baixa o 03 – Pronta entrega). Clique no atalho "Robô Kanban - mapear" e faça os 10 pontos de novo.' }
  foreach ($k in @($PT.Keys) + 'fatModulo', 'fatConsulta') { if ($pj.$k) { $PT[$k] = @([int]($TELA.X + $pj.$k[0] * $TELA.Width), [int]($TELA.Y + $pj.$k[1] * $TELA.Height)) } } }
# sem mapeamento neste computador: os pontos da janela de filtro (pronta entrega) não têm como ser adivinhados
if (-not $Mapear -and -not (Test-Path $PONTOS)) { Falha 'Este computador ainda não foi mapeado. Clique no atalho "Robô Kanban - mapear" (10 pontos) e depois rode de novo.' }

# grava os pontos novos sem perder os que já estavam salvos (os 10 do Kanban e os 2 do Faturamento são mapeados em separado)
function SalvarPontos($res) {
  if (Test-Path $PONTOS) { $ant = Get-Content $PONTOS -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($q in $ant.PSObject.Properties) { if (-not $res.ContainsKey($q.Name)) { $res[$q.Name] = $q.Value } } }
  $res | ConvertTo-Json | Set-Content $PONTOS -Encoding UTF8 }
if ($Mapear) {
  $passos = @(
    @('listaConsultas', 'Na TELA INICIAL do Matriz, aponte o 2º ícone da coluna da esquerda (o que abre "Selecione o Registro").'),
    @('linha20069',     'Clique nesse ícone para abrir a lista. Aponte a linha "20069 Consulta OPs x Pedidos".'),
    @('lupa',           'Abra a 20069 (duplo clique na linha). Aponte a LUPA (pesquisar), no alto à direita.'),
    @('sair',           'Aponte o botão de SAIR (seta verde no canto de cima, à direita).'),
    @('grade',          'Clique na lupa e espere a lista aparecer. Aponte um ponto no MEIO da grade de resultado.'),
    @('menuModulos',    'Feche a tela (botão sair). Na tela inicial, aponte o 3º ÍCONE de cima para baixo da coluna da esquerda (o que mostra os módulos).'),
    @('vendas',         'Clique nesse ícone. Aponte o módulo VENDAS.'),
    @('pedDigitados',   'Clique em Vendas. Aponte "Consulta de Pedidos Digitados".'),
    @('aprovacao',      'Abra a Consulta de Pedidos Digitados. Aponte a lista "Aprovação do Pedido" (a caixinha).'),
    @('opcoesAux',      'Aponte a SETINHA ao lado do ícone de lista, no alto à direita ("Opções Auxiliares da Tela"). Depois feche a tela de pedidos.')
  )
  if ($MapearFaturamento) { $passos = @(
    @('fatModulo',   'Na TELA INICIAL do Matriz, clique no 3º ÍCONE da coluna da esquerda (o que mostra os módulos). Aponte o módulo FATURAMENTO.'),
    @('fatConsulta', 'Clique em Faturamento. Aponte "Consulta de Faturamentos" (só aponte, não precisa abrir).')) }
  # a janela preta do PowerShell sai da frente (cobria o Matriz)
  try { Add-Type -Name CW -Namespace RKc -MemberDefinition '[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();'; [void][RK]::ShowWindow([RKc.CW]::GetConsoleWindow(), 6) } catch {}
  # tamanho proporcional à escala da tela (em telas de alta resolução a caixinha ficava minúscula e cortava o texto)
  $esc = [System.Drawing.Graphics]::FromHwnd([IntPtr]::Zero).DpiX / 96
  $f = New-Object System.Windows.Forms.Form; $f.Text = 'Robô Kanban — mapear (pode arrastar e aumentar)'; $f.TopMost = $true
  $f.Width = [int](640 * $esc); $f.Height = [int](260 * $esc); $f.FormBorderStyle = 'SizableToolWindow'
  $f.StartPosition = 'Manual'; $f.Left = $TELA.Right - $f.Width - [int](20 * $esc); $f.Top = $TELA.Bottom - $f.Height - [int](70 * $esc)
  $lb = New-Object System.Windows.Forms.Label; $lb.Dock = 'Fill'; $lb.Font = New-Object System.Drawing.Font('Segoe UI', 13); $lb.Padding = [int](10 * $esc); $lb.BackColor = 'LightYellow'; $f.Controls.Add($lb)
  $f.Show(); $f.WindowState = 'Normal'; $f.Activate(); $f.BringToFront(); $res = @{}
  for ($i = 0; $i -lt $passos.Count; $i++) {
    $lb.Text = "Passo $($i+1) de $($passos.Count):`n" + $passos[$i][1] + "`n`nCom o mouse parado em cima, aperte F8.   (Esc cancela)"
    while ($true) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 40
      if ([RK]::GetAsyncKeyState(0x1B) -band 0x8000) { $f.Close(); Write-Host 'cancelado'; exit 0 }
      if ([RK]::GetAsyncKeyState(0x77) -band 0x8000) { $c = [System.Windows.Forms.Cursor]::Position
        $res[$passos[$i][0]] = @([math]::Round(($c.X - $TELA.X) / $TELA.Width, 4), [math]::Round(($c.Y - $TELA.Y) / $TELA.Height, 4))
        while ([RK]::GetAsyncKeyState(0x77) -band 0x8000) { Start-Sleep -Milliseconds 40 }; break } } }
  $f.Close(); SalvarPontos $res
  [System.Windows.Forms.MessageBox]::Show("Pronto! As posições deste computador foram salvas.`n`nAgora deixe o Matriz na tela inicial e clique no atalho Atualizar Kanban para testar.", 'Robô Kanban', 'OK', 'Information') | Out-Null
  exit 0 }

function Clique($p, [switch]$Direito, [switch]$Duplo) {
  [void][RK]::SetCursorPos($p[0], $p[1]); Start-Sleep -Milliseconds 150
  if ($Direito) { [RK]::mouse_event(0x0008,0,0,0,0); [RK]::mouse_event(0x0010,0,0,0,0) }
  else { [RK]::mouse_event(0x0002,0,0,0,0); [RK]::mouse_event(0x0004,0,0,0,0)
         if ($Duplo) { Start-Sleep -Milliseconds 90; [RK]::mouse_event(0x0002,0,0,0,0); [RK]::mouse_event(0x0004,0,0,0,0) } }
  Start-Sleep -Milliseconds 300 }
function Teclas($k) { [System.Windows.Forms.SendKeys]::SendWait($k); Start-Sleep -Milliseconds 250 }

# acha a tela inicial do Matriz em TODAS as janelas abertas (o nome do programa e o título podem variar de computador para computador)
$procs = @(Get-Process SisFab -ErrorAction SilentlyContinue)
$PID_M = [uint32]0
function Janela($regex) { [RK]::Janelas($PID_M) | Where-Object { $_.Value -match $regex } | Select-Object -First 1 }
function Esperar($regex, $seg, $oque) {
  $fim = (Get-Date).AddSeconds($seg)
  while ((Get-Date) -lt $fim) { $j = Janela $regex; if ($j) { return $j }; Start-Sleep -Milliseconds 400 }
  $av = Janela '^(Aviso|Erro|Atenção|Informação|Confirma)'
  if ($av) { Falha "o Matriz mostrou uma janela '$($av.Value)' por cima (às vezes é falta de conexão com o servidor). Clique em OK nela, confira se o Matriz está funcionando e rode o robô de novo." }
  Falha "não apareceu: $oque (esperei $seg s)." }
# traz a janela para a frente: o Windows só deixa trocar a janela da frente logo depois de uma tecla, por isso o "Alt" falso antes
function Frente($j, [switch]$SemMax) { for ($n = 0; $n -lt 4; $n++) {
    if ([RK]::IsIconic($j.Key)) { [void][RK]::ShowWindow($j.Key, 9); Start-Sleep -Milliseconds 400 }
    [RK]::keybd_event(0x12, 0, 0, 0); [RK]::keybd_event(0x12, 0, 2, 0)
    [void][RK]::ShowWindow($j.Key, $(if ($SemMax) { 5 } else { 3 })); [void][RK]::BringWindowToTop($j.Key); [void][RK]::SetForegroundWindow($j.Key); Start-Sleep -Milliseconds 600
    if ([RK]::GetForegroundWindow() -eq $j.Key) { return } }
  Log ('aviso: não confirmei a janela da frente (' + $j.Value + ')') }

# ---- Shopify pelo e-mail: a pessoa só exporta; o robô acha os e-mails na janela dele (login do Gmail feito uma vez, pela pessoa), abre os links no Chrome
# normal (onde o Shopify já está logado), salva numa pasta de passagem, confere e copia para a pasta da base ----
function ValorDe($h) { $s = New-Object Text.StringBuilder 600; [void][RK]::SendMessage($h, 0x000D, [IntPtr]590, $s); $s.ToString() }
function DestinoShopify($link, $q) {   # segue o endereço de passagem do e-mail e só aceita arquivo de exportação da loja da Dash
  $u = $link; $quer = "^https://admin\.shopify\.com/store/dash-uniformes/files/[0-9a-f]+/${q}_export[^/]*\.zip/download"
  for ($n = 0; $n -lt 5 -and $u -notmatch $quer; $n++) {
    if (([Uri]$u).Scheme -ne 'https' -or ([Uri]$u).Host -ne 'email.shopify.com') { break }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $w = [Net.HttpWebRequest]::Create($u); $w.AllowAutoRedirect = $false; $w.Timeout = 15000; $w.UserAgent = 'Mozilla/5.0'; $r = $w.GetResponse(); $v = $r.Headers['Location']; $r.Close(); if (-not $v) { break }; $u = $v }
  if ($u -notmatch $quer) { throw 'o link do e-mail não leva para uma exportação da loja.' }; return $u }
# o link abre numa janela separada do Chrome; no fim fecha só essa janela, e só se ela estiver em branco (nunca as janelas da pessoa: o painel roda numa delas)
function FecharBranca($antes) { for ($n = 0; $n -lt 6; $n++) { Start-Sleep -Milliseconds 400
    foreach ($w in @([RK]::Janelas(0) | Where-Object { $antes -notcontains $_.Key -and $_.Value -match '^(Sem título|Untitled|about:blank) - Google Chrome$' })) { [void][RK]::PostMessage($w.Key, 0x0010, 0, 0); return } } }
function BaixarNoChrome($link, $q, $passa, $down) {
  $alvo = Join-Path $passa "${q}_export_1.zip"; if (Test-Path -LiteralPath $alvo) { Remove-Item -LiteralPath $alvo -Force }
  $ja = @([RK]::Janelas(0) | Where-Object { $_.Value -match '^(Salvar como|Save As)$' } | ForEach-Object { $_.Key }); $todas = @([RK]::Janelas(0) | ForEach-Object { $_.Key }); $t0 = Get-Date
  $chr = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  $nv = Join-Path $PSScriptRoot 'navegador.txt'; $pf = if (Test-Path $nv) { Get-Content $nv -Encoding UTF8 | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' } | Select-Object -First 1 } else { $null }
  if ($pf) { Start-Process $chr -ArgumentList "--profile-directory=`"$($pf.Trim())`"", '--new-window', $link } else { Start-Process $chr -ArgumentList '--new-window', $link }
  $dlg = $null; $ed = $null
  while (((Get-Date) - $t0).TotalMinutes -lt 5) { Start-Sleep -Milliseconds 400
    if (Get-ChildItem -LiteralPath $down -File -Filter "${q}_export*.zip" -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $t0 -and $_.Length -gt 0 }) { return }   # este Chrome não pergunta onde salvar
    foreach ($w in @([RK]::Janelas(0) | Where-Object { $_.Value -match '^(Salvar como|Save As)$' -and $ja -notcontains $_.Key })) {
      $ed = [RK]::Filhos($w.Key) | Where-Object { [RK]::Classe($_) -eq 'Edit' -and (ValorDe $_) -match "^${q}_export" } | Select-Object -First 1; if ($ed) { $dlg = $w; break } }
    if ($dlg) { break }
    if (((Get-Date) - $t0).TotalSeconds -gt 40) { SituacaoShopify 'O Shopify não liberou o arquivo ainda. Se ele pediu login na aba que abri, entre com a sua digital: eu espero.' }
    if (Test-Path $PARAR_SH) { throw 'parado pelo painel' } }
  if (-not $dlg) { throw 'o Shopify não liberou o arquivo (entre no Shopify no seu Chrome e tente de novo).' }
  for ($n = 0; $n -lt 3; $n++) { Frente $dlg -SemMax; if ($n) { [RK]::ClicarNo($ed); Start-Sleep -Milliseconds 300 }
    if ([RK]::GetForegroundWindow() -ne $dlg.Key) { continue }
    Set-Clipboard -Value $alvo; Teclas '^a'; Teclas '^v'; if ((ValorDe $ed) -eq $alvo) { break } }
  if ((ValorDe $ed) -ne $alvo -or [RK]::GetForegroundWindow() -ne $dlg.Key) { [void][RK]::PostMessage($dlg.Key, 0x0010, 0, 0); throw 'não consegui escrever a pasta na janela Salvar como (não mexa no mouse nem no teclado).' }
  Teclas '{ENTER}'
  for ($n = 0; $n -lt 120; $n++) { Start-Sleep -Milliseconds 500; if ((Test-Path -LiteralPath $alvo) -and (Get-Item -LiteralPath $alvo).Length -gt 0) { FecharBranca $todas; return } }
  throw 'o arquivo não foi salvo.' }
$PARAR_SH = Join-Path $PASTA 'robo-shopify-parar.json'; $SHMSG = ''; $SHLIDO = $false; $SHERRO = $false; $SHPASTAS = @(); $SHDESDE = Get-Date
function SituacaoShopify($t) { if ($t -eq $script:SHMSG) { return }; $script:SHMSG = $t; Log "Shopify: $t"
  $f = Join-Path $PASTA 'robo-shopify.json'; $o = $null; if ($script:SHLIDO) { try { $o = [IO.File]::ReadAllText($f) | ConvertFrom-Json } catch {} }
  if (-not $o) { $script:SHLIDO = $true; [void](PegarShopify $script:SHPASTAS $script:SHDESDE); return }
  $o.msg = $t; $o.erro = [bool]$script:SHERRO; $o.at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds(); [IO.File]::WriteAllText($f, ($o | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)) }
# hora de chegada do e-mail, tirada do próprio código dele no Gmail (os 11 primeiros dígitos são o instante, em milissegundos)
function HoraEmail($id) { [Convert]::ToInt64($id.Substring(0, 11), 16) }
# vale SEMPRE o e-mail mais recente de cada relatório, em qualquer ordem que o Gmail mostre; $min = quando a pessoa clicou em Exportar nesta rodada
function MaisRecente($lista, $q, [long]$min) { $lista | Where-Object { $_.q -eq $q -and $_.ult -match '^[0-9a-f]{16}$' -and (HoraEmail $_.ult) -ge $min } | Sort-Object { HoraEmail $_.ult } -Descending | Select-Object -First 1 }
function EtapaShopify([datetime]$desde, [long]$dPed, [long]$dProd) {
  $perf = Join-Path $env:USERPROFILE 'RoboKanban-navegador'; $passa = Join-Path $perf 'baixados-shopify'; New-Item -ItemType Directory -Force $passa | Out-Null
  Get-ChildItem -LiteralPath $passa -File | Remove-Item -Force; if (Test-Path $PARAR_SH) { Remove-Item $PARAR_SH -Force }
  $down = (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path; $script:SHPASTAS = @($passa, $down); $script:SHDESDE = $ini = Get-Date   # só valem arquivos baixados nesta rodada: um antigo em Downloads não passa na frente do e-mail mais novo
  SituacaoShopify 'Procurando os e-mails do Shopify…'
  $chr = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $chr) { throw 'o Chrome não está instalado neste computador.' }
  $pa = Join-Path $perf 'DevToolsActivePort'; if (Test-Path $pa) { Remove-Item $pa -Force -ErrorAction SilentlyContinue }
  $busca = '#search/from%3Amailer%40shopify.com+after%3A' + ([DateTimeOffset]$desde).ToUnixTimeSeconds()
  Start-Process $chr -ArgumentList "--user-data-dir=`"$perf`"", '--remote-debugging-port=0', '--no-first-run', '--no-default-browser-check', '--disable-sync', '--window-size=1200,850', "https://mail.google.com/mail/u/0/$busca"
  $c = @{ ws = $null; id = 0 }; $ate = (Get-Date).AddMinutes(40)
  try {
    for ($n = 0; $n -lt 40 -and -not (Test-Path $pa); $n++) { Start-Sleep -Milliseconds 500 }
    if (-not (Test-Path $pa)) { throw 'a janela do robô não abriu (feche a janela antiga do robô, se houver).' }
    $porta = [int]((Get-Content $pa)[0]); $alvo = $null
    for ($n = 0; $n -lt 30 -and -not $alvo; $n++) { Start-Sleep -Milliseconds 500; try { $alvo = @((Invoke-RestMethod "http://127.0.0.1:$porta/json" -TimeoutSec 5) | Where-Object { $_.type -eq 'page' -and $_.url -match '^https://[a-z]+\.google\.com' })[0] } catch {} }
    if (-not $alvo) { throw 'não achei o Gmail na janela do robô.' }
    $c.ws = New-Object Net.WebSockets.ClientWebSocket
    [void]$c.ws.ConnectAsync([Uri]$alvo.webSocketDebuggerUrl, (New-Object Threading.CancellationTokenSource 15000).Token).GetAwaiter().GetResult()
    $dentro = "location.host==='mail.google.com'&&!!document.querySelector('div[role=main]')"
    if (-not (PPEsperar $c $dentro 30)) { SituacaoShopify 'O e-mail pediu login. Entre com o e-mail que recebe as exportações do Shopify na janela do robô que está aberta: eu espero.'
      [void](PPChamar $c 'Page.bringToFront' $null); $fl = (Get-Date).AddMinutes(10); $ok = $false
      while (-not $ok -and (Get-Date) -lt $fl -and -not (Test-Path $PARAR_SH)) { $ok = PPEsperar $c $dentro 5 }
      if (-not $ok) { throw 'o e-mail está pedindo login na janela do robô.' } }
    $feito = @{}
    while ((Get-Date) -lt $ate -and -not (Test-Path $PARAR_SH)) {
      # a lista da busca (a ordem não importa: MaisRecente compara a hora de chegada)
      [void](PPJs $c "location.hash='#inbox'"); Start-Sleep -Milliseconds 700; [void](PPJs $c "location.hash='$busca'")
      $js = "(function(){if(location.hash.indexOf('#search/')!==0)return '';var L=[].slice.call(document.querySelectorAll('div[role=main] tr.zA')).filter(function(x){return x.offsetParent!==null;}).map(function(t){var s=t.querySelector('[data-legacy-thread-id]'),e=t.querySelector('[email]');return {id:s?s.getAttribute('data-legacy-thread-id'):'',ult:s?(s.getAttribute('data-legacy-last-message-id')||s.getAttribute('data-legacy-thread-id')):'',de:e?e.getAttribute('email'):'',q:/orders_export/.test(t.textContent)?'orders':(/products_export/.test(t.textContent)?'products':'')};}).filter(function(x){return x.q&&x.id&&x.de==='mailer@shopify.com';});return L.length?JSON.stringify(L):'';})()"
      Start-Sleep -Milliseconds 1500; $lista = PPEsperar $c $js 8; $lista = if ($lista) { @($lista | ConvertFrom-Json | ForEach-Object { $_ }) } else { @() }
      foreach ($q in 'orders', 'products') { if ($feito[$q]) { continue }
        $m = MaisRecente $lista $q $(if ($q -eq 'orders') { $dPed } else { $dProd }); if (-not $m) { continue }
        $hr = [DateTimeOffset]::FromUnixTimeMilliseconds((HoraEmail $m.ult)).LocalDateTime.ToString('dd/MM HH:mm', [Globalization.CultureInfo]::InvariantCulture); Log "Shopify: $q - $(@($lista | Where-Object { $_.q -eq $q }).Count) e-mail(s), usando o mais recente, de $hr"
        [void](PPJs $c "location.hash='#all/$($m.id)'")
        $l = PPEsperar $c "(function(){if(location.hash.indexOf('#all/')!==0)return '';var a=[].slice.call(document.querySelectorAll('div[role=main] a[href]')).filter(function(x){return x.offsetParent!==null&&/^\s*${q}_export[^\s]*\.zip\s*$/.test(x.textContent);});return a.length?a[a.length-1].href:'';})()" 15
        if (-not $l) { throw 'abri o e-mail do Shopify, mas não achei o link do arquivo.' }
        SituacaoShopify $(if ($q -eq 'orders') { "Achei o e-mail mais recente dos pedidos ($hr). Baixando… não mexa no mouse nem no teclado." } else { "Achei o e-mail mais recente dos produtos ($hr). Baixando… não mexa no mouse nem no teclado." })
        BaixarNoChrome (DestinoShopify $l $q) $q $passa $down; $feito[$q] = $true; [void](PegarShopify $SHPASTAS $ini) }
      if (PegarShopify $SHPASTAS $ini) { return }
      $falta = @('orders', 'products' | Where-Object { -not $feito[$_] })
      if (-not $falta.Count) { throw 'baixei os arquivos, mas a conferência não passou.' }
      SituacaoShopify ('Esperando chegar o e-mail d' + $(if ($falta.Count -eq 2) { 'os pedidos e o dos produtos' } elseif ($falta[0] -eq 'orders') { 'os pedidos' } else { 'os produtos' }) + '. Se ainda não exportou, exporte agora.')
      for ($n = 0; $n -lt 15 -and -not (Test-Path $PARAR_SH); $n++) { Start-Sleep -Seconds 1 } }
    if (-not (Test-Path $PARAR_SH)) { throw 'o e-mail da exportação não chegou.' }
  } finally { try { if ($c.ws -and $c.ws.State -eq 'Open') { [void](PPChamar $c 'Browser.close' $null) } } catch {}
    Get-ChildItem -LiteralPath $passa -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue } }
if ($Shopify) { try { EtapaShopify ([DateTimeOffset]::FromUnixTimeMilliseconds($Desde).LocalDateTime) $DesdePed $DesdeProd; SituacaoShopify 'Terminei.' } catch { $e = $_.Exception.Message; $script:SHERRO = $true; SituacaoShopify ('Não consegui: ' + $e) }
  if (Test-Path $PARAR_SH) { Remove-Item $PARAR_SH -Force -ErrorAction SilentlyContinue }
  $nv = [RK]::Janelas(0) | Where-Object { $_.Value -match '^Painel Operacional' } | Select-Object -First 1; if ($nv) { try { Frente $nv -SemMax } catch {} }; exit 0 }

function NaoE($s) { $s -match '\b\d{5} - ' -or $s -match '^(Aviso|Erro|Atenção|Informa|Confirma|Salvar|Selecione)' -or $s -match 'Kanban|PowerShell|Chrome|Edge|Firefox' }
function AcharInicio {
  $c = [RK]::Janelas(0) | Where-Object { $_.Value -match '^Matriz - ' -and -not (NaoE $_.Value) } | Select-Object -First 1
  if (-not $c) { $c = [RK]::Janelas(0) | Where-Object { $_.Value -match '^Matriz\b' -and -not (NaoE $_.Value) } | Select-Object -First 1 }
  if ($c) { return $c }
  foreach ($p in $procs) { $w = [RK]::Janelas([uint32]$p.Id) | Where-Object { -not (NaoE $_.Value) -and [RK]::Larg($_.Key) -gt 600 } | Select-Object -First 1; if ($w) { return $w } }
  return $null }
$inicio = AcharInicio
if (-not $inicio) { Log 'tela inicial não visível: restaurando o Matriz'
  foreach ($p in $procs) { foreach ($w in [RK]::Todas([uint32]$p.Id)) { if ([RK]::IsIconic($w.Key)) { [void][RK]::PostMessage($w.Key, 0x0112, 0xF120, 0); [void][RK]::ShowWindow($w.Key, 9) } }   # WM_SYSCOMMAND / SC_RESTORE
    if ($p.MainWindowHandle -ne [IntPtr]::Zero) { [RK]::keybd_event(0x12, 0, 0, 0); [RK]::keybd_event(0x12, 0, 2, 0); [void][RK]::ShowWindow($p.MainWindowHandle, 9); [void][RK]::SetForegroundWindow($p.MainWindowHandle) } }
  for ($n = 0; $n -lt 10 -and -not $inicio; $n++) { Start-Sleep -Milliseconds 500; $inicio = AcharInicio } }
if (-not $inicio) {
  $tit = ([RK]::Janelas(0) | ForEach-Object { $_.Value } | Where-Object { $_ -and $_ -notmatch 'Program Manager' } | Select-Object -First 15) -join ' | '
  Falha ("Não achei a tela inicial do Matriz. " + $(if (-not $procs.Count) { 'O Matriz (SisFab) não parece estar aberto. ' } else { '' }) + "Janelas abertas: $tit") }
$PID_M = [RK]::Pid($inicio.Key); Log ("tela inicial: '" + $inicio.Value + "'")
# não começa se já houver uma tela de consulta aberta (o robô parte da tela inicial)
$aberta = [RK]::Janelas($PID_M) | Where-Object { $_.Value -match '^\d{5} - ' }
if ($aberta) { Falha ("Feche no Matriz a tela '" + $aberta[0].Value + "' e deixe só a tela inicial.") }
$av0 = Janela '^(Aviso|Erro|Atenção)'
if ($av0) { Falha "o Matriz está com uma janela '$($av0.Value)' aberta (às vezes é falta de conexão com o servidor). Clique em OK nela e rode o robô de novo." }

if (-not $SemPerguntar) {   # aviso na frente de tudo por 3 s (sem pergunta: uma pergunta escondida atrás das janelas travava o robô)
  $av = New-Object System.Windows.Forms.Form; $av.TopMost = $true; $av.FormBorderStyle = 'None'; $av.StartPosition = 'CenterScreen'; $av.Width = 620; $av.Height = 120; $av.BackColor = 'DarkGreen'; $av.ShowInTaskbar = $false
  $al = New-Object System.Windows.Forms.Label; $al.Dock = 'Fill'; $al.ForeColor = 'White'; $al.TextAlign = 'MiddleCenter'; $al.Font = New-Object System.Drawing.Font('Segoe UI', 14)
  $al.Text = "🤖 Robô do Kanban começando…`nNão mexa no mouse nem no teclado por 2 minutos."; $av.Controls.Add($al); $av.Show()
  for ($n = 0; $n -lt 30; $n++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 100 }; $av.Close() }

# onde clicar na tabela do resultado: 1ª linha, a 35% da largura (coluna Razão Social nos clientes) — ali sempre há uma linha, mesmo com poucos registros
function PrimeiraLinha { $tela = Janela '^\d{5} - '; $maior = 0; $pt = $PT.grade
  if ($tela) { foreach ($h in [RK]::Filhos($tela.Key)) { if (-not [RK]::IsWindowVisible($h) -or [RK]::Classe($h) -notmatch 'DBGrid') { continue }
      $q = New-Object RK+RECT; [void][RK]::GetWindowRect($h, [ref]$q); $l = $q.R - $q.L; $ar = $l * ($q.B - $q.T)
      if ($ar -gt $maior) { $maior = $ar; $pt = @([int]($q.L + 0.35 * $l), [int]($q.T + 54 * $l / 2864)) } } }   # título = 36 px e linha = 36 px numa tabela de 2864 px
  return $pt }
# -Conferir: lê o menu do botão direito e só escolhe o item que tem TXT no nome (telas que também alteram dados)
function Exportar($nomeArq, [switch]$Conferir, [int]$Espera = 30) {
  $alvo = Join-Path $PASTA $nomeArq; $antes = if (Test-Path $alvo) { (Get-Item $alvo).LastWriteTime } else { [datetime]::MinValue }
  for ($t = 1; $t -le 2; $t++) {
    $pt1 = $(if ($Conferir) { PrimeiraLinha } else { $PT.grade })
    Clique $pt1 -Direito; Start-Sleep -Milliseconds 500
    $desce = 5                                     # 5º item do menu: "Exportar Grid para arquivo TXT"
    if ($Conferir) { $it = @([RK]::ItensDoMenu())
      for ($m = 1; $m -le 3 -and -not $it.Count; $m++) {   # o menu às vezes demora ou não abre no 1º clique: espera até 2,5 s e clica de novo
        for ($k = 0; $k -lt 10 -and -not $it.Count; $k++) { Start-Sleep -Milliseconds 250; $it = @([RK]::ItensDoMenu()) }
        if ($it.Count -or $m -eq 3) { break }
        Log "o menu não abriu na tentativa $m"; Clique $(if ($m -eq 1) { $PT.grade } else { $pt1 }) -Direito }
      Log "menu: $($it -join ' | ')"; $desce = 0
      for ($q = 0; $q -lt $it.Count; $q++) { if ($it[$q] -match 'Export.*TXT') { $desce = $q + 1; break } }
      if (-not $desce) { [void](Foto); Teclas '{ESC}'; Falha "não confirmei o item de exportar para TXT no menu do botão direito ($nomeArq)." } }
    Teclas "{DOWN $desce}"; Teclas '{ENTER}'
    $fim = (Get-Date).AddSeconds(8); $dlg = $null
    while ((Get-Date) -lt $fim -and -not $dlg) { $dlg = Janela '^Salvar como$'; Start-Sleep -Milliseconds 300 }
    if ($dlg) { break }
    Teclas '{ESC}' }
  if (-not $dlg) { Falha "a janela 'Salvar como' não abriu para o $nomeArq." }
  Frente $dlg -SemMax
  Set-Clipboard -Value $alvo; Teclas '^a'; Teclas '^v'; Teclas '{ENTER}'
  Start-Sleep -Milliseconds 800
  $conf = Janela '^Confirmar Salvar como$'; if ($conf) { Frente $conf -SemMax; Teclas '%s' }   # "já existe, substituir?" → Sim
  $info = Esperar '^Informa' $Espera "o aviso de arquivo gerado do $nomeArq"
  # fecha o aviso "gerado com sucesso" (OK); se o Enter não fechar, fecha a janela direto
  for ($k = 0; $k -lt 6; $k++) {
    $info = Janela '^Informa'; if (-not $info) { break }
    if ($k -lt 3) { Frente $info -SemMax; Teclas '{ENTER}' } else { [void][RK]::PostMessage($info.Key, 0x0010, 0, 0) }   # WM_CLOSE
    Start-Sleep -Milliseconds 700 }
  if (Janela '^Informa') { Falha "não consegui fechar o aviso de arquivo gerado do $nomeArq (clique em OK e rode de novo)." }
  if (-not (Test-Path $alvo) -or (Get-Item $alvo).LastWriteTime -le $antes) { Falha "o arquivo $nomeArq não foi gravado." }
  Log ("✓ $nomeArq salvo (" + [math]::Round((Get-Item $alvo).Length / 1KB) + ' KB)') }

# controles das janelas do Matriz
function Controle($pai, $classe, $texto) { [RK]::Filhos($pai) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -eq $classe -and ($null -eq $texto -or [RK]::Texto($_) -eq $texto) } }
function Apertar($pai, $classe, $texto) { $b = Controle $pai $classe $texto | Select-Object -First 1
  if (-not $b) { Falha "não achei o botão '$texto' na janela de filtro." }; [void][RK]::PostMessage($b, 0x00F5, 0, 0); Start-Sleep -Milliseconds 700 }   # BM_CLICK
# escolhe um item de uma lista do Matriz com o teclado de verdade (só assim o Matriz percebe a troca): deixa o anterior marcado, abre, desce 1 e Enter
function EscolherNaLista($cb, $item) { $i = [RK]::Achar($cb, $item)
  [void][RK]::SendMessage($cb, 0x014E, [IntPtr]($i - 1), [IntPtr]::Zero)   # CB_SETCURSEL
  [RK]::ClicarNo($cb); Start-Sleep -Milliseconds 500; Teclas '{DOWN}'; Teclas '{ENTER}'; Start-Sleep -Milliseconds 500
  if ([RK]::Num($cb, 0x0147, 0) -ne $i) { Falha "não consegui escolher '$item' na janela de filtro." } }
# 09 — faturamento (11007 – Consulta de Faturamentos): do dia 1º do mês atual até hoje. O painel usa para achar a NF de cada pedido.
# Etapa extra: se falhar, só avisa (o 01, o 02 e o 03 já estão salvos).
$ARQ_FAT = 'robo_faturamento.txt'
function Valor($h) { $s = New-Object Text.StringBuilder 300; [void][RK]::SendMessage($h, 0x000D, [IntPtr]290, $s); $s.ToString() }   # WM_GETTEXT
# botões da tela inicial: não têm nome, mas têm tamanho e ordem fixos (coluna por coluna). Módulos: 100x80; itens do módulo: 110x90
function Botoes($jan, [switch]$Itens) {
  @([RK]::Filhos($jan) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -eq 'TPanel' } | ForEach-Object {
      $r = New-Object RK+RECT; [void][RK]::GetWindowRect($_, [ref]$r); $l = $r.R - $r.L; $a = $r.B - $r.T
      if ($a -ge 60 -and $l -le $a * 1.3) { $p = $l / $a; if (($Itens -and $p -gt 1.2 -and $p -lt 1.236) -or (-not $Itens -and $p -ge 1.236 -and $p -lt 1.27)) { [pscustomobject]@{ X = [int](($r.L + $r.R) / 2); Y = [int](($r.T + $r.B) / 2) } } } } | Sort-Object X, Y) }
# atalho para mapear o Faturamento: só aparece no computador em que o menu do Matriz é diferente
function AtalhoFaturamento($arq, $desk) {
  try { $lk = Join-Path $desk 'Robô Kanban - mapear faturamento.lnk'; if (Test-Path $lk) { return }
    $ws = New-Object -ComObject WScript.Shell; $l = $ws.CreateShortcut($lk); $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
    $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$arq`" -MapearFaturamento"; $l.WorkingDirectory = Split-Path $arq -Parent; $l.IconLocation = "$ps,0"; $l.Save() } catch { Log ('atalho do faturamento: ' + $_.Exception.Message) } }
function PedirMapa($porque) { Log "faturamento: $porque"; AtalhoFaturamento $PSCommandPath ([Environment]::GetFolderPath('Desktop'))
  Falha 'o menu do Matriz deste usuário é diferente. Clique no atalho "Robô Kanban - mapear faturamento", na área de trabalho, aponte os 2 botões e rode de novo.' }
function AbrirFaturamento {
  for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if (-not $x) { Falha 'não achei a tela inicial do Matriz.' }
  for ($t = 1; $t -le 3; $t++) {
    Frente $x; $m = Botoes $x.Key
    if (-not $m.Count) { Clique $PT.menuModulos; Start-Sleep -Milliseconds 1500; $m = Botoes $x.Key }
    if ($PT.fatModulo -and $PT.fatConsulta) { Clique $PT.fatModulo; Start-Sleep -Milliseconds 1500; Clique $PT.fatConsulta }   # mapeado neste computador
    else {
      if (-not $m.Count) { continue }
      if ($m.Count -ne 14) { PedirMapa "$($m.Count) módulos em vez de 14" }
      Clique @($m[8].X, $m[8].Y); Start-Sleep -Milliseconds 1500; $i = Botoes $x.Key -Itens     # 9º módulo: Faturamento
      if ($i.Count -ne 21) { Log "menu Faturamento: $($i.Count) itens (tentativa $t)"; $itens = $i.Count; continue }
      Clique @($i[5].X, $i[5].Y) }                                                                # 6º item: Consulta de Faturamentos
    for ($k = 0; $k -lt 50; $k++) { Start-Sleep -Milliseconds 400; $j = Janela '^\d{5} - '; if ($j) { break } }
    if ($j -and $j.Value -match '^11007 - ') { return $j }
    if ($j) { [void][RK]::PostMessage($j.Key, 0x0010, 0, 0); AtalhoFaturamento $PSCommandPath ([Environment]::GetFolderPath('Desktop')); Falha "abriu a tela '$($j.Value)' no lugar da 11007 (já fechei). Mapeie pelo atalho 'Robô Kanban - mapear faturamento'." } }
  if ($PT.fatModulo) { AtalhoFaturamento $PSCommandPath ([Environment]::GetFolderPath('Desktop')); Falha 'não consegui abrir a tela 11007 com os 2 pontos mapeados. Confira se este usuário tem acesso à Consulta de Faturamentos e mapeie de novo pelo atalho "Robô Kanban - mapear faturamento".' }
  PedirMapa "não achei a Consulta de Faturamentos no menu (itens: $itens)" }
# filtro Empresa (jeito do Guilherme): cursor no campo vazio + Enter abre a lista; marca a 3 (DASH UNIFORMES ECOMMERCE) e a 1 (MOD AMONT LTDA) + Enter
function DuasEmpresas($t) { ($t -replace '\s*,\s*', ',') -in "'DASH UNIFORMES ECOMMERCE','MOD AMONT LTDA'", "'MOD AMONT LTDA','DASH UNIFORMES ECOMMERCE'" }
# quantas linhas a lista mostra: olha se há uma caixinha desenhada (borda escura) em cada linha
function LinhasDaLista($r, $e) { $n = 0; $l = [int](24 * $e)
  $b = New-Object System.Drawing.Bitmap $l, $l; $g = [System.Drawing.Graphics]::FromImage($b)
  foreach ($y in 46, 75, 103, 132, 161, 189) { $g.CopyFromScreen([int]($r.L + 54 * $e - $l / 2), [int]($r.T + $y * $e - $l / 2), 0, 0, $b.Size); $esc = 0
    for ($i = 0; $i -lt $l; $i++) { for ($k = 0; $k -lt $l; $k++) { if ($b.GetPixel($i, $k).GetBrightness() -lt 0.35) { $esc++ } } }
    if ($esc -ge 36 * $e) { $n++ } }
  $g.Dispose(); $b.Dispose(); return $n }
function EscolherEmpresas($j) {
  $ck = Controle $j.Key 'TCheckBox' 'Empresa' | Select-Object -First 1; if (-not $ck) { Falha 'não achei o filtro Empresa na tela 11007.' }
  $a = New-Object RK+RECT; [void][RK]::GetWindowRect($ck, [ref]$a); $cp = $null; $menor = 99999
  foreach ($h in @(Controle $j.Key 'TZEditBeleza' $null)) { $r = New-Object RK+RECT; [void][RK]::GetWindowRect($h, [ref]$r); $d = $r.T - $a.T; if ([math]::Abs($r.L - $a.L) -lt 12 -and $d -gt 0 -and $d -lt $menor) { $menor = $d; $cp = $h } }
  if (-not $cp) { Falha 'não achei o campo Empresa na tela 11007.' }
  if (-not (DuasEmpresas (Valor $cp))) {
    if ([RK]::Num($ck, 0x00F0, 0) -ne 1) { [void][RK]::PostMessage($ck, 0x00F5, 0, 0); Start-Sleep -Milliseconds 500 }
    # o campo precisa estar vazio: com a MOD AMONT já escrita, a lista abre sem a empresa 3
    if (Valor $cp) { [RK]::ClicarNo($cp); Start-Sleep -Milliseconds 400; Teclas '^a'; Teclas '{DEL}'; if (Valor $cp) { Teclas '{BACKSPACE}' } }
    if (Valor $cp) { foreach ($v in 1, 2) { [void][RK]::PostMessage($ck, 0x00F5, 0, 0); Start-Sleep -Milliseconds 500 } }   # desmarca e marca a caixinha
    Log "empresa: campo limpo=[$(Valor $cp)] caixinha=$([RK]::Num($ck, 0x00F0, 0))"
    if (Valor $cp) { Falha "não consegui limpar o campo Empresa (ficou: $(Valor $cp))." }
    [RK]::ClicarNo($cp); Start-Sleep -Milliseconds 800; Teclas '{ENTER}'
    $s = Esperar '^Selecione o Registro' 15 'a lista de empresas (Selecione o Registro)'; Start-Sleep -Milliseconds 800
    Frente $s -SemMax; Start-Sleep -Milliseconds 600   # às vezes ela abre atrás da tela 11007
    $g = [RK]::Filhos($s.Key) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -match 'Grid' } | Select-Object -First 1
    if (-not $g) { Falha 'não achei a lista dentro da janela de empresas.' }
    $r = New-Object RK+RECT; [void][RK]::GetWindowRect($g, [ref]$r); $e = ($r.R - $r.L) / 1920; $nl = LinhasDaLista $r $e; Log "lista de empresas: $nl linhas"
    if ($nl -ne 4) { Falha "a lista de empresas veio com $nl linhas em vez de 4." }
    foreach ($y in 46, 132) { Clique @([int]($r.L + 54 * $e), [int]($r.T + $y * $e)); Start-Sleep -Milliseconds 700 }   # 1ª linha: código 3; 4ª linha: código 1
    Teclas '{ENTER}'; for ($k = 0; $k -lt 15 -and (Janela '^Selecione o Registro'); $k++) { Start-Sleep -Milliseconds 300 }
    if (Janela '^Selecione o Registro') { Falha 'a lista de empresas não fechou depois do Enter.' }
    Frente $j; Log "empresas: $(Valor $cp)" }
  if (-not (DuasEmpresas (Valor $cp))) { Falha "não consegui marcar as duas empresas (ficou: $(Valor $cp))." }
  if ([RK]::Num($ck, 0x00F0, 0) -ne 1) { [void][RK]::PostMessage($ck, 0x00F5, 0, 0); Start-Sleep -Milliseconds 400; if ([RK]::Num($ck, 0x00F0, 0) -ne 1 -or -not (DuasEmpresas (Valor $cp))) { Falha 'não consegui ligar o filtro Empresa.' } }
  return $cp }
function BaixarFaturamento {
  $ini = (Get-Date -Day 1).ToString('dd/MM/yyyy'); $fim = (Get-Date).ToString('dd/MM/yyyy')
  if ($COMPLETA) { $u = [datetime]::ParseExact((DesdeQuando '09_Faturamento' 'Emissão' 0), 'dd/MM/yyyy', [Globalization.CultureInfo]::InvariantCulture); $ini = $u.AddDays(1 - $u.Day).ToString('dd/MM/yyyy') }
  $j = AbrirFaturamento; Frente $j; Start-Sleep -Seconds 1; $w = $j.Key
  $datas = @(Controle $w 'TEdit_Calendario' $null)
  if ($datas.Count -ne 2) { Teclas '%f'; Start-Sleep -Milliseconds 800; $datas = @(Controle $w 'TEdit_Calendario' $null) }   # Alt+F: aba "Filtros para Pesquisa"
  if ($datas.Count -ne 2) { Falha 'não achei as datas de emissão na tela 11007.' }
  # a ordem importa (Guilherme, 24/12/2026): data, empresa, consumíveis, CFOPs, devolvidas e só então pesquisar
  $marcar = { param($so) foreach ($c in @(Controle $w 'TCheckBox' $null)) { $tx = [RK]::Texto($c); if ($tx -match '^Empresa' -or ($so -and $tx -notmatch $so)) { continue }
      $quer = [int]($tx -match '^(Emiss|Notas Fiscais de Venda|Consum)'); if ([RK]::Num($c, 0x00F0, 0) -ne $quer) { Log "filtro '$tx': mudei para $quer"; [void][RK]::PostMessage($c, 0x00F5, 0, 0); Start-Sleep -Milliseconds 400
        if ([RK]::Num($c, 0x00F0, 0) -ne $quer) { Falha "não consegui ajustar o filtro '$tx'." } } } }
  # 1) data de emissão
  & $marcar '^Emiss'
  $pos = @{}; foreach ($d in $datas) { $r = New-Object RK+RECT; [void][RK]::GetWindowRect($d, [ref]$r); $pos[$d] = $r }
  $datas = @($datas | Sort-Object { $pos[$_].L }); $quero = @($ini, $fim)
  for ($n = 0; $n -lt 2; $n++) { $d = $datas[$n]; $r = $pos[$d]; $ok = $false
    for ($t = 1; $t -le 2 -and -not $ok; $t++) { Clique @([int]($r.L + ($r.R - $r.L) * 0.2), [int](($r.T + $r.B) / 2)); Teclas '{HOME}'; Teclas ($quero[$n] -replace '/', ''); Teclas '{TAB}'; $ok = (Valor $d) -eq $quero[$n] }
    if (-not $ok) { Falha "não consegui preencher a data $($quero[$n]) (ficou '$(Valor $d)')." } }
  # 2) empresa   3) consumíveis (e os outros quadradinhos)   4) CFOPs   5) devolvidas (e canceladas/estornadas)
  $cpEmp = EscolherEmpresas $j
  & $marcar $null
  foreach ($it in 'Somente CFOPs Vendas', 'Não Incluir') { foreach ($c in @(Controle $w 'TComboBox' $null)) { $i = [RK]::Achar($c, $it)
      if ($i -ge 1 -and [RK]::Num($c, 0x0147, 0) -ne $i) { Log "filtro '$(Valor $c)': mudei para '$it'"; EscolherNaLista $c $it } } }
  # confere tudo antes de pesquisar
  if ((Valor $datas[0]) -ne $ini -or (Valor $datas[1]) -ne $fim -or -not (DuasEmpresas (Valor $cpEmp))) { Falha "os filtros mudaram antes de pesquisar (datas $(Valor $datas[0]) a $(Valor $datas[1]); empresas $(Valor $cpEmp))." }
  Log ('faturamento: emissão de ' + (Valor $datas[0]) + ' a ' + (Valor $datas[1]))
  Clique $PT.lupa; Start-Sleep -Seconds 10
  if (@(Controle $w 'TEdit_Calendario' $null).Count) { Start-Sleep -Seconds 8 }   # ainda na aba dos filtros: a pesquisa não terminou
  Exportar $ARQ_FAT
  $li = @(Get-Content (Join-Path $PASTA $ARQ_FAT)); if ($li[0] -notmatch '^nf_saida\|') { Falha 'o arquivo do faturamento não tem as colunas esperadas.' }
  $ie = [array]::IndexOf($li[0].Split('|'), 'Empresa'); $emp = @($li | Select-Object -Skip 1 | ForEach-Object { $_.Split('|')[$ie] } | Where-Object { $_ } | Group-Object)
  if ($ie -lt 0 -or ($emp.Count -ne 2 -and (Get-Date).Day -gt 5)) { Falha ('o faturamento tinha que vir com as duas empresas e veio com: ' + (($emp | ForEach-Object { $_.Name }) -join ', ')) }
  # (até o dia 5, uma das empresas pode ainda não ter nota no mês)
  $a = [datetime]::ParseExact($ini, 'dd/MM/yyyy', $null); $fora = 0; $n = 0
  foreach ($l in ($li | Select-Object -Skip 1)) { $c = $l.Split('|'); $dt = [datetime]::MinValue; if ($c.Count -gt 20 -and [datetime]::TryParseExact($c[6], 'dd/MM/yyyy', $null, 'None', [ref]$dt)) { $n++; if ($dt -lt $a -or $dt -gt (Get-Date)) { $fora++ } } }
  if (-not $n) { Falha 'o arquivo do faturamento veio sem notas.' }; if ($fora) { Falha "o arquivo do faturamento veio com $fora notas fora do período." }
  Log ("faturamento: $n notas (" + (($emp | ForEach-Object { "$($_.Name): $($_.Count)" }) -join ', ') + ')')
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 1 }
function EtapaFaturamento {
  $o = [ordered]@{ ok = $true; txt = ''; at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }; $script:SUAVE = $true
  try { [void](BaixarFaturamento) } catch { $o.ok = $false; $o.txt = $_.Exception.Message; Log ('faturamento: ' + $o.txt); [void](Foto)
    try { Teclas '{ESC}'; $sl = Janela '^Selecione o Registro'; if ($sl) { [void][RK]::PostMessage($sl.Key, 0x0010, 0, 0); Start-Sleep -Milliseconds 600 }; $sv = Janela '^Salvar como$'; if ($sv) { [void][RK]::PostMessage($sv.Key, 0x0010, 0, 0); Start-Sleep -Milliseconds 600 }
      $jf = Janela '^11007 - '; if ($jf) { [void][RK]::PostMessage($jf.Key, 0x0010, 0, 0) } } catch {} }
  $script:SUAVE = $false
  try { [IO.File]::WriteAllText((Join-Path $PASTA 'robo-faturamento.json'), ($o | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)) } catch {}
  return $o }
# Opções Auxiliares › Pesquisa Personalizada; com $pe: Campos = Pronta_Entrega, Cláusula '=', Valor Sim, Adicionar; sem: só limpa. Depois Ok.
function FiltroPersonalizado([switch]$pe) {
  Frente $j; Clique $PT.opcoesAux; Start-Sleep -Milliseconds 700; Teclas '{DOWN}'; Teclas '{ENTER}'   # 1º item do menu: Pesquisa Personalizada
  $fp = Esperar '^Filtro Personalizado' 10 'a janela "Filtro Personalizado de Pesquisa"'
  Frente $fp -SemMax; $w = $fp.Key
  Apertar $w 'TBitBtn' 'Limpar Tudo'
  $cf = Janela '^(Confirma|Aten)'; if ($cf) { Frente $cf -SemMax; Teclas '{ENTER}'; Start-Sleep -Milliseconds 500; Frente $fp -SemMax }
  if ($pe) {
    $campos = Controle $w 'TComboBox' $null | Where-Object { [RK]::Achar($_, 'Pronta_Entrega') -ge 0 } | Select-Object -First 1
    if (-not $campos) { Falha 'não achei "Pronta_Entrega" na lista de campos da janela de filtro.' }
    EscolherNaLista $campos 'Pronta_Entrega'
    $cl = Controle $w 'TComboBox' $null | Where-Object { $_ -ne $campos -and [RK]::Achar($_, '=') -ge 0 } | Select-Object -First 1
    if (-not $cl) { Falha 'não achei a lista "Cláusula" na janela de filtro.' }
    [void][RK]::SendMessage($cl, 0x014E, [IntPtr](-1), [IntPtr]::Zero); [RK]::ClicarNo($cl); Start-Sleep -Milliseconds 500; Teclas '{DOWN}'; Teclas '{ENTER}'; Start-Sleep -Milliseconds 400
    Apertar $w 'TBitBtn' '&Adicionar'
    $lb = Controle $w 'TListBox' $null | Select-Object -First 1; $txt = ''
    if ($lb) { $n = [RK]::Num($lb, 0x018B, 0); $txt = (0..([Math]::Max($n, 1) - 1) | ForEach-Object { [RK]::ItemLista($lb, $_) }) -join ' ' }
    if ($txt -notmatch 'Pronta_Entrega\s*=\s*1') { Falha "o filtro de pronta entrega não entrou (ficou: '$txt')." }
    Log "filtro: $txt" }
  Apertar $w 'TButton' '&Ok'
  for ($k = 0; $k -lt 50 -and (Janela '^Filtro Personalizado'); $k++) { Start-Sleep -Milliseconds 500 }   # sem filtro o Matriz recarrega tudo: pode levar uns 15 s
  if (Janela '^Filtro Personalizado') { Falha 'a janela "Filtro Personalizado de Pesquisa" não fechou depois do Ok.' } }
# ---- base completa (-Base; -So 11 roda só um relatório): tudo pelo nome dos campos da tela, sem pontos novos ----
# abre a 05002 – Consulta de Pedidos Digitados (mesmo caminho do 02)
function AbrirPedidos {
  for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if (-not $x) { Falha 'não achei a tela inicial do Matriz.' }
  for ($t = 1; $t -le 2; $t++) {
    Frente $x; if ($t -gt 1 -or -not @(Botoes $x.Key).Count) { Clique $PT.menuModulos; Start-Sleep -Milliseconds 1500 }   # o 3º ícone liga/desliga a lista: não clica se ela já está aberta
    Clique $PT.vendas; Start-Sleep -Seconds 1; Frente $x; Clique $PT.vendas; Start-Sleep -Seconds 2
    Clique $PT.pedDigitados
    for ($k = 0; $k -lt 25; $k++) { $j = Janela '^05002 - '; if ($j) { Frente $j; Start-Sleep -Seconds 1; return $j }; Start-Sleep -Milliseconds 400 }
    Log "a 05002 não abriu na tentativa $t" }
  Falha 'não consegui abrir a tela 05002 – Consulta de Pedidos Digitados.' }
function Lugar($h) { $q = New-Object RK+RECT; [void][RK]::GetWindowRect($h, [ref]$q); return $q }
function MarcarCaixa($w, $nome, [int]$quer) { $c = Controle $w 'TCheckBox' $nome | Select-Object -First 1; if (-not $c) { Falha "não achei a caixinha '$nome'." }
  if ([RK]::Num($c, 0x00F0, 0) -ne $quer) { [void][RK]::PostMessage($c, 0x00F5, 0, 0); Start-Sleep -Milliseconds 400 }
  if ([RK]::Num($c, 0x00F0, 0) -ne $quer) { Falha "não consegui ajustar a caixinha '$nome'." } }
function EscolherItem($w, $item) { $cb = Controle $w 'TComboBox' $null | Where-Object { [RK]::Achar($_, $item) -ge 1 } | Select-Object -First 1; if (-not $cb) { Falha "não achei a opção '$item' na tela." }
  if ([RK]::Num($cb, 0x0147, 0) -ne [RK]::Achar($cb, $item)) { EscolherNaLista $cb $item } }
# preenche as duas datas que ficam logo abaixo da caixinha $caixa e devolve os dois campos
function PreencherDatas($w, $caixa, $ini, $fim) {
  $a = Lugar (Controle $w 'TCheckBox' $caixa | Select-Object -First 1)
  $ds = @(Controle $w 'TEdit_Calendario' $null | Where-Object { $q = Lugar $_; $q.T -gt $a.T -and $q.T - $a.T -lt 1.6 * ($a.B - $a.T) -and $q.L -ge $a.L - 12 } | Sort-Object { (Lugar $_).L } | Select-Object -First 2)   # as duas primeiras a partir da caixinha (na 20070 há outro par ao lado)
  if ($ds.Count -ne 2) { Falha "não achei as datas '$caixa' ($($ds.Count))." }
  $quero = @($ini, $fim)
  for ($n = 0; $n -lt 2; $n++) { $d = $ds[$n]; $q = Lugar $d; $ok = $false
    for ($t = 1; $t -le 2 -and -not $ok; $t++) { Clique @([int]($q.L + ($q.R - $q.L) * 0.2), [int](($q.T + $q.B) / 2)); Teclas '{HOME}'; Teclas ($quero[$n] -replace '/', ''); Teclas '{TAB}'; $ok = (Valor $d) -eq $quero[$n] }
    if (-not $ok) { Falha "não consegui preencher a data $($quero[$n]) (ficou '$(Valor $d)')." } }
  return $ds }
# datas "Digitados Entre" (cadastramento) + aprovação + sem mostruário + sem estoque + encerrados; confere tudo antes de pesquisar
function FiltrarPedidos($j, $ini, $fim, $aprov, [int]$encerrados) {
  $w = $j.Key; Frente $j
  if (-not (Controle $w 'TCheckBox' 'Digitados Entre')) { Teclas '%f'; Start-Sleep -Milliseconds 800 }   # Alt+F: volta para a aba dos filtros
  MarcarCaixa $w 'Digitados Entre' 1; MarcarCaixa $w 'Entrega Entre' 0
  $ds = PreencherDatas $w 'Digitados Entre' $ini $fim
  EscolherItem $w $aprov; EscolherItem $w 'Somente NÃO Mostruários'; EscolherItem $w 'Somente NÃO Estoque'
  MarcarCaixa $w 'Mostrar também pedidos encerrados' $encerrados
  $lista = @(Controle $w 'TComboBox' $null | ForEach-Object { Valor $_ } | Where-Object { $_ })
  $sobra = @(Controle $w 'TCheckBox' $null | Where-Object { [RK]::Num($_, 0x00F0, 0) -eq 1 } | ForEach-Object { [RK]::Texto($_) } | Where-Object { $_ -notin 'Digitados Entre', 'Mostrar também pedidos encerrados' })
  if ($sobra.Count) { Falha "há filtros a mais ligados: $($sobra -join ', ')." }
  if ((Valor $ds[0]) -ne $ini -or (Valor $ds[1]) -ne $fim -or $lista -notcontains $aprov -or $lista -notcontains 'Somente NÃO Mostruários' -or $lista -notcontains 'Somente NÃO Estoque') { Falha "os filtros mudaram antes de pesquisar ($(Valor $ds[0]) a $(Valor $ds[1]); $($lista -join ', '))." }
  Log "filtros: $ini a $fim; $($lista -join ', '); encerrados=$encerrados"
  Frente $j; Clique $PT.lupa
  for ($k = 0; $k -lt 120 -and [RK]::IsWindowVisible($ds[0]); $k++) { Start-Sleep -Milliseconds 500 }   # quando a pesquisa termina, a tela sai da aba dos filtros
  if ([RK]::IsWindowVisible($ds[0])) { Falha 'a pesquisa não terminou em 1 minuto.' }
  Start-Sleep -Seconds 4 }
# confere o arquivo baixado: colunas certas e todas as datas dentro do período pedido
function ConferirPedidos($arq, $ini, $fim) {
  $li = @([IO.File]::ReadAllLines((Join-Path $PASTA $arq), [Text.Encoding]::GetEncoding(1252))); $ic = [array]::IndexOf($li[0].Split('|'), 'Cadastramento')
  if ($li[0] -notmatch '^Pedido\|' -or $ic -lt 0) { Falha "o arquivo $arq não tem as colunas esperadas." }
  $cu = [Globalization.CultureInfo]::InvariantCulture; $a = [datetime]::ParseExact($ini, 'dd/MM/yyyy', $cu); $b = [datetime]::ParseExact($fim, 'dd/MM/yyyy', $cu); $n = 0; $fora = 0; $min = [datetime]::MaxValue; $max = [datetime]::MinValue
  foreach ($l in ($li | Select-Object -Skip 1)) { $c = $l.Split('|'); $dt = [datetime]::MinValue
    if ($c.Count -gt $ic -and [datetime]::TryParseExact($c[$ic], [string[]]('dd/MM/yy', 'dd/MM/yyyy'), $cu, 'None', [ref]$dt)) { $n++; if ($dt -lt $a -or $dt -gt $b) { $fora++ }; if ($dt -lt $min) { $min = $dt }; if ($dt -gt $max) { $max = $dt } } }
  if (-not $n) { Falha "o arquivo $arq veio sem pedidos." }; if ($fora) { Falha "o arquivo $arq veio com $fora pedidos fora do período." }
  Log "${arq}: $n pedidos, de $($min.ToString('dd/MM/yyyy', $cu)) a $($max.ToString('dd/MM/yyyy', $cu))"; return $n }
# relatórios da 05002 (filtros ditados pelo Guilherme em 24/12/2026): saem todos da mesma tela aberta uma vez só
# 11 — não aprovados e encerrados: sempre os últimos 6 meses pela data de digitação (quem sumiu do relatório foi excluído no Matriz)
# 20 — igual ao 12, só os de pronta entrega (Pesquisa Personalizada: Pronta_Entrega = 1)
# 12 — aprovados e encerrados: também 6 meses, para o pedido antigo aprovado só agora sair do 11 e entrar no 12
$BASE_PED = @(
  @{ n = '11'; meses = 6; aprov = 'Somente NÃO Aprovados'; arq = '11_Pedidos NÃO Aprovados e Encerrados.txt' },
  @{ n = '12'; meses = 6; aprov = 'Somente Aprovados';     arq = '12_Pedidos Aprovados e Encerrados.txt' },
  @{ n = '20'; meses = 6; aprov = 'Somente Aprovados';     arq = '20_Pedidos Pronta Entrega Total.txt'; pe = $true })   # por último: o filtro de pronta entrega fica ligado até fechar a tela
function BaixarPedidos($lista) { $cu = [Globalization.CultureInfo]::InvariantCulture; $fim = (Get-Date).ToString('dd/MM/yyyy', $cu); $j = AbrirPedidos; $qt = @{}
  foreach ($b in $lista) { $ini = (Get-Date).AddMonths(-$b.meses).ToString('dd/MM/yyyy', $cu)
    if ($b.pe) { FiltroPersonalizado -pe }
    FiltrarPedidos $j $ini $fim $b.aprov 1; Exportar $b.arq; $qt[$b.n] = ConferirPedidos $b.arq $ini $fim }
  if ($qt['12'] -and $qt['20'] -and $qt['20'] -ge $qt['12']) { Falha "o 20 saiu igual ao 12 ($($qt['20']) pedidos): o filtro de pronta entrega não pegou." }
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2 }
# abre uma tela pelo menu: módulo e item pela posição (contados de cima para baixo, coluna por coluna) e confere o título
function AbrirPeloMenu([int]$mod, [int]$qtdItens, [int]$item, $titulo, $nome) {
  for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if (-not $x) { Falha 'não achei a tela inicial do Matriz.' }
  for ($t = 1; $t -le 3; $t++) {
    Frente $x; $m = @(Botoes $x.Key); if (-not $m.Count) { Clique $PT.menuModulos; Start-Sleep -Milliseconds 1500; $m = @(Botoes $x.Key) }
    if (-not $m.Count) { continue }; if ($m.Count -ne 14) { Falha "o menu do Matriz está diferente ($($m.Count) módulos em vez de 14)." }
    Clique @($m[$mod - 1].X, $m[$mod - 1].Y); Start-Sleep -Milliseconds 1500; $i = @(Botoes $x.Key -Itens)
    if ($i.Count -ne $qtdItens) { Log "menu ${nome}: $($i.Count) itens em vez de $qtdItens (tentativa $t)"; continue }
    Clique @($i[$item - 1].X, $i[$item - 1].Y)
    for ($k = 0; $k -lt 50; $k++) { Start-Sleep -Milliseconds 400; $j = Janela '^\d{5} - '; if ($j) { break } }
    if ($j -and $j.Value -match $titulo) { Frente $j; Start-Sleep -Seconds 1; return $j }
    if ($j) { [void][RK]::PostMessage($j.Key, 0x0010, 0, 0); Falha "abriu a tela '$($j.Value)' no lugar de $nome (já fechei)." } }
  Falha "não consegui abrir a tela $nome." }
# 07001 – Geração de Ordens de Produção (10, 05 e 14). Essa tela também inclui, altera e exclui OP: aqui o robô só usa os filtros, a lupa, o exportar (conferido pelo nome) e o sair.
# caixinhas "Somente OPs ..." são de um tipo próprio do Matriz: clica até ficar como se quer (0 = desligada, 1 = ligada)
function CaixaSimNao($w, $nome, [int]$quer) { $c = Controle $w 'tFiltroSimNao' $nome | Select-Object -First 1; if (-not $c) { Falha "não achei a caixinha '$nome'." }
  for ($t = 0; $t -lt 3 -and [RK]::Num($c, 0x00F0, 0) -ne $quer; $t++) { [void][RK]::PostMessage($c, 0x00F5, 0, 0); Start-Sleep -Milliseconds 500 }
  if ([RK]::Num($c, 0x00F0, 0) -ne $quer) { Falha "não consegui ajustar a caixinha '$nome'." } }
function LigadasOps($w) { @(@(Controle $w 'TCheckBox' $null) + @(Controle $w 'tFiltroSimNao' $null) | Where-Object { $_ -and [RK]::Num($_, 0x00F0, 0) -ne 0 } | ForEach-Object { [RK]::Texto($_).Trim() } | Sort-Object) -join ', ' }
function PesquisarOps($j, $arq) { Frente $j; Clique $PT.lupa; Start-Sleep -Seconds 2
  [void](Valor $j.Key); Start-Sleep -Seconds 5; [void](Valor $j.Key)   # enquanto pesquisa, a tela não responde: a leitura só volta quando termina
  Exportar $arq -Conferir -Espera 900                                  # a 07001 exporta devagar (508 OPs = 1 minuto)
  $li = @([IO.File]::ReadAllLines((Join-Path $PASTA $arq), [Text.Encoding]::GetEncoding(1252)))
  if ($li[0] -notmatch '^OP\|' -or $li[0] -notmatch '\|Inicio da Produção\|' -or $li[0] -notmatch '\|Encerrada\?\|') { Falha "o arquivo $arq não tem as colunas esperadas." }
  $ops = @($li | Select-Object -Skip 1 | Where-Object { $_ -match '^\d+\|' }); if (-not $ops.Count) { Falha "o arquivo $arq veio sem OPs." }
  Log "${arq}: $($ops.Count) OPs"; return @{ ops = $ops; enc = [array]::IndexOf($li[0].Split('|'), 'Encerrada?'); ini = [array]::IndexOf($li[0].Split('|'), 'Inicio da Produção') } }
# lê uma coluna de um arquivo da "Base do painel" (só leitura, numa cópia temporária)
function ColunaDaBase($f, $coluna) { Add-Type -AssemblyName System.IO.Compression.FileSystem
  $tmp = Join-Path $env:TEMP ('rk-' + [guid]::NewGuid().ToString('N') + '.xlsx'); Copy-Item -LiteralPath $f.FullName $tmp; $z = [IO.Compression.ZipFile]::OpenRead($tmp)
  try { $ler = { param($n) $e = $z.GetEntry($n); if ($e) { $sr = New-Object IO.StreamReader($e.Open(), [Text.Encoding]::UTF8); $sr.ReadToEnd(); $sr.Close() } }
    $ss = [regex]::Matches([string](& $ler 'xl/sharedStrings.xml'), '(?s)<si>(.*?)</si>'); $x = [string](& $ler 'xl/worksheets/sheet1.xml')
  } finally { $z.Dispose(); Remove-Item -LiteralPath $tmp }
  $txt = { param($n) [Net.WebUtility]::HtmlDecode(($ss[$n].Groups[1].Value -replace '<[^>]+>', '')) }
  $is = -1; for ($n = 0; $n -lt $ss.Count; $n++) { if ((& $txt $n) -eq $coluna) { $is = $n; break } }
  $m = [regex]::Match($x, '<c r="([A-Z]+)(\d+)"[^>]*t="s"[^>]*><v>' + $is + '</v>'); if ($is -lt 0 -or -not $m.Success) { Falha "não achei a coluna '$coluna' em $($f.Name)." }
  $lin = [int]$m.Groups[2].Value; $r = New-Object System.Collections.Generic.List[string]
  foreach ($c in [regex]::Matches($x, '<c r="' + $m.Groups[1].Value + '(\d+)"([^>]*)>(?:<f>[^<]*</f>)?<v>([^<]*)</v>')) { if ([int]$c.Groups[1].Value -le $lin) { continue }
    $v = $c.Groups[3].Value; if ($c.Groups[2].Value -match 't="s"') { $v = & $txt ([int]$v) }; $r.Add($v) }
  return , $r }
# mesma conta do aviso do painel ("Tenho até ... baixe de ..."): última data que está na Base menos os dias que ele relê
function DesdeQuando($pref, $coluna, [int]$dias) { $dir = Join-Path (Split-Path $PASTA) 'Base do painel (não mexer)'
  $f = @(Get-ChildItem -LiteralPath $dir -Filter "$pref 20*.xlsx" -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -match ' \d{4}(-\d{2})?$' } | Sort-Object Name)[-1]; if (-not $f) { Falha "não achei o histórico '$pref' na pasta Base do painel." }
  $cu = [Globalization.CultureInfo]::InvariantCulture; $max = [datetime]::MinValue
  foreach ($v in (ColunaDaBase $f $coluna)) { $d = [datetime]::MinValue; $num = 0.0
    if (-not [datetime]::TryParseExact($v, 'dd/MM/yyyy', $cu, 'None', [ref]$d) -and [double]::TryParse($v, 'Float', $cu, [ref]$num) -and $num -gt 40000 -and $num -lt 60000) { $d = [datetime]::FromOADate($num).Date }
    if ($d -gt $max) { $max = $d } }
  if ($max.Year -lt 2020) { Falha "não consegui ler a última data em $($f.Name)." }; if ($max -gt (Get-Date).Date) { $max = (Get-Date).Date }
  Log "histórico de ${pref}: até $($max.ToString('dd/MM/yyyy', $cu))"; return $max.AddDays(-$dias).ToString('dd/MM/yyyy', $cu) }
# último código de cliente que está na Base
function UltimoCodigo { $f = Get-Item -LiteralPath (Join-Path (Join-Path (Split-Path $PASTA) 'Base do painel (não mexer)') '21_Cadastro de Clientes.xlsx') -ErrorAction SilentlyContinue; if (-not $f) { Falha 'não achei o cadastro de clientes na pasta Base do painel.' }
  $max = 0; foreach ($v in (ColunaDaBase $f 'Código')) { if ($v -match '^\d{1,7}$' -and [int]$v -gt $max) { $max = [int]$v } }
  if (-not $max) { Falha 'não consegui ler o último código de cliente na Base.' }; Log "clientes na Base: até o código $max"; return $max }
# 10 — OPs em aberto: sem mexer em filtro (a tela já abre em "Somente OPs em Aberto").  05 — todas as OPs, por "Cadastramento Entre", desde a data que o painel pede
# 14 — igual ao 05 (com a data do próprio 14), só do lote PILOTO
# escreve um texto no campo que fica logo abaixo da caixinha $caixa e confere; se o Matriz abrir a lista de escolha, só aceita quando há uma linha
# (-Digitar/-Tecla: quando se digita um código e o Matriz troca pelo nome, como 8 + Enter no Estoque)
function EscreverFiltro($j, $caixa, $texto, $Digitar = $texto, $Tecla = '{TAB}') { $w = $j.Key; MarcarCaixa $w $caixa 1; $a = Lugar (Controle $w 'TCheckBox' $caixa | Select-Object -First 1)
  $cp = Controle $w 'TZEditBeleza' $null | Where-Object { $q = Lugar $_; [math]::Abs($q.L - $a.L) -lt 12 -and $q.T -gt $a.T -and $q.T - $a.T -lt 1.6 * ($a.B - $a.T) } | Select-Object -First 1
  if (-not $cp) { Falha "não achei o campo do filtro '$caixa'." }
  if ((Valor $cp) -ne $texto) { [RK]::ClicarNo($cp); Start-Sleep -Milliseconds 500; Teclas '^a'; Teclas '{DEL}'; Teclas $Digitar; Teclas $Tecla; Start-Sleep -Milliseconds 1000
    $s = Janela '^Selecione o Registro'
    if ($s) { Frente $s -SemMax; Start-Sleep -Milliseconds 600; $g = [RK]::Filhos($s.Key) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -match 'Grid' } | Select-Object -First 1; $nl = 0
      if ($g) { $r = Lugar $g; $nl = LinhasDaLista $r (($r.R - $r.L) / 1920) }; Log "lista do filtro '$caixa': $nl linhas"
      if ($nl -ne 1) { [void](Foto); Falha "abriu uma lista com $nl opções no filtro '$caixa'." }
      Teclas '{ENTER}'; Start-Sleep -Seconds 1; Frente $j } }
  if ((Valor $cp).Trim() -ne $texto -or [RK]::Num((Controle $w 'TCheckBox' $caixa | Select-Object -First 1), 0x00F0, 0) -ne 1) { Falha "o filtro '$caixa' não ficou com '$texto' (ficou '$(Valor $cp)')." }
  return $cp }
function BaixarOps([bool]$f10, [bool]$f05, [bool]$f14) { $aberto = 'Somente OPs em Aberto'; $cu = [Globalization.CultureInfo]::InvariantCulture
  $fim = (Get-Date).ToString('dd/MM/yyyy', $cu); if ($f05) { $ini05 = DesdeQuando '05_Data das Ops' 'Inicio da Produção' 90 }; if ($f14) { $ini14 = DesdeQuando '14_Ops Piloto' 'Inicio da Produção' 90 }
  $j = AbrirPeloMenu 6 21 1 '^07001 - ' '07001 – Ordens de Produção'; $w = $j.Key
  if ($f10) { $lig = LigadasOps $w; if ($lig -ne $aberto) { Falha "a 07001 abriu com filtros diferentes ($lig)." }
    $r = PesquisarOps $j '10_Ops em Aberto.txt'; $n = @($r.ops | Where-Object { $_.Split('|')[$r.enc] -notmatch '^N' }).Count; if ($n) { Falha "o 10 veio com $n OPs encerradas." } }
  $n05 = 0
  foreach ($q in '05', '14') { if (($q -eq '05' -and -not $f05) -or ($q -eq '14' -and -not $f14)) { continue }   # o 14 por último: o lote fica ligado até fechar a tela
    $ini = $(if ($q -eq '05') { $ini05 } else { $ini14 }); $certo = $(if ($q -eq '05') { 'Cadastramento Entre' } else { 'Cadastramento Entre, Lote' })
    Frente $j; CaixaSimNao $w $aberto 0; MarcarCaixa $w 'Cadastramento Entre' 1; $ds = PreencherDatas $w 'Cadastramento Entre' $ini $fim; $cp = $null
    if ($q -eq '14') { $cp = EscreverFiltro $j 'Lote' 'PILOTO' }
    $lig = LigadasOps $w; if ($lig -ne $certo -or (Valor $ds[0]) -ne $ini -or (Valor $ds[1]) -ne $fim) { Falha "os filtros do $q não ficaram certos ($lig; $(Valor $ds[0]) a $(Valor $ds[1]))." }
    Log "filtros do ${q}: cadastramento de $ini a $fim, OPs abertas e encerradas$(if ($cp) { ', lote ' + (Valor $cp) })"
    $r = PesquisarOps $j $(if ($q -eq '05') { '05_Data das Ops.txt' } else { '14_Ops Piloto.txt' })
    if ($q -eq '05') { $n05 = $r.ops.Count } elseif ($n05 -and $r.ops.Count -ge $n05) { Falha "o 14 saiu com $($r.ops.Count) OPs, tantas quanto o 05: o filtro do lote PILOTO não pegou." } }
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^07001 - ') { Falha 'a tela 07001 não fechou.' } }
# abre uma tela da lista de consultas: clica na 20069 (ponto já mapeado), desce $abaixo linhas e confere o número da tela que abriu
function AbrirConsulta([int]$abaixo, $num, $nome) {
  for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if (-not $x) { Falha 'não achei a tela inicial do Matriz.' }
  Frente $x; Clique $PT.listaConsultas; [void](Esperar '^Selecione o Registro' 10 'a lista de consultas (Selecione o Registro)')
  Clique $PT.linha20069; Start-Sleep -Milliseconds 400; for ($n = 0; $n -lt $abaixo; $n++) { Teclas '{DOWN}' }; Teclas '{ENTER}'
  $j = Esperar '^\d{5} - ' 20 "a tela $num – $nome"
  if ($j.Value -notmatch "^$num - ") { [void][RK]::PostMessage($j.Key, 0x0010, 0, 0); Falha "abriu a tela '$($j.Value)' no lugar da $num (já fechei)." }
  Frente $j; Start-Sleep -Seconds 1; return $j }
# 07 — entrada no estoque (20070 – Consulta OPs Concluidas): a linha logo abaixo da 20069 na lista de consultas; por "Cadastramento", desde a data que o painel pede
function Baixar07 { $arq = '07_Entrada no Estoque (datas das encerradas).txt'; $cu = [Globalization.CultureInfo]::InvariantCulture
  $ini = DesdeQuando '07_Entrada no Estoque' 'Cadastramento OP' 90; $fim = (Get-Date).ToString('dd/MM/yyyy', $cu)
  $j = AbrirConsulta 1 '20070' 'Consulta OPs Concluidas'; $w = $j.Key
  MarcarCaixa $w 'Ops Entre' 0; MarcarCaixa $w 'Entrada Estoque' 0; MarcarCaixa $w 'Cadastramento' 1; $ds = PreencherDatas $w 'Cadastramento' $ini $fim
  $lig = @(Controle $w 'TCheckBox' $null | Where-Object { [RK]::Num($_, 0x00F0, 0) -eq 1 } | ForEach-Object { [RK]::Texto($_) }) -join ', '
  if ($lig -ne 'Cadastramento' -or (Valor $ds[0]) -ne $ini -or (Valor $ds[1]) -ne $fim) { Falha "os filtros do 07 não ficaram certos ($lig; $(Valor $ds[0]) a $(Valor $ds[1]))." }
  Log "filtros do 07: cadastramento de $ini a $fim"
  Clique $PT.lupa; for ($k = 0; $k -lt 240 -and [RK]::IsWindowVisible($ds[0]); $k++) { Start-Sleep -Milliseconds 500 }   # quando termina, a tela vai para a aba do resultado
  if ([RK]::IsWindowVisible($ds[0])) { Falha 'a pesquisa do 07 não terminou em 2 minutos.' }; Start-Sleep -Seconds 4
  Exportar $arq -Conferir -Espera 600
  $li = @([IO.File]::ReadAllLines((Join-Path $PASTA $arq), [Text.Encoding]::GetEncoding(1252)))
  if ($li[0] -notmatch '^OP\|' -or $li[0] -notmatch '\|Entrada Estoque\|') { Falha "o arquivo $arq não tem as colunas esperadas." }
  $n = @($li | Where-Object { $_ -match '^\d+\|' }).Count; if (-not $n) { Falha "o arquivo $arq veio sem OPs." }; Log "${arq}: $n OPs"
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^20070 - ') { Falha 'a tela 20070 não fechou.' } }
# 16 — vendas por referência (Vendas > Consulta de Vendas por Refs., 05009): Digitados Entre desde a data que o painel pede, só pedidos aprovados; o resto fica como a tela abre
function Baixar16 { $arq = '16_Vendas por ref.txt'; $cu = [Globalization.CultureInfo]::InvariantCulture
  $ini = DesdeQuando '16_Vendas por ref' 'Cadastrado em' 45; $fim = (Get-Date).ToString('dd/MM/yyyy', $cu)
  $j = AbrirPeloMenu 8 18 8 '^05009 - ' '05009 – Consulta de Vendas por Refs.'; $w = $j.Key
  if (-not (Controle $w 'TCheckBox' 'Digitados Entre')) { Teclas '%f'; Start-Sleep -Milliseconds 800 }   # Alt+F: aba dos filtros
  MarcarCaixa $w 'Digitados Entre' 1; $ds = PreencherDatas $w 'Digitados Entre' $ini $fim
  $quer = 'Somente Pedidos Aprovados', 'Somente Pedidos NÃO Estoque', 'Somente Pedidos NÃO Mostruário', 'Não Incluir'; foreach ($q in $quer) { EscolherItem $w $q }
  $lig = @(Controle $w 'TCheckBox' $null | Where-Object { [RK]::Num($_, 0x00F0, 0) -eq 1 } | ForEach-Object { [RK]::Texto($_) }) -join ', '
  $lista = @(Controle $w 'TComboBox' $null | ForEach-Object { Valor $_ }); $falta = @($quer | Where-Object { $lista -notcontains $_ })
  if ($lig -ne 'Digitados Entre' -or $falta.Count -or $lista -notcontains 'Todos' -or (Valor $ds[0]) -ne $ini -or (Valor $ds[1]) -ne $fim) { Falha "os filtros do 16 não ficaram certos ($lig; $(Valor $ds[0]) a $(Valor $ds[1]); falta: $($falta -join ', '))." }
  Log "filtros do 16: digitados de $ini a $fim; $($quer -join ', ')"
  Frente $j; Clique $PT.lupa; for ($k = 0; $k -lt 240 -and [RK]::IsWindowVisible($ds[0]); $k++) { Start-Sleep -Milliseconds 500 }
  if ([RK]::IsWindowVisible($ds[0])) { Falha 'a pesquisa do 16 não terminou em 2 minutos.' }; Start-Sleep -Seconds 4
  Exportar $arq -Conferir -Espera 600
  $li = @([IO.File]::ReadAllLines((Join-Path $PASTA $arq), [Text.Encoding]::GetEncoding(1252))); $h = $li[0].Split('|'); $ic = [array]::IndexOf($h, 'Cadastrado em')
  if ($h[0] -ne 'Referência' -or $ic -lt 0 -or $h -notcontains 'Nº Pedido') { Falha "o arquivo $arq não tem as colunas esperadas." }
  $a = [datetime]::ParseExact($ini, 'dd/MM/yyyy', $cu); $b = [datetime]::ParseExact($fim, 'dd/MM/yyyy', $cu); $n = 0; $fora = 0
  foreach ($l in ($li | Select-Object -Skip 1)) { $c = $l.Split('|'); $dt = [datetime]::MinValue
    if ($c.Count -gt $ic -and [datetime]::TryParseExact($c[$ic], [string[]]('dd/MM/yyyy', 'dd/MM/yy'), $cu, 'None', [ref]$dt)) { $n++; if ($dt -lt $a -or $dt -gt $b) { $fora++ } } }
  if (-not $n) { Falha "o arquivo $arq veio sem vendas." }; if ($fora) { Falha "o arquivo $arq veio com $fora linhas fora do período." }; Log "${arq}: $n linhas"
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^05009 - ') { Falha 'a tela 05009 não fechou.' } }
# 18 — estoque pronta entrega (Referências > Estoque de Referências, 04004): quantidade em estoque > 0 e estoque 8 = PRONTA ENTREGA - LOTE 1
function Baixar18 { $arq = '18_Estoque Pronta Entrega.txt'; $est = 'PRONTA ENTREGA - LOTE 1'
  $j = AbrirPeloMenu 7 14 4 '^04004 - ' '04004 – Estoque de Referências'; $w = $j.Key
  if (-not (Controle $w 'TCheckBox' 'Qtde em Estoque entre')) { Teclas '%f'; Start-Sleep -Milliseconds 800 }   # Alt+F: aba dos filtros
  $cx = 'Qtde em Estoque entre'; MarcarCaixa $w $cx 1; $a = Lugar (Controle $w 'TCheckBox' $cx | Select-Object -First 1)
  $perto = { param($classe) @(Controle $w $classe $null | Where-Object { $q = Lugar $_; $q.L -ge $a.L - 12 -and $q.L -lt $a.R -and $q.T -gt $a.T -and $q.T - $a.T -lt 1.6 * ($a.B - $a.T) } | Sort-Object { (Lugar $_).L }) }
  $cb = (& $perto 'TComboBox')[0]; if (-not $cb) { Falha "não achei o filtro '$cx'." }; if ((Valor $cb) -ne '>') { EscolherNaLista $cb '>' }
  $cp = EscreverFiltro $j 'Estoque' $est '8' '{ENTER}'
  $v = (& $perto 'TEditDinheiro')[0]; $lig = @(@(Controle $w 'TCheckBox' $null) + @(Controle $w 'tFiltroSimNao' $null) | Where-Object { $_ -and [RK]::Num($_, 0x00F0, 0) -ne 0 } | ForEach-Object { [RK]::Texto($_).Trim() } | Sort-Object) -join ', '
  if ($lig -ne "Estoque, $cx" -or (Valor $cb) -ne '>' -or (Valor $v).Trim() -notmatch '^0(,0+)?$' -or (Valor $cp).Trim() -ne $est) { Falha "os filtros do 18 não ficaram certos ($lig; $(Valor $cb) $(Valor $v); $(Valor $cp))." }
  Log "filtros do 18: estoque maior que 0, $est"
  Frente $j; Clique $PT.lupa; for ($k = 0; $k -lt 240 -and [RK]::IsWindowVisible($cb); $k++) { Start-Sleep -Milliseconds 500 }
  if ([RK]::IsWindowVisible($cb)) { Falha 'a pesquisa do 18 não terminou em 2 minutos.' }; Start-Sleep -Seconds 4
  $alvo = Join-Path $PASTA $arq; if (Test-Path -LiteralPath $alvo) { $ant = Join-Path $PASTA '_anteriores'; [void](New-Item -ItemType Directory -Force $ant)   # guarda a posição de estoque anterior antes de trocar
    Copy-Item -LiteralPath $alvo (Join-Path $ant ('18_Estoque Pronta Entrega (' + (Get-Item -LiteralPath $alvo).LastWriteTime.ToString('yyyy-MM-dd-HH-mm') + ').txt')) -Force }
  Exportar $arq -Conferir -Espera 600
  $li = @([IO.File]::ReadAllLines($alvo, [Text.Encoding]::GetEncoding(1252))); $h = $li[0].Split('|'); $ie = [array]::IndexOf($h, 'Estoque')
  if ($h[0] -ne 'Referência' -or $h[3] -ne 'Total' -or $ie -lt 0) { Falha "o arquivo $arq não tem as colunas esperadas." }
  $li = @($li | Select-Object -Skip 1 | Where-Object { $_ -match '^[^|]+\|' }); $outro = @($li | Where-Object { $_.Split('|')[$ie].Trim() -ne $est }).Count
  if (-not $li.Count) { Falha "o arquivo $arq veio vazio." }; if ($outro) { Falha "o arquivo $arq veio com $outro linhas de outro estoque." }; Log "${arq}: $($li.Count) linhas"
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^04004 - ') { Falha 'a tela 04004 não fechou.' } }
# 21 — clientes novos (Operacional > Clientes, 02001): situação Ativos e código maior que o último da Base.
# A 02001 também inclui, altera e exclui cliente: aqui o robô só usa os filtros, a lupa, o exportar (conferido pelo nome) e o sair.
function Baixar21 { $arq = '21_Cadastro de Clientes.txt'; $ult = UltimoCodigo; $cx = 'Código entre'
  $j = AbrirPeloMenu 5 11 1 '^02001 - ' '02001 – Cadastro de Clientes'; $w = $j.Key
  if (-not (Controle $w 'TCheckBox' $cx)) { Teclas '%f'; Start-Sleep -Milliseconds 800 }   # Alt+F: aba dos filtros
  MarcarCaixa $w $cx 1; $a = Lugar (Controle $w 'TCheckBox' $cx | Select-Object -First 1)
  $perto = { param($classe) @(Controle $w $classe $null | Where-Object { $q = Lugar $_; $q.L -ge $a.L - 12 -and $q.L -lt $a.R -and $q.T -gt $a.T -and $q.T - $a.T -lt 1.6 * ($a.B - $a.T) } | Sort-Object { (Lugar $_).L }) }
  $cb = (& $perto 'TComboBox')[0]; if (-not $cb) { Falha "não achei o filtro '$cx'." }; if ((Valor $cb) -ne '>') { EscolherNaLista $cb '>' }
  EscolherItem $w 'Ativos'
  $cp = (& $perto 'TEditDinheiro')[0]; $num = { ((Valor $cp) -replace ',.*$', '') -replace '\D', '' }
  [RK]::ClicarNo($cp); Start-Sleep -Milliseconds 400; Teclas '{HOME}'; Teclas '+{END}'; Teclas "$ult"; Teclas '{TAB}'; Start-Sleep -Milliseconds 400
  $lista = @(Controle $w 'TComboBox' $null | ForEach-Object { Valor $_ }); $lig = LigadasOps $w
  if ($lig -ne $cx -or (Valor $cb) -ne '>' -or (& $num) -ne "$ult" -or $lista -notcontains 'Ativos') { Falha "os filtros do 21 não ficaram certos ($lig; $(Valor $cb) $(Valor $cp); $($lista -join ', '))." }
  Log "filtros do 21: ativos, código maior que $ult"
  Frente $j; Clique $PT.lupa; Start-Sleep -Seconds 2; [void](Valor $w); Start-Sleep -Seconds 4; [void](Valor $w)
  if (-not @([RK]::Filhos($w) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -match '^TDB.*Edit' -and (Valor $_).Trim() }).Count) { Log '21: nenhum cliente novo desde a última atualização' }
  else { Exportar $arq -Conferir -Espera 900
    $li = @([IO.File]::ReadAllLines((Join-Path $PASTA $arq), [Text.Encoding]::GetEncoding(1252))); if ($li[0] -notmatch '^Código\|Nome\|') { Falha "o arquivo $arq não tem as colunas esperadas." }
    $c = @($li | Select-Object -Skip 1 | Where-Object { $_ -match '^\d+\|' } | ForEach-Object { [int]$_.Split('|')[0] }); $velho = @($c | Where-Object { $_ -le $ult }).Count
    if (-not $c.Count) { Falha "o arquivo $arq veio sem clientes." }; if ($velho) { Falha "o arquivo $arq veio com $velho clientes antigos: o filtro do código não pegou." }; Log "${arq}: $($c.Count) clientes novos" }
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^02001 - ') { Falha 'a tela 02001 não fechou.' } }
# 22 — códigos de barras (25499 – Informacoes Produto X CodBar): 7 linhas abaixo da 20069, sem filtro. É o maior relatório (mais de 340 mil linhas)
function Baixar22 { $arq = '22_Códigos de barras das etiquetas.txt'; $alvo = Join-Path $PASTA $arq
  $conta = { param($f) $k = 0; $sr = New-Object IO.StreamReader($f, [Text.Encoding]::GetEncoding(1252)); $h = $sr.ReadLine(); while ($null -ne $sr.ReadLine()) { $k++ }; $sr.Close(); @{ h = $h; n = $k } }
  $antes = 0; if (Test-Path -LiteralPath $alvo) { $antes = (& $conta $alvo).n }
  $j = AbrirConsulta 7 '25499' 'Informacoes Produto X CodBar'; $w = $j.Key
  $lig = LigadasOps $w; if ($lig) { Falha "a 25499 abriu com filtro ligado: $lig." }
  $aba = [RK]::Filhos($w) | Where-Object { [RK]::IsWindowVisible($_) -and [RK]::Classe($_) -eq 'TTabSheet' -and [RK]::Texto($_) -match 'Filtros' } | Select-Object -First 1; if (-not $aba) { Falha 'não achei a aba de filtros da 25499.' }
  Clique $PT.lupa; $sw = [Diagnostics.Stopwatch]::StartNew(); while ([RK]::IsWindowVisible($aba) -and $sw.Elapsed.TotalMinutes -lt 15) { Start-Sleep -Milliseconds 500 }
  if ([RK]::IsWindowVisible($aba)) { Falha 'a pesquisa do 22 não terminou em 15 minutos.' }; Log "22: pesquisa em $([int]$sw.Elapsed.TotalSeconds) s"; Start-Sleep -Seconds 4
  $sw.Restart(); Exportar $arq -Conferir -Espera 1800; $c = & $conta $alvo; Log "${arq}: $($c.n) linhas, exportado em $([int]$sw.Elapsed.TotalSeconds) s"
  if ($c.h -notmatch '^Referencia\|' -or $c.h -notmatch '\|Cod barra\|') { Falha "o arquivo $arq não tem as colunas esperadas." }
  if (-not $c.n -or $c.n -lt 0.9 * $antes) { Falha "o arquivo $arq veio incompleto: $($c.n) linhas, e o anterior tinha $antes." }
  Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2; if (Janela '^25499 - ') { Falha 'a tela 25499 não fechou.' } }
if ($Base) {
  if (-not (Test-Path -LiteralPath (Join-Path (Split-Path $PASTA) 'Base do painel (não mexer)'))) { Falha 'a base completa só roda no computador que tem a pasta "Base do painel (não mexer)".' }
  # o que já ficou pronto é anotado: se o robô parar no meio, a próxima rodada (em até 3 horas) continua de onde parou
  $NOTA = Join-Path $PASTA 'robo-base.json'; $feitos = @(); $agora = Get-Date
  $ARQS = @{ '05' = '05_Data das Ops.txt'; '07' = '07_Entrada no Estoque (datas das encerradas).txt'; '10' = '10_Ops em Aberto.txt'; '11' = '11_Pedidos NÃO Aprovados e Encerrados.txt'; '12' = '12_Pedidos Aprovados e Encerrados.txt'; '14' = '14_Ops Piloto.txt'; '16' = '16_Vendas por ref.txt'; '18' = '18_Estoque Pronta Entrega.txt'; '20' = '20_Pedidos Pronta Entrega Total.txt'; '21' = '21_Cadastro de Clientes.txt'; '22' = '22_Códigos de barras das etiquetas.txt' }
  if ($COMPLETA -and (Test-Path -LiteralPath $NOTA)) { try { foreach ($q in @(([IO.File]::ReadAllText($NOTA) | ConvertFrom-Json).feitos)) {
        if ($q -eq '21-vazio') { if (((Get-Date) - (Get-Item -LiteralPath $NOTA).LastWriteTime).TotalHours -lt 3) { $feitos += $q }; continue }
        $fq = Get-Item -LiteralPath (Join-Path $PASTA $ARQS[$q]) -ErrorAction SilentlyContinue; if ($fq -and ($agora - $fq.LastWriteTime).TotalHours -lt 3) { $feitos += $q } } } catch { $feitos = @() } }
  if ($feitos.Count) { Log ('base: continuando; já prontos: ' + ($feitos -join ', ')) }
  $falta = { param($n) (-not $So -or $n -in ($So -split ',')) -and $n -notin $feitos }
  $pronto = { param($ns) $script:feitos = @($script:feitos) + @($ns); if ($COMPLETA) { [IO.File]::WriteAllText($NOTA, (@{ feitos = @($script:feitos) } | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false)) } }
  $quais = @($BASE_PED | Where-Object { & $falta $_.n }); if ($quais.Count) { Status 1 'Comecei! Baixando os pedidos dos últimos 6 meses (11, 12 e 20)…'; [void](BaixarPedidos $quais); & $pronto @($quais | ForEach-Object { $_.n }) }
  if (& $falta '07') { Status 4 'Baixando o 07 – Entrada no estoque…'; [void](Baixar07); & $pronto '07' }
  if (& $falta '16') { Status 5 'Baixando o 16 – Vendas por referência…'; [void](Baixar16); & $pronto '16' }
  if (& $falta '18') { Status 6 'Baixando o 18 – Estoque pronta entrega…'; [void](Baixar18); & $pronto '18' }
  if ((& $falta '21') -and '21-vazio' -notin $feitos) { Status 7 'Baixando o 21 – Clientes novos…'; $antes21 = Get-Date; [void](Baixar21)
    $a21 = Get-Item -LiteralPath (Join-Path $PASTA $ARQS['21']) -ErrorAction SilentlyContinue; & $pronto $(if ($a21 -and $a21.LastWriteTime -ge $antes21) { '21' } else { '21-vazio' }) }
  if (& $falta '22') { Status 8 'Baixando o 22 – Códigos de barras…'; [void](Baixar22); & $pronto '22' }
  $d = (& $falta '10'); $c = (& $falta '05'); $p14 = (& $falta '14')
  if ($d -or $c -or $p14) { Status 9 'Baixando as ordens de produção (10, 05 e 14). É a parte mais demorada, uns 6 minutos…'; [void](BaixarOps $d $c $p14); if ($d) { & $pronto '10' }; if ($c) { & $pronto '05' }; if ($p14) { & $pronto '14' } }
  Log ('--- base: ' + ($feitos -join ', '))
  if (-not $COMPLETA) { Aviso ('Base: baixado do Matriz: ' + ($feitos -join ', ') + '.') 'Information'; exit 0 }
  $PASSO0 = 12
  for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if (-not $x) { Falha 'não achei a tela inicial do Matriz.' }; $inicio = $x }
if ($Faturamento) { $r = EtapaFaturamento; Aviso $(if ($r.ok) { 'Faturamento baixado do Matriz.' } else { 'Faturamento: ' + $r.txt }) 'Information'; exit 0 }

Log '--- início'; Status 1 $(if ($COMPLETA) { 'Agora os do dia a dia: 01 – OPs x Pedidos…' } else { 'Comecei! Baixando do Matriz o relatório 01 – OPs x Pedidos…' })
# 01 — Consulta OPs x Pedidos (20069), sem filtro
Frente $inicio
Clique $PT.listaConsultas
Esperar '^Selecione o Registro' 10 'a lista de consultas (Selecione o Registro)' | Out-Null
Clique $PT.linha20069 -Duplo
$j = Esperar '^20069 - ' 20 'a tela 20069 – Consulta OPs x Pedidos'
if (-not $j) { Falha 'abriu outra tela no lugar da 20069.' }
Frente $j; Clique $PT.lupa; Start-Sleep -Seconds 10
Exportar '01_Ops com pedidos.txt'; Status 2 '01 salvo. Agora o 02 – Pedidos em aberto…'
Frente $j; Clique $PT.sair; Start-Sleep -Seconds 2

# 02 — Consulta de Pedidos Digitados (05002), Aprovação = Somente Aprovados (padrão da tela)
for ($n = 0; $n -lt 20 -and -not ($x = AcharInicio); $n++) { Start-Sleep -Milliseconds 500 }; if ($x) { $inicio = $x }
Frente $inicio
# o 1º clique às vezes só ativa a janela do Matriz (aí o seguinte cairia em outro botão da tela inicial, como o assistente): clica em Vendas 2 vezes
# o 3º ícone liga/desliga a lista de módulos: se ela já estava aberta, o 1º clique fecha. Então, se a 05002 não abrir, tenta de novo.
for ($tent = 1; $tent -le 2; $tent++) {
  Frente $inicio
  Clique $PT.menuModulos; Start-Sleep -Milliseconds 1500   # 3º ícone: mostra os módulos
  Clique $PT.vendas; Start-Sleep -Seconds 1; Frente $inicio; Clique $PT.vendas; Start-Sleep -Seconds 2
  Clique $PT.pedDigitados
  for ($k = 0; $k -lt 25 -and -not (Janela '^05002 - '); $k++) { Start-Sleep -Milliseconds 400 }
  if (Janela '^05002 - ') { break }
  Log "a 05002 não abriu na tentativa $tent" }
$j = Esperar '^05002 - ' 20 'a tela 05002 – Consulta de Pedidos Digitados'
Frente $j; Start-Sleep -Seconds 1
Clique $PT.aprovacao; Start-Sleep -Milliseconds 500; Teclas '{HOME}'; Teclas '{DOWN}'; Teclas '{ENTER}'   # Todos -> Somente Aprovados
Clique $PT.lupa; Start-Sleep -Seconds 10
Exportar '02_Pedidos em aberto.txt'; Status 3 '02 salvo. Agora o 03 – Pronta entrega. Já estou quase acabando…'

# 03 — mesma tela, só os de pronta entrega: Opções Auxiliares › Pesquisa Personalizada › filtro "v.Pronta_Entrega = 1"
FiltroPersonalizado -pe
Clique $PT.lupa; Start-Sleep -Seconds 10
Exportar '03_Pedido pronta entrega.txt'
# confere: o 03 tem que ser bem menor que o 02 (senão o filtro de pronta entrega não pegou)
$n2 = @(Get-Content (Join-Path $PASTA '02_Pedidos em aberto.txt')).Count; $n3 = @(Get-Content (Join-Path $PASTA '03_Pedido pronta entrega.txt')).Count
Log "linhas: 02 = $n2, 03 = $n3"
# (não precisa tirar o filtro: ao fechar a tela 05002 o Matriz já esquece)
if ($n3 -ge $n2) { Falha "o 03 saiu igual ao 02 ($n3 linhas): o filtro de pronta entrega não pegou. Confira se o campo Pronta_Entrega ainda existe na Pesquisa Personalizada da 05002." }
Frente $j; Clique $PT.sair; Start-Sleep -Seconds 1

Status 4 'Relatórios dos pedidos salvos. Agora o faturamento…'; $fatu = EtapaFaturamento
if ($COMPLETA) {   # o 09 é o mesmo relatório de notas do Kanban, com o nome que a Base reconhece (as etiquetas do Portal Postal ficam só no Atualizar Kanban)
  if (-not $fatu.ok) { Falha ('o faturamento (09) não baixou: ' + $fatu.txt) }
  Copy-Item -LiteralPath (Join-Path $PASTA $ARQ_FAT) (Join-Path $PASTA '09_Faturamento até agora.txt') -Force
  Remove-Item -LiteralPath $NOTA -ErrorAction SilentlyContinue
  Status 5 'Os relatórios da base estão salvos. Terminei!' -Fim; Log '--- base completa: arquivos baixados'
  if (-not $DoPainel) { Aviso 'Base completa baixada do Matriz. Agora, no painel: Base de Dados, Ler a pasta e Publicar dados.' 'Information' }
  else { $nv = [RK]::Janelas(0) | Where-Object { $_.Value -match '^Painel Operacional' } | Select-Object -First 1; if ($nv) { try { Frente $nv -SemMax } catch {} } }
  exit 0 }

# etiquetas do Portal Postal (rastreios): se falhar, só avisa; os relatórios do Matriz já estão salvos
if (Test-Path (Join-Path $env:USERPROFILE 'RoboKanban-navegador')) { Status 4 'Matriz pronto. Agora as etiquetas do Portal Postal…'; [void](EtapaPostal) }
Status 4 'Os relatórios estão salvos. Terminei!' -Fim
if ($DoPainel) { Log '--- arquivos baixados; o painel que chamou publica'
  $nv = [RK]::Janelas(0) | Where-Object { $_.Value -match '^Painel Operacional' } | Select-Object -First 1; if ($nv) { try { Frente $nv -SemMax } catch {} }   # traz o navegador de volta para a frente
  exit 0 }
Log '--- arquivos baixados; abrindo o painel para publicar'
# o painel (com ?auto=kanban) abre o Kanban, lê a pasta e publica o 01, o 02 e o 03 para todos; o resultado aparece numa faixa no alto da tela
$URL_AUTO = 'https://painel.dashuniformes.com.br/?auto=kanban'
# navegador: se houver "navegador.txt" na pasta do robô com o nome da pasta de um perfil do Chrome (ex.: Profile 4), abre no Chrome nesse perfil;
# sem o arquivo, abre no Chrome (último perfil usado) se ele estiver instalado; só sem Chrome usa o navegador padrão do Windows
$NAV = Join-Path $PSScriptRoot 'navegador.txt'; $chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$perfil = if (Test-Path $NAV) { (Get-Content $NAV -Encoding UTF8 | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' } | Select-Object -First 1) } else { $null }
if ($perfil -and $chrome) { Log "abrindo o painel no Chrome, perfil '$($perfil.Trim())'"; Start-Process $chrome -ArgumentList "--profile-directory=`"$($perfil.Trim())`"", $URL_AUTO }
elseif ($chrome) { Log 'abrindo o painel no Chrome'; Start-Process $chrome -ArgumentList $URL_AUTO }
else { Start-Process $URL_AUTO }
