@{
    Name = "1_Distributions"
    WaitCells = @("B17", "G17", "C31", "B42", "G42")
    Build = {
        param($ctx, $ws)

        $em = $ctx.EmDash
        Set-DemoBanner $ws "B2:L2" -WithBackLink `
            "1. Analytical Probability Distributions $em Direct .bml.dist.* API" `
            "Edit mu, sigma, comparison distribution dropdown, df/scale, or quantile p in C6:C11; inline q blocks call .bml.dist.* directly and clean up all handles."

        # 1. Interactive Inputs & Dropdown (B5:E11)
        Set-DemoSection $ws "B5:E5" "1. Distribution Parameters (Editable)"
        $ws.Range("B6").Value2  = "Normal mean (mu)"
        $ws.Range("B7").Value2  = "Normal std dev (sigma)"
        $ws.Range("B8").Value2  = "Compare family"
        $ws.Range("B9").Value2  = "Compare df / scale"
        $ws.Range("B10").Value2 = "Tail probe quantile p"
        $ws.Range("B11").Value2 = "Plot grid points (N)"
        Set-DemoLabel $ws "B6:B11"

        $ws.Range("C6").Value2  = 0.0
        $ws.Range("C7").Value2  = 2.0
        Set-DemoDropdown $ws "C8" @("students_t","laplace","logistic") "students_t"
        $ws.Range("C9").Value2  = 5.0
        $ws.Range("C10").Value2 = 0.95
        $ws.Range("C11").Value2 = 101
        Set-DemoInput $ws "C6:C7"
        Set-DemoInput $ws "C9:C11"
        $ws.Range("C10").NumberFormat = "0.00%"

        Set-DemoNote $ws "D6"  "Location parameter"
        Set-DemoNote $ws "D7"  "Scale > 0"
        Set-DemoNote $ws "D8"  "Dropdown: students_t / laplace / logistic"
        Set-DemoNote $ws "D9"  "df (>4 for Student-t kurtosis) or scale"
        Set-DemoNote $ws "D10" "Drives custom quantile row"
        Set-DemoNote $ws "D11" "Grid passed to MXO -> ggplot2"

        # 2. Visible 2-Column Format Table (G6:H14)
        Set-DemoSection $ws "G5:I5" "2. Editable mxl Number Formats"
        $fmtRange = Set-DemoFormatTable -Worksheet $ws -ColKey "G" -ColFmt "H" -StartRow 6 -Rows @(
            ,@("normal",     "0.0000")
            ,@("compare",    "0.0000")
            ,@("diff",       "[Blue]+0.0000;[Red]-0.0000;0.0000")
            ,@("x",          "0.00")
            ,@("pdfNormal",  "0.00000")
            ,@("cdfNormal",  "0.00%")
            ,@("survNormal", "0.00%")
            ,@("hazard",     "0.0000")
        )
        Set-DemoNote $ws "I7" "Auto-applied by"
        Set-DemoNote $ws "I8" "mxq_fquery on"
        Set-DemoNote $ws "I9" "Tables 4 & 5"

        # 3. Live Excel Formula KPIs (J5:L10)
        Set-DemoSection $ws "J5:L5" "3. Live Excel KPIs"
        $ws.Range("J6").Value2  = "90% Normal Span"
        $ws.Range("J7").Value2  = "90% Compare Span"
        $ws.Range("J8").Value2  = "Tail Width Ratio"
        $ws.Range("J9").Value2  = "Peak PDF (x=mu)"
        $ws.Range("J10").Value2 = "Active Dist Handles"
        Set-DemoLabel $ws "J6:J10"

        # Table 4 header is row 17: 18=mean, 19=sd, 20=var, 21=skew, 22=kurtEx, 23=q01, 24=q05, 25=q50, 26=q95, 27=qProbe
        Set-DemoFormula $ws.Range("K6")  '=C26-C24' "0.0000"
        Set-DemoFormula $ws.Range("K7")  '=D26-D24' "0.0000"
        Set-DemoFormula $ws.Range("K8")  '=IF(K6=0,0,K7/K6)' "0.000x"
        Set-DemoFormula $ws.Range("K9")  '=MAX(H18:H28)' "0.00000"
        Set-DemoFormula $ws.Range("K10") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,"count .bml.dist.list[]")' "0"
        Set-DemoKpi $ws "K6:K10"
        Set-DemoNote $ws "L8"  ">1 = heavier tails"
        Set-DemoNote $ws "L10" "Zero leaks"

        # Editable Inline q Code Blocks (Rows 67..90 — strictly single-quoted so PS never strips $)
        Set-DemoSection $ws "B66:F66" "10. Editable q API Block: Moments & Quantiles (B67:B79)"
        $qMoments = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 67 -EndCol "F" -IsQ -Lines @(
            '{[mu;sig;fam;prm;pq]'
            '  mu:"f"$mu; sig:"f"$sig; prm:"f"$prm; pq:"f"$pq; f:`$string fam;'
            '  dn:.bml.dist.normal[mu;sig];'
            '  dc:$[f=`students_t; .bml.dist.students_t prm; f=`laplace; .bml.dist.laplace[mu;prm]; .bml.dist.logistic[mu;prm]];'
            '  nv:(.bml.dist.mean dn; .bml.dist.standard_deviation dn; .bml.dist.variance dn; .bml.dist.skewness dn;'
            '      .bml.dist.kurtosis_excess dn; .bml.dist.quantile[dn;0.01]; .bml.dist.quantile[dn;0.05];'
            '      .bml.dist.quantile[dn;0.50]; .bml.dist.quantile[dn;0.95]; .bml.dist.quantile[dn;pq]);'
            '  cv:(.bml.dist.mean dc; .bml.dist.standard_deviation dc; .bml.dist.variance dc; .bml.dist.skewness dc;'
            '      .bml.dist.kurtosis_excess dc; .bml.dist.quantile[dc;0.01]; .bml.dist.quantile[dc;0.05];'
            '      .bml.dist.quantile[dc;0.50]; .bml.dist.quantile[dc;0.95]; .bml.dist.quantile[dc;pq]);'
            '  .bml.dist.del dn; .bml.dist.del dc;'
            '  ([] metric:`mean`stdDev`variance`skewness`kurtosisExcess`q01`q05`q50`q95`qProbe; normal:nv; compare:cv; diff:cv - nv)'
            '}'
        )

        Set-DemoSection $ws "G66:L66" "11. Editable q API Block: 11-Point Density/CDF/Hazard Table (G67:G75)"
        $qTable = Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 67 -EndCol "L" -IsQ -Lines @(
            '{[mu;sig]'
            '  mu:"f"$mu; sig:"f"$sig;'
            '  x:mu + sig * -2.5 + 0.5 * til 11;'
            '  dn:.bml.dist.normal[mu;sig];'
            '  res:([] x:x; pdfNormal:.bml.dist.pdf[dn;x]; cdfNormal:.bml.dist.cdf[dn;x];'
            '          survNormal:.bml.dist.cdf_comp[dn;x]; hazard:.bml.dist.hazard[dn;x]);'
            '  .bml.dist.del dn;'
            '  res'
            '}'
        )

        Set-DemoSection $ws "G77:L77" "12. Editable q API Block: Plot Grid MXO (G78:G89)"
        $qGrid = Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 78 -EndCol "L" -IsQ -Lines @(
            '{[mu;sig;fam;prm;n]'
            '  mu:"f"$mu; sig:"f"$sig; prm:"f"$prm; n:"j"$n; f:`$string fam;'
            '  x:(mu - 4f*sig) + (8f*sig) * (til n) % "f"$n - 1;'
            '  dn:.bml.dist.normal[mu;sig];'
            '  dc:$[f=`students_t; .bml.dist.students_t prm; f=`laplace; .bml.dist.laplace[mu;prm]; .bml.dist.logistic[mu;prm]];'
            '  z:(x - mu) % sig;'
            '  pc:$[f=`students_t; (.bml.dist.pdf[dc;z]) % sig; .bml.dist.pdf[dc;x]];'
            '  cc:$[f=`students_t; .bml.dist.cdf[dc;z]; .bml.dist.cdf[dc;x]];'
            '  res:([] x:x; pdfNormal:.bml.dist.pdf[dn;x]; cdfNormal:.bml.dist.cdf[dn;x]; pdfCompare:pc; cdfCompare:cc);'
            '  .bml.dist.del dn; .bml.dist.del dc;'
            '  res'
            '}'
        )

        # 4 & 5. Spilled Tables (Rows 17..28 — clean separation below G6:H14 format table)
        Set-DemoSection $ws "B16:E16" "4. Analytical Moments & Quantiles (.bml.dist.*)"
        Set-DemoFormula $ws.Range("B17") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qMoments,$fmtRange,C6,C7,C8,C9,C10)"

        Set-DemoSection $ws "G16:L16" "5. 11-Point Normal PDF, CDF, Survival & Hazard Table"
        Set-DemoFormula $ws.Range("G17") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qTable,$fmtRange,C6,C7)"
        Add-DemoDataBars -Worksheet $ws -RangeAddress "H18:H28"
        Add-DemoColorScale -Worksheet $ws -RangeAddress "I18:I28"

        # 6. MXO Handle & Compact Native Excel Chart (Rows 30..39)
        Set-DemoSection $ws "B30:F30" "6. MXO Bus Handle (q -> R ggplot2)"
        $ws.Range("B31").Value2 = "Dist Grid MXO:"
        Set-DemoLabel $ws "B31"
        Set-DemoFormula $ws.Range("C31") "=mxq_queryo('0_Launcher'!C6,'0_Launcher'!G6,""bml_dist_grid"",$qGrid,C6,C7,C8,C9,C11)"
        Set-DemoNote $ws "E31" "Zero-copy MXO table"

        Set-DemoSection $ws "G30:L30" "7. Native Excel Chart: Live CDF & Survival Curve (From G17:J28)"
        Add-DemoExcelChart -Worksheet $ws -AnchorRange "G31:L39" -DataRange "I17:J28" `
            -XValuesRange "G18:G28" -Title "Live Excel Chart: Normal CDF vs Survival" -ChartType 4 | Out-Null

        # 7. Two R ggplot2 Charts (Rows 41..55)
        Set-DemoSection $ws "B41:F41" "8. R ggplot2: Analytical PDF Overlay (B43:F55)"
        Set-DemoFormula $ws.Range("B42") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,B58:B64,"B43:F55",,,,C31,C8)'

        Set-DemoSection $ws "G41:L41" "9. R ggplot2: Analytical CDF Comparison (G43:L55)"
        Set-DemoFormula $ws.Range("G42") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,G58:G64,"G43:L55",,,,C31,C8)'

        Set-DemoSection $ws "B57:F57" "R Script: PDF Overlay (B58:B64)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 58 -EndCol "F" -Lines @(
            'library(ggplot2); fam <- as.character(arg2)'
            'df <- rbind(data.frame(x=arg1$x, y=arg1$pdfNormal, dist="Normal"),'
            '            data.frame(x=arg1$x, y=arg1$pdfCompare, dist=fam))'
            'ggplot(df, aes(x=x, y=y, color=dist, linetype=dist)) + geom_line(linewidth=1.1) +'
            '  scale_color_manual(values=c("#1d4ed8","#dc2626")) +'
            '  labs(title=paste("bml PDF: Normal vs", fam), x="x", y="Density", color=NULL, linetype=NULL) +'
            '  theme_minimal(base_size=10) + theme(legend.position="top")'
        ) | Out-Null

        Set-DemoSection $ws "G57:L57" "R Script: CDF Comparison (G58:G64)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 58 -EndCol "L" -Lines @(
            'library(ggplot2); fam <- as.character(arg2)'
            'df <- rbind(data.frame(x=arg1$x, y=arg1$cdfNormal, dist="Normal"),'
            '            data.frame(x=arg1$x, y=arg1$cdfCompare, dist=fam))'
            'ggplot(df, aes(x=x, y=y, color=dist)) + geom_line(linewidth=1.1) +'
            '  scale_color_manual(values=c("#1d4ed8","#059669")) +'
            '  labs(title=paste("bml CDF: Normal vs", fam), x="x", y="F(x)", color=NULL) +'
            '  theme_minimal(base_size=10) + theme(legend.position="top")'
        ) | Out-Null

        Set-DemoColumnWidths $ws @{
            A = 3; B = 22; C = 16; D = 16; E = 16; F = 4; G = 16; H = 18; I = 15; J = 18; K = 15; L = 16
        }
    }
    Verify = {
        param($ctx, $ws, $failures)
        $normMean = [double]$ws.Range("C18").Value2
        $normSd   = [double]$ws.Range("C19").Value2
        $span90   = [double]$ws.Range("K6").Value2
        $handles  = [double]$ws.Range("K10").Value2
        $mxoH     = "$($ws.Range('C31').Value2)"
        Write-Host "1_Distributions: mean=$normMean sd=$normSd span90=$span90 handles=$handles mxo=$mxoH"
        Assert-DemoCell $failures "1_Distributions!C18:C19" ($normMean -eq 0 -and $normSd -eq 2) "Expected N(0,2), got ($normMean,$normSd)"
        Assert-DemoCell $failures "1_Distributions!K6" ([Math]::Abs($span90 - 6.5794) -lt 1e-2) "Expected 90% span ~6.5794, got $span90"
        Assert-DemoCell $failures "1_Distributions!K10" ($handles -eq 0) "Expected 0 leaked dist handles, got $handles"
        Assert-DemoCell $failures "1_Distributions!C31" ($mxoH -match '^mxo:bml_dist_grid#\d+$') "Expected bml_dist_grid handle, got '$mxoH'"
        Assert-DemoPlotShape $failures $ws "1_Distributions!Plot1" "mxl_plot_r42_c2"
        Assert-DemoPlotShape $failures $ws "1_Distributions!Plot2" "mxl_plot_r42_c7"
    }
}
