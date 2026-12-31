param(
    [Parameter(Mandatory=$true)][string]$TemplatePath,
    [Parameter(Mandatory=$true)][string]$OutputDocx,
    [Parameter(Mandatory=$true)][string]$ProjectName,
    [Parameter(Mandatory=$true)][string]$LocationFull,
    [Parameter(Mandatory=$true)][string]$LocationShort,
    [Parameter(Mandatory=$true)][string]$ClientName,
    [Parameter(Mandatory=$true)][string]$FunctionDesc,
    [Parameter(Mandatory=$true)][string]$PodiumDesc,
    [Parameter(Mandatory=$true)][string]$TowerDesc,
    [Parameter(Mandatory=$true)][string]$WindZone,
    [Parameter(Mandatory=$true)][string]$WindPressure,
    [Parameter(Mandatory=$true)][string]$TerrainCat,
    [string]$OutputPdf = "",
    [string]$DateText = "TP.HCM, ngày 31 tháng 12 năm 2026"
)

$ErrorActionPreference = "Stop"

# Ensure output folder exists
$outDir = Split-Path -Parent $OutputDocx
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}
if (-not $OutputPdf) {
    $OutputPdf = [System.IO.Path]::ChangeExtension($OutputDocx, ".pdf")
}

Copy-Item -Path $TemplatePath -Destination $OutputDocx -Force

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc = $null

function Replace-InRange($range, $findText, $replaceText) {
    $find = $range.Find
    $find.ClearFormatting()
    $find.Replacement.ClearFormatting()
    $find.Execute($findText, $false, $false, $false, $false, $false, $true, 1, $false, $replaceText, 2) | Out-Null
}

try {
    $doc = $word.Documents.Open($OutputDocx)

    # 1. Populate Table 1 (3-column structure) BEFORE global XXX replace
    $t1 = $doc.Tables.Item(1)
    $t1.Cell(1, 3).Range.Text = $ProjectName
    $t1.Cell(2, 3).Range.Text = $LocationFull
    $t1.Cell(3, 3).Range.Text = $ClientName
    $t1.Cell(5, 1).Range.Text = "CHỦ ĐẦU TƯ`r$ClientName"

    # 2. Global body replacements
    $lq = [char]0x201C
    $rq = [char]0x201D

    Replace-InRange $doc.Content "DỰ ÁN: XXX" "DỰ ÁN: $ProjectName"
    Replace-InRange $doc.Content "Địa điểm: XXX" "Địa điểm: $LocationFull"
    Replace-InRange $doc.Content "TP.HCM, ngày…… tháng…… năm 2026" $DateText
    Replace-InRange $doc.Content "Công trình ${lq}XXX${rq} tại XXX do XXX làm chủ đầu tư" "Công trình ${lq}$ProjectName${rq} tại $LocationFull do $ClientName làm chủ đầu tư."
    Replace-InRange $doc.Content "chung cư căn hộ cho thuê và khách sạn" $FunctionDesc
    Replace-InRange $doc.Content "Khối đế công trình: 02 tầng" $PodiumDesc
    Replace-InRange $doc.Content "Khối tháp công trình: 11 tầng (gồm 4 tháp)" $TowerDesc
    Replace-InRange $doc.Content "Thông tư 06/2021/TT-BXD" "Thông tư 34/2026/TT-BXD"
    Replace-InRange $doc.Content "06/2021/TT-BXD" "34/2026/TT-BXD"

    # 3. Replace sample Hanoi wind/seismic fields (Sections 3.6 & 3.7)
    Replace-InRange $doc.Content "Phường Long Biên, TP. Hà Nội" $LocationShort
    Replace-InRange $doc.Content "Vùng gió: II" "Vùng gió: $WindZone"
    Replace-InRange $doc.Content "Wo = 95 daN/m²" "Wo = $WindPressure"
    Replace-InRange $doc.Content "Dạng địa hình: B" "Dạng địa hình: $TerrainCat"

    # 4. Final sweep for any leftover XXX
    Replace-InRange $doc.Content "XXX" $ProjectName

    # 5. Update Headers & Footers
    foreach ($sec in $doc.Sections) {
        foreach ($hf in $sec.Headers) {
            Replace-InRange $hf.Range "Dự án:……" "Dự án: $ProjectName"
            Replace-InRange $hf.Range "Dự án: XXX" "Dự án: $ProjectName"
            Replace-InRange $hf.Range "XXX" $ProjectName
        }
        foreach ($ff in $sec.Footers) {
            Replace-InRange $ff.Range "XXX" $ProjectName
        }
    }

    # 6. Automated QA checks
    $leftoverXXX = 0
    if ($doc.Content.Text -match "XXX") { $leftoverXXX++ }
    foreach ($sec in $doc.Sections) {
        foreach ($hf in $sec.Headers) {
            if ($hf.Range.Text -match "XXX") { $leftoverXXX++ }
        }
    }
    $leftoverOldTT = if ($doc.Content.Text -match "06/2021/TT-BXD") { 1 } else { 0 }
    $leftoverHanoi = if ($doc.Content.Text -match "Long Biên|Hà Nội") { 1 } else { 0 }

    Write-Output "TOTAL_LEFTOVER_XXX = $leftoverXXX"
    Write-Output "TOTAL_OLD_06_2021_TT = $leftoverOldTT"
    Write-Output "LEFTOVER_SAMPLE_CITY = $leftoverHanoi"

    $doc.Save()
    $doc.SaveAs([ref]$OutputPdf, [ref]17)
    Write-Output "SAVED_DOCX=$OutputDocx"
    Write-Output "SAVED_PDF=$OutputPdf"
}
finally {
    if ($doc) { $doc.Close($false) }
    $word.Quit()
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
}
