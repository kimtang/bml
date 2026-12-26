# Shared Excel COM styling, formula, format-table, code-block, chart, and verification helpers.
# Strictly ASCII-safe so Windows PowerShell 5.1 loads cleanly without a UTF-8 BOM.

$script:DemoEmDash    = [char]0x2014
$script:DemoLeftArrow = [char]0x2190

# Per-library subtle accent themes (Excel COM uses 0xBBGGRR color integers)
$script:DemoThemes = @{
    navy    = @{ BannerBg = 0x5B371F; SubBg = 0xF5EFE8; SectionBg = 0xEEDFD0; SectionFg = 0x5B371F; Accent = 0x9C6B3B; HeaderBg = 0x7A5434; QBg = 0xFAF5F0; RBg = 0xF7F5F2 }
    indigo  = @{ BannerBg = 0x6B2E2E; SubBg = 0xF5EEF5; SectionBg = 0xEBDCEB; SectionFg = 0x5E245E; Accent = 0x9E4B8A; HeaderBg = 0x7D3B6E; QBg = 0xF8F2FA; RBg = 0xF7F5F2 }
    teal    = @{ BannerBg = 0x5E5A14; SubBg = 0xF2F5E8; SectionBg = 0xE0ECD6; SectionFg = 0x4A4A10; Accent = 0x80801F; HeaderBg = 0x6B681E; QBg = 0xF0F7F5; RBg = 0xF7F5F2 }
    emerald = @{ BannerBg = 0x3D5E18; SubBg = 0xEDF5EE; SectionBg = 0xD8EAD9; SectionFg = 0x2A4F14; Accent = 0x4E8A2E; HeaderBg = 0x3C7022; QBg = 0xF0F8F2; RBg = 0xF7F5F2 }
    plum    = @{ BannerBg = 0x6E264C; SubBg = 0xF6EEF3; SectionBg = 0xECD9E5; SectionFg = 0x5E1F42; Accent = 0x994274; HeaderBg = 0x7A325C; QBg = 0xF9F2F6; RBg = 0xF7F5F2 }
    cyan    = @{ BannerBg = 0x70520E; SubBg = 0xF5F2E6; SectionBg = 0xEBE3CE; SectionFg = 0x5C430B; Accent = 0xA67C1E; HeaderBg = 0x856416; QBg = 0xF5F3EB; RBg = 0xF7F5F2 }
    amber   = @{ BannerBg = 0x16447A; SubBg = 0xEDF3FA; SectionBg = 0xD6E4F2; SectionFg = 0x123866; Accent = 0x2B6CB0; HeaderBg = 0x1F5691; QBg = 0xF0F5FA; RBg = 0xF7F5F2 }
    crimson = @{ BannerBg = 0x261E6E; SubBg = 0xF0EEF7; SectionBg = 0xDFD9ED; SectionFg = 0x1F185C; Accent = 0x4739A3; HeaderBg = 0x362B82; QBg = 0xF3F1FA; RBg = 0xF7F5F2 }
    slate   = @{ BannerBg = 0x4F3E33; SubBg = 0xF2F0EE; SectionBg = 0xE3DFDC; SectionFg = 0x3D3028; Accent = 0x786557; HeaderBg = 0x615044; QBg = 0xF5F3F0; RBg = 0xF7F5F2 }
    forest  = @{ BannerBg = 0x2A541E; SubBg = 0xECF5EA; SectionBg = 0xD5E8D3; SectionFg = 0x1E4215; Accent = 0x437D34; HeaderBg = 0x336626; QBg = 0xEFF7EE; RBg = 0xF7F5F2 }
    cobalt  = @{ BannerBg = 0x803B14; SubBg = 0xF7F0EA; SectionBg = 0xEDE0D3; SectionFg = 0x662F10; Accent = 0xB35E24; HeaderBg = 0x914B1C; QBg = 0xF8F3EE; RBg = 0xF7F5F2 }
    olive   = @{ BannerBg = 0x1F5246; SubBg = 0xEDF4F2; SectionBg = 0xD6E8E4; SectionFg = 0x174036; Accent = 0x367D6C; HeaderBg = 0x286355; QBg = 0xEFF6F4; RBg = 0xF7F5F2 }
}

