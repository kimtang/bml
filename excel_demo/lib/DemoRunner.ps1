# Reusable Excel COM + mxl + q + Rserve workbook generator & verifier (macro-free .xlsx).
# Dot-sourced by each library's New-<Lib>Workbook.ps1 script.

function Test-DemoTcpPortOpen {
    param([string]$HostName, [int]$Port)
    try {
        $c = New-Object System.Net.Sockets.TcpClient
        $ar = $c.BeginConnect($HostName, $Port, $null, $null)
        $ok = $ar.AsyncWaitHandle.WaitOne(250, $false)
        if ($ok -and $c.Connected) { $c.EndConnect($ar); $c.Close(); return $true }
        $c.Close()
    } catch { }
    return $false
}

function Stop-DemoQOnPort {
    param([int]$Port)
    $pids = @(Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique)
    foreach ($p in $pids) {
        $pr = Get-Process -Id $p -ErrorAction SilentlyContinue
        if ($null -ne $pr -and $pr.ProcessName -eq "q") {
            Stop-Process -Id $p -Force -ErrorAction SilentlyContinue
        }
    }
}

if (-not ("MxlDemoWin32" -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

[ComImport, Guid("00000016-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IMxlDemoOleMessageFilter {
    [PreserveSig] int HandleInComingCall(int dwCallType, IntPtr hTaskCaller, int dwTickCount, IntPtr lpInterfaceInfo);
    [PreserveSig] int RetryRejectedCall(IntPtr hTaskCallee, int dwTickCount, int dwRejectType);
    [PreserveSig] int MessagePending(IntPtr hTaskCallee, int dwTickCount, int dwPendingType);
}

public class MxlDemoWin32 : IMxlDemoOleMessageFilter {
    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);

    [DllImport("ole32.dll")]
    private static extern int CoRegisterMessageFilter(IMxlDemoOleMessageFilter newFilter, out IMxlDemoOleMessageFilter oldFilter);

    public static void RegisterFilter() {
        IMxlDemoOleMessageFilter oldFilter;
        CoRegisterMessageFilter(new MxlDemoWin32(), out oldFilter);
    }

    public static void RevokeFilter() {
        IMxlDemoOleMessageFilter oldFilter;
        CoRegisterMessageFilter(null, out oldFilter);
    }

    int IMxlDemoOleMessageFilter.HandleInComingCall(int dwCallType, IntPtr hTaskCaller, int dwTickCount, IntPtr lpInterfaceInfo) { return 0; }
    int IMxlDemoOleMessageFilter.RetryRejectedCall(IntPtr hTaskCallee, int dwTickCount, int dwRejectType) {
        if (dwRejectType == 2 && dwTickCount < 15000) return 100;
        return -1;
    }
    int IMxlDemoOleMessageFilter.MessagePending(IntPtr hTaskCallee, int dwTickCount, int dwPendingType) { return 2; }
}
"@
}

function Invoke-DemoComRetry {
    param([Parameter(Mandatory)] [scriptblock] $Action)
    $attempt = 0
    while ($true) {
        try {
            return (& $Action)
        } catch [System.Runtime.InteropServices.COMException] {
            if ($_.Exception.ErrorCode -eq -2147418111 -and $attempt -lt 80) {
                $attempt++
                Start-Sleep -Milliseconds 100
            } else {
                throw
            }
        }
    }
}

function Invoke-DemoWorkbookBuild {
    param(
        [Parameter(Mandatory)] [string] $LibName,
        [Parameter(Mandatory)] [string] $Theme,
        [Parameter(Mandatory)] [string] $DemoRoot,
        [Parameter(Mandatory)] [string] $SheetsDir,
        [Parameter(Mandatory)] [string] $ServerScript,
        [Parameter(Mandatory)] [string] $OutputPath,
        [Parameter(Mandatory)] [string] $XllPath,
        [Parameter(Mandatory)] [string] $QHost,
        [Parameter(Mandatory)] [int]    $QPort,
        [string] $QUid = "",
        [string] $RUid = "",
        [switch] $SkipEval,
        [switch] $Verify,
        [switch] $KeepQRunning,
        [int]    $WaitTimeoutSec = 60
    )

    if ($Verify -and $SkipEval) { throw "-Verify cannot be combined with -SkipEval." }
    if ([string]::IsNullOrWhiteSpace($QUid)) { $QUid = $LibName }
    if ([string]::IsNullOrWhiteSpace($RUid)) { $RUid = "r_$LibName" }

    Set-DemoTheme -Name $Theme

    $sheetFiles = Get-ChildItem -Path $SheetsDir -Filter "*.ps1" | Sort-Object Name
    if ($sheetFiles.Count -eq 0) { throw "No sheet scripts found in $SheetsDir." }

    $outDir = Split-Path -Parent $OutputPath
    if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    Remove-Item -Path $OutputPath -Force -ErrorAction SilentlyContinue

    $spawnedQProc = $null
    if (-not $SkipEval -and -not (Test-DemoTcpPortOpen -HostName $QHost -Port $QPort)) {
        $qExe = if ($env:QHOME -and (Test-Path (Join-Path $env:QHOME "w64\q.exe"))) {
            Join-Path $env:QHOME "w64\q.exe"
        } else {
            (Get-Command q).Source
        }
        Write-Host "Starting temporary q server: $qExe $ServerScript -port $QPort" -ForegroundColor Cyan
        $spawnedQProc = Start-Process -FilePath $qExe -ArgumentList @($ServerScript, "-port", "$QPort") -WorkingDirectory $DemoRoot -WindowStyle Hidden -PassThru
        $dl = (Get-Date).AddSeconds(20)
        while ((Get-Date) -lt $dl) {
            if (Test-DemoTcpPortOpen -HostName $QHost -Port $QPort) { break }
            Start-Sleep -Milliseconds 250
        }
        if (-not (Test-DemoTcpPortOpen -HostName $QHost -Port $QPort)) {
            throw "Timed out waiting for q server on ${QHost}:${QPort}"
        }
        Write-Host "q server ready on ${QHost}:${QPort} (PID $($spawnedQProc.Id))" -ForegroundColor Green
    }

    try { [MxlDemoWin32]::RegisterFilter() } catch { }

    $excel = New-Object -ComObject Excel.Application
    $excelPid = [uint32]0
    [void][MxlDemoWin32]::GetWindowThreadProcessId([IntPtr]$excel.Hwnd, [ref]$excelPid)
    $excel.Visible = $false
    $excel.DisplayAlerts = $false
    $excel.ScreenUpdating = $false

    $wb = $null
    $verifyFailures = New-Object 'System.Collections.Generic.List[string]'

    try {
        if (Test-Path $XllPath) {
            $registered = $excel.RegisterXLL($XllPath)
            if (-not $registered) { Write-Warning "RegisterXLL returned false for $XllPath" }
        } elseif (-not $SkipEval) {
            throw "Add-in not found at '$XllPath'."
        }

        $wb = $excel.Workbooks.Add()
        $excel.Calculation = -4135 # xlCalculationManual

        $ctx = [ordered]@{
            Excel        = $excel
            Workbook     = $wb
            LibName      = $LibName
            QHost        = $QHost
            QPort        = $QPort
            QUid         = $QUid
            RUid         = $RUid
            ServerScript = (Split-Path -Leaf $ServerScript)
            EmDash       = $script:DemoEmDash
            LeftArrow    = $script:DemoLeftArrow
            Sheets       = @{}
            Descriptors  = New-Object 'System.Collections.Generic.List[object]'
        }

        # Pass 1: create all worksheets so hyperlinks & cross-sheet formulas resolve cleanly
        $idx = 1
        foreach ($file in $sheetFiles) {
            $desc = & $file.FullName
            $ws = New-DemoWorksheet -Workbook $wb -Name $desc.Name -Index $idx
            $ctx.Sheets[$desc.Name] = $ws
            $ctx.Descriptors.Add($desc)
            $idx++
        }

        # Pass 2: build sheet contents
        foreach ($desc in $ctx.Descriptors) {
            $ws = $ctx.Sheets[$desc.Name]
            & $desc.Build $ctx $ws
        }

        if (-not $SkipEval) {
            Invoke-DemoComRetry { $excel.Calculation = -4105 } # xlCalculationAutomatic
            $launcher = $ctx.Sheets["0_Launcher"]
            Invoke-DemoComRetry { $launcher.Activate() | Out-Null }
            Invoke-DemoComRetry { $launcher.Calculate() }

            # Wait for q and R connections to open
            $qRegex = "^mxq:$([regex]::Escape($QUid))#\d+$"
            $rRegex = "^mxr:$([regex]::Escape($RUid))#\d+$"
            $dl = (Get-Date).AddSeconds(30)
            while ((Get-Date) -lt $dl) {
                Start-Sleep -Milliseconds 350
                try { Invoke-DemoComRetry { $excel.RTD.RefreshData() } } catch { }
                $qh = Invoke-DemoComRetry { "$($launcher.Range('G6').Value2)" }
                $rh = Invoke-DemoComRetry { "$($launcher.Range('G14').Value2)" }
                if ($qh -match $qRegex -and $rh -match $rRegex) { break }
            }
            Write-Host "Connections opened: q=$(Invoke-DemoComRetry { $launcher.Range('G6').Value2 }), R=$(Invoke-DemoComRetry { $launcher.Range('G14').Value2 })" -ForegroundColor Cyan

            Invoke-DemoComRetry { $excel.CalculateFull() }
            Start-Sleep -Milliseconds 1200

            # Bump both rnd tokens once so all downstream sheets bind cleanly to open handles
            Invoke-DemoComRetry { $launcher.Range("C6").Value2 = 2 }
            Invoke-DemoComRetry { $launcher.Range("C14").Value2 = 2 }
            Invoke-DemoComRetry { $excel.CalculateFull() }

            # Poll WaitCells across all sheets
            $waitDl = (Get-Date).AddSeconds($WaitTimeoutSec)
            while ((Get-Date) -lt $waitDl) {
                Start-Sleep -Milliseconds 500
                try { Invoke-DemoComRetry { $excel.RTD.RefreshData() } } catch { }
                $allReady = $true
                foreach ($desc in $ctx.Descriptors) {
                    $ws = $ctx.Sheets[$desc.Name]
                    if ($null -ne $desc.WaitCells) {
                        foreach ($addr in $desc.WaitCells) {
                            $v = Invoke-DemoComRetry { "$($ws.Range($addr).Value2)" }
                            if ([string]::IsNullOrWhiteSpace($v) -or $v -eq "-2146826246" -or $v -like "*Getting_Data*") {
                                $allReady = $false
                                break
                            }
                        }
                    }
                    if (-not $allReady) { break }
                }
                if ($allReady) { break }
            }
            Start-Sleep -Milliseconds 1200

            # Activate each sheet briefly so queued COM formatting & ggplot2 shapes settle cleanly
            foreach ($desc in $ctx.Descriptors) {
                $s = $ctx.Sheets[$desc.Name]
                Invoke-DemoComRetry { $s.Activate() | Out-Null }
                Start-Sleep -Milliseconds 700
                try { Invoke-DemoComRetry { $excel.RTD.RefreshData() } } catch { }
            }
            Invoke-DemoComRetry { $launcher.Activate() | Out-Null }
            Start-Sleep -Milliseconds 500
        } else {
            Invoke-DemoComRetry { $excel.Calculation = -4105 }
            Invoke-DemoComRetry { $wb.Worksheets.Item(1).Activate() | Out-Null }
        }

        Invoke-DemoComRetry { $excel.ScreenUpdating = $true }
        Invoke-DemoComRetry { $wb.SaveAs($OutputPath, 51) } # 51 = xlOpenXMLWorkbook (.xlsx)

        if ($Verify) {
            Write-Host "--- Live Formula, Format & Plot Verification ($LibName) ---" -ForegroundColor Cyan
            foreach ($desc in $ctx.Descriptors) {
                if ($null -ne $desc.Verify) {
                    $ws = $ctx.Sheets[$desc.Name]
                    Invoke-DemoComRetry { & $desc.Verify $ctx $ws $verifyFailures }
                }
            }
            $auditErrors = Invoke-DemoComRetry { Test-DemoWorkbookErrors -Workbook $wb }
            foreach ($err in $auditErrors) {
                $verifyFailures.Add("CELL_ERROR: $err")
            }
        }

        Write-Host "Saved macro-free workbook to $OutputPath ($($sheetFiles.Count) sheets)" -ForegroundColor Green

        if ($Verify) {
            if ($verifyFailures.Count -eq 0) {
                Write-Host "VERIFICATION [$LibName]: PASS (0 errors across all $($sheetFiles.Count) sheets)" -ForegroundColor Green
            } else {
                Write-Host "VERIFICATION [$LibName]: FAILED ($($verifyFailures.Count) issue(s))" -ForegroundColor Red
                foreach ($f in $verifyFailures) { Write-Host "  $f" -ForegroundColor Red }
            }
        }
    } finally {
        if ($null -ne $wb) { try { $wb.Close($false) } catch { } }
        try { $excel.Quit() } catch { }
        [System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        try { [MxlDemoWin32]::RevokeFilter() } catch { }
        if ($excelPid -gt 0) {
            $proc = Get-Process -Id $excelPid -ErrorAction SilentlyContinue
            if ($null -ne $proc -and -not $proc.WaitForExit(2000)) {
                try { $proc.Kill() } catch { }
            }
        }
        if (-not $KeepQRunning) {
            Stop-DemoQOnPort -Port $QPort
            if ($null -ne $spawnedQProc -and -not $spawnedQProc.HasExited) {
                try { $spawnedQProc.Kill() } catch { }
            }
        }
    }

    if ($Verify -and $verifyFailures.Count -gt 0) {
        exit 1
    }
}
