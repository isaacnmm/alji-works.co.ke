param([switch]$LiveCheck)
$d = "C:\Users\user\Desktop\alji-works"; $base = "https://aljiworks.co.ke"
$files = Get-ChildItem -Path $d -Filter *.html -Recurse | Where-Object { $_.FullName -notmatch '\\pos\\|\\services\\' }
$issues = @(); $totalWords = 0; $thinPages = @()

foreach ($f in $files) {
    $rel = $f.FullName.Substring($d.Length).Replace("\","/")
    $h = [IO.File]::ReadAllText($f.FullName)
    $noJs = [regex]::Replace($h, '<(script|style)\b[^>]*>.*?</\1>', ' ', 'Singleline')
    $wc = ([regex]::Replace($noJs, '<[^>]+>', ' ') -split '\s+' | Where-Object { $_ }).Count
    $totalWords += $wc
    if ($wc -lt 500 -and $rel -notmatch '404\.html') { $thinPages += "$rel ($wc w)" }
    if ($noJs -match '\$\{[a-zA-Z0-9_.]+\}|renderShop\(\)|pickVar\(') { $issues += "[JS LEAK] $rel" }
    if ($h -notmatch '<title>.*?</title>' -or $h -notmatch '<h1\b' -or $h -notmatch 'rel="canonical"') { $issues += "[SEO TAGS] $rel" }
    if ($h -notmatch 'application/ld\+json' -and $rel -notmatch '404\.html|/shop/index\.html') { $issues += "[SCHEMA] $rel" }
    if ($h -notmatch '254726868990' -or $h -notmatch '254717422100') { $issues += "[PHONES] $rel" }
    if ($h -match '0726 011 220|0726011220') { $issues += "[OLD PHONE] $rel" }
    foreach ($m in [regex]::Matches($h, 'src="(/assets/[a-zA-Z0-9_./-]+)')) {
        if (-not (Test-Path "$d$($m.Groups[1].Value.Replace('/','\'))")) { $issues += "[MISSING ASSET] $rel -> $($m.Groups[1].Value)" }
    }
}

$sm = [IO.File]::ReadAllText("$d\sitemap.xml")
$smUrls = ([regex]::Matches($sm, '<loc>(.*?)</loc>') | ForEach-Object { $_.Groups[1].Value })
$posAuth = $false
try { Invoke-WebRequest -Uri "$base/pos/" -UseBasicParsing -ErrorAction Stop | Out-Null } catch { if ($_.Exception.Response.StatusCode.value__ -eq 401) { $posAuth = $true } }

Write-Host "`n=== ALJIWORKS LIMITED FULL-SITE SCAN ($($files.Count) HTML FILES | $totalWords VISIBLE WORDS) ===" -ForegroundColor Cyan
Write-Host "1. Critical Issues Found: $($issues.Count) (Target: 0)" -ForegroundColor $(if($issues.Count){"Red"}else{"Green"})
$issues | ForEach-Object { Write-Host "   - $_" -ForegroundColor Red }
Write-Host "2. Pages Under 500 Words: $($thinPages.Count) (Target: 0)" -ForegroundColor $(if($thinPages.Count){"Yellow"}else{"Green"})
$thinPages | ForEach-Object { Write-Host "   - $_" -ForegroundColor Yellow }
Write-Host "3. Sitemap URLs: $($smUrls.Count) | POS Edge Auth (HTTP 401): $posAuth" -ForegroundColor $(if($smUrls.Count -ge 35 -and $posAuth){"Green"}else{"Yellow"})

if ($LiveCheck) {
    Write-Host "`n--- LIVE URL HTTP STATUS CHECK ---" -ForegroundColor Cyan
    foreach ($u in $smUrls) {
        try {
            $r = Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 10
            Write-Host "[200 OK] $u" -ForegroundColor Green
        } catch {
            Write-Host "[ERROR]  $u -> $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}