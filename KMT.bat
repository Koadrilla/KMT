@echo off
setlocal EnableExtensions
set "KMT_VER=1.1.0"
set "KMT_REPO=https://github.com/Koadrilla/KMT"
title KMT v%KMT_VER% - Koadrillas Multi Tool - by Koadrilla
mode con: cols=100 lines=40

rem ---------- compatibility checks ----------
ver | findstr /c:"Version 10." >nul
if errorlevel 1 (
    echo.
    echo   [!] KMT is built for Windows 10 and Windows 11.
    echo       On older versions colors and some tools may not work.
    echo.
    pause
)
where powershell >nul 2>&1
if errorlevel 1 (
    echo.
    echo   [X] Windows PowerShell was not found. KMT cannot run without it.
    echo.
    pause
    exit /b 1
)

rem ---------- ANSI red palette ----------
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "R=%ESC%[91m"
set "D=%ESC%[31m"
set "W=%ESC%[97m"
set "G=%ESC%[90m"
set "X=%ESC%[0m"

rem ---------- config ----------
set "KMT_DIR=%APPDATA%\KMT"
if not exist "%KMT_DIR%" mkdir "%KMT_DIR%"
set "KMT_SELF=%~f0"
set "KMT_ENGINE=%KMT_DIR%\kmt_engine.ps1"
set "VTKEY="
if exist "%KMT_DIR%\vt.key" set /p VTKEY=<"%KMT_DIR%\vt.key"

rem ---------- unpack the PowerShell engine and enlarge the scrollback ----------
powershell -NoProfile -ExecutionPolicy Bypass -Command "try{$r=$Host.UI.RawUI;$r.BufferSize=New-Object Management.Automation.Host.Size(100,3000)}catch{}; $s=[IO.File]::ReadAllText($env:KMT_SELF); $i=$s.IndexOf('#PS_'+'BEGIN'); if($i -lt 0){exit 2}; [IO.File]::WriteAllText($env:KMT_ENGINE,$s.Substring($i))"
if errorlevel 1 (
    echo.
    echo   [X] Could not unpack the KMT engine.
    echo       Make sure KMT.bat is the complete, unmodified file and that
    echo       PowerShell is not blocked on this PC. See the README.
    echo.
    pause
    exit /b 1
)

rem ---------- first run notice ----------
if exist "%KMT_DIR%\accepted" goto main
call :banner
echo %R%   //  WELCOME%X%
echo %D%  ============================================================================%X%
echo.
echo %W%   KMT is a free, open source toolkit for learning, troubleshooting and%X%
echo %W%   authorized security work.%X%
echo.
echo %R%    [+]%X% %W%Only test systems you own or have written permission to test.%X%
echo %R%    [+]%X% %W%Some tools send data to third party services such as VirusTotal,%X%
echo %W%        ip-api, crt.sh and Have I Been Pwned. See the README for details.%X%
echo %R%    [+]%X% %W%Provided as is, with no warranty. You are responsible for how%X%
echo %W%        you use it.%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "Y="
set /p "Y=%R%  Do you accept? (y/n) :: %W%"
echo %X%
if /i not "%Y%"=="y" goto quit
>"%KMT_DIR%\accepted" echo accepted
goto main

:banner
cls
echo.
echo %R%       _  __ __  __ _____ %X%
echo %R%      ^| ^|/ /^|  \/  ^|_   _^|%X%
echo %D%      ^| ' / ^| ^|\/^| ^| ^| ^|  %X%
echo %D%      ^| . \ ^| ^|  ^| ^| ^| ^|  %X%
echo %D%      ^|_^|\_\^|_^|  ^|_^| ^|_^|  %X%
echo.
echo %G%      K O A D R I L L A S   M U L T I   T O O L   %D%v%KMT_VER%%X%
echo %G%      by %R%Koadrilla%G%  ::  %W%github.com/Koadrilla/KMT%X%
echo %D%  ============================================================================%X%
goto :eof

:main
call :banner
set "KS=NOT SET"
if defined VTKEY set "KS=LOADED"
echo %G%   VirusTotal API key: %R%%KS%%X%
echo %D%  ============================================================================%X%
echo.
echo     %R%[1]%X%  %W%Recon Suite%X%        %G%file / url / whois / geo / leaks / dns / subdomains%X%
echo     %R%[2]%X%  %W%Network Suite%X%      %G%overview / ports / lan / speed / wifi / ssl%X%
echo     %R%[3]%X%  %W%System Tools%X%       %G%overview / startup / defender / hosts / cleanup%X%
echo     %R%[4]%X%  %W%Utilities%X%          %G%passwords / encoders / hashes / jwt / timestamps%X%
echo     %R%[5]%X%  %W%Settings%X%           %G%api key / updates / config%X%
echo     %R%[6]%X%  %W%About%X%              %G%credits and project page%X%
echo.
echo     %R%[0]%X%  %G%Exit%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT :: %W%"
echo %X%
if "%c%"=="1" goto recon
if "%c%"=="2" goto netmenu
if "%c%"=="3" goto sysmenu
if "%c%"=="4" goto utilmenu
if "%c%"=="5" goto settings
if "%c%"=="6" goto about
if "%c%"=="0" goto quit
goto main

rem =====================================================================
rem                              RECON SUITE
rem =====================================================================
:recon
call :banner
echo %R%   //  RECON SUITE%X%
echo %D%  ============================================================================%X%
echo.
echo     %R%[1]%X%  %W%VirusTotal File Scanner%X%      %G%sha-256 lookup, upload if unknown%X%
echo     %R%[2]%X%  %W%URL Scanner%X%                  %G%scan a link with 70+ engines%X%
echo     %R%[3]%X%  %W%WHOIS / RDAP Lookup%X%          %G%domain or ip registration data%X%
echo     %R%[4]%X%  %W%IP Geolocator%X%               %G%location, isp, proxy and vpn flags%X%
echo     %R%[5]%X%  %W%Leaked Email Lookup%X%         %G%known data breaches for an email%X%
echo     %R%[6]%X%  %W%Leaked Password Check%X%       %G%private k-anonymity check%X%
echo     %R%[7]%X%  %W%DNS Records Lookup%X%          %G%A / AAAA / MX / NS / TXT / CNAME%X%
echo     %R%[8]%X%  %W%HTTP Header Inspector%X%       %G%headers + missing security headers%X%
echo     %R%[9]%X%  %W%File Hash Calculator%X%        %G%md5 / sha1 / sha256%X%
echo     %R%[A]%X%  %W%VirusTotal Hash Lookup%X%      %G%check a pasted md5 / sha1 / sha256%X%
echo     %R%[B]%X%  %W%Subdomain Finder%X%            %G%passive, via certificate transparency%X%
echo     %R%[C]%X%  %W%Redirect Tracer%X%             %G%see where a short link really goes%X%
echo.
echo     %R%[K]%X%  %W%Set VirusTotal API Key%X%
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/recon :: %W%"
echo %X%
if "%c%"=="1" goto r_vtfile
if "%c%"=="2" goto r_vturl
if "%c%"=="3" goto r_whois
if "%c%"=="4" goto r_geo
if "%c%"=="5" goto r_leakmail
if "%c%"=="6" goto r_leakpass
if "%c%"=="7" goto r_dns
if "%c%"=="8" goto r_headers
if "%c%"=="9" goto r_hash
if /i "%c%"=="a" goto r_vthash
if /i "%c%"=="b" goto r_subs
if /i "%c%"=="c" goto r_redir
if /i "%c%"=="k" goto r_key
if "%c%"=="0" goto main
goto recon

:r_vtfile
if not defined VTKEY call :setkey
if not defined VTKEY goto recon
set "F="
echo %G%  Drag and drop a file here, or paste its full path.%X%
set /p "F=%R%  File :: %W%"
echo %X%
if not defined F goto recon
set "F=%F:"=%"
set "KMT_MODE=vtfile"
set "KMT_A=%F%"
call :runps
goto recon

:r_vturl
if not defined VTKEY call :setkey
if not defined VTKEY goto recon
set "U="
set /p "U=%R%  URL :: %W%"
echo %X%
if not defined U goto recon
set "U=%U:"=%"
set "KMT_MODE=vturl"
set "KMT_A=%U%"
call :runps
goto recon

:r_whois
set "T="
set /p "T=%R%  Domain or IP :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=whois"
set "KMT_A=%T%"
call :runps
goto recon

:r_geo
set "T="
echo %G%  Leave blank to locate your own public IP.%X%
set /p "T=%R%  IP / hostname :: %W%"
echo %X%
set "T=%T:"=%"
set "KMT_MODE=geoip"
set "KMT_A=%T%"
call :runps
goto recon

:r_leakmail
set "T="
set /p "T=%R%  Email address :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=leakmail"
set "KMT_A=%T%"
call :runps
goto recon

:r_leakpass
set "KMT_MODE=leakpass"
set "KMT_A="
call :runps
goto recon

:r_dns
set "T="
set /p "T=%R%  Domain :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=dns"
set "KMT_A=%T%"
call :runps
goto recon

:r_headers
set "T="
set /p "T=%R%  URL :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=headers"
set "KMT_A=%T%"
call :runps
goto recon

:r_hash
set "F="
echo %G%  Drag and drop a file here, or paste its full path.%X%
set /p "F=%R%  File :: %W%"
echo %X%
if not defined F goto recon
set "F=%F:"=%"
set "KMT_MODE=hash"
set "KMT_A=%F%"
call :runps
goto recon

