<#
.SYNOPSIS
  PowerShell test runner for bml using btick2's qtx.q (isolated btick2Home).

.EXAMPLE
  .\scripts\test.ps1
  .\scripts\test.ps1 -BuildType Debug
  .\scripts\test.ps1 -File 002_dist
  .\scripts\test.ps1 -Isolate
  .\scripts\test.ps1 -Mode doc
#>
param(
  [ValidateSet('test', 'coverage', 'doc', 'tutorial')]
  [string]$Mode = 'test',
  [ValidateSet('Release', 'Debug')]
  [string]$BuildType = 'Release',
  [string]$File = 'all',
  [switch]$Isolate,
  [int]$Timeout = 60,
  [string]$QExe = '',
  [string]$Btick2 = ''
)

$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

if (-not $Btick2) {
  if ($env:btick2 -and (Test-Path (Join-Path $env:btick2 'qtx.q'))) {
    $Btick2 = $env:btick2
  } else {
    $sibling = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot '..\..\btick2\src'))
    if (Test-Path (Join-Path $sibling 'qtx.q')) {
      $Btick2 = $sibling
    } else {
      throw "Could not locate btick2/src. Set `$env:btick2 or pass -Btick2."
    }
  }
}

if (-not $QExe) {
  if ($env:QHOME -and (Test-Path (Join-Path $env:QHOME 'w64\q.exe'))) {
    $QExe = Join-Path $env:QHOME 'w64\q.exe'
  } elseif (Get-Command q -ErrorAction SilentlyContinue) {
    $QExe = (Get-Command q).Source
  } else {
    throw "Could not locate q executable. Set QHOME or pass -QExe."
  }
}

$DllPath = Join-Path $RepoRoot "qlib\bml\cpp\bin\w64\$BuildType\bml.dll"
if (-not (Test-Path $DllPath)) {
  throw "bml.dll not found at $DllPath. Run .\scripts\build.ps1 -Config $BuildType first."
}

$TmpHome = Join-Path ([System.IO.Path]::GetTempPath()) ("bml_test_home_" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $TmpHome -Force | Out-Null

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$NormRepo = $RepoRoot -replace '\\', '/'
$CfgPath  = Join-Path $TmpHome 'default.json'
$CfgJson  = @{
  dependsOn = @{
    repository = @{
      bml = @{ path = $NormRepo }
    }
    config = @{}
  }
  bml = @{
    buildType = $BuildType
  }
} | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($CfgPath, $CfgJson, $Utf8NoBom)

$OldBtick2 = $env:btick2
$OldHome   = $env:btick2Home
$OldType   = $env:BML_LIB_TYPE
$env:btick2       = $Btick2
$env:btick2Home   = $TmpHome
$env:BML_LIB_TYPE = $BuildType

$BeforeQ = @(Get-Process -Name q -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id)

$ExitCode = 0
try {
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  Push-Location $Btick2
  try {
    if ($Mode -eq 'test' -or $Mode -eq 'coverage') {
      $qArgs = @('qtx.q', '-repo', 'bml', '-lib', 'bml', '-file', $File, '-timeout', "$Timeout")
      if ($Isolate) { $qArgs += @('-isolate', '1') }
      $qArgs += @($Mode, 'all')
      Write-Host "=== bml qtx $Mode (BuildType=$BuildType, File=$File, Isolate=$Isolate) ===" -ForegroundColor Cyan
      & $QExe @qArgs | Out-Host
      $ExitCode = [int]$LASTEXITCODE
    } elseif ($Mode -eq 'doc') {
      Write-Host "=== bml doc & import summary check ===" -ForegroundColor Cyan
      $docScript = Join-Path $TmpHome 'check_doc.q'
      $docBody = @'
.self.mode:`proc;
\l qlib.q
.bml.lib.type:`__BUILD_TYPE__;
.import.require`bml;
ls:.import.summary`bml;
ds:.doc.summary`bml;
-1 "Libraries documented: ",string count ls;
-1 "Functions documented: ",string count ds;
-1 "Total exported functions: ",string count .bml.summary[];
if[0=count ls; -2 "ERROR: .import.summary returned 0 libraries"; exit 1];
if[0=count ds; -2 "ERROR: .doc.summary returned 0 functions"; exit 1];
if[not `healthy~.import.status[]; -2 "ERROR: .import.status is not healthy"; exit 1];
exit 0;
'@.Replace('__BUILD_TYPE__', $BuildType)
      [System.IO.File]::WriteAllText($docScript, $docBody, $Utf8NoBom)
      & $QExe $docScript -q | Out-Host
      $ExitCode = [int]$LASTEXITCODE
    } elseif ($Mode -eq 'tutorial') {
      $tuts = Get-ChildItem (Join-Path $RepoRoot 'qlib\bml\tutorial') -Filter '*.q' | Sort-Object Name
      foreach ($t in $tuts) {
        Write-Host "=== bml tutorial/$($t.Name) ===" -ForegroundColor Cyan
        $tutScript = Join-Path $TmpHome ("run_" + $t.Name)
        $tutPath = $t.FullName -replace '\\', '/'
        $tutBody = @'
.self.mode:`proc;
.bml.lib.type:`__BUILD_TYPE__;
\l __TUT_PATH__
exit 0;
'@.Replace('__BUILD_TYPE__', $BuildType).Replace('__TUT_PATH__', $tutPath)
        [System.IO.File]::WriteAllText($tutScript, $tutBody, $Utf8NoBom)
        & $QExe $tutScript -q | Out-Host
        if ($LASTEXITCODE -ne 0) { $ExitCode = [int]$LASTEXITCODE; break }
      }
    }
  } finally {
    Pop-Location
  }

  $sw.Stop()
  Write-Host ("Finished in {0:N2}s (exit={1})" -f $sw.Elapsed.TotalSeconds, $ExitCode) -ForegroundColor $(if ($ExitCode -eq 0) { 'Green' } else { 'Red' })
} catch {
  Write-Host "ERROR: $_" -ForegroundColor Red
  if ($ExitCode -eq 0) { $ExitCode = 1 }
} finally {
  $env:btick2       = $OldBtick2
  $env:btick2Home   = $OldHome
  $env:BML_LIB_TYPE = $OldType
  Remove-Item -Recurse -Force $TmpHome -ErrorAction SilentlyContinue

  $AfterQ = @(Get-Process -Name q -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id)
  $Leaked = @($AfterQ | Where-Object { $BeforeQ -notcontains $_ })
  if ($Leaked.Count -gt 0) {
    Write-Host ("WARNING: {0} new q.exe process(es) still running (PIDs: {1})" -f $Leaked.Count, ($Leaked -join ', ')) -ForegroundColor Yellow
  }
}

exit $ExitCode
