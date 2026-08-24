[CmdletBinding()]
param(
  [switch]$NoBrowser,
  [ValidateRange(5, 120)]
  [int]$StartupTimeoutSeconds = 45
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$utf8Encoding = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $utf8Encoding
$OutputEncoding = $utf8Encoding

$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$frontendUrl = 'http://127.0.0.1:5173'
$apiUrl = 'http://127.0.0.1:3001'
$apiHealthUrl = "$apiUrl/api/health"
$runtimeDirectory = Join-Path $projectRoot '.crm-runtime'
$nullInputPath = Join-Path $runtimeDirectory 'empty.stdin'
$taskkillPath = Join-Path $env:SystemRoot 'System32\taskkill.exe'
$startedProcesses = [System.Collections.Generic.List[System.Diagnostics.Process]]::new()
$ownedListenerIds = [System.Collections.Generic.HashSet[int]]::new()
$apiStartedByLauncher = $false
$frontendStartedByLauncher = $false
$startupStopwatch = [System.Diagnostics.Stopwatch]::StartNew()

function Write-Line([string]$Message = '') {
  [Console]::WriteLine($Message)
}

function Write-Step([string]$Message) {
  Write-Line "[CRM] $Message"
}

function Test-PortListening([int]$Port) {
  $client = [System.Net.Sockets.TcpClient]::new()
  $connectResult = $null
  try {
    $connectResult = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
    if (-not $connectResult.AsyncWaitHandle.WaitOne(100)) { return $false }
    $client.EndConnect($connectResult)
    return $true
  }
  catch {
    return $false
  }
  finally {
    if ($null -ne $connectResult) { $connectResult.AsyncWaitHandle.Close() }
    $client.Close()
  }
}

function Test-HttpMarker([string]$Uri, [string]$Marker) {
  $response = $null
  $reader = $null
  try {
    $request = [System.Net.WebRequest]::Create($Uri)
    $request.Method = 'GET'
    $request.Timeout = 500
    $request.ReadWriteTimeout = 500
    $request.Proxy = $null
    $response = $request.GetResponse()
    if ([int]$response.StatusCode -ne 200) { return $false }
    $reader = [System.IO.StreamReader]::new($response.GetResponseStream(), $utf8Encoding, $true)
    return $reader.ReadToEnd().Contains($Marker)
  }
  catch {
    return $false
  }
  finally {
    if ($null -ne $reader) { $reader.Close() }
    if ($null -ne $response) { $response.Close() }
  }
}

function Test-ApiReady {
  if (-not (Test-PortListening 3001)) { return $false }
  return Test-HttpMarker $apiHealthUrl '"status":"ok"'
}

function Test-FrontendReady {
  if (-not (Test-PortListening 5173)) { return $false }
  return Test-HttpMarker $frontendUrl '<div id="root"></div>'
}

function Get-ListenerProcessId([int]$Port) {
  $pattern = '^\s*TCP\s+127\.0\.0\.1:' + $Port + '\s+\S+\s+LISTENING\s+(\d+)\s*$'
  foreach ($line in (& netstat.exe -ano -p TCP)) {
    if ($line -match $pattern) { return [int]$Matches[1] }
  }
  return $null
}

function Start-CrmProcess([string]$Name, [string[]]$NpmArguments, [string]$LogPrefix) {
  $standardOutput = Join-Path $runtimeDirectory "$LogPrefix.out.log"
  $standardError = Join-Path $runtimeDirectory "$LogPrefix.err.log"
  $process = Start-Process -FilePath $npmCommand.Source `
    -ArgumentList $NpmArguments `
    -WorkingDirectory $projectRoot `
    -WindowStyle Hidden `
    -RedirectStandardInput $nullInputPath `
    -RedirectStandardOutput $standardOutput `
    -RedirectStandardError $standardError `
    -PassThru
  $startedProcesses.Add($process)
  Write-Step "$Name 进程已创建。"
  return $process
}

function Show-ServiceLogs([string]$LogPrefix) {
  foreach ($suffix in 'out', 'err') {
    $logPath = Join-Path $runtimeDirectory "$LogPrefix.$suffix.log"
    if (Test-Path -LiteralPath $logPath) {
      Get-Content -LiteralPath $logPath -Tail 30 -ErrorAction SilentlyContinue
    }
  }
}

function Stop-ProcessTree([int]$ProcessId) {
  $previousErrorActionPreference = $ErrorActionPreference
  try {
    $ErrorActionPreference = 'SilentlyContinue'
    & $taskkillPath /PID $ProcessId /T /F 2>$null | Out-Null
  }
  finally {
    $ErrorActionPreference = $previousErrorActionPreference
  }
}

function Stop-StartedProcesses {
  if ($startedProcesses.Count -eq 0) { return }

  Write-Step '正在停止本次启动的服务...'

  for ($attempt = 1; $attempt -le 3; $attempt++) {
    $targetIds = [System.Collections.Generic.HashSet[int]]::new()
    foreach ($process in $startedProcesses) { $null = $targetIds.Add($process.Id) }
    foreach ($listenerId in $ownedListenerIds) { $null = $targetIds.Add($listenerId) }

    if ($apiStartedByLauncher -and (Test-ApiReady)) {
      $listenerId = Get-ListenerProcessId 3001
      if ($null -ne $listenerId) { $null = $targetIds.Add($listenerId) }
    }
    if ($frontendStartedByLauncher -and (Test-FrontendReady)) {
      $listenerId = Get-ListenerProcessId 5173
      if ($null -ne $listenerId) { $null = $targetIds.Add($listenerId) }
    }

    foreach ($targetId in $targetIds) {
      Stop-ProcessTree $targetId
    }
    Start-Sleep -Milliseconds 250
    if ((-not $apiStartedByLauncher -or -not (Test-PortListening 3001)) -and
        (-not $frontendStartedByLauncher -or -not (Test-PortListening 5173))) { break }
  }

  $stopDeadline = (Get-Date).AddSeconds(5)
  while ((($apiStartedByLauncher -and (Test-PortListening 3001)) -or
      ($frontendStartedByLauncher -and (Test-PortListening 5173))) -and
      (Get-Date) -lt $stopDeadline) {
    Start-Sleep -Milliseconds 100
  }

  $remainingPorts = [System.Collections.Generic.List[int]]::new()
  if ($apiStartedByLauncher -and (Test-PortListening 3001)) { $remainingPorts.Add(3001) }
  if ($frontendStartedByLauncher -and (Test-PortListening 5173)) { $remainingPorts.Add(5173) }
  if ($remainingPorts.Count -eq 0) {
    Write-Step '项目已停止。'
  }
  else {
    Write-Line "[CRM] 警告：端口 $($remainingPorts -join ', ') 仍被占用，请查看运行日志。"
  }
}

Set-Location -LiteralPath $projectRoot

$npmCommand = Get-Command npm.cmd -ErrorAction SilentlyContinue
if ($null -eq $npmCommand) {
  throw '未找到 npm，请先安装 Node.js 并重新打开此启动器。'
}
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot '.env.local'))) {
  throw '缺少 .env.local，请先根据 .env.example 完成本地配置。'
}
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'node_modules'))) {
  throw '依赖尚未安装，请先在项目目录运行 npm install。'
}
New-Item -ItemType Directory -Path $runtimeDirectory -Force | Out-Null
[System.IO.File]::WriteAllText($nullInputPath, [string]::Empty, $utf8Encoding)

$apiPortListening = Test-PortListening 3001
$frontendPortListening = Test-PortListening 5173
$apiReady = $apiPortListening -and (Test-HttpMarker $apiHealthUrl '"status":"ok"')
$frontendReady = $frontendPortListening -and (Test-HttpMarker $frontendUrl '<div id="root"></div>')

if ($apiPortListening -and -not $apiReady) {
  throw '端口 3001 已被其他程序占用，且该程序不是可用的 CRM API。'
}
if ($frontendPortListening -and -not $frontendReady) {
  throw '端口 5173 已被其他程序占用，且该程序不是可用的 CRM 前端。'
}

try {
  if (-not $apiReady) {
    Write-Step '正在启动后端 API...'
    $null = Start-CrmProcess 'CRM API' @('run', 'dev:api') 'api'
    $apiStartedByLauncher = $true
  }
  else {
    Write-Step '后端 API 已在运行。'
  }

  if (-not $frontendReady) {
    Write-Step '正在启动前端...'
    $null = Start-CrmProcess 'CRM Frontend' @('run', 'dev', '--', '--host', '127.0.0.1') 'frontend'
    $frontendStartedByLauncher = $true
  }
  else {
    Write-Step '前端已在运行。'
  }

  $deadline = (Get-Date).AddSeconds($StartupTimeoutSeconds)
  while ((-not $apiReady -or -not $frontendReady) -and (Get-Date) -lt $deadline) {
    foreach ($process in $startedProcesses) {
      if ($process.HasExited) {
        Show-ServiceLogs 'api'
        Show-ServiceLogs 'frontend'
        throw "CRM 服务启动进程已退出，退出码：$($process.ExitCode)。"
      }
    }
    if (-not $apiReady) { $apiReady = Test-ApiReady }
    if (-not $frontendReady) { $frontendReady = Test-FrontendReady }
    if (-not $apiReady -or -not $frontendReady) { Start-Sleep -Milliseconds 100 }
  }

  if (-not $apiReady) { throw "后端 API 未能在 $StartupTimeoutSeconds 秒内就绪。" }
  if (-not $frontendReady) { throw "前端未能在 $StartupTimeoutSeconds 秒内就绪。" }

  if ($apiStartedByLauncher) {
    $listenerId = Get-ListenerProcessId 3001
    if ($null -ne $listenerId) { $null = $ownedListenerIds.Add($listenerId) }
  }
  if ($frontendStartedByLauncher) {
    $listenerId = Get-ListenerProcessId 5173
    if ($null -ne $listenerId) { $null = $ownedListenerIds.Add($listenerId) }
  }

  $startupStopwatch.Stop()
  Write-Line
  Write-Line '销途 CRM 已启动'
  Write-Line "启动耗时：$([Math]::Round($startupStopwatch.Elapsed.TotalSeconds, 2)) 秒"
  Write-Line "前端：$frontendUrl"
  Write-Line "API： $apiUrl"

  if (-not $NoBrowser) {
    Start-Process -FilePath $frontendUrl
  }

  if ($startedProcesses.Count -eq 0) {
    Write-Step '服务由其他进程维护，本启动器无需保持打开。'
    return
  }

  Write-Line
  Write-Line '请保持此窗口打开；按 Enter 可停止本次启动的服务。'
  $null = Read-Host
}
finally {
  Stop-StartedProcesses
}
