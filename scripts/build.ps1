<#
.SYNOPSIS
  Build and install bml.dll (Windows x64 MSVC + Ninja) and verify bml.def exports.

.EXAMPLE
  .\scripts\build.ps1
  .\scripts\build.ps1 -Config Debug
  .\scripts\build.ps1 -Config Release -Clean
  .\scripts\build.ps1 -BuildKpi
#>
param(
  [ValidateSet('Release', 'Debug')]
  [string]$Config = 'Release',
  [switch]$Clean,
  [switch]$BuildKpi,
  [string]$BoostRoot = '',
  [string]$KpiDir = '',
  [string]$ChkDir = ''
)

$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$CppDir   = Join-Path $RepoRoot 'qlib\bml\cpp'

function Find-VsDevTool {
  $candidates = @(
    'C:\Program Files\Microsoft Visual Studio\2022\Community',
    'C:\Program Files\Microsoft Visual Studio\2022\Professional',
    'C:\Program Files\Microsoft Visual Studio\2022\Enterprise',
    'C:\Program Files\Microsoft Visual Studio\2022\BuildTools',
    'C:\Program Files\Microsoft Visual Studio\18\Community'
  )
  foreach ($root in $candidates) {
    $vcvars = Join-Path $root 'VC\Auxiliary\Build\vcvars64.bat'
    if (Test-Path $vcvars) {
      $cmake = Join-Path $root 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
      $ninja = Join-Path $root 'Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe'
      if (-not (Test-Path $cmake)) { $cmake = (Get-Command cmake -ErrorAction Stop).Source }
      if (-not (Test-Path $ninja)) { $ninja = (Get-Command ninja -ErrorAction Stop).Source }
      return @{ VcVars = $vcvars; CMake = $cmake; Ninja = $ninja }
    }
  }
  throw "Could not locate Visual Studio x64 vcvars64.bat."
}

function Test-DefAlignment {
  $defPath = Join-Path $CppDir 'bml.def'
  $cppFiles = Get-ChildItem -Path $CppDir -Recurse -Filter '*.cpp' | Where-Object { $_.FullName -notmatch '\\out\\' }
  $cppText = ($cppFiles | ForEach-Object { Get-Content $_.FullName -Raw }) -join "`n"

  $errors = @()
  foreach ($line in Get-Content $defPath) {
    $t = $line.Trim()
    if (-not $t -or $t -eq 'EXPORTS' -or $t.StartsWith(';')) { continue }
    if ($t -match '^([A-Za-z0-9_]+)\s*;\s*(\d+)$') {
      $sym = $matches[1]
      $arity = [int]$matches[2]
      if ($sym -match '^bml_seed_(.+)$' -and ($matches[1] -notin @('del','list','clear'))) {
        $macroPat = "BML_DEFINE_SEED\($([regex]::Escape($matches[1]))\)"
        if ($cppText -notmatch $macroPat) {
          $errors += "Missing seed definition for $sym"
        } elseif ($arity -ne 1) {
          $errors += "Expected arity 1 for $sym, got $arity in bml.def"
        }
        continue
      }
      $fnPat = "kx::K\s+$([regex]::Escape($sym))\s*\(([^)]*)\)"
      if ($cppText -match $fnPat) {
        $params = $matches[1].Trim()
        $paramCount = if (-not $params) { 0 } else { ($params -split ',').Count }
        if ($paramCount -ne $arity) {
          $errors += "Arity mismatch for ${sym}: bml.def=$arity, C++=$paramCount"
        }
      } else {
        $errors += "Missing C++ definition for $sym"
      }
    }
  }
  if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host "DEF CHECK ERROR: $_" -ForegroundColor Red }
    throw "bml.def verification failed with $($errors.Count) error(s)."
  }
  Write-Host "bml.def verification passed." -ForegroundColor Green
}

$vs = Find-VsDevTool

if (-not $KpiDir) {
  $siblingKpi = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot '..\..\kpi\src\qlib\kpi\cpp'))
  if (Test-Path (Join-Path $siblingKpi 'kdb\kdb.hpp')) { $KpiDir = $siblingKpi }
}

