<#
  FreeLLMAPI Connect — instalador universal (Windows 10/11)
  ==========================================================
  Un doble clic. Detecta el idioma del sistema (es / ru / en), comprueba e instala
  sin preguntar lo que falte (Node.js, pnpm, Git, OpenCode, DeepSeek Harness y la
  app FreeLLMAPI), arranca el servidor local y conecta el proveedor `freellmapi` en
  OpenCode y en DeepSeek Harness.

  No contiene datos personales, ni rutas de nadie, ni claves fijas: todo se detecta
  en el equipo de quien lo ejecuta.
#>
[CmdletBinding()]
param(
  [switch]$SinEspera
)

$ErrorActionPreference = 'Continue'
$ProgressPreference    = 'SilentlyContinue'

# ---------------------------------------------------------------------------
# 1. Idioma del sistema
# ---------------------------------------------------------------------------
try {
  $ui  = (Get-UICulture).Name
  $iso = if ($ui -match '^ru') { 'ru' } elseif ($ui -match '^es') { 'es' } else { 'en' }
} catch { $iso = 'en' }

$L = @{
  es = @{
    title    = 'FreeLLMAPI Connect'
    lang     = 'Idioma del sistema: espanol'
    ok       = 'OK'
    miss     = 'FALTA'
    inst     = 'instalando'
    node     = 'Node.js'
    pnpm     = 'pnpm'
    git      = 'Git'
    opencode = 'OpenCode'
    dsh      = 'DeepSeek Harness'
    freellm  = 'FreeLLMAPI'
    port     = 'Puerto'
    key      = 'Clave unificada'
    ocwrite  = 'OpenCode: proveedor freellmapi'
    dshwrite = 'DeepSeek Harness: proveedor freellmapi'
    api      = 'Prueba de la API'
    summary  = 'RESUMEN'
    live     = 'FreeLLMAPI esta VIVO en'
    dead     = 'FreeLLMAPI NO responde todavia'
    pick     = 'En OpenCode elige: FreeLLMAPI (gratis) -> modelo auto.'
    pick2    = 'En DeepSeek Harness elige: FreeLLMAPI (gratis) -> FreeLLMAPI Auto.'
    panel    = 'Panel del router:'
    waiting  = 'Arrancando el servidor, espera...'
    press    = 'Pulsa ENTER para cerrar.'
    never    = 'No se pudo:'
    already  = 'ya estaba'
    wrote    = 'escrito en'
    foundkey = 'Clave unificada encontrada'
    nokey    = 'No se encontro la clave unificada: abre el panel de FreeLLMAPI una vez y repite.'
  }
  ru = @{
    title    = 'FreeLLMAPI Connect'
    lang     = 'Язык системы: русский'
    ok       = 'OK'
    miss     = 'НЕТ'
    inst     = 'установка'
    node     = 'Node.js'
    pnpm     = 'pnpm'
    git      = 'Git'
    opencode = 'OpenCode'
    dsh      = 'DeepSeek Harness'
    freellm  = 'FreeLLMAPI'
    port     = 'Порт'
    key      = 'Единый ключ'
    ocwrite  = 'OpenCode: провайдер freellmapi'
    dshwrite = 'DeepSeek Harness: провайдер freellmapi'
    api      = 'Проверка API'
    summary  = 'ИТОГО'
    live     = 'FreeLLMAPI работает по адресу'
    dead     = 'FreeLLMAPI пока не отвечает'
    pick     = 'В OpenCode выберите: FreeLLMAPI (gratis) -> модель auto.'
    pick2    = 'В DeepSeek Harness выберите: FreeLLMAPI (gratis) -> FreeLLMAPI Auto.'
    panel    = 'Панель роутера:'
    waiting  = 'Запуск сервера, подождите...'
    press    = 'Нажмите ENTER, чтобы закрыть.'
    never    = 'Не удалось:'
    already  = 'уже было'
    wrote    = 'записано в'
    foundkey = 'Единый ключ найден'
    nokey    = 'Единый ключ не найден: откройте панель FreeLLMAPI один раз и повторите.'
  }
  en = @{
    title    = 'FreeLLMAPI Connect'
    lang     = 'System language: English'
    ok       = 'OK'
    miss     = 'MISSING'
    inst     = 'installing'
    node     = 'Node.js'
    pnpm     = 'pnpm'
    git      = 'Git'
    opencode = 'OpenCode'
    dsh      = 'DeepSeek Harness'
    freellm  = 'FreeLLMAPI'
    port     = 'Port'
    key      = 'Unified key'
    ocwrite  = 'OpenCode: freellmapi provider'
    dshwrite = 'DeepSeek Harness: freellmapi provider'
    api      = 'API test'
    summary  = 'SUMMARY'
    live     = 'FreeLLMAPI is LIVE at'
    dead     = 'FreeLLMAPI is not responding yet'
    pick     = 'In OpenCode pick: FreeLLMAPI (gratis) -> model auto.'
    pick2    = 'In DeepSeek Harness pick: FreeLLMAPI (gratis) -> FreeLLMAPI Auto.'
    panel    = 'Router panel:'
    waiting  = 'Starting the server, please wait...'
    press    = 'Press ENTER to close.'
    never    = 'Could not:'
    already  = 'already present'
    wrote    = 'written to'
    foundkey = 'Unified key found'
    nokey    = 'Unified key not found: open the FreeLLMAPI panel once and run again.'
  }
}
$T = $L[$iso]

