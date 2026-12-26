@{
    Name = "0_Launcher"
    WaitCells = @("G6", "G7", "G8", "G9", "G14", "G15", "B26", "B34")
    Build = {
        param($ctx, $ws)

        $em = $ctx.EmDash
        Set-DemoBanner $ws "B2:J2" `
            "bml $em Boost.Math & Boost.Random Interactive Workbook (.bml.dist / .seed / .rand / .stat / .spfn)" `
            "Start 'q bml_server.q' (port $($ctx.QPort)), then edit any cream input cell, dropdown, format rule, q block, or R ggplot2 script to recompute live via mxl."

        # 1. q/kdb+ Connection Parameters
        Set-DemoSection $ws "B5:D5" "1. q/kdb+ Connection Parameters"
        $ws.Range("B6").Value2 = "rnd (q refresh token)"
        $ws.Range("B7").Value2 = "uid"
        $ws.Range("B8").Value2 = "host"
        $ws.Range("B9").Value2 = "port"
        $ws.Range("B10").Value2 = "server command"
        Set-DemoLabel $ws "B6:B10"

        $ws.Range("C6").Value2 = 1
        $ws.Range("C7").Value2 = $ctx.QUid
        Set-DemoValue $ws.Range("C8") $ctx.QHost
        Set-DemoValue $ws.Range("C9") $ctx.QPort
        $ws.Range("C10").Value2 = "q $($ctx.ServerScript)"
        Set-DemoInput $ws "C6:C9"
        $ws.Range("C10").Font.Name = "Consolas"
        $ws.Range("C10").Font.Size = 9.5

        Set-DemoNote $ws "D6" "Increment to force full q refresh"
        Set-DemoNote $ws "D7" "Unique UID (safe with other libs)"
        Set-DemoNote $ws "D9" "Dedicated bml port ($($ctx.QPort))"
        Set-DemoNote $ws "D10" "Run from src/excel_demo/"

        # 2. Live q Handle & Library Health
        Set-DemoSection $ws "F5:J5" "2. Live q/kdb+ Handle & Library Health"
        $ws.Range("F6").Value2 = "q Handle (mxq):"
        $ws.Range("F7").Value2 = "bml Version:"
        $ws.Range("F8").Value2 = "Active C++ Handles:"
        $ws.Range("F9").Value2 = "Exported Functions:"
        Set-DemoLabel $ws "F6:F9"

        Set-DemoFormula $ws.Range("G6") '=mxq_open_connection(C6,C7,C8,C9,"","")'
        Set-DemoFormula $ws.Range("G7") '=mxq_query(C6,G6,"`$(""Boost "",string[((.bml.version[])`boost)],"" | "",string[((.bml.version[])`build)],"" | "",string[((.bml.version[])`os)])")'
        Set-DemoFormula $ws.Range("G8") '=mxq_query(C6,G6,"sum count each (.bml.seed.list[]; .bml.rand.list[]; .bml.dist.list[])")' "0"
        Set-DemoFormula $ws.Range("G9") '=mxq_query(C6,G6,"count .bml.summary[]")' "#,##0"
        Set-DemoKpi $ws "G8:G9"
        Set-DemoNote $ws "I6" "mxq:$($ctx.QUid)#<ver>"
        Set-DemoNote $ws "I8" "0 = zero leaked handles"

        # 3. R (Rserve) Connection Parameters
        Set-DemoSection $ws "B13:D13" "3. R (Rserve) Connection (mxr_plot)"
        $ws.Range("B14").Value2 = "rnd (R refresh token)"
        $ws.Range("B15").Value2 = "R uid"
        Set-DemoLabel $ws "B14:B15"
        $ws.Range("C14").Value2 = 1
        $ws.Range("C15").Value2 = $ctx.RUid
        Set-DemoInput $ws "C14:C15"
        Set-DemoNote $ws "D14" "Auto-launches private Rserve"
        Set-DemoNote $ws "D15" "Shared by all ggplot2 charts"

        # 4. Live R Handle & ggplot2 Readiness
        Set-DemoSection $ws "F13:J13" "4. Live R Handle & ggplot2 Readiness"
        $ws.Range("F14").Value2 = "R Handle (mxr):"
        $ws.Range("F15").Value2 = "R / ggplot2 Check:"
        Set-DemoLabel $ws "F14:F15"
        Set-DemoFormula $ws.Range("G14") '=mxr_open_connection(C14,C15)'
        Set-DemoFormula $ws.Range("G15") '=mxr_query(C14,G14,"paste0(R.version.string, '' | ggplot2 '', as.character(packageVersion(''ggplot2'')))")'
        Set-DemoNote $ws "I14" "mxr:$($ctx.RUid)#<ver>"

        # 5. Hyperlinked Sheet Navigation Directory
        Set-DemoSection $ws "B18:J18" "5. Interactive Workbook Navigation (Click Any Sheet to Jump)"
        $ws.Range("B19").Value2 = "Sheet (Click)"
        $ws.Range("C19").Value2 = "Namespaces"
        $ws.Range("D19:G19").Merge(); $ws.Range("D19").Value2 = "Direct Native .bml.* API Demonstrations"
        $ws.Range("H19:J19").Merge(); $ws.Range("H19").Value2 = "Visualizations & Interactivity"
        Set-DemoTableHeader $ws "B19:J19"

        $guide = @(
            ,@("1_Distributions", ".bml.dist.*",              "Normal vs Student-t/Laplace/Logistic moments, quantiles, PDF/CDF/survival/hazard", "Dropdown family + Native Excel chart + 2 ggplot2 overlays")
            ,@("2_Random_Stats",  ".bml.seed / .rand / .stat", "PRNG engines, Monte Carlo sampling, order stats, OLS, t/z/AD/Ljung-Box/Runs tests", "PRNG dropdown + p-value highlights + Histogram & OLS ggplot2")
            ,@("3_Special_Fns",   ".bml.spfn.*",              "Error, Gamma, Beta, Bessel J/K, Zeta, Lambert W, combinatorics, ML activations",    "Plot family dropdown + identity checks + 2 ggplot2 curves")
        )
        for ($i = 0; $i -lt $guide.Length; $i++) {
            $r = 20 + $i
            Add-DemoSheetHyperlink -Worksheet $ws -CellAddress "B$r" -TargetSheet $guide[$i][0]
            $ws.Range("C$r").Value2 = $guide[$i][1]
            $ws.Range("D${r}:G${r}").Merge(); $ws.Range("D$r").Value2 = $guide[$i][2]
            $ws.Range("H${r}:J${r}").Merge(); $ws.Range("H$r").Value2 = $guide[$i][3]
            $ws.Range("B${r}:J${r}").Borders.LineStyle = 1
            $ws.Range("B${r}:J${r}").Borders.Color = 0xD0D0D0
        }

        # 6. Live API Namespace Summary + Visible Format Table
        Set-DemoSection $ws "B24:E24" "6. Live .bml.summary[] Namespace Counts"
        Set-DemoSection $ws "G24:J24" "7. Editable mxl Format Table (Applied to Table 6)"
        $fmtRange = Set-DemoFormatTable -Worksheet $ws -ColKey "G" -ColFmt "H" -StartRow 25 -Rows @(
            ,@("cnt",   "#,##0")
            ,@("share", "0.0%")
        )
        Set-DemoNote $ws "I26" "Edit format strings live"
        Set-DemoNote $ws "I27" "Passed to mxq_fquery"

        $qSum = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 41 -EndCol "J" -IsQ -Lines @(
            '{[] s:.bml.summary[]; t:0!select cnt:count i by mode from s; update share:cnt % sum cnt from t }[]'
        )
        Set-DemoSection $ws "B40:J40" "9. Inline q Query for Namespace Summary (B41)"
        Set-DemoFormula $ws.Range("B26") "=mxq_fquery(C6,G6,$qSum,$fmtRange)"
        Add-DemoDataBars -Worksheet $ws -RangeAddress "C27:C31"

        # 8. Live q Connection Table
        Set-DemoSection $ws "B33:J33" "8. Live mxl q Connection Audit (mxq_list_connections)"
        Set-DemoFormula $ws.Range("B34") '=mxq_list_connections(C6)'

        Set-DemoColumnWidths $ws @{
            A = 3; B = 22; C = 22; D = 26; E = 16; F = 20; G = 24; H = 22; I = 22; J = 18
        }
    }
    Verify = {
        param($ctx, $ws, $failures)
        $qh = "$($ws.Range('G6').Value2)"
        $rh = "$($ws.Range('G14').Value2)"
        $handles = [double]$ws.Range("G8").Value2
        $fnCnt = [double]$ws.Range("G9").Value2
        $rVer = "$($ws.Range('G15').Value2)"
        Write-Host "0_Launcher: q=$qh | R=$rh ($rVer) | fns=$fnCnt | handles=$handles"
        Assert-DemoCell $failures "0_Launcher!G6" ($qh -match "^mxq:bml#\d+$") "Expected mxq:bml#<ver>, got '$qh'"
        Assert-DemoCell $failures "0_Launcher!G14" ($rh -match "^mxr:r_bml#\d+$") "Expected mxr:r_bml#<ver>, got '$rh'"
        Assert-DemoCell $failures "0_Launcher!G8" ($handles -eq 0) "Expected 0 leaked handles, got $handles"
        Assert-DemoCell $failures "0_Launcher!G9" ($fnCnt -ge 150) "Expected >=150 bml functions, got $fnCnt"
        Assert-DemoCell $failures "0_Launcher!G15" ($rVer -like "*ggplot2*") "Expected ggplot2 version string, got '$rVer'"
    }
}
