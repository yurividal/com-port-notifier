# COM Port Notifier 🚀

A lightweight Windows daemon that automatically detects when you plug in a USB-to-serial adapter and displays a popup notification with the assigned COM port number.

No more opening Device Manager just to see which port your console cable got!

![Notification Example](https://raw.githubusercontent.com/yurividal/com-port-notifier/main/assets/preview.png)

## Features

- ✨ **Instant Detection**: Monitors for new USB serial devices in real-time.
- 🔔 **Toast Notifications**: Shows the COM port number as a native Windows notification.
- 🚀 **Auto-Start**: Automatically runs in the background when you log in.
- 💡 **Lightweight**: Minimal CPU and RAM usage.
- 🛠️ **Seamless Integration**: Uses native PowerShell and WMI (no external dependencies).

## Quick Install (PowerShell)

Open PowerShell as **Administrator** and run this command:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/yurividal/com-port-notifier/main/Install-COMMonitor.ps1'))
```

*Alternatively, download the repository and run `.\Install-COMMonitor.ps1` as Administrator.*

## Manual Installation

1. **Clone the repository:**
   ```powershell
   git clone https://github.com/yurividal/com-port-notifier.git
   cd com-port-notifier
   ```

2. **Run the installer as Administrator:**
   ```powershell
   .\Install-COMMonitor.ps1
   ```

## Uninstallation

To remove the notifier, run this command as Administrator from the project folder:
```powershell
.\Uninstall-COMMonitor.ps1
```

## How it Works

The notifier runs as a Windows Scheduled Task in your user session (to allow UI notifications). It listens for WMI events (`__InstanceCreationEvent` for `Win32_PnPEntity`) and filters for devices that contain "COM" in their name.

When a match is found, it extracts the port number (e.g., `COM3`) and triggers a Windows Toast Notification using the PowerShell AppID to ensure it bypasses Focus Assist / DND settings when possible.

## Logging

Logs are stored in your temporary folder:
`%TEMP%\COMPortMonitor.log`

## License

MIT
