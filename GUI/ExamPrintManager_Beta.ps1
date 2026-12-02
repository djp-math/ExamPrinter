# Exam Print Manager - Windows PowerShell 5.1
# AI Usage: This file was created by ChatGPT.
# Development build: print submission is disabled for UI testing.
# Run with Launch_ExamPrintManager.bat or Windows PowerShell.
param([string]$PrintPlanPath)

$ErrorActionPreference = 'Stop'
$script:AppPath = $PSCommandPath
# Keep this enabled on the development branch until real-print testing is approved.
$script:TestMode = $true

# The same script runs in a separate PowerShell console when given a plan.
# The plan is JSON data, not executable code.
function Invoke-PrintBatch($Plan) {
    if ($script:TestMode) { throw 'TEST MODE: Actual print submission is disabled.' }
    $Sumatra = [string]$Plan.Sumatra
    $Printer = [string]$Plan.Printer
    $Files = @($Plan.Files)
    $Repetitions = [int]$Plan.Repetitions
    $Delay = [double]$Plan.Delay
    if (-not $Sumatra -or -not (Test-Path -LiteralPath $Sumatra -PathType Leaf)) {
        throw "SumatraPDF not found: $Sumatra"
    }
    if (-not $Printer -or $Printer.Contains('"')) { throw 'Invalid printer name.' }
    if ($Repetitions -lt 1 -or $Repetitions -gt 1000 -or $Delay -lt 0 -or $Delay -gt 60 -or $Files.Count -eq 0) {
        throw 'Invalid print plan.'
    }
    foreach ($File in $Files) {
        if (-not $File -or -not (Test-Path -LiteralPath $File -PathType Leaf) -or [IO.Path]::GetExtension($File) -ne '.pdf') {
            throw "PDF not found or invalid: $File"
        }
    }
    $TotalJobs = $Files.Count * $Repetitions
    if ($TotalJobs -ne [int]$Plan.Jobs) { throw 'Print plan job count does not match its sequence.' }
    Write-Host ''
    Write-Host "Complete packets: $($Plan.Exams)"
    Write-Host "Total print jobs: $TotalJobs"
    Write-Host "Printer: $Printer"
    Write-Host "Delay between jobs: $Delay seconds"
    Write-Host 'Leave Exam Print Manager and all associated PowerShell windows open during submission. Minimizing is fine.'
    Write-Host ''
    $JobNumber = 0
    $clock = [System.Diagnostics.Stopwatch]::StartNew()
    for ($i = 0; $i -lt $Repetitions; $i++) {
        foreach ($FilePath in $Files) {
            $File = [IO.Path]::GetFileName($FilePath)
            $JobNumber++
            Write-Host "$(Get-Date -Format 'HH:mm:ss') [$JobNumber/$TotalJobs] Submitting: $File" -ForegroundColor Cyan
            # Wait only for SumatraPDF, not its descendant processes.
            $Process = Start-Process -FilePath $Sumatra `
                -ArgumentList "-print-to `"$Printer`" -print-settings `"1x,duplexlong,monochrome`" `"$FilePath`"" `
                -PassThru -ErrorAction Stop
            try {
                Write-Host "SumatraPDF started (PID: $($Process.Id))"
                $Process.WaitForExit()
                Write-Host "SumatraPDF exited (Code: $($Process.ExitCode))"
                if ($Process.ExitCode -ne 0) { throw "Printing failed at job $JobNumber of ${TotalJobs}: $File" }
            } finally { $Process.Dispose() }
            if ($Delay -gt 0) { Start-Sleep -Milliseconds ([int][Math]::Round($Delay * 1000)) }
        }
    }
    $clock.Stop()
    Write-Host ''
    Write-Host 'All print jobs submitted to the Windows print system.' -ForegroundColor Green
    Write-Host "Elapsed submission time: $($clock.Elapsed.ToString('hh\:mm\:ss'))"
    Write-Host 'Before release, wait for PaperCut notifications to stop and verify the expected held-job count. Remain near the printer during printing; check completeness, order and stapling. Submission does not guarantee physical printing.'
}

# Simulation deliberately has no printer or SumatraPDF calls.
function Invoke-SimulatedPrintBatch($Plan) {
    $Files = @($Plan.Files)
    $Repetitions = [int]$Plan.Repetitions
    $Delay = [double]$Plan.Delay
    if ($Repetitions -lt 1 -or $Repetitions -gt 1000 -or $Delay -lt 0 -or $Delay -gt 60 -or $Files.Count -eq 0) {
        throw 'Invalid simulation plan.'
    }
    $TotalJobs = $Files.Count * $Repetitions
    if ($TotalJobs -ne [int]$Plan.Jobs) { throw 'Simulation job count does not match its sequence.' }
    Write-Host ''
    Write-Host 'TEST MODE - SIMULATED SUBMISSION ONLY' -ForegroundColor Yellow
    Write-Host 'No print jobs will be submitted. SumatraPDF will not be launched.'
    Write-Host "Complete packets: $($Plan.Exams)"
    Write-Host "Total planned print jobs: $TotalJobs"
    Write-Host "Printer (not contacted): $($Plan.Printer)"
    Write-Host "Delay between simulated jobs: $Delay seconds"
    Write-Host ''
    $JobNumber = 0
    $clock = [System.Diagnostics.Stopwatch]::StartNew()
    for ($i = 0; $i -lt $Repetitions; $i++) {
        foreach ($FilePath in $Files) {
            $File = [IO.Path]::GetFileName([string]$FilePath)
            $JobNumber++
            Write-Host "$(Get-Date -Format 'HH:mm:ss') [$JobNumber/$TotalJobs] Submitting (SIMULATED): $File" -ForegroundColor Cyan
            if ($Delay -gt 0) { Start-Sleep -Milliseconds ([int][Math]::Round($Delay * 1000)) }
        }
    }
    $clock.Stop()
    Write-Host ''
    Write-Host "Simulation complete: $JobNumber of $TotalJobs planned jobs." -ForegroundColor Green
    Write-Host "Elapsed simulation time: $($clock.Elapsed.ToString('hh\:mm\:ss'))"
    Write-Host 'No print jobs were submitted.' -ForegroundColor Yellow
}

