$lines = Select-String -Path 'C:\EAProject\tester\logs\20260325.log' -Pattern 'Tester: (stop loss|take profit)'
$sl = ($lines | Where-Object { $_.Line -match 'stop loss' }).Count
$tp = ($lines | Where-Object { $_.Line -match 'take profit' }).Count
$total = $sl + $tp
$winrate = if ($total -gt 0) { [math]::Round($tp / $total * 100, 1) } else { 0 }
Write-Output "Total trades: $total"
Write-Output "Stop Loss: $sl"
Write-Output "Take Profit: $tp"
Write-Output "Win rate: $winrate%"
