<#
.SYNOPSIS
    Generates and live-verifies bml_demo.xlsx (Boost.Math & Boost.Random interactive showcase).
.EXAMPLE
    .\New-BmlWorkbook.ps1 -Verify
#>
[CmdletBinding()]
param(
    [ValidateSet("Release", "Debug")]
    [string] $Configuration = "Release",
    [string] $OutputPath = "",
    [string] $XllPath = "",
    [string] $QHost = "localhost",
    [int]    $QPort = 9101,
    [switch] $SkipEval,
    [switch] $Verify,
    [switch] $KeepQRunning
)

$ErrorActionPreference = "Stop"
$demoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $demoRoot "bml_demo.xlsx"
} elseif (-not [System.IO.Path]::IsPathRooted($OutputPath)) {
    $OutputPath = [System.IO.Path]::GetFullPath((Join-Path (Get-Location) $OutputPath))
}
if ([string]::IsNullOrWhiteSpace($XllPath)) {
    $XllPath = "C:\edev\private_projects\mxl\mxl\bin\$Configuration\net9.0-windows8.0\mxl-AddIn64.xll"
}

. (Join-Path $demoRoot "lib\DemoHelpers.ps1")
. (Join-Path $demoRoot "lib\DemoRunner.ps1")

Invoke-DemoWorkbookBuild `
    -LibName "bml" `
    -Theme "navy" `
    -DemoRoot $demoRoot `
    -SheetsDir (Join-Path $demoRoot "sheets") `
    -ServerScript (Join-Path $demoRoot "bml_server.q") `
    -OutputPath $OutputPath `
    -XllPath $XllPath `
    -QHost $QHost `
    -QPort $QPort `
    -SkipEval:$SkipEval `
    -Verify:$Verify `
    -KeepQRunning:$KeepQRunning
