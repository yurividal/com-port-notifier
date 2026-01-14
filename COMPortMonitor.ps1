#Requires -Version 5.1

<#
.SYNOPSIS
    USB COM Port Monitor Daemon
.DESCRIPTION
    Monitors for new USB-to-serial (COM port) adapters and displays a popup notification
    with the assigned COM port number when a device is plugged in.
.NOTES
    Author: Antigravity AI
    Version: 1.0
#>

# Set up logging
$LogPath = "$env:TEMP\COMPortMonitor.log"
$MaxLogSize = 1MB

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] $Message"
    
    # Rotate log if too large
    if (Test-Path $LogPath) {
        if ((Get-Item $LogPath).Length -gt $MaxLogSize) {
            Remove-Item $LogPath -Force
        }
    }
    
    Add-Content -Path $LogPath -Value $logMessage
}

function Show-COMPortNotification {
    param(
        [string]$ComPort,
        [string]$DeviceName
    )
    
    Write-Log "Showing notification for $ComPort - $DeviceName"
    
    # Use Windows Toast Notification (Windows 10/11)
    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
        
        # Use a well-known AppID to ensure notification is not blocked
        $APP_ID = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        
        $toastXml = @"
<toast>
    <visual>
        <binding template="ToastGeneric">
            <text>USB Serial Device Connected</text>
            <text>$ComPort assigned to device</text>
            <text>$DeviceName</text>
        </binding>
    </visual>
    <audio src="ms-winsoundevent:Notification.Default" />
</toast>
"@
        
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml($toastXml)
        $toast = New-Object Windows.UI.Notifications.ToastNotification $xml
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($APP_ID).Show($toast)
        
        Write-Log "Toast notification displayed successfully"
    }
    catch {
        Write-Log "Toast notification failed: $_"
        # Fallback to balloon tip using Windows Forms
        try {
            Add-Type -AssemblyName System.Windows.Forms
            
            $notification = New-Object System.Windows.Forms.NotifyIcon
            $notification.Icon = [System.Drawing.SystemIcons]::Information
            $notification.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
            $notification.BalloonTipText = "$ComPort assigned to device`n$DeviceName"
            $notification.BalloonTipTitle = "USB Serial Device Connected"
            $notification.Visible = $true
            $notification.ShowBalloonTip(5000)
            
            # Clean up after 6 seconds
            Start-Sleep -Seconds 6
            $notification.Dispose()
            
            Write-Log "Balloon notification displayed successfully"
        }
        catch {
            Write-Log "Balloon notification also failed: $_"
        }
    }
}

function Get-COMPortFromDevice {
    param([string]$DeviceName)
    
    # Extract COM port number from device name
    if ($DeviceName -match '\(COM(\d+)\)') {
        return "COM$($Matches[1])"
    }
    return $null
}

# Main monitoring loop
Write-Log "=== COM Port Monitor Started ==="
Write-Log "Monitoring for USB serial device connections..."

# Register WMI event for new PnP devices with a 1-second interval for faster response
$query = "SELECT * FROM __InstanceCreationEvent WITHIN 1 WHERE TargetInstance ISA 'Win32_PnPEntity'"

try {
    Register-WmiEvent -Query $query -SourceIdentifier "USBDeviceArrival" -Action {
        $device = $Event.SourceEventArgs.NewEvent.TargetInstance
        
        # Check if this is a COM port device
        if ($device.Name -match 'COM\d+') {
            $comPort = $null
            $deviceName = $device.Name
            
            # Extract COM port number
            if ($deviceName -match '\(COM(\d+)\)') {
                $comPort = "COM$($Matches[1])"
            }
            
            if ($comPort) {
                # Load the function in this scope
                function Write-Log {
                    param([string]$Message)
                    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
                    $logMessage = "[$timestamp] $Message"
                    $LogPath = "$env:TEMP\COMPortMonitor.log"
                    Add-Content -Path $LogPath -Value $logMessage -ErrorAction SilentlyContinue
                }
                
                function Show-COMPortNotification {
                    param(
                        [string]$ComPort,
                        [string]$DeviceName
                    )
                    
                    Write-Log "Showing notification for $ComPort - $DeviceName"
                    
                    try {
                        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
                        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
                        
                        $APP_ID = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
                        
                        $toastXml = @"
<toast>
    <visual>
        <binding template="ToastGeneric">
            <text>USB Serial Device Connected</text>
            <text>$ComPort assigned to device</text>
            <text>$DeviceName</text>
        </binding>
    </visual>
    <audio src="ms-winsoundevent:Notification.Default" />
</toast>
"@
                        
                        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
                        $xml.LoadXml($toastXml)
                        $toast = New-Object Windows.UI.Notifications.ToastNotification $xml
                        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($APP_ID).Show($toast)
                        
                        Write-Log "Toast notification displayed successfully with AppID: $APP_ID"
                    }
                    catch {
                        Write-Log "Toast notification failed: $_"
                        try {
                            Add-Type -AssemblyName System.Windows.Forms
                            
                            $notification = New-Object System.Windows.Forms.NotifyIcon
                            $notification.Icon = [System.Drawing.SystemIcons]::Information
                            $notification.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Info
                            $notification.BalloonTipText = "$ComPort assigned to device`n$DeviceName"
                            $notification.BalloonTipTitle = "USB Serial Device Connected"
                            $notification.Visible = $true
                            $notification.ShowBalloonTip(5000)
                            
                            Start-Sleep -Seconds 6
                            $notification.Dispose()
                            
                            Write-Log "Balloon notification displayed successfully"
                        }
                        catch {
                            Write-Log "Balloon notification also failed: $_"
                        }
                    }
                }
                
                Write-Log "Detected new COM port device: $deviceName"
                Show-COMPortNotification -ComPort $comPort -DeviceName $deviceName
            }
        }
    }
    
    Write-Log "WMI event handler registered successfully"
    
    # Keep the script running
    while ($true) {
        Start-Sleep -Seconds 30
    }
}
catch {
    Write-Log "Error in main loop: $_"
    throw
}
finally {
    # Cleanup
    Unregister-Event -SourceIdentifier "USBDeviceArrival" -ErrorAction SilentlyContinue
    Write-Log "=== COM Port Monitor Stopped ==="
}