$script:ActiveTheme = $script:DemoThemes["navy"]

function Set-DemoTheme {
    param([Parameter(Mandatory)] [string] $Name)
    if ($script:DemoThemes.ContainsKey($Name)) {
        $script:ActiveTheme = $script:DemoThemes[$Name]
    } else {
        $script:ActiveTheme = $script:DemoThemes["navy"]
    }
}

function Set-DemoValue {
    param([Parameter(Mandatory)] $Cell, $Value)
    if ($null -eq $Value) {
        $Cell.Value2 = ""
    } elseif ($Value -is [string]) {
        $Cell.Value2 = [string]$Value
    } elseif ($Value -is [int] -or $Value -is [long] -or $Value -is [double] -or $Value -is [decimal]) {
        $Cell.Value2 = [double]$Value
    } elseif ($Value -is [bool]) {
        $Cell.Value2 = [bool]$Value
    } else {
        $Cell.Value2 = "$Value"
    }
}

function Set-DemoFormula {
    param(
        [Parameter(Mandatory)] $Cell,
        [Parameter(Mandatory)] [string] $Formula,
        [string] $NumberFormat = "General"
    )
    $Cell.NumberFormat = $NumberFormat
    try {
        $Cell.Formula2 = $Formula
    } catch {
        $Cell.Formula = $Formula
    }
}

function New-DemoWorksheet {
    param(
        [Parameter(Mandatory)] $Workbook,
        [Parameter(Mandatory)] [string] $Name,
        [Parameter(Mandatory)] [int] $Index
    )
    if ($Index -eq 1) {
        $ws = $Workbook.Worksheets.Item(1)
    } else {
        $prev = $Workbook.Worksheets.Item($Workbook.Worksheets.Count)
        $ws = $Workbook.Worksheets.Add([System.Reflection.Missing]::Value, $prev)
    }
    $ws.Name = $Name
    $ws.Cells.Font.Name = "Segoe UI"
    $ws.Cells.Font.Size = 10
    return $ws
}

function Set-DemoBanner {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress,
        [Parameter(Mandatory)] [string] $Title,
        [Parameter(Mandatory)] [string] $Subtitle,
        [switch] $WithBackLink
    )
    $th = $script:ActiveTheme
    $r = $Worksheet.Range($RangeAddress)
    $r.Merge()
    $r.Value2 = $Title
    $r.Font.Name = "Segoe UI"
    $r.Font.Size = 14.5
    $r.Font.Bold = $true
    $r.Font.Color = 0xFFFFFF
    $r.Interior.Color = $th.BannerBg
    $r.VerticalAlignment = -4108 # xlCenter
    $r.RowHeight = 28

    $subRow = $r.Row + 1
    $parts = $r.Address($false, $false).Split(':')
    $subAddr = "$($parts[0] -replace '\d+', $subRow):$($parts[1] -replace '\d+', $subRow)"
    $sr = $Worksheet.Range($subAddr)
    $sr.Merge()
    $sr.Value2 = $Subtitle
    $sr.Font.Name = "Segoe UI"
    $sr.Font.Size = 9.5
    $sr.Font.Italic = $true
    $sr.Font.Color = 0x404040
    $sr.Interior.Color = $th.SubBg
    $sr.RowHeight = 20

    if ($WithBackLink) {
        $backCell = $Worksheet.Range("B1")
        $Worksheet.Rows.Item(1).RowHeight = 18
        $Worksheet.Hyperlinks.Add($backCell, "", "'0_Launcher'!B2", "Return to 0_Launcher Control Panel", "$($script:DemoLeftArrow) Back to 0_Launcher") | Out-Null
        $backCell.Font.Name = "Segoe UI"
        $backCell.Font.Size = 9
        $backCell.Font.Bold = $true
        $backCell.Font.Color = $th.Accent
    }
}

