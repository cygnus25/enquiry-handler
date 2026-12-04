param(
    [string]$WebhookUrl = "http://localhost:5678/webhook/48fa9770-4224-460d-8c07-d7780433dfe8"
)

$enquiries = Get-Content (Join-Path $PSScriptRoot "sample-enquiries.json") -Raw | ConvertFrom-Json

foreach ($item in $enquiries) {
    $json = $item | ConvertTo-Json -Depth 5
    Write-Host "Sending enquiry from $($item.from_name) ($($item.subject))..." -ForegroundColor Cyan
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $resp = Invoke-RestMethod -Uri $WebhookUrl -Method Post -ContentType "application/json" -Body $json
        $sw.Stop()
        Write-Host "  -> Done in $($sw.Elapsed.TotalSeconds.ToString('0.0'))s | Category: $($resp.category) | Urgency: $($resp.urgency) | Status: $($resp.status)" -ForegroundColor Green
    } catch {
        $sw.Stop()
        Write-Host "  -> Failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}
