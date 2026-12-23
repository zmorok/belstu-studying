param([string]$Url = 'http://localhost:5100/lb')

$ErrorActionPreference = 'Stop'
$counts = @{ X = 0; Y = 0; Z = 0 }
$headers = @{ Cookie = 'GatewayNode=client1' }

foreach ($method in 'GET', 'POST', 'PUT', 'DELETE') {
    foreach ($i in 1..50) {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-RestMethod -Uri $Url -Method $method -Headers $headers -TimeoutSec 20
        $sw.Stop()
        
        $counts[$response.Nick]++
        $word = "[$method]"
        $time = $sw.Elapsed.TotalSeconds

        Write-Host ("{0,-8} Выполнен запрос #{1,2}, пришёл с {2}, время: {3:N2} с." -f $word, $i, $response.Nick, $time)
    }
    Write-Host "$method : 50 запросов выполнено"
}

$counts.GetEnumerator() | Sort-Object Name | Format-Table -AutoSize