:r_vthash
if not defined VTKEY call :setkey
if not defined VTKEY goto recon
set "KMT_MODE=vthash"
call :runps
goto recon

:r_subs
set "T="
set /p "T=%R%  Domain :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=subs"
set "KMT_A=%T%"
call :runps
goto recon

:r_redir
set "T="
set /p "T=%R%  Link :: %W%"
echo %X%
if not defined T goto recon
set "T=%T:"=%"
set "KMT_MODE=redir"
set "KMT_A=%T%"
call :runps
goto recon

:r_key
call :setkey
goto recon

:setkey
echo.
echo %G%  Get a free key at: https://www.virustotal.com  (Profile, API key)%X%
set "NEWKEY="
set /p "NEWKEY=%R%  Paste API key :: %W%"
echo %X%
if not defined NEWKEY goto :eof
set "NEWKEY=%NEWKEY:"=%"
set "VTKEY=%NEWKEY%"
>"%KMT_DIR%\vt.key" echo %VTKEY%
echo %R%  [+] Key saved.%X%
timeout /t 1 >nul
goto :eof

rem =====================================================================
rem                             NETWORK SUITE
rem =====================================================================
:netmenu
call :banner
echo %R%   //  NETWORK SUITE%X%
echo %D%  ============================================================================%X%
echo.
echo     %R%[1]%X%  %W%Network Overview%X%            %G%adapters, ip, gateway, dns, mac%X%
echo     %R%[2]%X%  %W%Connection Health Check%X%     %G%public ip, latency, loss, diagnosis%X%
echo     %R%[3]%X%  %W%Ping Host%X%                   %G%counted ping%X%
echo     %R%[4]%X%  %W%Traceroute%X%                  %G%hop-by-hop path to a host%X%
echo     %R%[5]%X%  %W%Port Checker%X%                %G%test a single tcp port%X%
echo     %R%[6]%X%  %W%Common Port Scan%X%            %G%top 25 tcp ports%X%
echo     %R%[7]%X%  %W%LAN Device Discovery%X%        %G%find devices on your subnet%X%
echo     %R%[8]%X%  %W%Speed Test%X%                  %G%latency, download, upload%X%
echo     %R%[9]%X%  %W%DNS Benchmark%X%               %G%compare resolver speed%X%
echo     %R%[A]%X%  %W%Active Connections%X%          %G%tcp sessions with process names%X%
echo     %R%[B]%X%  %W%Wi-Fi Scanner%X%               %G%current link and nearby networks%X%
echo     %R%[C]%X%  %W%SSL Certificate Checker%X%     %G%issuer, expiry, protocol, chain%X%
echo     %R%[D]%X%  %W%Network Repair%X%              %G%flush dns, renew ip, reset stack%X%
echo.
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/net :: %W%"
echo %X%
if "%c%"=="1" goto n_info
if "%c%"=="2" goto n_health
if "%c%"=="3" goto n_ping
if "%c%"=="4" goto n_trace
if "%c%"=="5" goto n_port
if "%c%"=="6" goto n_scan
if "%c%"=="7" goto n_lan
if "%c%"=="8" goto n_speed
if "%c%"=="9" goto n_dnsb
if /i "%c%"=="a" goto n_conns
if /i "%c%"=="b" goto n_wifi
if /i "%c%"=="c" goto n_ssl
if /i "%c%"=="d" goto n_repair
if "%c%"=="0" goto main
goto netmenu

:n_info
set "KMT_MODE=netinfo"
call :runps
goto netmenu

:n_health
set "KMT_MODE=health"
call :runps
goto netmenu

:n_ping
set "H="
set /p "H=%R%  Host :: %W%"
echo %X%
if not defined H goto netmenu
set "N="
set /p "N=%R%  Count, default 4 :: %W%"
echo %X%
if not defined N set "N=4"
echo %W%
ping -n %N% %H%
echo %X%
call :waitkey
goto netmenu

:n_trace
set "H="
set /p "H=%R%  Host :: %W%"
echo %X%
if not defined H goto netmenu
echo %W%
tracert %H%
echo %X%
call :waitkey
goto netmenu

:n_port
set "H="
set "P="
set /p "H=%R%  Host :: %W%"
echo %X%
if not defined H goto netmenu
set /p "P=%R%  Port :: %W%"
echo %X%
if not defined P goto netmenu
set "H=%H:"=%"
set "KMT_MODE=portcheck"
set "KMT_A=%H%"
set "KMT_B=%P%"
call :runps
goto netmenu

:n_scan
set "H="
echo %G%  Only scan hosts you own or have permission to test.%X%
set /p "H=%R%  Host or IP :: %W%"
echo %X%
if not defined H goto netmenu
set "H=%H:"=%"
set "KMT_MODE=portscan"
set "KMT_A=%H%"
call :runps
goto netmenu

:n_lan
set "KMT_MODE=lan"
call :runps
goto netmenu

:n_speed
set "KMT_MODE=speed"
call :runps
goto netmenu

:n_dnsb
set "KMT_MODE=dnsbench"
call :runps
goto netmenu

:n_conns
set "KMT_MODE=conns"
call :runps
goto netmenu

:n_wifi
set "KMT_MODE=wifi"
call :runps
goto netmenu

:n_ssl
set "H="
set /p "H=%R%  Domain :: %W%"
echo %X%
if not defined H goto netmenu
set "H=%H:"=%"
set "KMT_MODE=ssl"
set "KMT_A=%H%"
call :runps
goto netmenu

:n_repair
call :banner
call :isadmin
set "AS=NO  (right-click KMT.bat, Run as administrator)"
if "%ADM%"=="1" set "AS=YES"
echo %R%   //  NETWORK REPAIR%X%
echo %D%  ============================================================================%X%
echo %G%   Administrator: %R%%AS%%X%
echo.
echo     %R%[1]%X%  %W%Flush DNS Cache%X%
echo     %R%[2]%X%  %W%Release and Renew IP%X%
echo     %R%[3]%X%  %W%Reset Winsock%X%
echo     %R%[4]%X%  %W%Reset TCP/IP Stack%X%
echo     %R%[5]%X%  %W%Run Everything Above%X%
echo.
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/repair :: %W%"
echo %X%
if "%c%"=="1" set "RP=flush" & goto rp_go
if "%c%"=="2" set "RP=renew" & goto rp_go
if "%c%"=="3" set "RP=winsock" & goto rp_go
if "%c%"=="4" set "RP=ip" & goto rp_go
if "%c%"=="5" set "RP=all" & goto rp_go
if "%c%"=="0" goto netmenu
goto n_repair

:rp_go
call :isadmin
if "%ADM%"=="0" goto rp_noadmin
set "Y="
set /p "Y=%R%  This may briefly interrupt your connection. Continue? (y/n) :: %W%"
echo %X%
if /i not "%Y%"=="y" goto n_repair
echo %W%
if "%RP%"=="flush" ipconfig /flushdns
if "%RP%"=="renew" ipconfig /release & ipconfig /renew
if "%RP%"=="winsock" netsh winsock reset
if "%RP%"=="ip" netsh int ip reset
if "%RP%"=="all" ipconfig /flushdns & ipconfig /release & ipconfig /renew & netsh winsock reset & netsh int ip reset
echo %X%
echo %R%  [+] Done. Winsock and TCP/IP resets need a restart to fully apply.%X%
call :waitkey
goto n_repair

:rp_noadmin
echo %R%  [!] This action needs Administrator rights.%X%
echo %G%      Close KMT, right-click KMT.bat and choose Run as administrator.%X%
call :waitkey
goto n_repair

:isadmin
net session >nul 2>&1
if errorlevel 1 (set "ADM=0") else (set "ADM=1")
goto :eof

rem =====================================================================
rem                             SYSTEM TOOLS
rem =====================================================================
:sysmenu
call :banner
echo %R%   //  SYSTEM TOOLS%X%
echo %D%  ============================================================================%X%
echo.
echo     %R%[1]%X%  %W%System Overview%X%            %G%os, cpu, ram, gpu, uptime%X%
echo     %R%[2]%X%  %W%Top Processes%X%              %G%biggest memory users%X%
echo     %R%[3]%X%  %W%Disk Usage%X%                 %G%space on every drive%X%
echo     %R%[4]%X%  %W%Startup Programs%X%          %G%what launches when you log in%X%
echo     %R%[5]%X%  %W%Defender Status%X%            %G%protection state, optional quick scan%X%
echo     %R%[6]%X%  %W%Hosts File Viewer%X%         %G%spot hijacked or custom entries%X%
echo     %R%[7]%X%  %W%Clean Temp Files%X%          %G%delete files in your temp folder%X%
echo.
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/sys :: %W%"
echo %X%
if "%c%"=="1" set "KMT_MODE=sysinfo" & goto s_run
if "%c%"=="2" set "KMT_MODE=procs" & goto s_run
if "%c%"=="3" set "KMT_MODE=disks" & goto s_run
if "%c%"=="4" set "KMT_MODE=startup" & goto s_run
if "%c%"=="5" set "KMT_MODE=defender" & goto s_run
if "%c%"=="6" set "KMT_MODE=hosts" & goto s_run
if "%c%"=="7" goto s_clean
if "%c%"=="0" goto main
goto sysmenu

:s_run
call :runps
goto sysmenu

