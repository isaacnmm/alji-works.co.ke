$ErrorActionPreference = "Stop"
$root = "C:\Users\user\Desktop\alji-works"
$db   = Get-Content "$root\data\catalog.json" -Raw | ConvertFrom-Json
$dom  = [string]::Concat("https://aljiworks", ".co.ke")
$wa   = [string]::Concat("https://wa", ".me/", "254726868990?text=")

# 1. Export lightweight global search index (/assets/search-index.json)
New-Item -ItemType Directory -Path "$root\assets" -Force | Out-Null
$searchIdx = $db | ForEach-Object {
    [PSCustomObject]@{ s = $_.slug; t = $_.title; p = "KES " + ("{0:N0}" -f [int]$_.price); d = $_.dept }
}
$searchIdx | ConvertTo-Json -Compress | Out-File "$root\assets\search-index.json" -Encoding UTF8

# 2. Deterministic SVG icon resolver (strictly matched by item type)
function Get-IconSvg($title, $dept) {
    $n = $title.ToLower()
    if ($n -match 'sign|assembly point|action plan|caution|notice|board') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="42" y="16" width="66" height="68" rx="8" fill="#16a34a"/><path d="M75 30v26M75 66h.01" stroke="#fff" stroke-width="9" stroke-linecap="round"/></svg>' }
    if ($dept -eq "plumbing-catalogue") {
        if ($n -match 'pipe|ppr|hdpe|upvc') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="24" y="30" width="102" height="14" rx="4" fill="#0d9488"/><rect x="24" y="56" width="102" height="14" rx="4" fill="#0f172a"/></svg>' }
        if ($n -match 'tank|valve|solar') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="46" y="20" width="58" height="66" rx="10" fill="#0f172a"/><rect x="58" y="12" width="34" height="8" rx="3" fill="#0d9488"/></svg>' }
        return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><circle cx="70" cy="54" r="24" fill="#0d9488"/><circle cx="70" cy="54" r="10" fill="#f8fafc"/><rect x="62" y="18" width="16" height="16" rx="2" fill="#0f172a"/></svg>'
    }
    if ($dept -eq "electrical-catalogue") { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="45" y="16" width="60" height="68" rx="10" fill="#0f172a"/><path d="M80 28L60 56h15l-5 20 22-28H77l3-20z" fill="#facc15"/></svg>' }
    if ($dept -eq "hvac-catalogue") { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="24" y="26" width="102" height="44" rx="8" fill="#0f172a"/><rect x="34" y="54" width="82" height="6" rx="2" fill="#38bdf8"/></svg>' }
    if ($dept -eq "fire-safety-catalogue") {
        if ($n -match 'hose reel|delivery hose|hydrant|cabinet|dry riser') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><circle cx="75" cy="50" r="30" fill="#dc2626"/><circle cx="75" cy="50" r="14" fill="#0f172a"/><rect x="70" y="50" width="42" height="8" rx="3" fill="#facc15"/></svg>' }
        if ($n -match 'alarm|smoke|heat|gong|break glass|sounder|blanket') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><circle cx="75" cy="50" r="28" fill="#dc2626"/><circle cx="75" cy="50" r="18" stroke="#fecaca" stroke-width="4"/><circle cx="75" cy="50" r="6" fill="#facc15"/></svg>' }
        return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><rect x="56" y="26" width="38" height="62" rx="10" fill="#dc2626"/><rect x="68" y="14" width="14" height="12" fill="#0f172a"/><path d="M82 18h24v8H82z" fill="#0f172a"/></svg>'
    }
    if ($dept -eq "safety-boots-catalogue") {
        if ($n -match 'gumboot|wader') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M40 10h28v50l36 10c8 2 12 8 12 15v4H34V16c0-3 3-6 6-6z" fill="#0f172a"/><rect x="31" y="85" width="88" height="8" rx="3" fill="#eab308"/></svg>' }
        return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M35 20h32v34l38 12c8 3 12 9 12 16v6H28V26c0-3 3-6 7-6z" fill="#1e293b"/><rect x="25" y="84" width="95" height="8" rx="3" fill="#0d9488"/></svg>'
    }
    if ($n -match 'helmet|bump cap|hard hat') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M30 62c0-25 20-44 45-44s45 19 45 44H30z" fill="#f59e0b"/><rect x="22" y="62" width="106" height="9" rx="4" fill="#0f172a"/></svg>' }
    if ($n -match 'glove') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M52 16h12v32h6V12h12v36h6V18h12v46c0 14-10 24-24 24H64c-14 0-22-10-22-24V34h10V16z" fill="#334155"/></svg>' }
    if ($n -match 'respirator|mask|n95|kn95') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><ellipse cx="75" cy="52" rx="34" ry="26" fill="#1e293b"/><circle cx="46" cy="56" r="13" fill="#0d9488"/><circle cx="104" cy="56" r="13" fill="#0d9488"/></svg>' }
    if ($n -match 'harness|lanyard|rope|pulley|carabiner|descender|sling|fall') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M50 14l25 36 25-36M50 86l25-36 25 36" stroke="#0f172a" stroke-width="9" stroke-linecap="round"/><circle cx="75" cy="50" r="10" fill="#f59e0b"/></svg>' }
    if ($n -match 'overall|coverall|conti|dungaree|dust coat|lab coat|rain|poncho') { return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M48 12h54l16 22-12 10-10-10v54H78V60h-6v28H54V34L44 44 32 34l16-22z" fill="#1e293b"/></svg>' }
    return '<svg width="96" height="72" viewBox="0 0 150 100" fill="none"><path d="M45 14h60l18 24-14 12-10-12v48H51V38L41 50 27 38l18-24z" fill="#0f766e"/><rect x="51" y="54" width="48" height="7" fill="#facc15"/></svg>'
}

# 3. Rebuild all 6 department catalogues deterministically from data/catalog.json
$depts = @(
    @{ Slug="plumbing-catalogue"; Title="Plumbing, Pumps, Pipes &amp; Tanks" },
    @{ Slug="electrical-catalogue"; Title="Electrical &amp; High-Voltage Safety" },
    @{ Slug="hvac-catalogue"; Title="HVAC &amp; Air Conditioning" },
    @{ Slug="fire-safety-catalogue"; Title="Fire Extinguishers, Hose Reels &amp; Alarms" },
    @{ Slug="safety-boots-catalogue"; Title="Safety Boots, Gumboots &amp; Executive Footwear" },
    @{ Slug="ppe-catalogue"; Title="Workwear, Helmets &amp; Site PPE" }
)

foreach ($d in $depts) {
    $f = "$root\shop\$($d.Slug)\index.html"
    if (-not (Test-Path $f)) { continue }
    $items = $db | Where-Object { $_.dept -eq $d.Slug }
    $cardsSb = New-Object System.Text.StringBuilder
    foreach ($it in $items) {
        $hasVar = ($it.variants -and $it.variants.Count -gt 0)
        $tag    = if ($hasVar) { "SELECT OPTION" } else { "IN STOCK" }
        $pTxt   = if ($hasVar) { "From KES " + ("{0:N0}" -f [int]$it.price) } else { "KES " + ("{0:N0}" -f [int]$it.price) }
        $bTxt   = if ($hasVar) { "Select Option &amp; Order" } else { "View Specs &amp; Order" }
        $svg    = Get-IconSvg $it.title $d.Slug
        $safeT  = $it.title -replace '&','&amp;'
        [void]$cardsSb.AppendLine("<div class=`"wc-card`" data-price=`"$($it.price)`" data-name=`"$($it.title.ToLower())`"><div class=`"wc-img`"><span style=`"position:absolute;top:10px;left:10px;background:#ccfbf1;color:#0f766e;font-size:10.5px;font-weight:800;padding:2px 8px;border-radius:4px;`">$tag</span>$svg</div><div class=`"wc-body`"><h3 class=`"wc-title`"><a href=`"/shop/$($it.slug)/`">$safeT</a></h3><div class=`"wc-price`"><strong>$pTxt</strong></div><a class=`"wc-btn`" href=`"/shop/$($it.slug)/`">$bTxt</a></div></div>")
    }
    $h = [IO.File]::ReadAllText($f)
    $h = [regex]::Replace($h, '(<h1[^>]*>)[^<]+(</h1>)', "`${1}$($d.Title) ($($items.Count) Products)`${2}", 1)
    $h = [regex]::Replace($h, 'Showing \d+ results', "Showing $($items.Count) results")
    $h = [regex]::Replace($h, '(<a class="cat-nav active" href="/shop/[^"]+"><span>[^<]+</span><span class="cat-cnt">)\d+(</span>)', "`${1}$($items.Count)`${2}")
    $h = [regex]::Replace($h, '(?s)(<div class="wc-grid" id="wcGrid">).*?(</div>\s*<div style="margin-top:28px;)', "`${1}`r`n$($cardsSb.ToString())        `${2}", 1)
    [IO.File]::WriteAllText($f, $h)
    Write-Host "Built $($d.Slug): $($items.Count) verified products!" -ForegroundColor Green
}

# 4. Sync sitemap.xml cleanly with canonical URLs only
$sm = "$root\sitemap.xml"
$xml = [IO.File]::ReadAllText($sm)
foreach ($it in $db) {
    $u = "$dom/shop/$($it.slug)/"
    if ($xml -notmatch [regex]::Escape($u)) {
        $xml = $xml.Replace('</urlset>', "  <url><loc>$u</loc><lastmod>2027-01-02</lastmod></url>`r`n</urlset>")
    }
}
[IO.File]::WriteAllText($sm, $xml)
Write-Host "Build complete: data/catalog.json -> search-index.json + all 6 catalogues + sitemap.xml synced!" -ForegroundColor Cyan