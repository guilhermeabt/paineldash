# Robô Kanban — baixa do Matriz o 01 (Consulta OPs x Pedidos, tela 20069) e o 02 (Consulta de Pedidos Digitados,
# tela 05002, Somente Aprovados) em .txt, direto na pasta "Arquivos atualizados até hoje".
# Mapeado em 14/12/2026 no computador do Guilherme (Matriz maximizado, tela 2880x1800).
# As posições de clique são proporções da tela (valem em outra resolução se o Matriz estiver maximizado).
# Cada passo confere o título da janela; se algo não bater, o robô para e avisa (não sai clicando no escuro).

# Instalação: baixe pelo botão "🤖 Robô do Kanban" no Kanban do painel (instalar-robo-kanban.cmd), que baixa este arquivo e roda -Instalar.
# Em cada computador: -Mapear uma vez (você aponta com o mouse onde ficam os botões; fica salvo em pontos.json).
# Atualiza sozinho: a cada execução confere no site se há versão nova deste arquivo.
param([switch]$SemPerguntar, [switch]$Mapear, [switch]$Instalar, [switch]$JaAtualizado, [switch]$DoPainel, [switch]$Vigia, [switch]$Postal, [switch]$Faturamento, [switch]$MapearFaturamento)   # -DoPainel: chamado pelo botão do painel (link robokanban:)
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
# andamento para o painel: robo-status.json na pasta dos arquivos (o botão "Atualizar Kanban" do painel lê e mostra na caixinha)
function Status($passo, $texto, [switch]$Fim, [switch]$Erro) {
  try { $o = [ordered]@{ passo = $passo; texto = $texto; fim = [bool]$Fim; erro = [bool]$Erro; painel = [bool]$DoPainel; at = [DateTimeOffset]::Now.ToUnixTimeMilliseconds() }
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

# ---- modo vigia ----
if ($Vigia) {
  $mx = New-Object Threading.Mutex($false, 'Local\RoboKanbanVigia'); $livre = try { $mx.WaitOne(0) } catch [Threading.AbandonedMutexException] { $true }; if (-not $livre) { exit 0 }   # já tem um vigia ligado
  $ped = Join-Path $PASTA 'robo-pedido.json'; $hb = Join-Path $PASTA 'robo-vigia.json'; $ver = (Get-Item $PSCommandPath).LastWriteTime
  $ps = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"; $proc = $null; $ultHb = [datetime]::MinValue; Log 'vigia ligado'
  while ($true) {
    try {
      $rodando = [bool]($proc -and -not $proc.HasExited)
      if (((Get-Date) - $ultHb).TotalSeconds -ge 15) { [IO.File]::WriteAllText($hb, ('{"at":' + [DateTimeOffset]::Now.ToUnixTimeMilliseconds() + ',"rodando":' + $rodando.ToString().ToLower() + '}'), (New-Object Text.UTF8Encoding $false)); $ultHb = Get-Date }
      if (Test-Path $ped) { Remove-Item $ped -Force
        if (-not $rodando) { Log 'vigia: pedido do painel, chamando o robô'; $proc = Start-Process $ps -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Minimized', '-File', "`"$PSCommandPath`"", '-SemPerguntar', '-DoPainel' -PassThru } }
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
      $ar = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-JaAtualizado'); if ($SemPerguntar) { $ar += '-SemPerguntar' }; if ($DoPainel) { $ar += '-DoPainel' }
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

function Exportar($nomeArq) {
  $alvo = Join-Path $PASTA $nomeArq; $antes = if (Test-Path $alvo) { (Get-Item $alvo).LastWriteTime } else { [datetime]::MinValue }
  for ($t = 1; $t -le 2; $t++) {
    Clique $PT.grade -Direito; Start-Sleep -Milliseconds 500
    Teclas '{DOWN 5}'; Teclas '{ENTER}'            # 5º item do menu: "Exportar Grid para arquivo TXT"
    $fim = (Get-Date).AddSeconds(8); $dlg = $null
    while ((Get-Date) -lt $fim -and -not $dlg) { $dlg = Janela '^Salvar como$'; Start-Sleep -Milliseconds 300 }
    if ($dlg) { break }
    Teclas '{ESC}' }
  if (-not $dlg) { Falha "a janela 'Salvar como' não abriu para o $nomeArq." }
  Frente $dlg -SemMax
  Set-Clipboard -Value $alvo; Teclas '^a'; Teclas '^v'; Teclas '{ENTER}'
  Start-Sleep -Milliseconds 800
  $conf = Janela '^Confirmar Salvar como$'; if ($conf) { Frente $conf -SemMax; Teclas '%s' }   # "já existe, substituir?" → Sim
  $info = Esperar '^Informa' 30 "o aviso de arquivo gerado do $nomeArq"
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
if ($Faturamento) { $r = EtapaFaturamento; Aviso $(if ($r.ok) { 'Faturamento baixado do Matriz.' } else { 'Faturamento: ' + $r.txt }) 'Information'; exit 0 }

Log '--- início'; Status 1 'Comecei! Baixando do Matriz o relatório 01 – OPs x Pedidos…'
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
FiltroPersonalizado -pe
Clique $PT.lupa; Start-Sleep -Seconds 10
Exportar '03_Pedido pronta entrega.txt'
# confere: o 03 tem que ser bem menor que o 02 (senão o filtro de pronta entrega não pegou)
$n2 = @(Get-Content (Join-Path $PASTA '02_Pedidos em aberto.txt')).Count; $n3 = @(Get-Content (Join-Path $PASTA '03_Pedido pronta entrega.txt')).Count
Log "linhas: 02 = $n2, 03 = $n3"
# (não precisa tirar o filtro: ao fechar a tela 05002 o Matriz já esquece)
if ($n3 -ge $n2) { Falha "o 03 saiu igual ao 02 ($n3 linhas): o filtro de pronta entrega não pegou. Confira se o campo Pronta_Entrega ainda existe na Pesquisa Personalizada da 05002." }
Frente $j; Clique $PT.sair; Start-Sleep -Seconds 1

Status 4 'Relatórios dos pedidos salvos. Agora o faturamento…'; [void](EtapaFaturamento)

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
