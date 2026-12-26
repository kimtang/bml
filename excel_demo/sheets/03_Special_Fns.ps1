@{
    Name = "3_Special_Fns"
    WaitCells = @("B14", "G14", "C28", "G28", "B31", "G31")
    Build = {
        param($ctx, $ws)

        $em = $ctx.EmDash
        Set-DemoBanner $ws "B2:L2" -WithBackLink `
            "3. Special Functions & Activations $em Direct .bml.spfn.* API" `
            "Edit probe parameters x, v, a, b, n, k or choose a curve family in C6:C11; direct .bml.spfn.* calls verify analytical identities and drive live ggplot2 plots."

        # 1. Interactive Inputs & Dropdown
        Set-DemoSection $ws "B5:E5" "1. Special Function Parameters"
        $ws.Range("B6").Value2  = "Probe x"
        $ws.Range("B7").Value2  = "Bessel order v"
        $ws.Range("B8").Value2  = "Gamma / Beta a"
        $ws.Range("B9").Value2  = "Beta b"
        $ws.Range("B10").Value2 = "Combinatorics n, k"
        $ws.Range("B11").Value2 = "Plot 1 Curve Family"
        Set-DemoLabel $ws "B6:B11"

        $ws.Range("C6").Value2 = 1.0
        $ws.Range("C7").Value2 = 0
        $ws.Range("C8").Value2 = 2.5
        $ws.Range("C9").Value2 = 3.0
        $ws.Range("C10").Value2 = 10
        $ws.Range("D10").Value2 = 3
        Set-DemoDropdown $ws "C11" @("bessel_j","gamma_pq","erf_family") "bessel_j"
        Set-DemoInput $ws "C6:C10"
        Set-DemoInput $ws "D10"
        Set-DemoNote $ws "D6" "Input to erf/bessel/lambert_w0"
        Set-DemoNote $ws "D8" "Used by tgamma/gamma_p/beta"
        Set-DemoNote $ws "D11" "Switches Plot 1 live"

        # 2. Visible 2-Column Format Table
        Set-DemoSection $ws "G5:I5" "2. Editable mxl Number Formats"
        $fmtRange = Set-DemoFormatTable -Worksheet $ws -ColKey "G" -ColFmt "H" -StartRow 6 -Rows @(
            ,@("val",       "0.000000")
            ,@("x",         "0.00")
            ,@("ncdf",      "0.0000")
            ,@("sigmoid",   "0.0000")
            ,@("tanh",      "0.0000")
            ,@("softplus",  "0.0000")
        )

        # 3. Direct Analytical Identity Verification (Excel Formulas)
        Set-DemoSection $ws "J5:L5" "3. Live Analytical Identity Checks"
        $ws.Range("J6").Value2 = "erf(x) + erfc(x)"
        $ws.Range("J7").Value2 = "gamma_p + gamma_q"
        $ws.Range("J8").Value2 = "w*exp(w) vs x"
        $ws.Range("J9").Value2 = "Binomial C(n,k)"
        Set-DemoLabel $ws "J6:J9"

        Set-DemoFormula $ws.Range("K6") '=C15+C16' "0.000000"
        Set-DemoFormula $ws.Range("K7") '=C19+C20' "0.000000"
        Set-DemoFormula $ws.Range("K8") '=ABS(C23*EXP(C23)-C6)' "0.00E+00"
        Set-DemoFormula $ws.Range("K9") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,".bml.spfn.binomial_coefficient",C10,D10)' "#,##0"
        Set-DemoKpi $ws "K6:K9"
        Set-DemoNote $ws "L6" "Exact 1.0"
        Set-DemoNote $ws "L7" "Exact 1.0"
        Set-DemoNote $ws "L8" "Lambert W0 check"

        # Editable Inline q Code Blocks (Rows 56..78)
        Set-DemoSection $ws "B55:F55" "9. Editable q API Block: Scalar Special Functions (B56:B66)"
        $qSpfn = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 56 -EndCol "F" -IsQ -Lines @(
            '{[x;v;a;b]'
            '  x:"f"$x; v:"f"$v; a:"f"$a; b:"f"$b;'
            '  ([] fn:`erf`erfc`tgamma_a`lgamma_a`gamma_p`gamma_q`beta_ab`cyl_bessel_j`lambert_w0`zeta_2;'
            '      val:(.bml.spfn.erf x; .bml.spfn.erfc x; .bml.spfn.tgamma a; .bml.spfn.lgamma a;'
            '             .bml.spfn.gamma_p[a;x]; .bml.spfn.gamma_q[a;x]; .bml.spfn.beta[a;b];'
            '             .bml.spfn.cyl_bessel_j[v;x]; .bml.spfn.lambert_w0 x; .bml.spfn.zeta 2f))'
            '}'
        )

        Set-DemoSection $ws "G55:L55" "10. Editable q API Block: Activations Table (G56:G60)"
        $qAct = Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 56 -EndCol "L" -IsQ -Lines @(
            '{[]'
            '  xs:-3f + 0.6 * til 11;'
            '  ([] x:xs; ncdf:.bml.spfn.ncdf xs; sigmoid:.bml.spfn.sigmoid xs;'
            '      tanh:.bml.spfn.tanh xs; softplus:.bml.spfn.softplus xs)'
            '}[]'
        )

        Set-DemoSection $ws "B68:F68" "11. Editable q API Block: Plot 1 Curve MXO (B69:B75)"
        $qPlot1 = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 69 -EndCol "F" -IsQ -Lines @(
            '{[fam;a]'
            '  f:`$string fam; a:"f"$a;'
            '  if[f=`bessel_j; xs:0.1 * til 121; :([] x:xs; c1:.bml.spfn.cyl_bessel_j[0;xs]; c2:.bml.spfn.cyl_bessel_j[1;xs]; c3:.bml.spfn.cyl_bessel_j[2;xs])];'
            '  if[f=`gamma_pq; xs:0.05 + 0.1 * til 100; :([] x:xs; c1:.bml.spfn.gamma_p[a;xs]; c2:.bml.spfn.gamma_q[a;xs]; c3:.bml.spfn.gamma_p[a+2f;xs])];'
            '  xs:-3f + 0.06 * til 101;'
            '  ([] x:xs; c1:.bml.spfn.erf xs; c2:.bml.spfn.erfc xs; c3:.bml.spfn.ncdf xs)'
            '}'
        )

        Set-DemoSection $ws "G68:L68" "12. Editable q API Block: Activations MXO (G69:G73)"
        $qPlot2 = Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 69 -EndCol "L" -IsQ -Lines @(
            '{[]'
            '  xs:-4f + 0.08 * til 101;'
            '  ([] x:xs; ncdf:.bml.spfn.ncdf xs; sigmoid:.bml.spfn.sigmoid xs; tanh:.bml.spfn.tanh xs; softplus:.bml.spfn.softplus xs)'
            '}[]'
        )

        # 4. Spilled Tables
        Set-DemoSection $ws "B13:E13" "4. Live Special Function Evaluations (.bml.spfn.*)"
        Set-DemoFormula $ws.Range("B14") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qSpfn,$fmtRange,C6,C7,C8,C9)"

        Set-DemoSection $ws "G13:L13" "5. Vectorized Normal & ML Activations (.bml.spfn.*)"
        Set-DemoFormula $ws.Range("G14") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qAct,$fmtRange)"
        Add-DemoColorScale -Worksheet $ws -RangeAddress "H15:I25"

        # 5. MXO Handles
        Set-DemoSection $ws "B27:L27" "6. MXO Curve Handles Passed from q to R (ggplot2)"
        $ws.Range("B28").Value2 = "Family Curve MXO:"
        $ws.Range("F28").Value2 = "Activations MXO:"
        Set-DemoLabel $ws "B28"
        Set-DemoLabel $ws "F28"
        Set-DemoFormula $ws.Range("C28") "=mxq_queryo('0_Launcher'!C6,'0_Launcher'!G6,""bml_spfn_curve"",$qPlot1,C11,C8)"
        Set-DemoFormula $ws.Range("G28") "=mxq_queryo('0_Launcher'!C6,'0_Launcher'!G6,""bml_spfn_act"",$qPlot2)"

        # 6. Two R ggplot2 Charts
        Set-DemoSection $ws "B30:F30" "7. R ggplot2: Special Function Family Curves (B32:F45)"
        Set-DemoFormula $ws.Range("B31") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,B47:B53,"B32:F45",,,,C28,C11)'

        Set-DemoSection $ws "G30:L30" "8. R ggplot2: Normal CDF & Smooth ML Activations (G32:L45)"
        Set-DemoFormula $ws.Range("G31") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,G47:G53,"G32:L45",,,,G28)'

        Set-DemoSection $ws "B46:F46" "R Script: Special Function Curves (B47:B53)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 47 -EndCol "F" -Lines @(
            "library(ggplot2); fam <- as.character(arg2)"
            "lbl <- if(fam=='bessel_j') c('J0(x)','J1(x)','J2(x)') else if(fam=='gamma_pq') c('P(a,x)','Q(a,x)','P(a+2,x)') else c('erf(x)','erfc(x)','ncdf(x)')"
            "df <- rbind(data.frame(x=arg1`$x, y=arg1`$c1, fn=lbl[1]), data.frame(x=arg1`$x, y=arg1`$c2, fn=lbl[2]), data.frame(x=arg1`$x, y=arg1`$c3, fn=lbl[3]))"
            "ggplot(df, aes(x=x, y=y, color=fn)) + geom_line(linewidth=1.1) +"
            "  scale_color_manual(values=c('#1d4ed8','#dc2626','#059669')) +"
            "  labs(title=paste('bml.spfn Family:', fam), x='x', y='Value', color=NULL) +"
            "  theme_minimal(base_size=10) + theme(legend.position='top')"
        ) | Out-Null

        Set-DemoSection $ws "G46:L46" "R Script: Smooth Activations (G47:G53)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 47 -EndCol "L" -Lines @(
            "library(ggplot2)"
            "df <- rbind(data.frame(x=arg1`$x, y=arg1`$ncdf, fn='ncdf'), data.frame(x=arg1`$x, y=arg1`$sigmoid, fn='sigmoid'),"
            "            data.frame(x=arg1`$x, y=arg1`$tanh, fn='tanh'), data.frame(x=arg1`$x, y=arg1`$softplus, fn='softplus'))"
            "ggplot(df, aes(x=x, y=y, color=fn)) + geom_line(linewidth=1.1) +"
            "  scale_color_brewer(palette='Dark2') +"
            "  labs(title='bml.spfn Normal CDF & ML Activations', x='x', y='f(x)', color=NULL) +"
            "  theme_minimal(base_size=10) + theme(legend.position='top')"
            ""
        ) | Out-Null

        Set-DemoColumnWidths $ws @{
            A = 3; B = 22; C = 16; D = 16; E = 14; F = 18; G = 16; H = 16; I = 15; J = 20; K = 15; L = 16
        }
    }
    Verify = {
        param($ctx, $ws, $failures)
        $erfSum = [double]$ws.Range("K6").Value2
        $gamSum = [double]$ws.Range("K7").Value2
        $lamErr = [double]$ws.Range("K8").Value2
        $binom  = [double]$ws.Range("K9").Value2
        $h1     = "$($ws.Range('C28').Value2)"
        $h2     = "$($ws.Range('G28').Value2)"
        Write-Host "3_Special_Fns: erf+erfc=$erfSum gamma_p+q=$gamSum lambertErr=$lamErr C(10,3)=$binom handles=($h1,$h2)"
        Assert-DemoCell $failures "3_Special_Fns!K6" ([Math]::Abs($erfSum - 1.0) -lt 1e-9) "Expected erf+erfc=1, got $erfSum"
        Assert-DemoCell $failures "3_Special_Fns!K7" ([Math]::Abs($gamSum - 1.0) -lt 1e-9) "Expected gamma_p+q=1, got $gamSum"
        Assert-DemoCell $failures "3_Special_Fns!K8" ($lamErr -lt 1e-9) "Expected Lambert W0 error <1e-9, got $lamErr"
        Assert-DemoCell $failures "3_Special_Fns!K9" ($binom -eq 120) "Expected C(10,3)=120, got $binom"
        Assert-DemoCell $failures "3_Special_Fns!C28" ($h1 -match '^mxo:bml_spfn_curve#\d+$') "Expected bml_spfn_curve handle, got '$h1'"
        Assert-DemoCell $failures "3_Special_Fns!G28" ($h2 -match '^mxo:bml_spfn_act#\d+$') "Expected bml_spfn_act handle, got '$h2'"
        Assert-DemoPlotShape $failures $ws "3_Special_Fns!Plot1" "mxl_plot_r31_c2"
        Assert-DemoPlotShape $failures $ws "3_Special_Fns!Plot2" "mxl_plot_r31_c7"
    }
}
