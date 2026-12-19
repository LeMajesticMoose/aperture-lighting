# Aperture Lighting self-check + support bundle. Read-only: it changes nothing. Run:  powershell -NoProfile -ExecutionPolicy Bypass -File .\SELFCHECK.ps1
# Writes a zip to your Desktop (AperturLighting-support-<time>.zip) that you can send to whoever is helping you. Your user name is masked in it.
$ErrorActionPreference = 'Continue'
$out = New-Object System.Collections.Generic.List[string]
function L($m) { $out.Add($m); $m }
function Mask($t) { if ($null -eq $t) { return $t }; $t.Replace($env:USERPROFILE, '%USERPROFILE%').Replace($env:USERNAME, '<user>').Replace($env:COMPUTERNAME, '<pc>') }
$here = $PSScriptRoot
$state = Join-Path $env:LOCALAPPDATA 'MooseNet\Aperture\lighting'
L "Aperture Lighting self-check  $(Get-Date -Format s)"
L "OS: $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).Version)  PowerShell $($PSVersionTable.PSVersion)"
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
L "Running as administrator: $admin   (Lighting itself does not need it; OpenRGB may need it to see some motherboards/RAM)"
L "Install folder: $(Mask $here)"
$exe = Join-Path $here 'bin\MooseNetLight.exe'
L "Engine file present: $(Test-Path $exe)"
if (Test-Path $exe) { L "Engine signature: $((Get-AuthenticodeSignature $exe).Status)  (NotSigned is expected for test builds)"; L "Engine sha256: $((Get-FileHash $exe).Hash)" }
L "State folder: $(Mask $state) exists=$(Test-Path $state)"
$kv = @{}; $lf = Join-Path $state 'state\light.txt'
if (Test-Path $lf) { Get-Content $lf | ForEach-Object { if ($_ -match '^([^=]+)=(.*)$') { $kv[$Matches[1].Trim()] = $Matches[2].Trim() } } }
$port = 54236; if ($kv['ui_port']) { $port = [int]$kv['ui_port'] }
L "Settings: enabled=$($kv['enabled']) providers=$($kv['providers']) scene=$($kv['scene']) detected=$($kv['detected']) release_to_vendor=$($kv['release_to_vendor'])"
try { $null = New-Item -ItemType Directory -Force (Join-Path $state 'state') -ErrorAction Stop; $t = Join-Path $state 'state\.selfcheck'; 'x' | Set-Content $t; Remove-Item $t; L 'State folder writable: True' } catch { L "State folder writable: FALSE $($_.Exception.Message)" }
$eng = Get-Process MooseNetLight -ErrorAction SilentlyContinue
L "Engine running: $([bool]$eng)"
try { $s = Invoke-RestMethod "http://127.0.0.1:$port/api/state" -TimeoutSec 3; L "UI server on port ${port}: answering (enabled=$($s.light.enabled), mode=$($s.status.mode))" } catch { L "UI server on port ${port}: not answering ($($_.Exception.Message)). If the engine is not running this is normal; use Start-Lighting.cmd." }
$listen = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
if ($listen -and -not $eng) { L "WARNING: something else is listening on port $port (process id $($listen.OwningProcess)). Change ui_port in $lf" }
$orgb = $false; try { $c = New-Object Net.Sockets.TcpClient; $r = $c.BeginConnect('127.0.0.1', 6742, $null, $null); $orgb = $r.AsyncWaitHandle.WaitOne(800) -and $c.Connected; $c.Close() } catch {}
L "OpenRGB SDK server reachable on 127.0.0.1:6742: $orgb"
if (-not $orgb) { L "  -> Start OpenRGB and press 'Start Server' on its SDK Server tab (or use the Start OpenRGB button in Lighting > Providers if this install includes the add-on)." }
L "OpenRGB process running: $([bool](Get-Process OpenRGB -ErrorAction SilentlyContinue))"
L "Other RGB software that can fight for the same devices (close it, or leave it running only if Lighting is off):"
foreach ($n in 'SignalRgb','SignalRGB','iCUE','RazerCentral','Razer Synapse 3','RGBFusion','SteelSeriesGG','SteelSeriesEngine3','Armoury Crate','LightingService','MSI Center','MysticLight') { $p = Get-Process | Where-Object { $_.ProcessName -like "*$($n -replace ' ','*')*" }; if ($p) { L "  running: $($p[0].ProcessName)" } }
$vend = @{ '048D'='ITE (Gigabyte/ASUS/MSI boards)'; '1532'='Razer'; '1038'='SteelSeries'; '1B1C'='Corsair'; '0B05'='ASUS'; '1E71'='NZXT'; '046D'='Logitech'; '0951'='HyperX/Kingston' }
$hid = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_([0-9A-F]{4})' -and $vend.ContainsKey($Matches[1]) } | ForEach-Object { $null = $_.InstanceId -match 'VID_([0-9A-F]{4})'; $vend[$Matches[1]] } | Sort-Object -Unique
L "USB vendors present that Lighting/OpenRGB know: $($hid -join ', ')"
$sum = Join-Path $here 'SHA256SUMS.txt'
if (Test-Path $sum) { $bad = 0; Get-Content $sum | ForEach-Object { if ($_ -match '^([0-9a-fA-F]{64})\s+(.+)$') { $f = Join-Path $here $Matches[2]; if (-not (Test-Path $f) -or (Get-FileHash $f).Hash -ne $Matches[1].ToUpper()) { $bad++; L "  file differs or missing: $($Matches[2])" } } }; L "Package files matching SHA256SUMS.txt: $(if ($bad -eq 0) { 'all' } else { "$bad problem(s)" })" }
# support bundle
$tmp = Join-Path $env:TEMP "lighting-support-$([guid]::NewGuid().ToString('N').Substring(0,8))"; New-Item -ItemType Directory $tmp | Out-Null
(Mask ($out -join "`r`n")) | Set-Content (Join-Path $tmp 'selfcheck.txt')
foreach ($rel in 'state\light.txt','state\light-status.txt','config\layout.json') { $f = Join-Path $state $rel; if (Test-Path $f) { (Mask (Get-Content $f -Raw)) | Set-Content (Join-Path $tmp (Split-Path $rel -Leaf)) } }
$lg = Join-Path $state 'logs\light.log'; if (Test-Path $lg) { (Mask ((Get-Content $lg -Tail 400) -join "`r`n")) | Set-Content (Join-Path $tmp 'light.log.tail.txt') }
$desk = [Environment]::GetFolderPath('Desktop'); $zip = Join-Path $desk "AperturLighting-support-$(Get-Date -Format yyyyMMdd-HHmmss).zip"
Compress-Archive -Path "$tmp\*" -DestinationPath $zip -Force; Remove-Item $tmp -Recurse -Force
""; "Support bundle written: $zip"; "(It contains the lines above, your light.txt, layout.json and the last 400 log lines, with your user and PC name masked.)"