:s_clean
echo %R%  This deletes everything in your temp folder:%X%
echo %G%  %TEMP%%X%
set "Y="
set /p "Y=%R%  Continue? (y/n) :: %W%"
echo %X%
if /i not "%Y%"=="y" goto sysmenu
del /q /f /s "%TEMP%\*" >nul 2>&1
for /d %%d in ("%TEMP%\*") do rd /s /q "%%d" >nul 2>&1
echo %R%  [+] Temp files cleaned. Files in use were skipped.%X%
call :waitkey
goto sysmenu

rem =====================================================================
rem                               UTILITIES
rem =====================================================================
:utilmenu
call :banner
echo %R%   //  UTILITIES%X%
echo %D%  ============================================================================%X%
echo.
echo     %R%[1]%X%  %W%Password Generator%X%         %G%secure random, optional clipboard copy%X%
echo     %R%[2]%X%  %W%Base64 Encode / Decode%X%
echo     %R%[3]%X%  %W%Text Hasher%X%                %G%md5 / sha1 / sha256 / sha512%X%
echo     %R%[4]%X%  %W%URL Encode / Decode%X%
echo     %R%[5]%X%  %W%JWT Decoder%X%                %G%read a token locally, nothing is sent%X%
echo     %R%[6]%X%  %W%Timestamp Converter%X%        %G%unix time to date and back%X%
echo     %R%[7]%X%  %W%GUID Generator%X%
echo.
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/utils :: %W%"
echo %X%
if "%c%"=="1" set "KMT_MODE=u_pass" & goto u_run
if "%c%"=="2" set "KMT_MODE=u_b64" & goto u_run
if "%c%"=="3" set "KMT_MODE=u_hash" & goto u_run
if "%c%"=="4" set "KMT_MODE=u_url" & goto u_run
if "%c%"=="5" set "KMT_MODE=u_jwt" & goto u_run
if "%c%"=="6" set "KMT_MODE=u_ts" & goto u_run
if "%c%"=="7" set "KMT_MODE=u_guid" & goto u_run
if "%c%"=="0" goto main
goto utilmenu

:u_run
call :runps
goto utilmenu

rem =====================================================================
rem                               SETTINGS
rem =====================================================================
:settings
call :banner
set "KS=NOT SET"
if defined VTKEY set "KS=LOADED"
echo %R%   //  SETTINGS%X%
echo %D%  ============================================================================%X%
echo %G%   VirusTotal API key: %R%%KS%%X%
echo %G%   Config folder:      %W%%KMT_DIR%%X%
echo.
echo     %R%[1]%X%  %W%Set or change VirusTotal API key%X%
echo     %R%[2]%X%  %W%Remove saved API key%X%
echo     %R%[3]%X%  %W%Check for updates%X%
echo     %R%[4]%X%  %W%Open config folder%X%
echo     %R%[5]%X%  %W%Reset everything%X%          %G%removes key and first-run notice%X%
echo.
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/settings :: %W%"
echo %X%
if "%c%"=="1" call :setkey & goto settings
if "%c%"=="2" goto st_rmkey
if "%c%"=="3" set "KMT_MODE=update" & goto st_run
if "%c%"=="4" start "" explorer "%KMT_DIR%" & goto settings
if "%c%"=="5" goto st_reset
if "%c%"=="0" goto main
goto settings

:st_run
call :runps
goto settings

:st_rmkey
del "%KMT_DIR%\vt.key" >nul 2>&1
set "VTKEY="
echo %R%  [+] API key removed.%X%
timeout /t 1 >nul
goto settings

:st_reset
set "Y="
set /p "Y=%R%  Remove saved key and notice? (y/n) :: %W%"
echo %X%
if /i not "%Y%"=="y" goto settings
del "%KMT_DIR%\vt.key" >nul 2>&1
del "%KMT_DIR%\accepted" >nul 2>&1
set "VTKEY="
echo %R%  [+] Reset complete.%X%
timeout /t 1 >nul
goto settings

rem =====================================================================
rem                                 ABOUT
rem =====================================================================
:about
call :banner
echo %R%   //  ABOUT%X%
echo %D%  ============================================================================%X%
echo.
echo     %D%Tool      %W%KMT - Koadrillas Multi Tool  v%KMT_VER%%X%
echo     %D%Author    %R%Koadrilla%X%
echo     %D%GitHub    %W%%KMT_REPO%%X%
echo     %D%License   %W%MIT%X%
echo.
echo     %D%Data sources used by the tools:%X%
echo     %G%VirusTotal, RDAP, ip-api.com, XposedOrNot, Have I Been Pwned,%X%
echo     %G%crt.sh, Cloudflare, ipify and GitHub for update checks.%X%
echo.
echo     %D%Use KMT only on systems you own or are authorized to test.%X%
echo.
echo     %R%[G]%X%  %W%Open the GitHub page%X%
echo     %R%[0]%X%  %G%Back%X%
echo.
echo %D%  ----------------------------------------------------------------------------%X%
set "c="
set /p "c=%R%  KMT/about :: %W%"
echo %X%
if /i "%c%"=="g" start "" "%KMT_REPO%" & goto about
if "%c%"=="0" goto main
goto about

rem =====================================================================
rem                               HELPERS
rem =====================================================================
:runps
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%KMT_ENGINE%"
echo.
call :waitkey
goto :eof

:waitkey
echo.
echo %D%  ----------------------------------------------------------------------------%X%
echo %G%  Press any key to return...%X%
pause >nul
goto :eof

:quit
del "%KMT_ENGINE%" >nul 2>&1
cls
echo.
echo %R%   KMT closed. Stay safe.%X%
echo %G%   by Koadrilla  ::  github.com/Koadrilla/KMT%X%
echo.
endlocal
exit /b 0

#PS_BEGIN
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$mode = $env:KMT_MODE
$a    = $env:KMT_A
$key  = $env:VTKEY
$b    = $env:KMT_B

function Say($t, $c = 'White') { Write-Host $t -ForegroundColor $c }
function Head($t) {
    Write-Host ''
    Write-Host "  [ $t ]" -ForegroundColor Red
    Write-Host ('  ' + ('-' * 60)) -ForegroundColor DarkRed
}
function Row($k, $v) {
    if ($null -eq $v -or "$v" -eq '') { $v = '-' }
    Write-Host ('  ' + "$k".PadRight(18)) -ForegroundColor DarkRed -NoNewline
    Write-Host $v -ForegroundColor White
}
function Fail($m) { Write-Host "  [!] $m" -ForegroundColor Red }
function Ts($n) {
    if ($n) { [DateTimeOffset]::FromUnixTimeSeconds([long]$n).LocalDateTime.ToString('yyyy-MM-dd HH:mm') } else { '-' }
}
function StatusCode($e) {
    try { return [int]$e.Exception.Response.StatusCode } catch { return 0 }
}
function RowC($k, $v, $c) {
    Write-Host ('  ' + "$k".PadRight(18)) -ForegroundColor DarkRed -NoNewline
    Write-Host $v -ForegroundColor $c
}
function PingStats($target, $n = 8) {
    $p = New-Object Net.NetworkInformation.Ping
    $t = @(); $lost = 0
    for ($i = 0; $i -lt $n; $i++) {
        try {
            $r = $p.Send($target, 1500)
            if ($r.Status -eq 'Success') { $t += [int]$r.RoundtripTime } else { $lost++ }
        } catch { $lost++ }
        Start-Sleep -Milliseconds 120
    }
    $j = 0
    if ($t.Count -gt 1) {
        $d = @()
        for ($i = 1; $i -lt $t.Count; $i++) { $d += [math]::Abs($t[$i] - $t[$i - 1]) }
        $j = ($d | Measure-Object -Average).Average
    }
    $m = $null
    if ($t.Count) { $m = $t | Measure-Object -Average -Minimum -Maximum }
    [pscustomobject]@{
        Ok     = $t.Count
        Avg    = $(if ($m) { [math]::Round($m.Average, 1) } else { 0 })
        Min    = $(if ($m) { $m.Minimum } else { 0 })
        Max    = $(if ($m) { $m.Maximum } else { 0 })
        Jitter = [math]::Round($j, 1)
        Loss   = [math]::Round($lost * 100 / $n)
    }
}
function ShowPing($label, $s) {
    if (-not $s.Ok) { RowC $label 'unreachable (100% loss)' 'Red'; return }
    $c = 'White'
    if ($s.Loss -gt 5) { $c = 'Yellow' }
    RowC $label ("avg {0} ms   min {1}   max {2}   jitter {3}   loss {4}%" -f $s.Avg, $s.Min, $s.Max, $s.Jitter, $s.Loss) $c
}
function VT($path, $method = 'GET', $body = $null) {
    $h = @{ 'x-apikey' = $key; 'accept' = 'application/json' }
    $uri = "https://www.virustotal.com/api/v3/$path"
    if ($method -eq 'POST') {
        return Invoke-RestMethod -Uri $uri -Method Post -Headers $h -Body $body -ContentType 'application/x-www-form-urlencoded'
    }
    return Invoke-RestMethod -Uri $uri -Headers $h
}
function ShowStats($s) {
    $mal = [int]$s.malicious; $sus = [int]$s.suspicious
    $har = [int]$s.harmless;  $und = [int]$s.undetected
    $tot = $mal + $sus + $har + $und
    Head 'ANALYSIS'
    Row 'Malicious'  "$mal / $tot"
    Row 'Suspicious' "$sus / $tot"
    Row 'Harmless'   $har
    Row 'Undetected' $und
    Write-Host ''
    if ($mal -gt 0) { Write-Host "  VERDICT: DANGEROUS - flagged by $mal engines" -ForegroundColor Red }
    elseif ($sus -gt 0) { Write-Host '  VERDICT: SUSPICIOUS' -ForegroundColor Yellow }
    else { Write-Host '  VERDICT: CLEAN - no engines flagged this' -ForegroundColor White }
}
function ShowDetections($res) {
    if (-not $res) { return }
    $det = $res.PSObject.Properties | Where-Object { $_.Value.category -in 'malicious', 'suspicious' } | Select-Object -First 15
    if ($det) {
        Head 'DETECTIONS'
        foreach ($d in $det) { Row $d.Name $d.Value.result }
    }
}

