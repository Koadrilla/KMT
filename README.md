# KMT - Koadrillas Multi Tool

![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-b00000)
![Language](https://img.shields.io/badge/made%20with-Batch%20%2B%20PowerShell-b00000)
![License](https://img.shields.io/badge/license-MIT-b00000)

A red-themed, menu-driven toolkit for **recon, networking, system checks and everyday utilities**, all in a single `KMT.bat` file. No installer, no dependencies, nothing to compile. Just double-click and go.

Made by **[Koadrilla](https://github.com/Koadrilla)** - project page: <https://github.com/Koadrilla/KMT>

```
       _  __ __  __ _____
      | |/ /|  \/  |_   _|
      | ' / | |\/| | | |
      | . \ | |  | | | |
      |_|\_\|_|  |_| |_|
```

><img width="773" height="633" alt="Screenshot" src="https://github.com/user-attachments/assets/80cfcc2a-f460-40ee-ae65-b17b149aaa17" />

> <!-- ![KMT screenshot](screenshot.png) -->

---

## Features

### Recon Suite
| Tool | What it does |
|---|---|
| VirusTotal File Scanner | Hashes a file (SHA-256), looks it up on VirusTotal, optionally uploads it if unknown |
| URL Scanner | Scans a link with 70+ engines and shows detections |
| WHOIS / RDAP Lookup | Registrar, dates, nameservers for a domain, or owner info for an IP |
| IP Geolocator | Country, city, ISP, ASN, reverse DNS, proxy / VPN / hosting flags |
| Leaked Email Lookup | Lists known data breaches that include an email address |
| Leaked Password Check | Checks a password against known breaches using k-anonymity (the password never leaves your PC) |
| DNS Records Lookup | A, AAAA, MX, NS, TXT and CNAME records |
| HTTP Header Inspector | Shows response headers and flags missing security headers |
| File Hash Calculator | MD5, SHA-1 and SHA-256 of any file |
| VirusTotal Hash Lookup | Check a pasted MD5 / SHA-1 / SHA-256 without having the file |
| Subdomain Finder | Passive discovery through certificate transparency logs |
| Redirect Tracer | Follows a short link hop by hop to reveal where it really goes |

### Network Suite
Network overview, connection health check with diagnosis, ping, traceroute, single port checker, common port scan, LAN device discovery, speed test, DNS benchmark, active connections with process names, Wi-Fi scanner, SSL certificate checker, and network repair (flush DNS, renew IP, reset Winsock / TCP-IP).

### System Tools
System overview, top processes, disk usage, startup programs, Windows Defender status with optional quick scan, hosts file viewer, and temp file cleanup.

### Utilities
Secure password generator, Base64 and URL encoders, text hasher, JWT decoder (local only), Unix timestamp converter, GUID generator.

### Settings
Save or remove your VirusTotal API key, check for updates, open the config folder, reset everything.

---

## Requirements

- **Windows 10 or Windows 11** (colors use ANSI escape codes)
- **Windows PowerShell 5.1** (already built into Windows)
- Internet access for the recon tools, speed test and update check
- *Optional:* a free [VirusTotal API key](https://www.virustotal.com/gui/join-us) for the file, URL and hash scanners

Nothing else to install. `curl.exe` (used only for VirusTotal uploads) ships with Windows 10 and 11.

---

## Install

**Option 1 - Download (easiest)**
1. Go to the [Releases page](https://github.com/Koadrilla/KMT/releases) and download the latest ZIP, or click **Code > Download ZIP** on the main page.
2. Extract it anywhere.
3. Double-click **`KMT.bat`**.

**Option 2 - Git**
```
git clone https://github.com/Koadrilla/KMT.git
cd KMT
KMT.bat
```

> **Important:** KMT.bat needs Windows line endings (CRLF). Download it with one of the methods above. Do **not** copy-paste the file contents into an editor, and do not save it from a browser's "raw" view, as that can change the line endings and break the menus.

> If Windows shows a SmartScreen warning, click **More info > Run anyway**. The script is plain text, so you can open it in Notepad and read exactly what it does before running it.

For the best experience use **Windows Terminal** or the classic console and let KMT size the window for you. Tools that need Administrator rights (Network Repair) will tell you: right-click `KMT.bat` and choose **Run as administrator**.

---

## First run

1. A short notice explains that KMT is for authorized use only. Type `y` to continue.
2. Use the number or letter shown in each menu to pick a tool. `0` always goes back.
3. For the VirusTotal tools, KMT asks for your API key the first time. Paste it once and it is saved.

### Where settings are stored
KMT stores everything in `%APPDATA%\KMT`:

| File | Purpose |
|---|---|
| `vt.key` | Your VirusTotal API key (plain text, on your PC only) |
| `accepted` | Marks that you accepted the first-run notice |
| `kmt_engine.ps1` | Temporary copy of the PowerShell engine, rebuilt every launch and deleted on exit |

Your key is **never** stored in `KMT.bat`, so it is safe to fork or share the script. Use **Settings > Remove saved API key** or delete the folder to wipe it.

---

## Privacy: what is sent where

Most tools run entirely on your PC. These contact third-party services:

| Tool | Service | What is sent |
|---|---|---|
| VirusTotal file / hash | virustotal.com | File hash (and the file itself only if you choose to upload) |
| URL Scanner | virustotal.com | The URL |
| WHOIS / RDAP | rdap.org and registry servers | Domain or IP |
| IP Geolocator | ip-api.com (HTTP) | IP address |
| Leaked Email Lookup | xposedornot.com | Email address |
| Leaked Password Check | api.pwnedpasswords.com | First 5 characters of the SHA-1 hash only |
| Subdomain Finder | crt.sh | Domain |
| Speed Test | speed.cloudflare.com | Test traffic |
| Health Check | api.ipify.org | Your public IP is requested |
| Update Check | api.github.com | A request for the latest release |

Uploaded files on VirusTotal can be viewed by VirusTotal and its security partners. Do not upload anything private.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Garbled text like `←[91m` instead of colors | Use Windows 10 1909 or newer, or open KMT in Windows Terminal |
| Window looks too big or too small | Resize the window by hand, or edit the `mode con: cols=100 lines=40` line near the top of `KMT.bat` |
| "Could not unpack the KMT engine" | The file was modified or PowerShell is blocked. Re-download KMT.bat and check that your antivirus or company policy allows PowerShell |
| Menus jump to the wrong place or flicker | The file lost its CRLF line endings. Re-download it (see the Install note) |
| Antivirus flags the file | Batch files that call PowerShell can trigger heuristics. The code is open: read it, or build your own copy from source |
| "API key rejected" | Re-enter the key in **Settings**. Free keys allow 4 requests per minute |
| Network Repair says it needs Administrator | Right-click `KMT.bat` and choose **Run as administrator** |
| Wi-Fi Scanner shows nothing | The PC needs a Wi-Fi adapter, and Windows must be set to an English display language for the parser |
| PowerShell errors about "constrained language mode" | Your organization restricts PowerShell. Many tools will not work there |

---

## How it works

`KMT.bat` is one file with two parts:

1. **Batch front end** - menus, colors and navigation.
2. **PowerShell engine** - everything after the `#PS_BEGIN` marker at the bottom. On launch, KMT copies that section to `%APPDATA%\KMT\kmt_engine.ps1` and runs it with a `KMT_MODE` value to pick the tool.

### Adding your own tool
1. Add a line to a menu and a label that sets `KMT_MODE` (for example `set "KMT_MODE=mytool"`) then runs `call :runps`.
2. Add a matching `'mytool' { ... }` block inside the `switch ($mode)` in the PowerShell section.

Please keep the file **ASCII-only with CRLF line endings**. The included `.gitattributes` helps Git preserve this.

---

## Contributing

Issues and pull requests are welcome at <https://github.com/Koadrilla/KMT>. Ideas for new tools, bug reports and fixes are all appreciated. Please test on a clean Windows 10 or 11 machine before opening a PR.

---

## Disclaimer

KMT is provided for **education, troubleshooting and authorized security testing**. Only scan, probe or look up systems and accounts you own or have explicit permission to test. The author is not responsible for misuse or damage. This software is provided "as is", without warranty of any kind.

## License

[MIT](LICENSE) - Copyright (c) 2026 Koadrilla
