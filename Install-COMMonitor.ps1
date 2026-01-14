#Requires -RunAsAdministrator
#Requires -Version 5.1

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$MonitorScript = Join-Path $ScriptDir "COMPortMonitor.ps1"

if (-not (Test-Path $MonitorScript)) {
    Write-Error "COMPortMonitor.ps1 not found in $ScriptDir"
    exit 1
}

Write-Host "Installing COM Port Monitor..."

$TaskName = "COMPortMonitor"

$existingTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
if ($existingTask) {
    Write-Host "Removing existing task..."
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
}

# Run as the current user at logon to ensure notifications work
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$MonitorScript`""
$triggerLogon = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal -LogonType Interactive -RunLevel Highest

# Task settings
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit (New-TimeSpan -Days 365)

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $triggerLogon -Principal $principal -Settings $settings -Description "Monitors for USB-to-serial adapters" | Out-Null

Write-Host "Task created successfully"

# Note: Since it's an interactive task, it's better to tell the user to logout/login or start it manually in their session
Write-Host "Starting COM Port Monitor in your session..."
Start-ScheduledTask -TaskName $TaskName

Start-Sleep -Seconds 2
$task = Get-ScheduledTask -TaskName $TaskName
if ($task.State -eq "Running") {
    Write-Host "COM Port Monitor is now running!"
}
else {
    Write-Host "Task registered. It will start at your next login or you can start it manually."
}

Write-Host ""
Write-Host "Log file: $env:TEMP\COMPortMonitor.log"
