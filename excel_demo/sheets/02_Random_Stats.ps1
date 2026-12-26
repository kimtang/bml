@{
    Name = "2_Random_Stats"
    WaitCells = @("B15", "G15", "C31", "G31", "B34", "G34")
    Build = {
        param($ctx, $ws)

        $em = $ctx.EmDash
        Set-DemoBanner $ws "B2:L2" -WithBackLink `
            "2. Random Generation, Statistics & Hypothesis Tests $em Direct .bml.seed / .rand / .stat API" `
            "Switch PRNG engine, seed, sample size N, or target correlation rho in C6:C12; all statistics, OLS fits, hypothesis tests, and ggplot2 plots update live."

        # 1. Interactive Inputs & PRNG Dropdown
        Set-DemoSection $ws "B5:E5" "1. Monte Carlo & Bivariate Inputs"
        $ws.Range("B6").Value2  = "PRNG Engine"
        $ws.Range("B7").Value2  = "Seed"
        $ws.Range("B8").Value2  = "Sample Size (N)"
        $ws.Range("B9").Value2  = "True Mean (mu)"
        $ws.Range("B10").Value2 = "True Std Dev (sigma)"
        $ws.Range("B11").Value2 = "Target Correlation (rho)"
        $ws.Range("B12").Value2 = "Ljung-Box Lags"
        Set-DemoLabel $ws "B6:B12"

        Set-DemoDropdown $ws "C6" @("mt19937","mt19937_64","ranlux24","taus88","hellekalek1995") "mt19937"
        $ws.Range("C7").Value2  = 42
        $ws.Range("C8").Value2  = 2500
        $ws.Range("C9").Value2  = 0.0
        $ws.Range("C10").Value2 = 2.0
        $ws.Range("C11").Value2 = 0.80
        $ws.Range("C12").Value2 = 10
        Set-DemoInput $ws "C7:C12"
        $ws.Range("C11").NumberFormat = "0.00"

        Set-DemoNote $ws "D6"  "Dropdown: 5 Boost.Random engines"
        Set-DemoNote $ws "D7"  "Deterministic PRNG seed"
        Set-DemoNote $ws "D8"  "Draws via .bml.rand.generate"
        Set-DemoNote $ws "D11" "y = rho*x + sqrt(1-rho^2)*eps"
        Set-DemoNote $ws "D12" "Autocorrelation test lags"

        # 2. Visible 2-Column Format Table
        Set-DemoSection $ws "G5:I5" "2. Editable mxl Number Formats"
        $fmtRange = Set-DemoFormatTable -Worksheet $ws -ColKey "G" -ColFmt "H" -StartRow 6 -Rows @(
            ,@("val",       "0.0000")
            ,@("statVal",   "0.0000")
            ,@("pValue",    "0.0000")
            ,@("estimate",  "0.0000")
            ,@("rSquared",  "0.00%")
        )
        Set-DemoNote $ws "I7" "p-values highlighted"
        Set-DemoNote $ws "I8" "green (>=0.05) vs red"

        # 3. Live Excel KPI Box
        Set-DemoSection $ws "J5:L5" "3. Live Excel Checks"
        $ws.Range("J6").Value2 = "Sample Mean Error"
        $ws.Range("J7").Value2 = "Pearson r^2"
        $ws.Range("J8").Value2 = "OLS R^2 Match"
        $ws.Range("J9").Value2 = "Active Seed/Rand Handles"
        Set-DemoLabel $ws "J6:J9"

        Set-DemoFormula $ws.Range("K6") '=ABS(C16-C9)' "0.0000"
        Set-DemoFormula $ws.Range("K7") '=H16*H16' "0.00%"
        Set-DemoFormula $ws.Range("K8") '=ABS(K7-H21)' "0.00E+00"
        Set-DemoFormula $ws.Range("K9") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,"sum count each (.bml.seed.list[]; .bml.rand.list[])")' "0"
        Set-DemoKpi $ws "K6:K9"
        Set-DemoNote $ws "L8" "r^2 == OLS R^2"
        Set-DemoNote $ws "L9" "Zero leaks"

        # Editable Inline q Blocks (Rows 59..86)
        Set-DemoSection $ws "B58:F58" "9. Editable q API Block: Univariate & Hypothesis Tests (B59:B74)"
        $qUni = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 59 -EndCol "F" -IsQ -Lines @(
            '{[eng;sd;n;mu;sig;lags]'
            '  sd:"j"$sd; n:"j"$n; mu:"f"$mu; sig:"f"$sig; lags:"j"$lags;'
            '  s:(.bml.seed `$string eng) sd; r:.bml.rand.normal[mu;sig];'
            '  xs:.bml.rand.generate[s;r;n]; .bml.rand.del r; .bml.seed.del s;'
            '  tt:.bml.stat.one_sample_t_test[xs;mu]; zt:.bml.stat.one_sample_z_test[xs;mu;sig];'
            '  lb:.bml.stat.ljung_box[xs;lags]; rn:.bml.stat.runs_above_and_below_median xs;'
            '  ([] metric:`mean`sampleVariance`stdDev`skewness`excessKurtosis`median`iqr`mad`tTest`zTest`andersonDarling`ljungBox`runsTest;'
            '      statVal:(.bml.stat.mean xs; .bml.stat.sample_variance xs; sqrt .bml.stat.sample_variance xs;'
            '               .bml.stat.skewness xs; .bml.stat.excess_kurtosis xs; .bml.stat.median xs;'
            '               .bml.stat.interquartile_range xs; .bml.stat.median_absolute_deviation xs;'
            '               tt`t; zt`z; .bml.stat.anderson_darling_normality_statistic xs; lb`q; rn`z);'
            '      pValue:(0n; 0n; 0n; 0n; 0n; 0n; 0n; 0n; tt`p; zt`p; 0n; lb`p; rn`p))'
            '}'
        )

        Set-DemoSection $ws "G58:L58" "10. Editable q API Block: Bivariate & OLS Summary (G59:G69)"
        $qBiv = Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 59 -EndCol "L" -IsQ -Lines @(
            '{[eng;sd;n;mu;sig;rho]'
            '  sd:"j"$sd; n:"j"$n; mu:"f"$mu; sig:"f"$sig; rho:"f"$rho;'
            '  s:(.bml.seed `$string eng) sd; r:.bml.rand.normal[mu;sig]; r0:.bml.rand.normal[0f;sig];'
            '  x:.bml.rand.generate[s;r;n]; eps:.bml.rand.generate[s;r0;n];'
            '  .bml.rand.del r; .bml.rand.del r0; .bml.seed.del s;'
            '  y:(rho * x) + (sqrt 1f - rho*rho) * eps;'
            '  ols:.bml.stat.simple_ordinary_least_squares_with_R_squared[x;y];'
            '  ([] metric:`pearsonCorr`chatterjeeCorr`covariance`olsIntercept`olsSlope`olsRSquared;'
            '      estimate:(.bml.stat.correlation_coefficient[x;y]; .bml.stat.chatterjee_correlation[x;y];'
            '                .bml.stat.covariance[x;y]; ols`intercept; ols`slope; ols`r_squared))'
            '}'
        )

        Set-DemoSection $ws "B76:L76" "11. Editable q API Block: Sample MXO for R ggplot2 (B77:B85)"
        $qMxo = Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 77 -EndCol "L" -IsQ -Lines @(
            '{[eng;sd;n;mu;sig;rho]'
            '  sd:"j"$sd; n:"j"$n; mu:"f"$mu; sig:"f"$sig; rho:"f"$rho;'
            '  s:(.bml.seed `$string eng) sd; r:.bml.rand.normal[mu;sig]; r0:.bml.rand.normal[0f;sig];'
            '  x:.bml.rand.generate[s;r;n]; eps:.bml.rand.generate[s;r0;n];'
            '  .bml.rand.del r; .bml.rand.del r0; .bml.seed.del s;'
            '  y:(rho * x) + (sqrt 1f - rho*rho) * eps;'
            '  ([] idx:1 + til n; x:x; y:y)'
            '}'
        )

        # 4. Spilled Tables
        Set-DemoSection $ws "B14:E14" "4. Univariate Stats & Hypothesis Tests (.bml.stat.*)"
        Set-DemoFormula $ws.Range("B15") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qUni,$fmtRange,C6,C7,C8,C9,C10,C12)"
        Add-DemoThresholdHighlight -Worksheet $ws -RangeAddress "D24:D28" -Threshold 0.05

        Set-DemoSection $ws "G14:L14" "5. Bivariate Statistics & OLS Regression (.bml.stat.*)"
        Set-DemoFormula $ws.Range("G15") "=mxq_fquery('0_Launcher'!C6,'0_Launcher'!G6,$qBiv,$fmtRange,C6,C7,C8,C9,C10,C11)"
        $ws.Range("H21").NumberFormat = "0.00%"

        # Compact Native Excel Bar Chart of Bivariate Metrics (G23:L29)
        Set-DemoSection $ws "G22:L22" "6. Direct Inline .bml.stat.* Spot Checks"
        $ws.Range("G23").Value2 = "Gini(|1 2 3 4 10|)"
        $ws.Range("G24").Value2 = "Median(9 1 5 3 7)"
        $ws.Range("G25").Value2 = "IQR(1..10)"
        Set-DemoLabel $ws "G23:G25"
        Set-DemoFormula $ws.Range("H23") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,".bml.stat.gini_coefficient 1 2 3 4 10f")' "0.0000"
        Set-DemoFormula $ws.Range("H24") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,".bml.stat.median 9 1 5 3 7f")' "0.0000"
        Set-DemoFormula $ws.Range("H25") '=mxq_query(''0_Launcher''!C6,''0_Launcher''!G6,".bml.stat.interquartile_range 1 2 3 4 5 6 7 8 9 10f")' "0.0000"
        Set-DemoNote $ws "I23" "Non-mutating C++ copy"
        Set-DemoNote $ws "I24" "Exact order statistic"

        # 5. MXO Handle
        Set-DemoSection $ws "B30:L30" "7. MXO Sample Handle Passed from q to R (ggplot2)"
        $ws.Range("B31").Value2 = "MC Sample MXO:"
        Set-DemoLabel $ws "B31"
        Set-DemoFormula $ws.Range("C31") "=mxq_queryo('0_Launcher'!C6,'0_Launcher'!G6,""bml_mc_xy"",$qMxo,C6,C7,C8,C9,C10,C11)"
        $ws.Range("F31").Value2 = "Row Count Check:"
        Set-DemoLabel $ws "F31"
        Set-DemoFormula $ws.Range("G31") '=mxr_query(''0_Launcher''!C14,''0_Launcher''!G14,"nrow(arg1)",C31)' "#,##0"

        # 6. Two R ggplot2 Charts
        Set-DemoSection $ws "B33:F33" "8a. R ggplot2: Monte Carlo Histogram + Theoretical PDF (B35:F48)"
        Set-DemoFormula $ws.Range("B34") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,B50:B56,"B35:F48",,,,C31,C9,C10)'

        Set-DemoSection $ws "G33:L33" "8b. R ggplot2: Correlated Scatter (x, y) + OLS Fit (G35:L48)"
        Set-DemoFormula $ws.Range("G34") '=mxr_plot(''0_Launcher''!C14,''0_Launcher''!G14,G50:G56,"G35:L48",,,,C31,C11)'

        Set-DemoSection $ws "B49:F49" "R Script: Histogram & Density (B50:B56)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "B" -StartRow 50 -EndCol "F" -Lines @(
            "library(ggplot2); mu <- as.numeric(arg2); sig <- as.numeric(arg3)"
            "ggplot(arg1, aes(x=x)) +"
            "  geom_histogram(aes(y=after_stat(density)), bins=36, fill='#3b82f6', alpha=0.55, color='white') +"
            "  stat_function(fun=dnorm, args=list(mean=mu, sd=sig), color='#b91c1c', linewidth=1.1) +"
            "  geom_vline(xintercept=mean(arg1`$x), linetype='dashed', color='#0f172a') +"
            "  labs(title=sprintf('bml Sample (N=%d) vs Normal(%.1f, %.1f)', nrow(arg1), mu, sig), x='x', y='Density') +"
            "  theme_minimal(base_size=10)"
        ) | Out-Null

        Set-DemoSection $ws "G49:L49" "R Script: Bivariate OLS Scatter (G50:G56)"
        Set-DemoCodeBlock -Worksheet $ws -StartCol "G" -StartRow 50 -EndCol "L" -Lines @(
            "library(ggplot2); rho <- as.numeric(arg2)"
            "df <- arg1[seq_len(min(nrow(arg1), 800)), ]"
            "ggplot(df, aes(x=x, y=y)) +"
            "  geom_point(alpha=0.35, color='#1d4ed8', size=1.4) +"
            "  geom_smooth(method='lm', color='#dc2626', fill='#fecaca', linewidth=1.0) +"
            "  labs(title=sprintf('Bivariate Sample & OLS Fit (target rho = %.2f)', rho), x='x', y='y') +"
            "  theme_minimal(base_size=10)"
            ""
        ) | Out-Null

        Set-DemoColumnWidths $ws @{
            A = 3; B = 24; C = 16; D = 16; E = 16; F = 18; G = 20; H = 16; I = 18; J = 22; K = 15; L = 16
        }
    }
    Verify = {
        param($ctx, $ws, $failures)
        $r2Diff  = [double]$ws.Range("K8").Value2
        $handles = [double]$ws.Range("K9").Value2
        $mxoH    = "$($ws.Range('C31').Value2)"
        $nRows   = [double]$ws.Range("G31").Value2
        $med     = [double]$ws.Range("H24").Value2
        Write-Host "2_Random_Stats: r2Diff=$r2Diff handles=$handles mxo=$mxoH rows=$nRows median=$med"
        Assert-DemoCell $failures "2_Random_Stats!K8" ($r2Diff -lt 1e-6) "Expected r^2 == OLS R^2, diff=$r2Diff"
        Assert-DemoCell $failures "2_Random_Stats!K9" ($handles -eq 0) "Expected 0 leaked seed/rand handles, got $handles"
        Assert-DemoCell $failures "2_Random_Stats!C31" ($mxoH -match '^mxo:bml_mc_xy#\d+$') "Expected bml_mc_xy handle, got '$mxoH'"
        Assert-DemoCell $failures "2_Random_Stats!G31" ($nRows -eq 2500) "Expected 2500 rows in R, got $nRows"
        Assert-DemoCell $failures "2_Random_Stats!H24" ($med -eq 5.0) "Expected median=5, got $med"
        Assert-DemoPlotShape $failures $ws "2_Random_Stats!Plot1" "mxl_plot_r34_c2"
        Assert-DemoPlotShape $failures $ws "2_Random_Stats!Plot2" "mxl_plot_r34_c7"
    }
}