function VTReport($hash, $path) {
    $r = $null
    try { $r = VT "files/$hash" }
    catch { if ((StatusCode $_) -ne 404) { throw } }
    if (-not $r) {
        Say '  Not found in the VirusTotal database.' Yellow
        if (-not $path) { return }
        $size = (Get-Item -LiteralPath $path).Length
        if ($size -gt 32MB) { Fail 'File is over 32 MB. Upload it manually at virustotal.com.'; return }
        if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { Fail 'curl.exe was not found, so the upload is unavailable.'; return }
        Say '  Note: uploaded files can be seen by VirusTotal and its security partners.' Gray
        $ans = Read-Host '  Upload this file for scanning? (y/n)'
        if ($ans -eq 'y') {
            Say '  Uploading...' Gray
            $null = & curl.exe -s -X POST 'https://www.virustotal.com/api/v3/files' -H "x-apikey: $key" -F "file=@$path"
            Say '  Submitted. Run this scan again in a minute to see results.' White
        }
        return
    }
    $at = $r.data.attributes
    Row 'Name'         $at.meaningful_name
    Row 'Type'         $at.type_description
    Row 'Size'         ("{0:N0} bytes" -f $at.size)
    Row 'Reputation'   $at.reputation
    if ($at.popular_threat_classification) { Row 'Threat label' $at.popular_threat_classification.suggested_threat_label }
    Row 'First seen'   (Ts $at.first_submission_date)
    Row 'Last scanned' (Ts $at.last_analysis_date)
    ShowStats $at.last_analysis_stats
    ShowDetections $at.last_analysis_results
    Write-Host ''
    Say "  Report: https://www.virustotal.com/gui/file/$($at.sha256)" Gray
}
function RandChar($set) {
    $max = 256 - (256 % $set.Length)
    $b = New-Object byte[] 1
    do { $script:rng.GetBytes($b) } while ($b[0] -ge $max)
    return $set[$b[0] % $set.Length]
}
function B64UrlDecode($s) {
    $s = $s.Replace('-', '+').Replace('_', '/')
    switch ($s.Length % 4) {
        2 { $s += '==' }
        3 { $s += '=' }
    }
    return [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($s))
}
function IsAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