if ($PSBoundParameters.ContainsKey('PrintPlanPath')) {
    $result = 0
    try {
        $batch = Get-Content -LiteralPath $PrintPlanPath -Raw | ConvertFrom-Json
        if ($script:TestMode) { Invoke-SimulatedPrintBatch $batch }
        else { Invoke-PrintBatch $batch }
    } catch {
        $result = 1
        if ($script:TestMode) {
            Write-Host "SIMULATION STOPPED: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host 'No print jobs were submitted.'
        } else {
            Write-Host "PRINT BATCH STOPPED: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host 'Some jobs may already be held or printed. Check the queue and physical output before retrying to avoid duplicates.'
        }
    }
    Write-Host ''
    [void](Read-Host 'Press Enter to return to Exam Print Manager')
    exit $result
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:FRCount = 2
$script:MCCount = 4
$script:Documents = @{}
$script:Extras = @(
    [pscustomobject]@{ Key = 'Bubble'; Label = 'Bubble sheet' }
    [pscustomobject]@{ Key = 'Formula'; Label = 'Formula sheet' }
    [pscustomobject]@{ Key = 'Scratch'; Label = 'Scratch paper' }
)
$script:PreferredPrinter = '\\papercut.clemson.edu\EmployeePrinting'
$script:Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'

function New-Label($Parent, [string]$Text, [int]$X, [int]$Y, [int]$W, [int]$H = 24) {
    $c = New-Object System.Windows.Forms.Label
    $c.Text = $Text
    $c.SetBounds($X, $Y, $W, $H)
    $Parent.Controls.Add($c)
    return $c
}
function New-Button($Parent, [string]$Text, [int]$X, [int]$Y, [int]$W, [int]$H = 30) {
    $c = New-Object System.Windows.Forms.Button
    $c.Text = $Text
    $c.SetBounds($X, $Y, $W, $H)
    $Parent.Controls.Add($c)
    return $c
}
function New-Grid($Parent, [int]$X, [int]$Y, [int]$W, [int]$H) {
    $g = New-Object System.Windows.Forms.DataGridView
    $g.SetBounds($X, $Y, $W, $H)
    $g.AllowUserToAddRows = $false
    $g.AllowUserToDeleteRows = $false
    $g.AllowUserToResizeRows = $false
    $g.AllowUserToOrderColumns = $false
    $g.RowHeadersVisible = $false
    $g.MultiSelect = $false
    $g.SelectionMode = 'FullRowSelect'
    $g.BackgroundColor = [System.Drawing.SystemColors]::Window
    $g.BorderStyle = 'FixedSingle'
    $g.RowTemplate.Height = 27
    $g.AutoSizeColumnsMode = 'None'
    $Parent.Controls.Add($g)
    return ,$g
}
function Add-TextColumn($Grid, [string]$Name, [string]$Header, [int]$Width, [bool]$ReadOnly = $true, [bool]$Fill = $false) {
    $c = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $c.Name = $Name
    $c.HeaderText = $Header
    $c.Width = $Width
    $c.ReadOnly = $ReadOnly
    $c.SortMode = 'NotSortable'
    if ($Fill) { $c.AutoSizeMode = 'Fill' }
    [void]$Grid.Columns.Add($c)
}
function Show-Notice([string]$Text, [string]$Title = 'Exam Print Manager', [string]$Icon = 'Information') {
    [void][System.Windows.Forms.MessageBox]::Show($script:Form, $Text, $Title, 'OK', $Icon)
}
function Choose-File([string]$Filter, [string]$Current = '') {
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Filter = $Filter
    $d.CheckFileExists = $true
    if ($Current -and (Test-Path -LiteralPath $Current -PathType Leaf)) { $d.FileName = $Current }
    try {
        if ($d.ShowDialog($script:Form) -eq 'OK') { return $d.FileName }
    } finally { $d.Dispose() }
    return $null
}
function Get-MCLetters {
    for ($j = 0; $j -lt $script:MCCount; $j++) { [string]$script:Alphabet[$j] }
}
function Read-DocumentGrid {
    [void]$script:DocGrid.EndEdit()
    foreach ($row in $script:DocGrid.Rows) {
        $key = [string]$row.Tag
        $script:Documents[$key] = [pscustomobject]@{
            Path = ([string]$row.Cells['Path'].Value).Trim()
            Enabled = [bool]$row.Cells['Use'].Value
        }
    }
}
function Add-DocumentRow([string]$Key, [string]$Label, [bool]$Optional) {
    if (-not $script:Documents.ContainsKey($Key)) {
        $script:Documents[$Key] = [pscustomobject]@{ Path = ''; Enabled = $true }
    }
    $data = $script:Documents[$Key]
    $r = $script:DocGrid.Rows[$script:DocGrid.Rows.Add()]
    $r.Tag = $Key
    $r.Cells['Use'].Value = if ($Optional) { [bool]$data.Enabled } else { $true }
    $r.Cells['Use'].ReadOnly = -not $Optional
    $r.Cells['Label'].Value = $Label
    $r.Cells['Path'].Value = [string]$data.Path
}
function Build-Documents {
    $script:DocGrid.Rows.Clear()
    foreach ($extra in $script:Extras) { Add-DocumentRow $extra.Key $extra.Label $true }
    for ($j = 1; $j -le $script:FRCount; $j++) { Add-DocumentRow "FR$j" "FR Version $j" $false }
    foreach ($letter in (Get-MCLetters)) { Add-DocumentRow "MC$letter" "MC Version $letter" $false }
}
function Read-Sequence {
    [void]$script:SeqGrid.EndEdit()
    foreach ($row in $script:SeqGrid.Rows) {
        $fr = [string]$row.Cells['FR'].Value
        $mc = [string]$row.Cells['MC'].Value
        if (-not $fr -or -not $mc) { throw 'Every combination row needs both an FR and an MC version.' }
        [pscustomobject]@{ FR = [int]$fr; MC = $mc }
    }
}
function Build-Sequence([object[]]$Pairs = @()) {
    $script:SeqGrid.Rows.Clear()
    $script:SeqGrid.Columns['FR'].Items.Clear()
    $script:SeqGrid.Columns['MC'].Items.Clear()
    for ($j = 1; $j -le $script:FRCount; $j++) { [void]$script:SeqGrid.Columns['FR'].Items.Add([string]$j) }
    foreach ($letter in (Get-MCLetters)) { [void]$script:SeqGrid.Columns['MC'].Items.Add($letter) }
    foreach ($p in $Pairs) {
        if ([int]$p.FR -lt 1 -or [int]$p.FR -gt $script:FRCount -or ([string]$p.MC -cnotin @(Get-MCLetters))) { continue }
        $r = $script:SeqGrid.Rows[$script:SeqGrid.Rows.Add()]
        $r.Cells['Number'].Value = $r.Index + 1
        $r.Cells['FR'].Value = [string]$p.FR
        $r.Cells['MC'].Value = [string]$p.MC
    }
    $script:SeqGrid.ClearSelection()
}
function Get-AllPairs {
    # Preserve the tested 2-FR / 4-MC ordering by default.
    if ($script:FRCount -eq 2 -and $script:MCCount -eq 4) {
        foreach ($s in @('1,A','2,B','1,C','2,D','1,B','2,A','1,D','2,C')) {
            $v = $s.Split(',')
            [pscustomobject]@{ FR = [int]$v[0]; MC = $v[1] }
        }
    } else {
        # Every FR appears with every MC exactly once. Adjacent repeats
        # are possible for some version counts; the order can be edited.
        for ($offset = 0; $offset -lt $script:MCCount; $offset++) {
            for ($j = 0; $j -lt $script:FRCount; $j++) {
                [pscustomobject]@{ FR = $j + 1; MC = [string]$script:Alphabet[(($offset + $j) % $script:MCCount)] }
            }
        }
    }
}
function Apply-VersionCounts {
    Read-DocumentGrid
    $pairs = @(Read-Sequence)
    $script:FRCount = [int]$script:FRInput.Value
    $script:MCCount = [int]$script:MCInput.Value
    Build-Documents
    Build-Sequence $pairs
    $script:CountLabel.Text = "Applied: $script:FRCount FR / $script:MCCount MC versions"
    Clear-Preview
}
function Select-SequenceRow([int]$Index) {
    if ($Index -ge 0 -and $Index -lt $script:SeqGrid.Rows.Count) {
        $script:SeqGrid.CurrentCell = $script:SeqGrid.Rows[$Index].Cells['FR']
        $script:SeqGrid.Rows[$Index].Selected = $true
    }
}
function Move-Combination([int]$Step) {
    if ($null -eq $script:SeqGrid.CurrentRow) { return }
    $i = $script:SeqGrid.CurrentRow.Index
    $pairs = @(Read-Sequence)
    $j = $i + $Step
    if ($j -lt 0 -or $j -ge $pairs.Count) { return }
    $tmp = $pairs[$i]; $pairs[$i] = $pairs[$j]; $pairs[$j] = $tmp
    Build-Sequence $pairs
    Select-SequenceRow $j
    Clear-Preview
}
function Clear-Preview {
    if ($null -ne $script:PreviewGrid) {
        $script:PreviewGrid.Rows.Clear()
        $script:CopyGrid.Rows.Clear()
        $script:SummaryLabel.Text = 'Click Preview print sequence to calculate this batch.'
        $script:WarningsBox.Text = ''
    }
}
function Get-PrintPlan {
    if ([int]$script:FRInput.Value -ne $script:FRCount -or [int]$script:MCInput.Value -ne $script:MCCount) {
        throw 'Apply the changed version counts on the Documents & Printer tab first.'
    }
    Read-DocumentGrid
    $pairs = @(Read-Sequence)
    if ($pairs.Count -eq 0) { throw 'Add at least one FR/MC combination on the Version Sequence tab.' }
    $reps = [int]$script:RepInput.Value
    $delay = [double]$script:DelayInput.Value
    $counts = [ordered]@{}
    $labels = @{}
    $cycle = New-Object 'System.Collections.Generic.List[object]'
    $fileSequence = New-Object 'System.Collections.Generic.List[string]'
    $enabledExtras = @($script:Extras | Where-Object { $script:Documents[$_.Key].Enabled })
    foreach ($extra in $enabledExtras) { $labels[$extra.Key] = $extra.Label }
    for ($j = 1; $j -le $script:FRCount; $j++) { $labels["FR$j"] = "FR Version $j" }
    foreach ($letter in (Get-MCLetters)) { $labels["MC$letter"] = "MC Version $letter" }
    $seen = @{}
    foreach ($p in $pairs) {
        $pairKey = "$($p.FR),$($p.MC)"
        if (-not $seen.ContainsKey($pairKey)) { $seen[$pairKey] = 0 }
        $seen[$pairKey]++
        $keys = @($enabledExtras | ForEach-Object { $_.Key }) + @("FR$($p.FR)", "MC$($p.MC)")
        $order = @()
        foreach ($key in $keys) {
            if (-not $counts.Contains($key)) { $counts[$key] = 0 }
            $counts[$key] += $reps
            $order += $labels[$key]
            $fileSequence.Add([string]$script:Documents[$key].Path)
        }
        $cycle.Add([pscustomobject]@{ FR = $p.FR; MC = $p.MC; Order = ($order -join '  >  ') })
    }
    $warnings = New-Object 'System.Collections.Generic.List[string]'
    $missing = $script:FRCount * $script:MCCount - $seen.Count
    $duplicates = $pairs.Count - $seen.Count
    if ($missing -or $duplicates) { $warnings.Add("Combination check: $missing missing; $duplicates duplicate entries. Intentional duplicates are allowed.") }
    else { $warnings.Add("All $($seen.Count) possible combinations are represented exactly once per cycle.") }
    $sumatra = $script:SumatraInput.Text.Trim()
    if (-not $sumatra -or -not (Test-Path -LiteralPath $sumatra -PathType Leaf)) { $warnings.Add('SumatraPDF executable is not selected or was not found.') }
    $printer = $script:PrinterInput.Text.Trim()
    if (-not $printer) { $warnings.Add('No printer specified.') }
    elseif ($printer -notin $script:InstalledPrinters) { $warnings.Add('Printer name is not in the Windows installed-printer list. Verify the queue name before submitting.') }
    $copies = New-Object 'System.Collections.Generic.List[object]'
    foreach ($key in $counts.Keys) {
        $path = [string]$script:Documents[$key].Path
        $status = if (-not $path) { 'Not selected' } elseif (Test-Path -LiteralPath $path -PathType Leaf) { 'Found' } else { 'Not found' }
        if ($status -ne 'Found') { $warnings.Add("$($labels[$key]): $status") }
        $copies.Add([pscustomobject]@{ Label = $labels[$key]; Count = $counts[$key]; Path = $path; Status = $status })
    }
    $jobCount = $pairs.Count * (2 + $enabledExtras.Count) * $reps
    if ($jobCount -gt 80) { $warnings.Add('Large batch: consider smaller batches (80 jobs or fewer). One 200-job release stopped unexpectedly; the cause is unknown.') }
    return [pscustomobject]@{
        Cycle = $cycle.ToArray(); Copies = $copies.ToArray(); Warnings = $warnings.ToArray()
        Jobs = $jobCount; Exams = $pairs.Count * $reps; Repetitions = $reps
        JobsPerCycle = $pairs.Count * (2 + $enabledExtras.Count); Delay = $delay
        Printer = $printer; Sumatra = $sumatra; Files = $fileSequence.ToArray()
    }
}
function Show-Preview($Plan) {
    $script:PreviewGrid.Rows.Clear()
    $script:CopyGrid.Rows.Clear()
    for ($j = 0; $j -lt $Plan.Cycle.Count; $j++) {
        [void]$script:PreviewGrid.Rows.Add(@([string]($j + 1), [string]$Plan.Cycle[$j].FR, [string]$Plan.Cycle[$j].MC, [string]$Plan.Cycle[$j].Order))
    }
    foreach ($c in $Plan.Copies) { [void]$script:CopyGrid.Rows.Add(@($c.Label, [string]$c.Count, $c.Status, $c.Path)) }
    $estimate = [Math]::Round(($Plan.Jobs * (3.825 + $Plan.Delay)) / 60, 1)
    $script:SummaryLabel.Text = "$($Plan.Exams) complete packets    |    $($Plan.Jobs) print jobs    |    $($Plan.Repetitions) repetitions`r`nOne cycle: $($Plan.JobsPerCycle) jobs. Delay: $($Plan.Delay) s. Repeat the displayed order for every cycle.`r`nRough submission estimate: $estimate min (based on earlier exam batches)."
    $script:WarningsBox.Text = $Plan.Warnings -join [Environment]::NewLine
    $script:Tabs.SelectedTab = $script:PreviewTab
}
function Save-Configuration {
    if ([int]$script:FRInput.Value -ne $script:FRCount -or [int]$script:MCInput.Value -ne $script:MCCount) { throw 'Apply the version counts before saving.' }
    Read-DocumentGrid
    $docs = [ordered]@{}
    foreach ($row in $script:DocGrid.Rows) { $docs[[string]$row.Tag] = $script:Documents[[string]$row.Tag] }
    $data = [ordered]@{
        Schema = 1; FRCount = $script:FRCount; MCCount = $script:MCCount
        Sumatra = $script:SumatraInput.Text; Printer = $script:PrinterInput.Text
        Repetitions = [int]$script:RepInput.Value; Delay = [double]$script:DelayInput.Value
        Documents = $docs; Pairs = @(Read-Sequence)
    }
    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Filter = 'Exam configuration (*.json)|*.json'
    $dialog.FileName = 'ExamPrintSettings.json'
    try {
        if ($dialog.ShowDialog($script:Form) -eq 'OK') {
            $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $dialog.FileName -Encoding UTF8 -ErrorAction Stop
            Show-Notice 'Configuration saved. It contains file paths and settings, not PDF contents.'
        }
    } finally { $dialog.Dispose() }
}
function Load-Configuration {
    $path = Choose-File 'Exam configuration (*.json)|*.json'
    if (-not $path) { return }
    $data = Get-Content -LiteralPath $path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    if ($data.Schema -ne 1) { throw 'Unsupported configuration format.' }
    $f = [int]$data.FRCount; $m = [int]$data.MCCount
    $rep = [int]$data.Repetitions; $delay = [decimal]$data.Delay
    if ($f -lt 1 -or $f -gt $script:FRInput.Maximum -or $m -lt 1 -or $m -gt $script:MCInput.Maximum -or $rep -lt 1 -or $rep -gt $script:RepInput.Maximum -or $delay -lt 0 -or $delay -gt $script:DelayInput.Maximum) { throw 'Configuration contains an out-of-range setting.' }
    $pairs = @($data.Pairs | Where-Object { $null -ne $_ })
    foreach ($p in $pairs) {
        if ([int]$p.FR -lt 1 -or [int]$p.FR -gt $f -or ([string]$p.MC -cnotin @($script:Alphabet.Substring(0,$m).ToCharArray() | ForEach-Object { [string]$_ }))) { throw 'Configuration contains an invalid FR/MC combination.' }
    }
    $docs = @{}
    foreach ($prop in $data.Documents.PSObject.Properties) {
        $docs[$prop.Name] = [pscustomobject]@{ Path = [string]$prop.Value.Path; Enabled = [bool]$prop.Value.Enabled }
    }
    $script:Documents = $docs
    $script:FRCount = $f; $script:MCCount = $m
    $script:FRInput.Value = $f; $script:MCInput.Value = $m
    $script:RepInput.Value = $rep; $script:DelayInput.Value = $delay
    $script:SumatraInput.Text = [string]$data.Sumatra
    $script:PrinterInput.Text = [string]$data.Printer
    Build-Documents
    Build-Sequence $pairs
    $script:CountLabel.Text = "Applied: $f FR / $m MC versions"
    Clear-Preview
    $script:Tabs.SelectedIndex = 0
}

# -------------------- Window and controls --------------------
$script:Form = New-Object System.Windows.Forms.Form
$script:Form.Text = if ($script:TestMode) { 'Exam Print Manager - TEST MODE' } else { 'Exam Print Manager' }
$script:Form.ClientSize = New-Object System.Drawing.Size(940, 690)
$script:Form.StartPosition = 'CenterScreen'
$script:Form.FormBorderStyle = 'Sizable'
$script:Form.MaximizeBox = $true
$script:Form.MinimizeBox = $true
$script:Form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$script:Form.AutoScaleDimensions = New-Object System.Drawing.SizeF(96, 96)
$script:Form.AutoScaleMode = 'Dpi'

$heading = New-Label $script:Form 'Exam Print Manager' 15 10 500 30
$heading.Font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$modeText = if ($script:TestMode) { 'TEST MODE: No print jobs will be submitted.' } else { 'Preview, confirm, and submit separate print jobs.' }
$mode = New-Label $script:Form $modeText 15 45 570 24
$load = New-Button $script:Form 'Load settings...' 660 15 125
$save = New-Button $script:Form 'Save settings...' 795 15 125

$script:Tabs = New-Object System.Windows.Forms.TabControl
$script:Tabs.SetBounds(12, 72, 916, 606)
$script:Tabs.Anchor = 'Top, Bottom, Left, Right'
$script:Form.Controls.Add($script:Tabs)
$docsTab = New-Object System.Windows.Forms.TabPage
$docsTab.Text = '1. Documents and Printer'
$seqTab = New-Object System.Windows.Forms.TabPage
$seqTab.Text = '2. Version Sequence'
$script:PreviewTab = New-Object System.Windows.Forms.TabPage
$script:PreviewTab.Text = '3. Preview and Print'
$script:Tabs.TabPages.AddRange(@($docsTab, $seqTab, $script:PreviewTab))
foreach ($tab in $script:Tabs.TabPages) {
    $tab.UseVisualStyleBackColor = $true
    $tab.AutoScroll = $true
}
# On small or scaled displays, fit the window within the working area.
# Tab pages scroll if their controls do not fit.
$script:Form.Add_Shown({
    $area = [System.Windows.Forms.Screen]::FromControl($script:Form).WorkingArea
    $script:Form.Width = [Math]::Min($script:Form.Width, $area.Width)
    $script:Form.Height = [Math]::Min($script:Form.Height, $area.Height)
    $script:Form.Left = $area.Left + [int](($area.Width - $script:Form.Width) / 2)
    $script:Form.Top = $area.Top + [int](($area.Height - $script:Form.Height) / 2)
})

# Tab 1: printer / documents
[void](New-Label $docsTab 'SumatraPDF executable:' 12 14 165)
$script:SumatraInput = New-Object System.Windows.Forms.TextBox
$script:SumatraInput.SetBounds(180, 12, 590, 25)
$docsTab.Controls.Add($script:SumatraInput)
$browseSumatra = New-Button $docsTab 'Browse...' 780 9 105
# If the portable executable is beside the script, prefill it.
$localSumatra = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'SumatraPDF*.exe' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
if ($localSumatra.Count) { $script:SumatraInput.Text = $localSumatra[0].FullName }
[void](New-Label $docsTab 'Windows printer:' 12 48 165)
$script:PrinterInput = New-Object System.Windows.Forms.ComboBox
$script:PrinterInput.SetBounds(180, 44, 705, 26)
$script:PrinterInput.DropDownStyle = 'DropDown'
$docsTab.Controls.Add($script:PrinterInput)
$script:InstalledPrinters = @()
try {
    $script:InstalledPrinters = @([System.Drawing.Printing.PrinterSettings]::InstalledPrinters | ForEach-Object { [string]$_ })
    foreach ($p in $script:InstalledPrinters) { [void]$script:PrinterInput.Items.Add($p) }
} catch { }
if ($script:PreferredPrinter -notin $script:InstalledPrinters) { [void]$script:PrinterInput.Items.Add($script:PreferredPrinter) }
$script:PrinterInput.Text = $script:PreferredPrinter
[void](New-Label $docsTab 'FR versions:' 12 87 86)
$script:FRInput = New-Object System.Windows.Forms.NumericUpDown
$script:FRInput.SetBounds(100, 84, 62, 25); $script:FRInput.Minimum = 1; $script:FRInput.Maximum = 26; $script:FRInput.Value = 2
$docsTab.Controls.Add($script:FRInput)
[void](New-Label $docsTab 'MC versions:' 186 87 95)
$script:MCInput = New-Object System.Windows.Forms.NumericUpDown
$script:MCInput.SetBounds(280, 84, 62, 25); $script:MCInput.Minimum = 1; $script:MCInput.Maximum = 26; $script:MCInput.Value = 4
$docsTab.Controls.Add($script:MCInput)
$apply = New-Button $docsTab 'Apply version counts' 359 80 160
$script:CountLabel = New-Label $docsTab 'Applied: 2 FR / 4 MC versions' 535 87 345
[void](New-Label $docsTab 'Select a PDF for each document. Uncheck supplementary sheets to omit them.' 12 123 870)
$script:DocGrid = New-Grid $docsTab 12 150 873 318
$useColumn = New-Object System.Windows.Forms.DataGridViewCheckBoxColumn
$useColumn.Name = 'Use'; $useColumn.HeaderText = 'Use'; $useColumn.Width = 45; $useColumn.SortMode = 'NotSortable'
[void]$script:DocGrid.Columns.Add($useColumn)
Add-TextColumn $script:DocGrid 'Label' 'Document' 155
Add-TextColumn $script:DocGrid 'Path' 'PDF file path (editable)' 500 $false $true
$browseColumn = New-Object System.Windows.Forms.DataGridViewButtonColumn
$browseColumn.Name = 'Browse'; $browseColumn.HeaderText = ''; $browseColumn.Text = 'Browse...'; $browseColumn.UseColumnTextForButtonValue = $true; $browseColumn.Width = 95; $browseColumn.SortMode = 'NotSortable'
[void]$script:DocGrid.Columns.Add($browseColumn)
[void](New-Label $docsTab 'Set stapling in Windows printer preferences. Jobs request one copy, black-and-white, long-edge duplex.' 12 478 870 29)
$next1 = New-Button $docsTab 'Next: Version Sequence >' 660 511 225 36

# Tab 2: version sequence
[void](New-Label $seqTab 'Each row is one complete packet. Arrange the combinations in the desired submission order.' 12 13 875)
$script:SeqGrid = New-Grid $seqTab 12 43 660 420
Add-TextColumn $script:SeqGrid 'Number' 'Packet' 70
foreach ($name in @('FR','MC')) {
    $c = New-Object System.Windows.Forms.DataGridViewComboBoxColumn
    $c.Name = $name; $c.HeaderText = "$name version"; $c.AutoSizeMode = 'Fill'; $c.SortMode = 'NotSortable'
    [void]$script:SeqGrid.Columns.Add($c)
}
$add = New-Button $seqTab '+ Add new combination' 687 43 198 32
$up = New-Button $seqTab 'Move selected up' 687 83 198
$down = New-Button $seqTab 'Move selected down' 687 120 198
$remove = New-Button $seqTab 'Remove selected' 687 157 198
$generate = New-Button $seqTab 'Auto-generate combinations' 687 211 198 37
$clear = New-Button $seqTab 'Clear sequence' 687 256 198
$check = New-Button $seqTab 'Check combinations' 687 309 198
[void](New-Label $seqTab 'Tip: Auto-generate creates every possible pairing once. You can then edit or reorder the rows.' 687 353 198 125)
[void](New-Label $seqTab 'The sequence repeats as a whole. Duplicate combinations are allowed if intentional.' 12 475 875 30)
$next2 = New-Button $seqTab 'Next: Preview and Print >' 660 511 225 36

# Tab 3: preview and print
[void](New-Label $script:PreviewTab 'Repetitions:' 12 15 90)
$script:RepInput = New-Object System.Windows.Forms.NumericUpDown
$script:RepInput.SetBounds(102, 12, 75, 25); $script:RepInput.Minimum = 1; $script:RepInput.Maximum = 1000; $script:RepInput.Value = 1
$script:PreviewTab.Controls.Add($script:RepInput)
[void](New-Label $script:PreviewTab 'Delay (seconds):' 200 15 115)
$script:DelayInput = New-Object System.Windows.Forms.NumericUpDown
$script:DelayInput.SetBounds(315, 12, 85, 25); $script:DelayInput.Minimum = 0; $script:DelayInput.Maximum = 60; $script:DelayInput.DecimalPlaces = 2; $script:DelayInput.Increment = [decimal]0.25
$script:PreviewTab.Controls.Add($script:DelayInput)
$preview = New-Button $script:PreviewTab 'Preview print sequence' 440 8 210 32
$printText = if ($script:TestMode) { 'Simulate print submission...' } else { 'Submit print jobs...' }
$print = New-Button $script:PreviewTab $printText 665 8 220 32
$print.ForeColor = [System.Drawing.Color]::DarkRed
$script:SummaryLabel = New-Label $script:PreviewTab 'Click Preview print sequence to calculate this batch.' 12 49 875 65
$script:SummaryLabel.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
[void](New-Label $script:PreviewTab 'Submission order - one complete cycle' 12 116 870)
$script:PreviewGrid = New-Grid $script:PreviewTab 12 140 873 148
Add-TextColumn $script:PreviewGrid 'Exam' 'Packet' 60
Add-TextColumn $script:PreviewGrid 'FR' 'FR' 55
Add-TextColumn $script:PreviewGrid 'MC' 'MC' 55
Add-TextColumn $script:PreviewGrid 'Order' 'Job order (left to right)' 600 $true $true
$script:PreviewGrid.ReadOnly = $true
[void](New-Label $script:PreviewTab 'Document totals for the entire batch' 12 296 870)
$script:CopyGrid = New-Grid $script:PreviewTab 12 319 873 128
Add-TextColumn $script:CopyGrid 'Document' 'Document' 165
Add-TextColumn $script:CopyGrid 'Copies' 'Copies' 70
Add-TextColumn $script:CopyGrid 'Status' 'File status' 105
Add-TextColumn $script:CopyGrid 'Path' 'PDF path' 500 $true $true
$script:CopyGrid.ReadOnly = $true
[void](New-Label $script:PreviewTab 'Validation and warnings (refresh using Preview)' 12 455 870)
$script:WarningsBox = New-Object System.Windows.Forms.TextBox
$script:WarningsBox.SetBounds(12, 478, 873, 70)
$script:WarningsBox.Multiline = $true; $script:WarningsBox.ReadOnly = $true; $script:WarningsBox.ScrollBars = 'Vertical'
$script:PreviewTab.Controls.Add($script:WarningsBox)

# -------------------- Events --------------------
$browseSumatra.Add_Click({ $p = Choose-File 'Executable (*.exe)|*.exe' $script:SumatraInput.Text; if ($p) { $script:SumatraInput.Text = $p; Clear-Preview } })
$script:DocGrid.Add_CellContentClick({
    param($sender, $e)
    if ($e.RowIndex -ge 0 -and $e.ColumnIndex -ge 0 -and $sender.Columns[$e.ColumnIndex].Name -eq 'Browse') {
        $row = $sender.Rows[$e.RowIndex]
        $path = Choose-File 'PDF documents (*.pdf)|*.pdf' ([string]$row.Cells['Path'].Value)
        if ($path) { $row.Cells['Path'].Value = $path; Clear-Preview }
    }
})
$script:DocGrid.Add_CurrentCellDirtyStateChanged({ if ($script:DocGrid.IsCurrentCellDirty -and $script:DocGrid.CurrentCell -is [System.Windows.Forms.DataGridViewCheckBoxCell]) { [void]$script:DocGrid.CommitEdit('Commit') } })
$script:SeqGrid.Add_CurrentCellDirtyStateChanged({ if ($script:SeqGrid.IsCurrentCellDirty) { [void]$script:SeqGrid.CommitEdit('Commit') } })
$apply.Add_Click({ try { Apply-VersionCounts } catch { Show-Notice $_.Exception.Message 'Cannot apply version counts' 'Warning' } })
$next1.Add_Click({ $script:Tabs.SelectedIndex = 1 })
$next2.Add_Click({ $script:Tabs.SelectedIndex = 2 })
$generate.Add_Click({
    if ($script:SeqGrid.Rows.Count -gt 0 -and [System.Windows.Forms.MessageBox]::Show($script:Form, 'Replace the current sequence with all possible combinations?', 'Auto-generate', 'YesNo', 'Question') -ne 'Yes') { return }
    Build-Sequence @(Get-AllPairs)
    Clear-Preview
})
$add.Add_Click({
    $pairs = @(Read-Sequence)
    $used = @{}
    foreach ($p in $pairs) { $used["$($p.FR),$($p.MC)"] = $true }
    $next = $null
    foreach ($candidate in (Get-AllPairs)) {
        if (-not $used.ContainsKey("$($candidate.FR),$($candidate.MC)")) { $next = $candidate; break }
    }
    if ($null -eq $next) { $next = [pscustomobject]@{ FR = 1; MC = 'A' } }
    Build-Sequence ($pairs + @($next))
    Select-SequenceRow ($script:SeqGrid.Rows.Count - 1)
    Clear-Preview
})
$up.Add_Click({ Move-Combination -1 })
$down.Add_Click({ Move-Combination 1 })
$remove.Add_Click({
    if ($null -eq $script:SeqGrid.CurrentRow) { return }
    $i = $script:SeqGrid.CurrentRow.Index
    $pairs = @(Read-Sequence)
    $remaining = @(for ($j = 0; $j -lt $pairs.Count; $j++) { if ($j -ne $i) { $pairs[$j] } })
    Build-Sequence $remaining
    Select-SequenceRow ([Math]::Min($i, $remaining.Count - 1))
    Clear-Preview
})
$clear.Add_Click({
    if ([System.Windows.Forms.MessageBox]::Show($script:Form, 'Clear all combinations?', 'Clear sequence', 'YesNo', 'Question') -eq 'Yes') { Build-Sequence @(); Clear-Preview }
})
$check.Add_Click({
    $pairs = @(Read-Sequence)
    $unique = @($pairs | ForEach-Object { "$($_.FR),$($_.MC)" } | Sort-Object -Unique).Count
    $missing = $script:FRCount * $script:MCCount - $unique
    $dups = $pairs.Count - $unique
    Show-Notice "Sequence rows: $($pairs.Count)`r`nUnique combinations: $unique`r`nMissing combinations: $missing`r`nDuplicate entries: $dups" 'Combination check'
})
$preview.Add_Click({ try { Show-Preview (Get-PrintPlan) } catch { Show-Notice $_.Exception.Message 'Cannot preview' 'Warning' } })
$print.Add_Click({
    $planPath = $null
    $console = $null
    try {
        $plan = Get-PrintPlan
        Show-Preview $plan
        # Hard validation before any jobs can be sent. Resolve paths so the
        # worker uses the exact same files even in a different working folder.
        if (-not $plan.Sumatra -or -not (Test-Path -LiteralPath $plan.Sumatra -PathType Leaf) -or [IO.Path]::GetExtension($plan.Sumatra) -ne '.exe') {
            throw 'Select a valid SumatraPDF executable first.'
        }
        if (-not $plan.Printer -or $plan.Printer.Contains('"')) { throw 'Select or enter a valid printer name.' }
        $badFiles = @($plan.Copies | Where-Object { $_.Status -ne 'Found' -or [IO.Path]::GetExtension($_.Path) -ne '.pdf' })
        if ($badFiles.Count) { throw ('Select all required PDF files: ' + (($badFiles | ForEach-Object { $_.Label }) -join ', ')) }
        $resolvedFiles = @(foreach ($path in $plan.Files) { (Get-Item -LiteralPath $path -ErrorAction Stop).FullName })
        $batch = [ordered]@{
            Sumatra = (Get-Item -LiteralPath $plan.Sumatra -ErrorAction Stop).FullName
            Printer = $plan.Printer; Files = $resolvedFiles
            Repetitions = $plan.Repetitions; Delay = $plan.Delay
            Exams = $plan.Exams; Jobs = $plan.Jobs
        }
        $message = "Submit $($plan.Jobs) print jobs for $($plan.Exams) complete packets?`r`n`r`nPrinter: $($plan.Printer)`r`nRepetitions: $($plan.Repetitions)`r`nDelay: $($plan.Delay) seconds`r`n`r`nCheck the preview, job count, printer and Windows stapling preferences before continuing."
        if ($plan.Jobs -gt 80) { $message += "`r`n`r`nLarge batch notice: one 200-job release stopped unexpectedly. The cause is unknown. Consider smaller batches (80 jobs or fewer)." }
        if ($plan.Printer -notin $script:InstalledPrinters) { $message += "`r`n`r`nWarning: this printer was not found in the installed-printer list. Verify the queue name." }
        $message += "`r`n`r`nKeep Exam Print Manager and all associated PowerShell windows open during submission. Before release, wait for PaperCut notifications to stop and verify the held-job count. Stay near the printer during printing."
        $confirmTitle = 'Confirm real print submission'
        if ($script:TestMode) {
            $message = "TEST MODE: This is a simulation only. No print jobs will be submitted.`r`n`r`n$message"
            $confirmTitle = 'Confirm simulated submission'
        }
        $answer = [System.Windows.Forms.MessageBox]::Show($script:Form, $message, $confirmTitle, 'YesNo', 'Warning', 'Button2')
        if ($answer -ne 'Yes') { return }
        # Pass a data-only temporary JSON file, not constructed PowerShell code.
        $planPath = [IO.Path]::GetTempFileName()
        $batch | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $planPath -Encoding UTF8 -ErrorAction Stop
        $script:Form.WindowState = 'Minimized'
        $console = Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') `
            -ArgumentList "-NoProfile -STA -File `"$script:AppPath`" -PrintPlanPath `"$planPath`"" `
            -WindowStyle Normal -PassThru -ErrorAction Stop
        # Keep one batch active at a time. No background GUI or progress bar.
        $console.WaitForExit()
        $result = $console.ExitCode
        $script:Form.WindowState = 'Normal'
        $script:Form.Activate()
        if ($script:TestMode) {
            # The console is the result display; do not show a second success dialog.
            if ($result -ne 0) {
                Show-Notice "The simulation console returned exit code $result. No print jobs were submitted." 'Simulation interrupted' 'Warning'
            }
        } elseif ($result -eq 0) {
            Show-Notice "Batch submission finished. Wait for PaperCut notifications to stop and verify that all $($plan.Jobs) jobs are held before release. Stay near the printer and check completeness, order and stapling. Submission does not guarantee physical printing." 'Submission complete'
        } else {
            Show-Notice "The printing console returned exit code $result. Some jobs may already be held or printed. Check the queue and physical output before retrying." 'Submission interrupted' 'Warning'
        }
    } catch { Show-Notice $_.Exception.Message 'Cannot submit batch' 'Error' }
    finally {
        if ($null -ne $console) { $console.Dispose() }
        if ($planPath) { Remove-Item -LiteralPath $planPath -Force -ErrorAction SilentlyContinue }
        $script:Form.WindowState = 'Normal'
    }
})
$load.Add_Click({ try { Load-Configuration } catch { Show-Notice $_.Exception.Message 'Cannot load settings' 'Error' } })
$save.Add_Click({ try { Save-Configuration } catch { Show-Notice $_.Exception.Message 'Cannot save settings' 'Error' } })

Build-Documents
Build-Sequence @(Get-AllPairs)
[void]$script:Form.ShowDialog()
$script:Form.Dispose()
