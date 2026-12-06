@echo off
setlocal

:: net-info.cmd
:: Everything about your connection on one screen: public IP and
:: ISP, local IP, gateway, DNS, MAC, link speed, Wi-Fi signal.

powershell -NoProfile -Command ^
  "$pub = try { Invoke-RestMethod 'https://ipinfo.io/json' -TimeoutSec 5 } catch { $null };" ^
  "'';" ^
  "if ($pub) { '  public ip   : {0}' -f $pub.ip; '  isp         : {0}' -f $pub.org; '  location    : {0}, {1}' -f $pub.city, $pub.country } else { '  public ip   : (offline?)' };" ^
  "'';" ^
  "foreach ($c in Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' -and $_.IPv4DefaultGateway }) {" ^
  "  '  adapter     : {0} ({1})' -f $c.InterfaceAlias, $c.NetAdapter.InterfaceDescription;" ^
  "  '  local ip    : {0}' -f ($c.IPv4Address.IPAddress -join ', ');" ^
  "  '  gateway     : {0}' -f ($c.IPv4DefaultGateway.NextHop -join ', ');" ^
  "  '  dns         : {0}' -f ($c.DNSServer | Where-Object AddressFamily -eq 2 | ForEach-Object { $_.ServerAddresses }) -join ', ';" ^
  "  '  mac         : {0}' -f $c.NetAdapter.MacAddress;" ^
  "  '  link speed  : {0}' -f $c.NetAdapter.LinkSpeed;" ^
  "  ''" ^
  "}"

for /f "tokens=2 delims=:" %%s in ('netsh wlan show interfaces 2^>nul ^| findstr /r /c:"^ *Signal"') do echo   wifi signal :%%s
for /f "tokens=1,* delims=:" %%a in ('netsh wlan show interfaces 2^>nul ^| findstr /r /c:"^ *SSID"') do echo   wifi ssid   :%%b
echo.
exit /b 0
