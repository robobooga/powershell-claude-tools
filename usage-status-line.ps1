# Claude Code status line: progress bars for session and weekly usage
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$json = $input | Out-String
if (-not $json.Trim()) { exit }
$data = $json | ConvertFrom-Json

function Make-Bar {
    param([double]$pct, [int]$width = 10)
    $filled = [int][math]::Round(($pct / 100) * $width)
    $empty = $width - $filled
    $bar = ""
    for ($i = 0; $i -lt $filled; $i++) { $bar += [char]0x2588 }
    for ($i = 0; $i -lt $empty;  $i++) { $bar += [char]0x2591 }
    return $bar
}

function Format-Reset {
    param($epoch)
    if (-not $epoch) { return "" }
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $diff = [long]$epoch - $now
    if ($diff -le 0) { return "resetting" }
    $hours = [math]::Floor($diff / 3600)
    $minutes = [math]::Floor(($diff % 3600) / 60)
    $mm = "{0:00}" -f $minutes
    if ($hours -gt 0) { return "${hours}h${mm}m" }
    return "${minutes}m"
}

$out = ""

$five_pct   = $data.rate_limits.five_hour.used_percentage
$five_reset = $data.rate_limits.five_hour.resets_at
$week_pct   = $data.rate_limits.seven_day.used_percentage
$week_reset = $data.rate_limits.seven_day.resets_at

if ($null -ne $five_pct) {
    $bar      = Make-Bar $five_pct
    $used_r   = [math]::Round($five_pct)
    $reset_in = Format-Reset $five_reset
    $part     = "5h [$bar] ${used_r}%"
    if ($reset_in) { $part += " ($reset_in)" }
    $out = $part
}

if ($null -ne $week_pct) {
    $bar      = Make-Bar $week_pct
    $used_r   = [math]::Round($week_pct)
    $reset_in = Format-Reset $week_reset
    $part     = "7d [$bar] ${used_r}%"
    if ($reset_in) { $part += " ($reset_in)" }
    if ($out) { $out += "  |  $part" } else { $out = $part }
}

if (-not $out) {
    $ctx_pct = $data.context_window.used_percentage
    if ($null -ne $ctx_pct) {
        $bar    = Make-Bar $ctx_pct
        $used_r = [math]::Round($ctx_pct)
        $out    = "ctx [$bar] ${used_r}%"
    }
}

# Prepend model name if available
$model = $data.model
if ($model) {
    # Extract model type and version (e.g., "claude-sonnet-4-5" -> "sonnet 4.5")
    $modelShort = ""
    if ($model -match "(opus|sonnet|haiku)") {
        $type = $matches[1]
        # Extract version like "4-5" or "4-6" and format as "4.5"
        if ($model -match "(\d)-(\d+)") {
            $version = "$($matches[1]).$($matches[2])"
            $modelShort = "$type $version"
        } else {
            $modelShort = $type
        }
    } else {
        $modelShort = $model -replace "^claude-", "" -replace "-latest$", ""
    }

    if ($out) { $out = "$modelShort  |  $out" } else { $out = $modelShort }
}

if ($out) { Write-Output $out }