if (-not $ChkDir) {
  $cachedChk = Join-Path $CppDir 'out\build\x64-Release\_deps\chk-src'
  if (Test-Path (Join-Path $cachedChk 'w64\q.lib')) { $ChkDir = $cachedChk }
}

Test-DefAlignment

if ($BuildKpi -and $KpiDir) {
  Write-Host "=== Building kpi ($Config) ===" -ForegroundColor Cyan
  $kpiBuild = Join-Path $KpiDir ("out\build\x64-" + $Config.ToLower())
  if ($Clean -and (Test-Path $kpiBuild)) { Remove-Item -Recurse -Force $kpiBuild }
  $kpiArgs = @('-S', $KpiDir, '-B', $kpiBuild, '-G', 'Ninja', "-DCMAKE_MAKE_PROGRAM=$($vs.Ninja)", "-DCMAKE_BUILD_TYPE=$Config")
  if ($BoostRoot) { $kpiArgs += "-DBoost_ROOT=$BoostRoot" }
  if ($ChkDir)    { $kpiArgs += "-DCHK_LOCAL_DIR=$ChkDir" }
  $cmdLine = "`"$($vs.VcVars)`" && `"$($vs.CMake)`" " + (($kpiArgs | ForEach-Object { "`"$_`"" }) -join ' ') + " && `"$($vs.CMake)`" --build `"$kpiBuild`" && `"$($vs.CMake)`" --install `"$kpiBuild`""
  cmd /c $cmdLine
  if ($LASTEXITCODE -ne 0) { throw "kpi build failed (exit $LASTEXITCODE)" }
}

function Clear-StaleCMakeCache {
  param([string]$BuildDir)
  $cache = Join-Path $BuildDir 'CMakeCache.txt'
  if (-not (Test-Path $cache)) { return }
  $match = Select-String -Path $cache -Pattern '^CMAKE_CXX_COMPILER:FILEPATH=(.+)$' | Select-Object -First 1
  if ($match) {
    $compilerPath = $match.Matches[0].Groups[1].Value.Trim()
    if (-not (Test-Path $compilerPath)) {
      Write-Host "Removing stale CMake cache in $BuildDir (missing compiler: $compilerPath)" -ForegroundColor Yellow
      Remove-Item -Force $cache -ErrorAction SilentlyContinue
      $cmFiles = Join-Path $BuildDir 'CMakeFiles'
      if (Test-Path $cmFiles) { Remove-Item -Recurse -Force $cmFiles -ErrorAction SilentlyContinue }
    }
  }
}

Write-Host "=== Building bml ($Config) ===" -ForegroundColor Cyan
$buildDir = Join-Path $CppDir ("out\build\x64-" + $Config.ToLower())
if ($Clean -and (Test-Path $buildDir)) { Remove-Item -Recurse -Force $buildDir }
Clear-StaleCMakeCache -BuildDir $buildDir

$cmakeArgs = @('-S', $CppDir, '-B', $buildDir, '-G', 'Ninja', "-DCMAKE_MAKE_PROGRAM=$($vs.Ninja)", "-DCMAKE_BUILD_TYPE=$Config")
if ($BoostRoot) { $cmakeArgs += "-DBoost_ROOT=$BoostRoot" }
if ($KpiDir)    { $cmakeArgs += "-DBML_KPI_DIR=$KpiDir" }
if ($ChkDir)    { $cmakeArgs += "-DCHK_LOCAL_DIR=$ChkDir" }

$bmlCmd = "`"$($vs.VcVars)`" && `"$($vs.CMake)`" " + (($cmakeArgs | ForEach-Object { "`"$_`"" }) -join ' ') + " && `"$($vs.CMake)`" --build `"$buildDir`" && `"$($vs.CMake)`" --install `"$buildDir`""
cmd /c $bmlCmd
if ($LASTEXITCODE -ne 0) { throw "bml build failed (exit $LASTEXITCODE)" }

$dllPath = Join-Path $CppDir "bin\w64\$Config\bml.dll"
if (-not (Test-Path $dllPath)) { throw "Expected output DLL not found: $dllPath" }
Write-Host "Built and installed: $dllPath" -ForegroundColor Green