function Add-DemoSheetHyperlink {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $CellAddress,
        [Parameter(Mandatory)] [string] $TargetSheet,
        [string] $DisplayText = "",
        [string] $TargetCell = "B2"
    )
    if ([string]::IsNullOrWhiteSpace($DisplayText)) { $DisplayText = $TargetSheet }
    $cell = $Worksheet.Range($CellAddress)
    $Worksheet.Hyperlinks.Add($cell, "", "'$TargetSheet'!$TargetCell", "Jump to $TargetSheet", $DisplayText) | Out-Null
    $cell.Font.Name = "Segoe UI"
    $cell.Font.Size = 10
    $cell.Font.Bold = $true
    $cell.Font.Color = $script:ActiveTheme.Accent
}

function Set-DemoSection {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress,
        [Parameter(Mandatory)] [string] $Title
    )
    $th = $script:ActiveTheme
    $r = $Worksheet.Range($RangeAddress)
    $r.Merge()
    $r.Value2 = $Title
    $r.Font.Name = "Segoe UI"
    $r.Font.Size = 10.5
    $r.Font.Bold = $true
    $r.Font.Color = $th.SectionFg
    $r.Interior.Color = $th.SectionBg
    $r.Borders.Item(9).LineStyle = 1 # xlEdgeBottom
    $r.Borders.Item(9).Color = $th.Accent
    $r.RowHeight = 22
}

function Set-DemoInput {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress
    )
    $r = $Worksheet.Range($RangeAddress)
    $r.Interior.Color = 0xD9F2FF # Soft cream highlight
    $r.Font.Color = 0x800000     # Dark blue input text
    $r.Borders.LineStyle = 1
    $r.Borders.Color = 0xC0C0C0
}

function Set-DemoDropdown {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $CellAddress,
        [Parameter(Mandatory)] [string[]] $Items,
        [Parameter(Mandatory)] [string] $DefaultValue
    )
    $cell = $Worksheet.Range($CellAddress)
    $cell.NumberFormat = "@"
    $cell.Value2 = $DefaultValue
    Set-DemoInput $Worksheet $CellAddress
    $cell.Validation.Delete()
    # 3 = xlValidateList, 1 = xlValidAlertStop, 1 = xlBetween
    $cell.Validation.Add(3, 1, 1, ($Items -join ","))
    $cell.Validation.IgnoreBlank = $true
    $cell.Validation.InCellDropdown = $true
}

function Set-DemoTableHeader {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress
    )
    $r = $Worksheet.Range($RangeAddress)
    $r.Font.Bold = $true
    $r.Font.Color = 0xFFFFFF
    $r.Interior.Color = $script:ActiveTheme.HeaderBg
    $r.Borders.LineStyle = 1
    $r.Borders.Color = 0xA0A0A0
}

function Set-DemoLabel {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress
    )
    $r = $Worksheet.Range($RangeAddress)
    $r.Font.Bold = $true
    $r.Font.Color = 0x303030
    $r.Interior.Color = 0xF4F4F4
    $r.Borders.LineStyle = 1
    $r.Borders.Color = 0xD0D0D0
}

function Set-DemoKpi {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress
    )
    $r = $Worksheet.Range($RangeAddress)
    $r.Interior.Color = 0xE8F5E9
    $r.Font.Bold = $true
    $r.Font.Color = 0x1B5E20
    $r.Borders.LineStyle = 1
    $r.Borders.Color = 0xA5D6A7
}

function Set-DemoNote {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress,
        [Parameter(Mandatory)] [string] $Text
    )
    $r = $Worksheet.Range($RangeAddress)
    $r.Value2 = $Text
    $r.Font.Italic = $true
    $r.Font.Size = 9
    $r.Font.Color = 0x606060
}