function Say([string]$m, [string]$c = 'Gray') { Write-Host $m -ForegroundColor $c }
function Step([string]$m) { Write-Host "`n== $m" -ForegroundColor Cyan }
function Ok([string]$m)   { Write-Host "  [$($T.ok)] $m" -ForegroundColor Green }
function Bad([string]$m)  { Write-Host "  [$($T.miss)] $m" -ForegroundColor Yellow }

# ---------------------------------------------------------------------------
# 2. Rutas y entorno (nada fijo de nadie)
# ---------------------------------------------------------------------------
$HomeDir  = $env:USERPROFILE
$AppData  = $env:APPDATA
$LocalApp = $env:LOCALAPPDATA
$ThisDir  = if ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }

function Has([string]$exe) {
  $c = Get-Command $exe -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($c) { return $c.Source }
  return $null
}
function HasWinget { return [bool](Get-Command winget -ErrorAction SilentlyContinue) }

function Try-Winget([string]$id, [string]$name) {
  if (-not (HasWinget)) { return $false }
  Write-Host "  [$($T.inst)] $name (winget)..." -ForegroundColor Gray
  try {
    & winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>$null | Out-Null
    return $true
  } catch { return $false }
}

function Add-ToolPath {
  $paths = @(
    (Join-Path $env:ProgramFiles 'nodejs'),
    (Join-Path $HomeDir 'AppData\Local\pnpm'),
    (Join-Path $HomeDir 'AppData\Roaming\npm'),
    (Join-Path $HomeDir '.bun\bin'),
    (Join-Path $env:ProgramFiles 'Git\cmd'),
    (Join-Path $HomeDir '.opencode\bin')
  )
  foreach ($p in $paths) {
    if ((Test-Path $p) -and ($env:Path -notlike "*$p*")) { $env:Path = "$p;$env:Path" }
  }
}

Say "`n$($T.title)" 'Cyan'
Say "  $($T.lang)`n"

# ---------------------------------------------------------------------------
# 3. Comprobador e instalador de las dependencias
# ---------------------------------------------------------------------------
Step $T.node
$node = Has 'node'
if (-not $node) {
  if (Try-Winget 'OpenJS.NodeJS.LTS' $T.node) { Add-ToolPath; $node = Has 'node' }
  if (-not $node) { Try-Winget 'OpenJS.NodeJS' $T.node; Add-ToolPath; $node = Has 'node' }
}
if ($node) { $v = (& node --version 2>$null); Ok "Node.js $v" }
else { Bad "$($T.never) $($T.node) (https://nodejs.org)" }

