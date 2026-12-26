# bml Excel Interactive Showcase (`bml_demo.xlsx`)

Interactive, macro-free Excel workbook powered by **`mxl`** (`mxq_query`, `mxq_fquery`, `mxq_queryo`, `mxr_plot`) calling **`bml`**'s native `.bml.*` APIs directly via editable inline q code blocks and editable 2-column `mxl` format tables.

## Quick Start

1. Start the minimal `bml` q/kdb+ server (default port `9101`):
   ```powershell
   q bml_server.q
   ```
2. Open `bml_demo.xlsx` in Excel with `mxl-AddIn64.xll` loaded.
3. Increment cell `C6` (q refresh) or `C14` (R refresh) on `0_Launcher` if needed, then edit any cream input cell, dropdown, format string, inline q block, or R `ggplot2` script.

## Rebuild & Live Verify

```powershell
powershell -ExecutionPolicy Bypass -File .\New-BmlWorkbook.ps1 -Verify
```

## Tabs

- **`0_Launcher`** — q & R connection setup, `.bml.version[]`, zero-leak handle audit, hyperlinked sheet directory, and live `.bml.summary[]` namespace counts.
- **`1_Distributions`** — `.bml.dist.*` Normal vs Student-t/Laplace/Logistic comparison, 11-point PDF/CDF/survival/hazard table with conditional formatting + native Excel chart, and 2 `mxr_plot` ggplot2 overlays.
- **`2_Random_Stats`** — `.bml.seed.*`, `.bml.rand.*`, `.bml.stat.*` PRNG engine dropdown, univariate/order stats, hypothesis tests (p-value conditional highlights), OLS regression, histogram & scatter ggplot2 plots.
- **`3_Special_Fns`** — `.bml.spfn.*` scalar & vectorized evaluations, live analytical identity checks, plot family dropdown, Bessel/Gamma/Erf curves and ML activations ggplot2 plots.