function Set-DemoFormatTable {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $ColKey,
        [Parameter(Mandatory)] [string] $ColFmt,
        [Parameter(Mandatory)] [int] $StartRow,
        [Parameter(Mandatory)] [object[]] $Rows
    )
    $Worksheet.Range("${ColKey}${StartRow}").Value2 = "column"
    $Worksheet.Range("${ColFmt}${StartRow}").Value2 = "format"
    Set-DemoTableHeader $Worksheet "${ColKey}${StartRow}:${ColFmt}${StartRow}"

    $firstData = $StartRow + 1
    $lastData  = $StartRow + $Rows.Length
    $dataRange = $Worksheet.Range("${ColKey}${firstData}:${ColFmt}${lastData}")
    $dataRange.NumberFormat = "@"
    Set-DemoInput $Worksheet "${ColKey}${firstData}:${ColFmt}${lastData}"
    $Worksheet.Range("${ColFmt}${firstData}:${ColFmt}${lastData}").Font.Name = "Consolas"
    $Worksheet.Range("${ColFmt}${firstData}:${ColFmt}${lastData}").Font.Size = 9

    for ($i = 0; $i -lt $Rows.Length; $i++) {
        $r = $firstData + $i
        $Worksheet.Range("${ColKey}$r").Value2 = [string]$Rows[$i][0]
        $Worksheet.Range("${ColFmt}$r").Value2 = [string]$Rows[$i][1]
    }
    return "${ColKey}${StartRow}:${ColFmt}${lastData}"
}

function Set-DemoCodeBlock {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $StartCol,
        [Parameter(Mandatory)] [int] $StartRow,
        [Parameter(Mandatory)] [string] $EndCol,
        [Parameter(Mandatory)] [AllowEmptyString()] [string[]] $Lines,
        [switch] $IsQ
    )
    $th = $script:ActiveTheme
    $endRow = $StartRow + $Lines.Length - 1
    $band = $Worksheet.Range("${StartCol}${StartRow}:${EndCol}${endRow}")
    $band.Interior.Color = if ($IsQ) { $th.QBg } else { $th.RBg }
    $band.Borders.Item(7).LineStyle = 1
    $band.Borders.Item(7).Weight = 3
    $band.Borders.Item(7).Color = $th.Accent
    $band.Borders.Item(8).LineStyle = 1
    $band.Borders.Item(8).Color = 0xD8D2CA
    $band.Borders.Item(9).LineStyle = 1
    $band.Borders.Item(9).Color = 0xD8D2CA
    $band.Borders.Item(10).LineStyle = 1
    $band.Borders.Item(10).Color = 0xD8D2CA

    $codeCol = $Worksheet.Range("${StartCol}${StartRow}:${StartCol}${endRow}")
    $codeCol.NumberFormat = "@"
    $codeCol.Font.Name = "Consolas"
    $codeCol.Font.Size = 9
    $codeCol.Font.Color = 0x2B2520
    $codeCol.HorizontalAlignment = -4131 # xlLeft

    for ($i = 0; $i -lt $Lines.Length; $i++) {
        $Worksheet.Range("${StartCol}$($StartRow + $i)").Value2 = [string]$Lines[$i]
    }
    return "${StartCol}${StartRow}:${StartCol}${endRow}"
}

function Add-DemoDataBars {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress,
        [int] $BarColor = 0xD6822E
    )
    try {
        $rng = $Worksheet.Range($RangeAddress)
        $db = $rng.FormatConditions.AddDatabar()
        $db.BarColor.Color = $BarColor
    } catch { }
}

function Add-DemoColorScale {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress
    )
    try {
        $rng = $Worksheet.Range($RangeAddress)
        $cs = $rng.FormatConditions.AddColorScale(2)
        $cs.ColorScaleCriteria.Item(1).FormatColor.Color = 0xF7F5EE
        $cs.ColorScaleCriteria.Item(2).FormatColor.Color = 0xA5D6A7
    } catch { }
}

function Add-DemoThresholdHighlight {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $RangeAddress,
        [double] $Threshold = 0.05
    )
    try {
        $rng = $Worksheet.Range($RangeAddress)
        # 1 = xlCellValue, 7 = xlGreaterEqual, 6 = xlLess
        $fcOk = $rng.FormatConditions.Add(1, 7, "$Threshold")
        $fcOk.Interior.Color = 0xE8F5E9
        $fcOk.Font.Color = 0x1B5E20
        $fcLow = $rng.FormatConditions.Add(1, 6, "$Threshold")
        $fcLow.Interior.Color = 0xE0E0FF
        $fcLow.Font.Color = 0x1C1CB9
    } catch { }
}