try {
    switch ($mode) {

        'vtfile' {
            if (-not (Test-Path -LiteralPath $a -PathType Leaf)) { Fail 'File not found.'; break }
            Head 'VIRUSTOTAL FILE SCAN'
            Say '  Hashing file...' Gray
            $hash = (Get-FileHash -LiteralPath $a -Algorithm SHA256).Hash.ToLower()
            Row 'File' (Split-Path $a -Leaf)
            Row 'SHA-256' $hash
            VTReport $hash $a
        }

        'vthash' {
            Head 'VIRUSTOTAL HASH LOOKUP'
            $hv = (Read-Host '  Paste an MD5, SHA-1 or SHA-256 hash').Trim().ToLower()
            if ($hv -notmatch '^([a-f0-9]{32}|[a-f0-9]{40}|[a-f0-9]{64})$') { Fail 'That is not a valid MD5, SHA-1 or SHA-256 hash.'; break }
            Row 'Hash' $hv
            VTReport $hv $null
        }

        'subs' {
            Head 'SUBDOMAIN FINDER'
            $d = $a.Trim().ToLower() -replace '^https?://', '' -replace '/.*$', '' -replace '^\*\.', ''
            Row 'Domain' $d
            Say '  Querying certificate transparency logs (crt.sh), this can take a while...' Gray
            $resp = Invoke-WebRequest -Uri "https://crt.sh/?q=%25.$d&output=json" -UseBasicParsing -TimeoutSec 60
            $names = @{}
            foreach ($m in [regex]::Matches($resp.Content, '"name_value":"(.*?)"')) {
                foreach ($n in ($m.Groups[1].Value -split '\\n')) {
                    $n = $n.Trim().ToLower() -replace '^\*\.', ''
                    if ($n -and ($n -eq $d -or $n.EndsWith(".$d"))) { $names[$n] = $true }
                }
            }
            $list = @($names.Keys | Sort-Object)
            Head "FOUND $($list.Count) NAME(S)"
            foreach ($n in ($list | Select-Object -First 150)) { Write-Host "   $n" -ForegroundColor White }
            if ($list.Count -gt 150) { Say "   ...and $($list.Count - 150) more." Gray }
            if ($list.Count -eq 0) { Say '  Nothing found. The domain may have no public certificates.' Yellow }
            Write-Host ''
            Say '  Passive lookup only. Source: crt.sh' Gray
        }

        'redir' {
            Head 'REDIRECT TRACER'
            $u = $a.Trim()
            if ($u -notmatch '^https?://') { $u = 'http://' + $u }
            $start = ([Uri]$u).Host
            for ($i = 1; $i -le 12; $i++) {
                $req = [Net.HttpWebRequest]::Create($u)
                $req.AllowAutoRedirect = $false
                $req.UserAgent = 'Mozilla/5.0'
                $req.Timeout = 10000
                $resp = $null
                try { $resp = $req.GetResponse() }
                catch [Net.WebException] { $resp = $_.Exception.Response }
                if (-not $resp) { Fail "No response from $u"; break }
                $code = [int]$resp.StatusCode
                $loc = $resp.Headers['Location']
                $resp.Close()
                Row "Hop $i" "$code  $u"
                if ($code -ge 300 -and $code -lt 400 -and $loc) {
                    $u = (New-Object Uri ([Uri]$u), $loc).AbsoluteUri
                } else {
                    Write-Host ''
                    Row 'Final URL' $u
                    $endHost = ([Uri]$u).Host
                    if ($endHost -ne $start) { RowC 'Destination' "$endHost (different from $start)" 'Yellow' }
                    Say '  Tip: paste the final URL into the URL Scanner to check it.' Gray
                    break
                }
            }
        }

        'sysinfo' {
            Head 'SYSTEM OVERVIEW'
            $os  = Get-CimInstance Win32_OperatingSystem
            $cs  = Get-CimInstance Win32_ComputerSystem
            $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
            $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
            $bios = Get-CimInstance Win32_BIOS
            $up = (Get-Date) - $os.LastBootUpTime
            $tot = $os.TotalVisibleMemorySize / 1MB
            $free = $os.FreePhysicalMemory / 1MB
            Row 'Computer'     $env:COMPUTERNAME
            Row 'User'         "$env:USERDOMAIN\$env:USERNAME"
            Row 'Administrator' (IsAdmin)
            Row 'OS'           "$($os.Caption) (build $($os.BuildNumber))"
            Row 'Architecture' $os.OSArchitecture
            Row 'Installed'    $os.InstallDate.ToString('yyyy-MM-dd')
            Row 'Uptime'       ("{0}d {1}h {2}m" -f $up.Days, $up.Hours, $up.Minutes)
            Row 'Make / model' "$($cs.Manufacturer) $($cs.Model)"
            Row 'CPU'          $cpu.Name.Trim()
            Row 'Cores'        "$($cpu.NumberOfCores) cores, $($cpu.NumberOfLogicalProcessors) threads"
            Row 'RAM'          ("{0:N1} GB used of {1:N1} GB" -f ($tot - $free), $tot)
            Row 'GPU'          $gpu.Name
            Row 'BIOS'         $bios.SMBIOSBIOSVersion
            Row 'PowerShell'   $PSVersionTable.PSVersion.ToString()
        }

        'procs' {
            Head 'TOP PROCESSES BY MEMORY'
            Write-Host ('  ' + 'NAME'.PadRight(30) + 'PID'.PadRight(10) + 'MEMORY') -ForegroundColor DarkRed
            $all = Get-Process
            foreach ($p in ($all | Sort-Object WorkingSet64 -Descending | Select-Object -First 20)) {
                Write-Host ('  ' + "$($p.ProcessName)".PadRight(30) + "$($p.Id)".PadRight(10) + ("{0:N0} MB" -f ($p.WorkingSet64 / 1MB))) -ForegroundColor White
            }
            Write-Host ''
            Say "  $($all.Count) processes running." Gray
        }

        'disks' {
            Head 'DISK USAGE'
            foreach ($d in (Get-PSDrive -PSProvider FileSystem | Where-Object { $null -ne $_.Used -and ($_.Used + $_.Free) -gt 0 })) {
                $tot = $d.Used + $d.Free
                $pct = [int](100 * $d.Used / $tot)
                $bar = ('#' * [int]($pct / 5)).PadRight(20, '.')
                $col = 'White'; if ($pct -ge 90) { $col = 'Red' }
                Write-Host ("  {0}:  [{1}] {2,3}%   {3:N1} GB used of {4:N1} GB" -f $d.Name, $bar, $pct, ($d.Used / 1GB), ($tot / 1GB)) -ForegroundColor $col
            }
            Write-Host ''
            Say '  Red means a drive is 90% full or more.' Gray
        }

        'startup' {
            Head 'STARTUP PROGRAMS'
            $keys = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce'
            $count = 0
            foreach ($k in $keys) {
                if (-not (Test-Path $k)) { continue }
                $props = (Get-ItemProperty $k).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' }
                foreach ($p in $props) {
                    $count++
                    $v = "$($p.Value)"
                    if ($v.Length -gt 62) { $v = $v.Substring(0, 59) + '...' }
                    Row $p.Name $v
                }
            }
            foreach ($f in [Environment]::GetFolderPath('Startup'), [Environment]::GetFolderPath('CommonStartup')) {
                if (Test-Path $f) {
                    foreach ($i in (Get-ChildItem $f -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' })) { $count++; Row $i.Name '(startup folder)' }
                }
            }
            Write-Host ''
            Say "  $count startup entries. Remove unknown ones in Task Manager, Startup tab." Gray
        }

        'defender' {
            Head 'WINDOWS DEFENDER'
            try { $s = Get-MpComputerStatus }
            catch { Fail 'Defender status is unavailable. Another antivirus may be active.'; break }
            if ($s.AntivirusEnabled) { Row 'Antivirus' 'Enabled' } else { RowC 'Antivirus' 'DISABLED' 'Red' }
            if ($s.RealTimeProtectionEnabled) { Row 'Real-time' 'Enabled' } else { RowC 'Real-time' 'DISABLED' 'Red' }
            Row 'Signatures'     $s.AntivirusSignatureVersion
            Row 'Sig. updated'   $s.AntivirusSignatureLastUpdated
            Row 'Last quick scan' $s.QuickScanEndTime
            Row 'Last full scan'  $s.FullScanEndTime
            Write-Host ''
            $ans = Read-Host '  Run a quick scan now? (y/n)'
            if ($ans -eq 'y') {
                Say '  Scanning, please wait...' Gray
                try { Start-MpScan -ScanType QuickScan; Say '  Quick scan finished.' White }
                catch { Fail 'Could not start the scan. Try running KMT as Administrator.' }
            }
        }

        'hosts' {
            Head 'HOSTS FILE'
            $f = "$env:SystemRoot\System32\drivers\etc\hosts"
            Row 'File' $f
            $lines = @(Get-Content $f | Where-Object { $_.Trim() -and -not $_.Trim().StartsWith('#') })
            if ($lines.Count -eq 0) { Write-Host ''; Say '  Default hosts file, no custom entries.' White; break }
            Write-Host ''
            foreach ($l in $lines) {
                $p = $l.Trim() -split '\s+', 2
                RowC $p[0] $p[1] 'Yellow'
            }
            Write-Host ''
            Say '  Unexpected entries can redirect sites. Check that you recognise each one.' Gray
        }

        'u_pass' {
            Head 'PASSWORD GENERATOR'
            $script:rng = [Security.Cryptography.RandomNumberGenerator]::Create()
            $in = Read-Host '  Length, 8-128 (default 20)'
            $len = 20
            if ($in -match '^\d+$') { $len = [Math]::Min(128, [Math]::Max(8, [int]$in)) }
            $sym = Read-Host '  Include symbols? (Y/n)'
            $set = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789'
            if ($sym -ne 'n') { $set += '!@#$%^&*-_=+?' }
            $first = $null
            Write-Host ''
            for ($n = 1; $n -le 5; $n++) {
                $pw = -join (1..$len | ForEach-Object { RandChar $set })
                if ($n -eq 1) { $first = $pw }
                Write-Host "   $n. " -ForegroundColor DarkRed -NoNewline
                Write-Host $pw -ForegroundColor White
            }
            $bits = [int]($len * [math]::Log($set.Length, 2))
            Write-Host ''
            Row 'Strength' "about $bits bits of entropy"
            $ans = Read-Host '  Copy #1 to the clipboard? (y/n)'
            if ($ans -eq 'y') { Set-Clipboard -Value $first; Say '  Copied. Clear your clipboard after pasting.' Gray }
        }

        'u_b64' {
            Head 'BASE64 ENCODE / DECODE'
            $m = Read-Host '  [E]ncode or [D]ecode'
            $t = Read-Host '  Text'
            Write-Host ''
            if ($m -match '^[eE]') { Row 'Encoded' ([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($t))) }
            else { Row 'Decoded' ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($t.Trim()))) }
        }

        'u_hash' {
            Head 'TEXT HASHER'
            $t = Read-Host '  Text to hash'
            Write-Host ''
            foreach ($alg in 'MD5', 'SHA1', 'SHA256', 'SHA512') {
                $h = [Security.Cryptography.HashAlgorithm]::Create($alg)
                $hex = ($h.ComputeHash([Text.Encoding]::UTF8.GetBytes($t)) | ForEach-Object { $_.ToString('x2') }) -join ''
                Say "  $alg" Red
                Say "  $hex" White
            }
        }

        'u_url' {
            Head 'URL ENCODE / DECODE'
            $m = Read-Host '  [E]ncode or [D]ecode'
            $t = Read-Host '  Text'
            Write-Host ''
            if ($m -match '^[eE]') { Row 'Encoded' ([Uri]::EscapeDataString($t)) }
            else { Row 'Decoded' ([Uri]::UnescapeDataString($t)) }
        }

        'u_jwt' {
            Head 'JWT DECODER'
            Say '  Decoded locally. The signature is NOT verified.' Gray
            $t = (Read-Host '  Paste the JWT').Trim()
            $p = $t -split '\.'
            if ($p.Count -lt 2) { Fail 'That does not look like a JWT.'; break }
            $hdr = B64UrlDecode $p[0] | ConvertFrom-Json
            $pl  = B64UrlDecode $p[1] | ConvertFrom-Json
            Head 'HEADER'
            foreach ($x in $hdr.PSObject.Properties) { Row $x.Name $x.Value }
            Head 'PAYLOAD'
            foreach ($x in $pl.PSObject.Properties) {
                $v = $x.Value
                if ($v -is [pscustomobject]) { $v = $v | ConvertTo-Json -Compress }
                elseif ($v -is [array]) { $v = $v -join ', ' }
                elseif (([string]$x.Name -in 'exp', 'iat', 'nbf') -and $v -is [ValueType]) { $v = "$v  ($(Ts $v))" }
                Row $x.Name $v
            }
            if ($pl.exp) {
                Write-Host ''
                if ([DateTimeOffset]::FromUnixTimeSeconds([long]$pl.exp) -lt [DateTimeOffset]::UtcNow) { Say '  This token has EXPIRED.' Red }
                else { Say '  This token has not expired yet.' White }
            }
        }

        'u_ts' {
            Head 'TIMESTAMP CONVERTER'
            $in = (Read-Host '  Unix timestamp or date (blank for now)').Trim()
            if (-not $in) { $dt = [DateTimeOffset]::UtcNow }
            elseif ($in -match '^\d+$') {
                if ($in.Length -ge 13) { $dt = [DateTimeOffset]::FromUnixTimeMilliseconds([long]$in) }
                else { $dt = [DateTimeOffset]::FromUnixTimeSeconds([long]$in) }
            }
            else { $dt = [DateTimeOffset]::Parse($in) }
            Write-Host ''
            Row 'UTC'        $dt.UtcDateTime.ToString('yyyy-MM-dd HH:mm:ss')
            Row 'Local'      $dt.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')
            Row 'Unix (sec)' $dt.ToUnixTimeSeconds()
            Row 'Unix (ms)'  $dt.ToUnixTimeMilliseconds()
            Row 'ISO 8601'   $dt.ToString('o')
        }

        'u_guid' {
            Head 'GUID GENERATOR'
            1..5 | ForEach-Object { Write-Host "   $([guid]::NewGuid())" -ForegroundColor White }
        }

        'update' {
            Head 'UPDATE CHECK'
            Row 'Installed' $env:KMT_VER
            $rel = $null
            try { $rel = Invoke-RestMethod 'https://api.github.com/repos/Koadrilla/KMT/releases/latest' -Headers @{ 'User-Agent' = 'KMT' } -TimeoutSec 10 }
            catch {
                if ((StatusCode $_) -eq 404) {
                    Say '  No release has been published yet.' Yellow
                    Say '  Project page: https://github.com/Koadrilla/KMT' Gray
                    break
                }
                throw
            }
            $latest = "$($rel.tag_name)".TrimStart('v', 'V')
            Row 'Latest' $latest
            Write-Host ''
            $newer = $false
            try { $newer = ([version]$latest -gt [version]$env:KMT_VER) } catch { $newer = ($latest -ne $env:KMT_VER) }
            if ($newer) {
                Say '  A newer version is available.' Red
                Say '  Download: https://github.com/Koadrilla/KMT/releases/latest' White
            } else {
                Say '  You are up to date.' White
            }
        }

        'vturl' {
            Head 'VIRUSTOTAL URL SCAN'
            if ($a -notmatch '^https?://') { $a = 'http://' + $a }
            Row 'Target' $a
            $id = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($a)).TrimEnd('=').Replace('+', '-').Replace('/', '_')
            $r = $null
            try { $r = VT "urls/$id" }
            catch { if ((StatusCode $_) -ne 404) { throw } }
            if ($r) {
                $at = $r.data.attributes
                Row 'Title'        $at.title
                Row 'Final URL'    $at.last_final_url
                Row 'Last scanned' (Ts $at.last_analysis_date)
                ShowStats $at.last_analysis_stats
                ShowDetections $at.last_analysis_results
            } else {
                Say '  Not in database. Submitting for analysis...' Gray
                $sub = VT 'urls' 'POST' ('url=' + [Uri]::EscapeDataString($a))
                $aid = $sub.data.id
                $an = $null
                for ($i = 0; $i -lt 12; $i++) {
                    Start-Sleep -Seconds 4
                    $an = VT "analyses/$aid"
                    if ($an.data.attributes.status -eq 'completed') { break }
                    Say '  Waiting for engines...' Gray
                }
                ShowStats $an.data.attributes.stats
                ShowDetections $an.data.attributes.results
            }
            Write-Host ''
            Say "  Report: https://www.virustotal.com/gui/url/$id" Gray
        }

        'whois' {
            Head 'WHOIS / RDAP LOOKUP'
            $t = $a.Trim().ToLower() -replace '^https?://', '' -replace '/.*$', ''
            if ($t -match '^\d{1,3}(\.\d{1,3}){3}$' -or $t -match ':') {
                $r = Invoke-RestMethod "https://rdap.org/ip/$t"
                Row 'Query'   $t
                Row 'Name'    $r.name
                Row 'Handle'  $r.handle
                Row 'Type'    $r.type
                Row 'Country' $r.country
                Row 'Range'   "$($r.startAddress) - $($r.endAddress)"
                foreach ($e in $r.events) { Row $e.eventAction $e.eventDate }
            } else {
                $r = Invoke-RestMethod "https://rdap.org/domain/$t"
                Row 'Domain' $r.ldhName
                Row 'Status' ($r.status -join ', ')
                foreach ($e in $r.events) { Row $e.eventAction $e.eventDate }
                try {
                    $reg = $r.entities | Where-Object { $_.roles -contains 'registrar' } | Select-Object -First 1
                    $fn = ($reg.vcardArray[1] | Where-Object { $_[0] -eq 'fn' } | Select-Object -First 1)[3]
                    Row 'Registrar' $fn
                } catch { }
                foreach ($ns in $r.nameservers) { Row 'Nameserver' $ns.ldhName }
                Row 'DNSSEC' $r.secureDNS.delegationSigned
            }
        }

        'geoip' {
            Head 'IP GEOLOCATOR'
            $t = $a.Trim()
            $f = 'status,message,continent,country,countryCode,regionName,city,zip,lat,lon,timezone,isp,org,as,reverse,mobile,proxy,hosting,query'
            $r = Invoke-RestMethod "http://ip-api.com/json/${t}?fields=$f"
            if ($r.status -ne 'success') { Fail "Lookup failed: $($r.message)"; break }
            Row 'IP'        $r.query
            Row 'Country'   "$($r.country) ($($r.countryCode))"
            Row 'Continent' $r.continent
            Row 'Region'    $r.regionName
            Row 'City'      $r.city
            Row 'ZIP'       $r.zip
            Row 'Coords'    "$($r.lat), $($r.lon)"
            Row 'Timezone'  $r.timezone
            Row 'ISP'       $r.isp
            Row 'Org'       $r.org
            Row 'ASN'       $r.as
            Row 'Reverse DNS' $r.reverse
            Row 'Proxy/VPN' $r.proxy
            Row 'Hosting'   $r.hosting
            Row 'Mobile'    $r.mobile
            Write-Host ''
            Say "  Map: https://www.google.com/maps?q=$($r.lat),$($r.lon)" Gray
        }

        'leakmail' {
            Head 'LEAKED EMAIL LOOKUP'
            $e = $a.Trim()
            Row 'Email' $e
            $r = $null
            try { $r = Invoke-RestMethod "https://api.xposedornot.com/v1/check-email/$([Uri]::EscapeDataString($e))" }
            catch {
                if ((StatusCode $_) -eq 404) {
                    Write-Host ''
                    Say '  No known breaches found for this email.' White
                    break
                }
                throw
            }
            $list = @()
            foreach ($x in $r.breaches) { $list += $x }
            if ($list.Count -eq 0) { Say '  No known breaches found for this email.' White; break }
            Write-Host ''
            Say "  FOUND IN $($list.Count) BREACH(ES):" Red
            Write-Host ''
            foreach ($b in $list) { Write-Host '   [x] ' -ForegroundColor Red -NoNewline; Write-Host $b -ForegroundColor White }
            Write-Host ''
            Say '  Tip: change reused passwords and enable 2FA on affected accounts.' Gray
            Say '  Source: XposedOrNot' Gray
        }

        'leakpass' {
            Head 'LEAKED PASSWORD CHECK'
            Say '  Only the first 5 characters of the SHA-1 hash leave this PC.' Gray
            Say '  Your password is never sent or stored.' Gray
            Write-Host ''
            $sec  = Read-Host '  Enter password to test' -AsSecureString
            $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
            $pw   = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
            if (-not $pw) { Fail 'No password entered.'; break }
            $sha = [Security.Cryptography.SHA1]::Create()
            $h = ($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($pw)) | ForEach-Object { $_.ToString('X2') }) -join ''
            $pw = $null
            $pre = $h.Substring(0, 5)
            $suf = $h.Substring(5)
            $resp = Invoke-RestMethod "https://api.pwnedpasswords.com/range/$pre"
            $hit = $resp -split "`r?`n" | Where-Object { $_ -like "$suf*" } | Select-Object -First 1
            Write-Host ''
            if ($hit) {
                $n = [int](($hit -split ':')[1])
                Write-Host '  [!] PWNED: ' -ForegroundColor Red -NoNewline
                Write-Host ("this password appears {0:N0} times in known breaches. Do not use it." -f $n) -ForegroundColor White
            } else {
                Say '  Not found in any known breach corpus.' White
            }
            Say '  Source: Have I Been Pwned (Pwned Passwords)' Gray
        }

        'dns' {
            Head 'DNS RECORDS'
            $t = $a.Trim().ToLower() -replace '^https?://', '' -replace '/.*$', ''
            Row 'Domain' $t
            Write-Host ''
            foreach ($type in 'A', 'AAAA', 'MX', 'NS', 'TXT', 'CNAME') {
                $recs = $null
                try { $recs = Resolve-DnsName -Name $t -Type $type -ErrorAction Stop | Where-Object { $_.Type -eq $type } }
                catch { continue }
                foreach ($r in $recs) {
                    $v = switch ($type) {
                        'A'     { $r.IPAddress }
                        'AAAA'  { $r.IPAddress }
                        'MX'    { "$($r.Preference)  $($r.NameExchange)" }
                        'NS'    { $r.NameHost }
                        'CNAME' { $r.NameHost }
                        'TXT'   { ($r.Strings -join ' ') }
                    }
                    Row $type $v
                }
            }
        }

        'headers' {
            Head 'HTTP HEADER INSPECTOR'
            if ($a -notmatch '^https?://') { $a = 'https://' + $a }
            try { $r = Invoke-WebRequest -Uri $a -Method Head -UseBasicParsing -MaximumRedirection 5 }
            catch { $r = Invoke-WebRequest -Uri $a -Method Get -UseBasicParsing -MaximumRedirection 5 }
            Row 'URL'    $a
            Row 'Status' "$($r.StatusCode) $($r.StatusDescription)"
            Write-Host ''
            foreach ($k in $r.Headers.Keys) {
                $v = ($r.Headers[$k] -join '; ')
                if ($v.Length -gt 60) { $v = $v.Substring(0, 57) + '...' }
                Row $k $v
            }
            Head 'SECURITY HEADERS'
            foreach ($sh in 'Strict-Transport-Security', 'Content-Security-Policy', 'X-Frame-Options', 'X-Content-Type-Options', 'Referrer-Policy') {
                if ($r.Headers.ContainsKey($sh)) {
                    Write-Host '   [+] ' -ForegroundColor White -NoNewline; Write-Host $sh -ForegroundColor White
                } else {
                    Write-Host '   [-] ' -ForegroundColor Red -NoNewline; Write-Host "$sh (missing)" -ForegroundColor DarkRed
                }
            }
        }

        'netinfo' {
            Head 'NETWORK OVERVIEW'
            Row 'Hostname' $env:COMPUTERNAME
            Row 'User' "$env:USERDOMAIN\$env:USERNAME"
            $cfgs = @(Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' })
            foreach ($c in $cfgs) {
                Head $c.InterfaceAlias.ToUpper()
                $v4 = $c.IPv4Address | Select-Object -First 1
                Row 'Adapter'    $c.InterfaceDescription
                Row 'MAC'        $c.NetAdapter.MacAddress
                Row 'Link speed' $c.NetAdapter.LinkSpeed
                if ($v4) { Row 'IPv4' "$($v4.IPAddress)/$($v4.PrefixLength)" }
                Row 'IPv6'    (($c.IPv6Address | Select-Object -First 1).IPAddress)
                Row 'Gateway' ($c.IPv4DefaultGateway.NextHop -join ', ')
                Row 'DNS'     ($c.DNSServer.ServerAddresses -join ', ')
                try { Row 'DHCP' (Get-NetIPInterface -InterfaceIndex $c.InterfaceIndex -AddressFamily IPv4).Dhcp } catch { }
            }
        }

        'health' {
            Head 'CONNECTION HEALTH CHECK'
            Say '  Running tests, this takes about 15 seconds...' Gray
            $gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop
            $sg = $null
            if ($gw) { $sg = PingStats $gw 8 }
            $s1 = PingStats '1.1.1.1' 8
            $s2 = PingStats '8.8.8.8' 8
            $dnsMs = $null
            try { $dnsMs = [math]::Round((Measure-Command { Resolve-DnsName 'google.com' -DnsOnly -ErrorAction Stop | Out-Null }).TotalMilliseconds) } catch { }
            $pub = $null
            try { $pub = Invoke-RestMethod 'https://api.ipify.org' -TimeoutSec 6 } catch { }
            Head 'RESULTS'
            Row 'Public IP' $pub
            Row 'Gateway' $gw
            if ($sg) { ShowPing 'Router ping' $sg }
            ShowPing 'Cloudflare' $s1
            ShowPing 'Google' $s2
            if ($null -ne $dnsMs) { Row 'DNS lookup' "$dnsMs ms" } else { RowC 'DNS lookup' 'FAILED' 'Red' }
            Write-Host ''
            if ($sg -and $sg.Ok -eq 0) { Write-Host '  DIAGNOSIS: Router unreachable. Check the cable, Wi-Fi or adapter.' -ForegroundColor Red }
            elseif ($s1.Ok -eq 0 -and $s2.Ok -eq 0) { Write-Host '  DIAGNOSIS: Router is fine but there is no internet. Check your modem or ISP.' -ForegroundColor Red }
            elseif ($null -eq $dnsMs) { Write-Host '  DIAGNOSIS: Internet works but DNS is failing. Try the DNS Benchmark.' -ForegroundColor Red }
            elseif ($s1.Loss -gt 5 -or $s2.Loss -gt 5) { Write-Host '  DIAGNOSIS: Packet loss detected. The connection is unstable.' -ForegroundColor Yellow }
            else { Write-Host '  DIAGNOSIS: HEALTHY. Everything looks good.' -ForegroundColor White }
        }

        'portcheck' {
            Head 'PORT CHECKER'
            $port = 0
            if (-not [int]::TryParse($b, [ref]$port) -or $port -lt 1 -or $port -gt 65535) { Fail 'Invalid port. Use 1-65535.'; break }
            $ip = [Net.Dns]::GetHostAddresses($a) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
            if (-not $ip) { Fail 'Could not resolve that host to an IPv4 address.'; break }
            Row 'Host'    $a
            Row 'Address' $ip.ToString()
            Row 'Port'    $port
            $c = New-Object Net.Sockets.TcpClient
            $sw = [Diagnostics.Stopwatch]::StartNew()
            $open = $false
            try {
                $iar = $c.BeginConnect($ip, $port, $null, $null)
                if ($iar.AsyncWaitHandle.WaitOne(3000, $false)) { $c.EndConnect($iar); $open = $c.Connected }
            } catch { }
            $sw.Stop(); $c.Close()
            Write-Host ''
            if ($open) { Write-Host "  [+] OPEN  ($($sw.ElapsedMilliseconds) ms)" -ForegroundColor White }
            else { Write-Host '  [-] CLOSED or FILTERED' -ForegroundColor Red }
        }

        'portscan' {
            Head 'COMMON PORT SCAN'
            $ip = [Net.Dns]::GetHostAddresses($a) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
            if (-not $ip) { Fail 'Could not resolve that host to an IPv4 address.'; break }
            Row 'Host'    $a
            Row 'Address' $ip.ToString()
            $ports = @{ 21 = 'FTP'; 22 = 'SSH'; 23 = 'Telnet'; 25 = 'SMTP'; 53 = 'DNS'; 80 = 'HTTP'; 110 = 'POP3'; 135 = 'MS RPC'; 139 = 'NetBIOS'; 143 = 'IMAP'; 443 = 'HTTPS'; 445 = 'SMB'; 993 = 'IMAPS'; 995 = 'POP3S'; 1433 = 'MSSQL'; 1723 = 'PPTP'; 3306 = 'MySQL'; 3389 = 'RDP'; 5432 = 'PostgreSQL'; 5900 = 'VNC'; 5985 = 'WinRM'; 6379 = 'Redis'; 8080 = 'HTTP-Alt'; 8443 = 'HTTPS-Alt'; 27017 = 'MongoDB' }
            Say "  Scanning $($ports.Count) ports..." Gray
            $pending = @()
            foreach ($p in $ports.Keys) {
                $c = New-Object Net.Sockets.TcpClient
                $pending += [pscustomobject]@{ Port = [int]$p; C = $c; I = $c.BeginConnect($ip, [int]$p, $null, $null) }
            }
            Start-Sleep -Milliseconds 2500
            Head 'OPEN PORTS'
            $found = 0
            foreach ($x in ($pending | Sort-Object Port)) {
                $open = $false
                try { if ($x.I.IsCompleted) { $x.C.EndConnect($x.I); $open = $x.C.Connected } } catch { }
                $x.C.Close()
                if ($open) { $found++; RowC "$($x.Port)/tcp" $ports[$x.Port] 'Red' }
            }
            if ($found -eq 0) { Say '  No open ports found among the common ports.' White }
            Write-Host ''
            Say "  $found open, $($ports.Count - $found) closed or filtered." Gray
        }

        'lan' {
            Head 'LAN DEVICE DISCOVERY'
            $cfg = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
            if (-not $cfg) { Fail 'No active network connection found.'; break }
            $me   = ($cfg.IPv4Address | Select-Object -First 1).IPAddress
            $gw   = $cfg.IPv4DefaultGateway.NextHop
            $base = ($me -split '\.')[0..2] -join '.'
            Row 'Your IP'  $me
            Row 'Sweeping' "$base.0/24"
            Say '  Pinging 254 addresses...' Gray
            $tasks = foreach ($i in 1..254) {
                [pscustomobject]@{ T = (New-Object Net.NetworkInformation.Ping).SendPingAsync("$base.$i", 900) }
            }
            try { [void][Threading.Tasks.Task]::WaitAll([Threading.Tasks.Task[]]@($tasks | ForEach-Object { $_.T }), 10000) } catch { }
            Start-Sleep -Milliseconds 500
            $nb = @(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {
                $_.IPAddress -like "$base.*" -and $_.IPAddress -ne "$base.255" -and $_.LinkLayerAddress -and
                $_.LinkLayerAddress -notmatch '^(00-00-00-00|FF-FF-FF-FF)' -and $_.State -ne 'Unreachable'
            } | Sort-Object { [version]$_.IPAddress })
            Head 'DEVICES'
            Write-Host ('  ' + 'IP ADDRESS'.PadRight(17) + 'MAC ADDRESS'.PadRight(20) + 'HOSTNAME') -ForegroundColor DarkRed
            Write-Host ('  ' + $me.PadRight(17) + "$($cfg.NetAdapter.MacAddress)".PadRight(20) + '[this PC]') -ForegroundColor Red
            foreach ($n in $nb) {
                $name = ''
                try { $name = (Resolve-DnsName $n.IPAddress -DnsOnly -QuickTimeout -ErrorAction Stop | Select-Object -First 1).NameHost } catch { }
                $tag = ''
                if ($n.IPAddress -eq $gw) { $tag = '  [gateway]' }
                Write-Host ('  ' + "$($n.IPAddress)".PadRight(17) + "$($n.LinkLayerAddress)".PadRight(20) + $name + $tag) -ForegroundColor White
            }
            Write-Host ''
            Say "  $($nb.Count + 1) device(s) found on the subnet." Gray
        }

        'speed' {
            Head 'SPEED TEST'
            Say '  Server: Cloudflare (speed.cloudflare.com)' Gray
            Say '  Testing latency...' Gray
            $lat = PingStats '1.1.1.1' 8
            Say '  Testing download (25 MB)...' Gray
            $sw = [Diagnostics.Stopwatch]::StartNew()
            $wc = New-Object Net.WebClient
            $wc.Headers.Add('User-Agent', 'Mozilla/5.0')
            $data = $wc.DownloadData('https://speed.cloudflare.com/__down?bytes=25000000')
            $sw.Stop()
            $dl = ($data.Length * 8 / 1e6) / $sw.Elapsed.TotalSeconds
            Say '  Testing upload (10 MB)...' Gray
            $buf = New-Object byte[] 10000000
            $sw = [Diagnostics.Stopwatch]::StartNew()
            $null = Invoke-RestMethod -Uri 'https://speed.cloudflare.com/__up' -Method Post -Body $buf -ContentType 'application/octet-stream' -UserAgent 'Mozilla/5.0'
            $sw.Stop()
            $ul = (10000000 * 8 / 1e6) / $sw.Elapsed.TotalSeconds
            Head 'RESULT'
            Row 'Download' ("{0:N1} Mbps" -f $dl)
            Row 'Upload'   ("{0:N1} Mbps" -f $ul)
            ShowPing 'Latency' $lat
            Write-Host ''
            Say '  Single-stream estimate. Very fast lines may read lower than real capacity.' Gray
        }

        'dnsbench' {
            Head 'DNS BENCHMARK'
            $cur = $null
            try { $cur = (Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses } | Select-Object -First 1).ServerAddresses[0] } catch { }
            $servers = @(
                @{ N = 'Cloudflare'; IP = '1.1.1.1' },
                @{ N = 'Google';     IP = '8.8.8.8' },
                @{ N = 'Quad9';      IP = '9.9.9.9' },
                @{ N = 'OpenDNS';    IP = '208.67.222.222' }
            )
            if ($cur -and ($servers.IP -notcontains $cur)) { $servers = @(@{ N = 'Current'; IP = $cur }) + $servers }
            $doms = 'google.com', 'youtube.com', 'amazon.com', 'wikipedia.org', 'github.com', 'microsoft.com', 'cloudflare.com', 'reddit.com'
            Say "  Testing $($servers.Count) resolvers with $($doms.Count) lookups each..." Gray
            $res = @()
            foreach ($s in $servers) {
                $times = @(); $fail = 0
                foreach ($d in $doms) {
                    $sw = [Diagnostics.Stopwatch]::StartNew()
                    try { Resolve-DnsName $d -Server $s.IP -DnsOnly -ErrorAction Stop | Out-Null; $times += $sw.ElapsedMilliseconds } catch { $fail++ }
                }
                $avg = 9999
                if ($times.Count) { $avg = [math]::Round(($times | Measure-Object -Average).Average) }
                $res += [pscustomobject]@{ Name = $s.N; IP = $s.IP; Avg = $avg; Fail = $fail }
            }
            Head 'RESULTS (lower is faster)'
            $res = $res | Sort-Object Avg
            $first = $true
            foreach ($r in $res) {
                $bar = '#' * [int][math]::Min(36, [math]::Ceiling($r.Avg / 4))
                $lbl = "$($r.Name) ($($r.IP))"
                $val = if ($r.Avg -eq 9999) { 'no response' } else { "$($r.Avg) ms" }
                $tag = ''
                if ($first -and $r.Avg -ne 9999) { $tag = '  <- fastest'; $first = $false }
                Write-Host ('  ' + $lbl.PadRight(30)) -ForegroundColor White -NoNewline
                Write-Host ($val.PadRight(13)) -ForegroundColor Red -NoNewline
                Write-Host ($bar + $tag) -ForegroundColor DarkRed
            }
            Write-Host ''
            Say '  Tip: your current resolver may answer faster from cache.' Gray
        }

        'conns' {
            Head 'ACTIVE CONNECTIONS'
            $pn = @{}
            Get-Process | ForEach-Object { $pn[[int]$_.Id] = $_.ProcessName }
            $est = Get-NetTCPConnection -State Established | Where-Object { $_.RemoteAddress -notin '127.0.0.1', '::1' } | Sort-Object OwningProcess | Select-Object -First 40
            Write-Host ('  ' + 'PROCESS'.PadRight(24) + 'REMOTE'.PadRight(44) + 'LOCAL PORT') -ForegroundColor DarkRed
            foreach ($c in $est) {
                $name = $pn[[int]$c.OwningProcess]
                if (-not $name) { $name = "pid $($c.OwningProcess)" }
                Write-Host ('  ' + "$name".PadRight(24) + "$($c.RemoteAddress):$($c.RemotePort)".PadRight(44) + $c.LocalPort) -ForegroundColor White
            }
            Head 'LISTENING PORTS'
            Write-Host ('  ' + 'PORT'.PadRight(10) + 'PROCESS') -ForegroundColor DarkRed
            $ls = Get-NetTCPConnection -State Listen | Sort-Object LocalPort -Unique | Select-Object -First 30
            foreach ($c in $ls) {
                $name = $pn[[int]$c.OwningProcess]
                if (-not $name) { $name = "pid $($c.OwningProcess)" }
                Write-Host ('  ' + "$($c.LocalPort)".PadRight(10) + $name) -ForegroundColor White
            }
        }

        'wifi' {
            Head 'WI-FI SCANNER'
            $ifc = netsh wlan show interfaces
            if (($ifc | Out-String) -match 'no wireless interface|not running') { Fail 'No Wi-Fi adapter available.'; break }
            foreach ($l in $ifc) {
                if ($l -match '^\s+(SSID|BSSID|Radio type|Authentication|Channel|Receive rate \(Mbps\)|Transmit rate \(Mbps\)|Signal)\s+:\s+(.+)$') {
                    Row $matches[1] $matches[2].Trim()
                }
            }
            $rows = @(); $ssid = ''; $auth = ''; $sig = 0
            foreach ($l in (netsh wlan show networks mode=bssid)) {
                if ($l -match '^SSID \d+ : (.*)$') { $ssid = $matches[1].Trim(); if (-not $ssid) { $ssid = '(hidden)' }; $auth = '' }
                elseif ($l -match '^\s+Authentication\s+: (.*)$') { $auth = $matches[1].Trim() }
                elseif ($l -match '^\s+Signal\s+: (\d+)%') { $sig = [int]$matches[1] }
                elseif ($l -match '^\s+Channel\s+: (\d+)') { $rows += [pscustomobject]@{ SSID = $ssid; Auth = $auth; Signal = $sig; Channel = [int]$matches[1] } }
            }
            if ($rows.Count -eq 0) { Say '  No nearby networks found.' Yellow; break }
            Head 'NEARBY NETWORKS'
            Write-Host ('  ' + 'SSID'.PadRight(26) + 'SIGNAL'.PadRight(16) + 'CH'.PadRight(5) + 'SECURITY') -ForegroundColor DarkRed
            foreach ($r in ($rows | Sort-Object Signal -Descending | Select-Object -First 25)) {
                $bar = ('|' * [int]($r.Signal / 10)).PadRight(10)
                $nm = $r.SSID; if ($nm.Length -gt 24) { $nm = $nm.Substring(0, 24) }
                $col = 'White'; if ($r.Auth -eq 'Open') { $col = 'Red' }
                Write-Host ('  ' + $nm.PadRight(26) + "$bar $($r.Signal)%".PadRight(16) + "$($r.Channel)".PadRight(5) + $r.Auth) -ForegroundColor $col
            }
            Head 'BUSIEST CHANNELS'
            foreach ($g in ($rows | Group-Object Channel | Sort-Object Count -Descending | Select-Object -First 5)) { Row "Channel $($g.Name)" "$($g.Count) networks" }
            Write-Host ''
            Say '  Red rows are open (unencrypted) networks.' Gray
        }

        'ssl' {
            Head 'SSL CERTIFICATE CHECKER'
            $h = $a.Trim() -replace '^https?://', '' -replace '/.*$', ''
            $port = 443
            if ($h -match '^(.+):(\d+)$') { $h = $matches[1]; $port = [int]$matches[2] }
            $c = New-Object Net.Sockets.TcpClient
            $c.ReceiveTimeout = 6000; $c.SendTimeout = 6000
            $c.Connect($h, $port)
            $ssl = New-Object Net.Security.SslStream($c.GetStream(), $false, ([Net.Security.RemoteCertificateValidationCallback]{ $true }))
            $ssl.AuthenticateAsClient($h)
            $cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $chain = New-Object Security.Cryptography.X509Certificates.X509Chain
            $trusted = $chain.Build($cert)
            $days = [int]($cert.NotAfter - (Get-Date)).TotalDays
            $san = ($cert.Extensions | Where-Object { $_.Oid.Value -eq '2.5.29.17' } | ForEach-Object { $_.Format($false) }) -join ''
            if ($san.Length -gt 70) { $san = $san.Substring(0, 67) + '...' }
            Row 'Host'      "${h}:$port"
            Row 'Subject'   $cert.Subject
            Row 'Issuer'    $cert.Issuer
            Row 'Valid from' $cert.NotBefore.ToString('yyyy-MM-dd')
            Row 'Valid to'   $cert.NotAfter.ToString('yyyy-MM-dd')
            if ($days -lt 0) { RowC 'Days left' "EXPIRED ($([math]::Abs($days)) days ago)" 'Red' }
            elseif ($days -lt 30) { RowC 'Days left' "$days (renew soon)" 'Yellow' }
            else { Row 'Days left' $days }
            Row 'Protocol'  $ssl.SslProtocol
            Row 'Cipher'    "$($ssl.CipherAlgorithm) $($ssl.CipherStrength)-bit"
            Row 'Signature' $cert.SignatureAlgorithm.FriendlyName
            Row 'Names'     $san
            Row 'Thumbprint' $cert.Thumbprint
            if ($trusted) { Row 'Chain' 'Trusted' } else { RowC 'Chain' 'NOT trusted by this PC' 'Red' }
            $c.Close()
        }

        'hash' {
            if (-not (Test-Path -LiteralPath $a -PathType Leaf)) { Fail 'File not found.'; break }
            Head 'FILE HASHES'
            Row 'File' (Split-Path $a -Leaf)
            foreach ($alg in 'MD5', 'SHA1', 'SHA256') {
                Row $alg ((Get-FileHash -LiteralPath $a -Algorithm $alg).Hash.ToLower())
            }
        }
    }
}
catch {
    $c = StatusCode $_
    Write-Host ''
    if ($c -eq 401 -or $c -eq 403) { Fail "API key rejected (HTTP $c). Update it with [K] in the Recon menu." }
    elseif ($c -eq 429) { Fail 'Rate limit reached. Free VirusTotal keys allow 4 requests per minute.' }
    elseif ($c -eq 404) { Fail 'Nothing found for that query (HTTP 404).' }
    else { Fail $_.Exception.Message }
}
