# Başlık
$host.UI.RawUI.WindowTitle = "SpotifyAdBlocker (Premium)"

# Yönetici kontrolü
If (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    Exit
}

$hostsPath = "C:\Windows\System32\drivers\etc\hosts"
$spotifyPath = "$env:APPDATA\Spotify\Spotify.exe"

$adBlockLines = @"
0.0.0.0 0-1-2-3.com
0.0.0.0 0000mps.igg.biz
0.0.0.0 01trackr.com
0.0.0.0 0k2.co
0.0.0.0 0x9.me
# ... (bu liste binlerce satır içerir, istersen indirip hosts dosyana ekleyebilirsin)

# ===== Spotify reklam sunucuları =====
0.0.0.0 audio-ads.spotify.com
0.0.0.0 pubads.g.doubleclick.net
0.0.0.0 googleads.g.doubleclick.net
0.0.0.0 spclient.wg.spotify.com

# ===== Diğer genel reklam sunucuları =====
0.0.0.0 ad.doubleclick.net
0.0.0.0 ads.google.com
0.0.0.0 pagead2.googlesyndication.com
0.0.0.0 ads.youtube.com
0.0.0.0 securepubads.g.doubleclick.net
"@

$defaultHosts = @"
# Copyright (c) 1993-2009 Microsoft Corp. 
# 
# This is a sample HOSTS file used by Microsoft TCP/IP for Windows. 
# 
# This file contains the mappings of IP addresses to host names. Each 
# entry should be kept on an individual line. The IP address should 
# be placed in the first column followed by the corresponding host name. 
# The IP address and the host name should be separated by at least one 
# space. 
# 
# Additionally, comments (such as these) may be inserted on individual 
# lines or following the machine name denoted by a '#' symbol. 
# 
# For example: 
# 
# 102.54.94.97 rhino.acme.com 
# source server 
# 38.25.63.10 x.acme.com 
# x client host 

# localhost name resolution is handled within DNS itself. 
# 127.0.0.1 localhost 
# ::1 localhost
"@

try{
Write-Host "Spotify Reklam Engelleyici Başlatılıyor..." -ForegroundColor Cyan

function Show-Progress {
    param([int]$percent)
    $barLength = 20
    $filled = [math]::Round(($percent / 100) * $barLength)
    $bar = ("#" * $filled).PadRight($barLength, "-")
    Write-Host ("`r[{0}] {1}%" -f $bar, $percent) -NoNewline
    Start-Sleep -Seconds 0.70
}

Show-Progress 25
Show-Progress 75
Show-Progress 99
Show-Progress 100

Write-Host "`nHosts dosyası güncelleniyor..." -ForegroundColor Yellow
Start-Sleep -Seconds 1

    Add-Content -Path $hostsPath -Value $adBlockLines
    Write-Host "`nReklam engelleme kuralları eklendi." -ForegroundColor Green

Write-Host "Spotify başarıyla kapatıldı!" -ForegroundColor Green

    # Spotify başlas
if (Test-Path $spotifyPath) {
    if (Get-Process -Name Spotify -ErrorAction SilentlyContinue) {
        Write-Host "Spotify zaten açık ✅" -ForegroundColor Green
    } else {
        Write-Host "Spotify başlatılıyor..." -ForegroundColor Yellow
        Start-Process $spotifyPath
    }
} else {
    Write-Host "Spotify bulunamadı! Manuel başlatın." -ForegroundColor Red
}



    Write-Host "`nProgram çalışıyor. Çıkmak için Enter'a basın..."
    Read-Host
}
finally {
    # Program kapanırken güvenli temizleme
    Write-Host "`nProgram kapatılıyor... Hosts dosyası sıfırlanıyor." -ForegroundColor Cyan
    Set-Content -Path $hostsPath -Value $defaultHosts
    Get-Process "Spotify" -ErrorAction SilentlyContinue | Stop-Process -Force
    Write-Host "Spotify kapatıldı. Program sonlandırıldı." -ForegroundColor Magenta
    Start-Sleep -Seconds 1
}