function Add-DemoExcelChart {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $AnchorRange,
        [Parameter(Mandatory)] [string] $DataRange,
        [Parameter(Mandatory)] [string] $Title,
        [int] $ChartType = 4, # 4 = xlLine, 51 = xlColumnClustered, 74 = xlXYScatterLinesNoMarkers
        [string] $XValuesRange = ""
    )
    $anc = $Worksheet.Range($AnchorRange)
    $co = $Worksheet.ChartObjects().Add([double]$anc.Left, [double]$anc.Top, [double]$anc.Width, [double]$anc.Height)
    $ch = $co.Chart
    $ch.ChartType = $ChartType
    $ch.SetSourceData($Worksheet.Range($DataRange))
    if (-not [string]::IsNullOrWhiteSpace($XValuesRange)) {
        for ($i = 1; $i -le $ch.SeriesCollection().Count; $i++) {
            $ch.SeriesCollection($i).XValues = $Worksheet.Range($XValuesRange)
        }
    }
    $ch.HasTitle = $true
    $ch.ChartTitle.Text = $Title
    $ch.ChartTitle.Font.Name = "Segoe UI"
    $ch.ChartTitle.Font.Size = 10
    $ch.ChartTitle.Font.Bold = $true
    $ch.HasLegend = $true
    $ch.Legend.Position = -4160 # xlTop
    $ch.Legend.Font.Size = 8.5
    return $co
}

function Set-DemoColumnWidths {
    param(
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [hashtable] $Widths
    )
    foreach ($col in $Widths.Keys) {
        $Worksheet.Columns.Item([string]$col).ColumnWidth = [double]$Widths[$col]
    }
}

function Assert-DemoCell {
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.List[string]] $Failures,
        [Parameter(Mandatory)] [string] $Label,
        [Parameter(Mandatory)] [bool] $Condition,
        [Parameter(Mandatory)] [string] $Detail
    )
    if (-not $Condition) {
        $Failures.Add("FAIL [$Label]: $Detail")
    }
}

function Assert-DemoPlotShape {
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.List[string]] $Failures,
        [Parameter(Mandatory)] $Worksheet,
        [Parameter(Mandatory)] [string] $Label,
        [Parameter(Mandatory)] [string] $ShapeName
    )
    $ok = $false
    try {
        $shp = $Worksheet.Shapes.Item($ShapeName)
        if ($null -ne $shp -and $shp.Width -gt 80 -and $shp.Height -gt 80) {
            $ok = $true
        }
    } catch { }
    Assert-DemoCell $Failures $Label $ok "Expected embedded ggplot2 plot shape '$ShapeName' on '$($Worksheet.Name)'"
}

function Test-DemoWorkbookErrors {
    param([Parameter(Mandatory)] $Workbook)
    $errors = New-Object 'System.Collections.Generic.List[string]'
    try {
        $extLinks = $Workbook.LinkSources(1)
        if ($null -ne $extLinks) {
            foreach ($lnk in @($extLinks)) {
                if (-not [string]::IsNullOrWhiteSpace("$lnk")) {
                    $errors.Add("External workbook link detected: $lnk")
                }
            }
        }
    } catch { }
    foreach ($ws in $Workbook.Worksheets) {
        $used = $ws.UsedRange
        foreach ($cell in $used.Cells) {
            $t = $cell.Text
            if ($cell.HasFormula -and "$($cell.NumberFormat)" -eq "@") {
                $errors.Add("$($ws.Name)!$($cell.Address($false, $false)) formula cell has Text ('@') NumberFormat")
            }
            if ($t -match '^#(VALUE!|NAME\?|N/A|REF!|NUM!|DIV/0!|SPILL!)' -or $t -match '^#{3,}$' -or (($t -match "^'[a-zA-Z0-9]" -or $t -match '^Error:') -and $cell.HasFormula)) {
                $errors.Add("$($ws.Name)!$($cell.Address($false, $false)) = $t")
            }
        }
    }
    return ,$errors
}