Step $T.pnpm
$pnpm = Has 'pnpm'
if (-not $pnpm) {
  if ($node) {
    Write-Host "  [$($T.inst)] $($T.pnpm)..." -ForegroundColor Gray
    try { & corepack enable 2>$null; & corepack prepare pnpm@latest --activate 2>$null } catch {}
    Add-ToolPath; $pnpm = Has 'pnpm'
  }
  if (-not $pnpm) {
    try {
      $cp = Join-Path $env:ProgramFiles 'nodejs\node_modules\corepack\dist\corepack.js'
      if (Test-Path $cp) { & node $cp enable 2>$null }
    } catch {}
    Add-ToolPath; $pnpm = Has 'pnpm'
  }
}
if ($pnpm) { Ok "pnpm en $pnpm" } else { Bad "$($T.never) $($T.pnpm) (corepack enable)" }

Step $T.git
$git = Has 'git'
if (-not $git) {
  if (Try-Winget 'Git.Git' $T.git) { Add-ToolPath; $git = Has 'git' }
}
if ($git) { Ok "Git en $git" } else { Bad "$($T.never) $($T.git) (https://git-scm.com)" }

Step $T.opencode
$oc = Has 'opencode'
if (-not $oc) {
  $cands = @(
    (Join-Path $HomeDir '.bun\bin\opencode.exe'),
    (Join-Path $LocalApp 'opencode\opencode.exe'),
    (Join-Path $HomeDir '.opencode\bin\opencode.exe')
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($cands) { $oc = $cands }
}
if (-not $oc) {
  if ($pnpm) {
    Write-Host "  [$($T.inst)] $($T.opencode) (pnpm)..." -ForegroundColor Gray
    try { & pnpm install -g opencode-ai 2>&1 | Out-Null } catch {}
    Add-ToolPath; $oc = Has 'opencode'
    if (-not $oc) {
      $c2 = Join-Path $HomeDir '.bun\bin\opencode.exe'
      if (Test-Path $c2) { $oc = $c2 }
    }
  }
}
if ($oc) { Ok "OpenCode en $oc" } else { Bad "$($T.never) $($T.opencode) (pnpm install -g opencode-ai)" }

Step $T.dsh
$dsh = $null
$dshPaths = @(
  (Join-Path $LocalApp 'Programs\DeepSeek Harness\DeepSeek Harness.exe'),
  (Join-Path $env:ProgramFiles 'DeepSeek Harness\DeepSeek Harness.exe')
)
foreach ($d in $dshPaths) { if (Test-Path $d) { $dsh = $d; break } }
if (-not $dsh) {
  Write-Host "  [$($T.inst)] $($T.dsh)..." -ForegroundColor Gray
  Try-Winget 'DeepSeek.Harness' $T.dsh | Out-Null
  foreach ($d in $dshPaths) { if (-not $dsh -and (Test-Path $d)) { $dsh = $d } }
  if (-not $dsh) {
    try {
      $rel = (Invoke-WebRequest 'https://api.github.com/repos/deepseek-ai/DeepSeek-Harness/releases/latest' -UseBasicParsing -TimeoutSec 15).Content | ConvertFrom-Json
      $asset = $rel.assets | Where-Object { $_.name -match 'win.*x64|windows' } | Select-Object -First 1
      if ($asset) {
        $tmp = Join-Path $env:TEMP ('dsh-' + $asset.name)
        Invoke-WebRequest $asset.browser_download_url -OutFile $tmp -UseBasicParsing -TimeoutSec 300
        Start-Process $tmp -ArgumentList '/S' -Wait
      }
    } catch {}
    foreach ($d in $dshPaths) { if (-not $dsh -and (Test-Path $d)) { $dsh = $d } }
  }
}
if ($dsh) { Ok "DeepSeek Harness en $dsh" } else { Bad "$($T.never) $($T.dsh) (instalador oficial)" }

Step $T.freellm
$freeExe = $null
$fk = @(
  (Join-Path $LocalApp 'Programs\FreeLLMAPI\FreeLLMAPI.exe'),
  (Join-Path $env:ProgramFiles 'FreeLLMAPI\FreeLLMAPI.exe')
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($fk) { $freeExe = $fk }
if (-not $freeExe) {
  $hit = Get-ChildItem -Path @($env:LOCALAPPDATA, $env:APPDATA, $env:ProgramFiles, $env:USERPROFILE) -Filter 'FreeLLMAPI.exe' -Recurse -ErrorAction SilentlyContinue -Depth 4 | Select-Object -First 1
  if ($hit) { $freeExe = $hit.FullName }
}
if (-not $freeExe) {
  Write-Host "  [$($T.inst)] $($T.freellm)..." -ForegroundColor Gray
  Try-Winget 'FreeLLMAPI.FreeLLMAPI' $T.freellm | Out-Null
  $c1 = Join-Path $LocalApp 'Programs\FreeLLMAPI\FreeLLMAPI.exe'
  if (Test-Path $c1) { $freeExe = $c1 }
  if (-not $freeExe) {
    try {
      $rel = (Invoke-WebRequest 'https://api.github.com/repos/tashfeenahmed/freellmapi/releases/latest' -UseBasicParsing -TimeoutSec 15).Content | ConvertFrom-Json
      $asset = $rel.assets | Where-Object { $_.name -match 'win.*\.zip$' } | Select-Object -First 1
      if (-not $asset) { $asset = $rel.assets | Where-Object { $_.name -match '\.zip$' } | Select-Object -First 1 }
      if ($asset) {
        $zip  = Join-Path $env:TEMP ('flapi-' + $asset.name)
        Invoke-WebRequest $asset.browser_download_url -OutFile $zip -UseBasicParsing -TimeoutSec 600
        $dest = Join-Path $LocalApp 'Programs\FreeLLMAPI'
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Expand-Archive -Path $zip -DestinationPath $dest -Force
        $e = Get-ChildItem $dest -Filter 'FreeLLMAPI.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($e) { $freeExe = $e.FullName }
      }
    } catch {}
  }
}
if ($freeExe) { Ok "FreeLLMAPI en $freeExe" } else { Bad "$($T.never) $($T.freellm) (ZIP de GitHub)" }

# ---------------------------------------------------------------------------
# 4. Puerto y estado del servidor
# ---------------------------------------------------------------------------
$DataDir = Join-Path $AppData 'FreeLLMAPI'
$DbFile  = Join-Path $DataDir 'freeapi.db'
$CfgFile = Join-Path $DataDir 'config.json'
$port = 31415
if (Test-Path $CfgFile) {
  try {
    $c = Get-Content $CfgFile -Raw | ConvertFrom-Json
    if ($c.port) { $port = [int]$c.port }
  } catch {}
}
$base = "http://127.0.0.1:$port/v1"
Step "$($T.port): $port"
Ok "API en $base"

function ServerAlive {
  try {
    $r = Invoke-WebRequest "http://127.0.0.1:$port/api/health" -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    return ($r.StatusCode -eq 200)
  } catch { return $false }
}

function Start-NodeServer([string]$dir) {
  $env:FREEAPI_DB_PATH = $DbFile
  $env:PORT = "$port"
  $env:HOST = '127.0.0.1'
  try { $env:ENCRYPTION_KEY = (Get-Content (Join-Path $DataDir '.encryption-key') -Raw).Trim() } catch {}
  Start-Process -FilePath 'node' -ArgumentList 'dist\index.js' -WorkingDirectory $dir -WindowStyle Hidden
  for ($i = 0; $i -lt 45 -and -not (ServerAlive); $i++) { Start-Sleep -Seconds 1 }
}

if (-not (ServerAlive)) {
  Say "  $($T.waiting)"
  $serverDir = @(
    (Join-Path $ThisDir 'server'),
    (Join-Path $ThisDir 'app\server')
  ) | Where-Object { Test-Path (Join-Path $_ 'dist\index.js') } | Select-Object -First 1

  if (-not $serverDir -and $git -and $pnpm) {
    # No hay servidor compilado: traer el repo y compilar (una vez)
    $repoDir = Join-Path $env:LOCALAPPDATA 'FreeLLMAPI\repo'
    if (-not (Test-Path (Join-Path $repoDir 'server'))) {
      Write-Host "  [$($T.inst)] descargando FreeLLMAPI (repo)..." -ForegroundColor Gray
      try {
        if (Test-Path $repoDir) { Remove-Item $repoDir -Recurse -Force -ErrorAction SilentlyContinue }
        & git clone --depth 1 https://github.com/tashfeenahmed/freellmapi.git $repoDir 2>$null | Out-Null
      } catch {}
    }
    if (Test-Path (Join-Path $repoDir 'server\package.json')) {
      Push-Location $repoDir
      try {
        if (-not (Test-Path (Join-Path $repoDir 'pnpm-workspace.yaml'))) {
          Set-Content (Join-Path $repoDir 'pnpm-workspace.yaml') "packages:`n  - shared`n  - server`n  - client`n  - cli`n"
        }
        $pkg = Get-Content (Join-Path $repoDir 'server\package.json') -Raw
        if ($pkg -match '"@freellmapi/shared": "\*"') {
          $pkg = $pkg -replace '"@freellmapi/shared": "\*"', '"@freellmapi/shared": "workspace:*"'
          Set-Content (Join-Path $repoDir 'server\package.json') $pkg -Encoding UTF8
        }
        & pnpm install --no-frozen-lockfile 2>&1 | Out-Null
        $ts = Join-Path $repoDir 'server\tsconfig.json'
        if (Test-Path $ts) {
          $tj = Get-Content $ts -Raw
          $tj = $tj -replace '"declaration": true', '"declaration": false'
          $tj = $tj -replace '"declarationMap": true', '"declarationMap": false'
          Set-Content $ts $tj -Encoding UTF8
        }
        & pnpm run build -w server 2>&1 | Out-Null
      } finally { Pop-Location }
      if (Test-Path (Join-Path $repoDir 'server\dist\index.js')) { $serverDir = Join-Path $repoDir 'server' }
    }
  }

  if ($serverDir) { Start-NodeServer $serverDir }
  elseif ($freeExe) {
    try { Start-Process -FilePath $freeExe -WindowStyle Hidden } catch {}
    for ($i = 0; $i -lt 45 -and -not (ServerAlive); $i++) { Start-Sleep -Seconds 1 }
  }
}
if (ServerAlive) { Ok ($T.live + " " + $base) } else { Say ("  " + $T.dead + " " + $base + " (reintentando en la prueba final)") 'Yellow' }

# ---------------------------------------------------------------------------
# 5. Clave unificada (de la base real)
# ---------------------------------------------------------------------------
Step $T.key
$clave = ''
if (Test-Path $DbFile) {
  try {
    $tmp = Join-Path $env:TEMP 'flapi-key.mjs'
    @'
import { DatabaseSync } from 'node:sqlite';
const db = new DatabaseSync(process.argv[2], { readOnly: true });
const r = db.prepare("SELECT value FROM settings WHERE key='unified_api_key'").get();
process.stdout.write(r ? r.value : '');
'@ | Set-Content $tmp -Encoding UTF8
    $clave = (& node $tmp $DbFile 2>$null) -join ''
    Remove-Item $tmp -ErrorAction SilentlyContinue
  } catch {}
}
if (-not $clave) { $clave = $env:FREELLMAPI_UNIFIED_KEY }
if ($clave) {
  $pref = $clave.Substring(0, [Math]::Min(10, $clave.Length))
  Ok ($T.foundkey + " (" + $pref + "...)")
} else {
  Bad $T.nokey
}

# ---------------------------------------------------------------------------
# 6. OpenCode: provider freellmapi
# ---------------------------------------------------------------------------
if ($clave) {
  Step $T.ocwrite
  try {
    $ocJson = @(
      (Join-Path $HomeDir '.config\opencode\opencode.json'),
      (Join-Path $HomeDir '.opencode\opencode.json')
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $ocJson) {
      $ocJson = Join-Path $HomeDir '.config\opencode\opencode.json'
      $d = Split-Path -Parent $ocJson
      if (-not (Test-Path $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    }
    $cfg = $null
    if (Test-Path $ocJson) { $cfg = Get-Content $ocJson -Raw | ConvertFrom-Json }
    if (-not $cfg) { $cfg = New-Object psobject }
    if (-not $cfg.PSObject.Properties['providers']) {
      $cfg | Add-Member -NotePropertyName providers -NotePropertyValue (New-Object psobject) -Force
    }
    $ids = @('auto','fusion','free-router','claude-sonnet-4-5','claude-opus-4-5','gpt-oss-120b','qwen3.8-27b','deepseek-v4.1-flash-1017','llama-3.3-70b')
    $names = @{
      'auto'='FreeLLMAPI - Auto (rota solo)'; 'fusion'='FreeLLMAPI - Fusion (panel)'
      'free-router'='FreeLLMAPI - Free Router'; 'claude-sonnet-4-5'='FreeLLMAPI - Sonnet slot'
      'claude-opus-4-5'='FreeLLMAPI - Opus slot'; 'gpt-oss-120b'='FreeLLMAPI - GPT-OSS 120B'
      'qwen3.8-27b'='FreeLLMAPI - Qwen3.8 27B'; 'deepseek-v4.1-flash-1017'='FreeLLMAPI - DeepSeek V4.1 Flash'
      'llama-3.3-70b'='FreeLLMAPI - Llama 3.3 70B'
    }
    $models = New-Object psobject
    foreach ($id in $ids) {
      $caps = New-Object psobject
      $caps | Add-Member -NotePropertyName tools -NotePropertyValue $true
      $caps | Add-Member -NotePropertyName input -NotePropertyValue @('text')
      $caps | Add-Member -NotePropertyName output -NotePropertyValue @('text')
      $rz = New-Object psobject
      $rz | Add-Member -NotePropertyName supported -NotePropertyValue $false
      $rz | Add-Member -NotePropertyName effort -NotePropertyValue @('low','medium','high')
      $rz | Add-Member -NotePropertyName toggle -NotePropertyValue $false
      $caps | Add-Member -NotePropertyName reasoning -NotePropertyValue $rz
      $lim = New-Object psobject
      $lim | Add-Member -NotePropertyName context -NotePropertyValue 1048576
      $lim | Add-Member -NotePropertyName input -NotePropertyValue 1048576
      $lim | Add-Member -NotePropertyName output -NotePropertyValue 32768
      $m = New-Object psobject
      $m | Add-Member -NotePropertyName modelID -NotePropertyValue $id
      $m | Add-Member -NotePropertyName name -NotePropertyValue $names[$id]
      $m | Add-Member -NotePropertyName type -NotePropertyValue 'chat'
      $m | Add-Member -NotePropertyName capabilities -NotePropertyValue $caps
      $m | Add-Member -NotePropertyName limit -NotePropertyValue $lim
      $models | Add-Member -NotePropertyName $id -NotePropertyValue $m
    }
    $st = New-Object psobject
    $st | Add-Member -NotePropertyName baseURL -NotePropertyValue $base
    $st | Add-Member -NotePropertyName apiKey -NotePropertyValue $clave
    $prov = New-Object psobject
    $prov | Add-Member -NotePropertyName package -NotePropertyValue '@opencode/ai/providers/openai-compatible'
    $prov | Add-Member -NotePropertyName name -NotePropertyValue 'FreeLLMAPI (gratis)'
    $prov | Add-Member -NotePropertyName settings -NotePropertyValue $st
    $prov | Add-Member -NotePropertyName models -NotePropertyValue $models
    $cfg.providers | Add-Member -NotePropertyName freellmapi -NotePropertyValue $prov -Force
    if (Test-Path $ocJson) { Copy-Item $ocJson "$ocJson.bak-freellmapi-$(Get-Date -Format yyyyMMdd-HHmmss)" }
    $cfg | ConvertTo-Json -Depth 14 | Set-Content -Path $ocJson -Encoding UTF8
    Ok ("Provider " + $T.wrote + " " + $ocJson)
  } catch { Bad "OpenCode: $($_.Exception.Message)" }

  # -------------------------------------------------------------------------
  # 7. DeepSeek Harness: ruta freellmapi + credencial
  # -------------------------------------------------------------------------
  Step $T.dshwrite
  try {
    $patch = @(
      (Join-Path $HomeDir '.dsh\profiles\desktop\cordis.patch.yml'),
      (Join-Path $HomeDir '.dsh\profiles\default\cordis.patch.yml')
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($patch) {
$patchText = Get-Content $patch -Raw
      if ($patchText -match '(?m)^\s+freellmapi:') {
        Ok ("Ruta freellmapi (" + $T.already + ") en " + $patch)
      } else {
        $block = @"
      freellmapi:
        displayName: FreeLLMAPI (gratis)
        apiKeyEnv: FREELLMAPI_API_KEY
        api: openai-completions
        baseURL: $base
        defaultContextWindow: 1048576
        defaultMaxTokens: 32768
        models:
          - id: auto
            name: FreeLLMAPI Auto (rota solo)
            contextWindow: 1048576
          - id: fusion
            name: FreeLLMAPI Fusion
            contextWindow: 1048576
          - id: free-router
            name: FreeLLMAPI Free Router
            contextWindow: 1048576
          - id: claude-sonnet-4-5
            name: FreeLLMAPI Sonnet slot
            contextWindow: 1048576
          - id: claude-opus-4-5
            name: FreeLLMAPI Opus slot
            contextWindow: 1048576
          - id: gpt-oss-120b
            name: FreeLLMAPI GPT-OSS 120B
            contextWindow: 1048576
          - id: qwen3.8-27b
            name: FreeLLMAPI Qwen3.8 27B
            contextWindow: 1048576
          - id: deepseek-v4.1-flash-1017
            name: FreeLLMAPI DeepSeek V4.1 Flash
            contextWindow: 1048576
          - id: llama-3.3-70b
            name: FreeLLMAPI Llama 3.3 70B
            contextWindow: 1048576
"@
        $mark = '- id: agent-default-model'
        $i = $patchText.IndexOf($mark)
        if ($i -lt 0) { Bad "No se encontro el ancla en cordis.patch.yml" }
        else {
          Copy-Item $patch "$patch.bak-freellmapi-$(Get-Date -Format yyyyMMdd-HHmmss)"
          Set-Content $patch -Value ($patchText.Substring(0, $i) + $block + "`n" + $patchText.Substring($i)) -NoNewline -Encoding UTF8
          Ok ("Ruta freellmapi " + $T.wrote + " " + $patch)
        }
      }
    } else { Bad "No hay cordis.patch.yml (abre DeepSeek Harness una vez y repite)" }

    $creds = Join-Path $HomeDir '.dsh\.credentials.yaml'
    if (Test-Path $creds) {
      $ct = Get-Content $creds -Raw
      if ($ct -match 'FREELLMAPI_API_KEY:') { Ok ("Credencial (" + $T.already + ")") }
      else {
        Copy-Item $creds "$creds.bak-freellmapi-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Set-Content $creds -Value ($ct.TrimEnd() + "`n  FREELLMAPI_API_KEY: $clave`n") -NoNewline -Encoding UTF8
        Ok "Credencial FREELLMAPI_API_KEY guardada"
      }
    } else { Bad "No existe .credentials.yaml de DSH (abre DeepSeek Harness una vez)" }
  } catch { Bad "DSH: $($_.Exception.Message)" }
}

# ---------------------------------------------------------------------------
# 8. Prueba viva
# ---------------------------------------------------------------------------
Step $T.api
$viva = $false
if ($clave) {
  try {
    $body = '{"model":"auto","messages":[{"role":"user","content":"Responde solo: listo"}]}'
    $r = Invoke-WebRequest -Uri "$base/chat/completions" -Method Post -Body $body -ContentType 'application/json' -Headers @{ Authorization = "Bearer $clave" } -TimeoutSec 90 -UseBasicParsing
    if ($r.StatusCode -eq 200) {
      $j = $r.Content | ConvertFrom-Json
      Ok "API responde: $($j.model) -> '$($j.choices[0].message.content)'"
      $viva = $true
    }
  } catch { Bad "La API no contesto: $($_.Exception.Message)" }
}

# ---------------------------------------------------------------------------
# 9. Resumen
# ---------------------------------------------------------------------------
Write-Host "`n======================= $($T.summary) =======================" -ForegroundColor Cyan
if ($viva) { Say "  $($T.live) $base" 'Green' } else { Say "  $($T.dead) $base" 'Yellow' }
Say "  $($T.pick)"
Say "  $($T.pick2)"
Say "  $($T.panel) http://127.0.0.1:$port"
Write-Host "======================================================`n" -ForegroundColor Cyan
if (-not $SinEspera) { try { Read-Host $T.press | Out-Null } catch {} }
exit 0
