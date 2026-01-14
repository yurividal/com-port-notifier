#Requires -RunAsAdministrator
#Requires -Version 5.1

<#
.SYNOPSIS
    Install COM Port Monitor Daemon
.DESCRIPTION
    Installs the COM Port Monitor as a scheduled task that runs at system startup
.NOTES
    Must be run as Administrator
#>

$ErrorActionPreference = "Stop"

# Get the script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$MonitorScript = Join-Path $ScriptDir "COMPortMonitor.ps1"

# Verify the monitor script exists
if (-not (Test-Path $MonitorScript)) {
    Write-Error "COMPortMonitor.ps1 not found in $ScriptDir"
    exit 1
}

Write-Host "Installing COM Port Monitor..." -ForegroundColor Cyan

# Task name
$TaskName = "COMPortMonitor"

# Check if task already exists
$existingTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
if ($existingTask) {
    Write-Host "Removing existing task..." -ForegroundColor Yellow
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
}

# Create the scheduled task action
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$MonitorScript`""

# Create trigger for system startup
$trigger = New-ScheduledTaskTrigger -AtStartup

# Create trigger for user logon (as backup)
$triggerLogon = New-ScheduledTaskTrigger -AtLogOn

# Set to run whether user is logged on or not, with highest privileges
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest

# Task settings
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit (New-TimeSpan -Days 365)

# Register the scheduled task
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger, $triggerLogon -Principal $principal -Settings $settings -Description "Monitors for USB-to-serial (COM port) adapters and displays notifications with COM port numbers" | Out-Null

Write-Host "✓ Scheduled task created successfully" -ForegroundColor Green

# Start the task immediately
Write-Host "Starting COM Port Monitor..." -ForegroundColor Cyan
Start-ScheduledTask -TaskName $TaskName

# Wait a moment and check if it's running
Start-Sleep -Seconds 2
$task = Get-ScheduledTask -TaskName $TaskName
$taskInfo = Get-ScheduledTaskInfo -TaskName $TaskName

if ($task.State -eq "Running" -or $taskInfo.LastTaskResult -eq 267009) {
    Write-Host "✓ COM Port Monitor is now running!" -ForegroundColor Green
    Write-Host ""
    Write-Host "The monitor will:" -ForegroundColor White
    Write-Host "  • Start automatically when Windows boots" -ForegroundColor Gray
    Write-Host "  • Run in the background" -ForegroundColor Gray
    Write-Host "  • Show notifications when USB serial devices are connected" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Log file location: $env:TEMP\COMPortMonitor.log" -ForegroundColor Gray
    Write-Host ""
    Write-Host "To uninstall, run: .\Uninstall-COMMonitor.ps1" -ForegroundColor Yellow
}
else {
    Write-Warning "Task created but may not be running. Check Task Scheduler for details."
    Write-Host "Task State: $($task.State)" -ForegroundColor Gray
    Write-Host "Last Result: $($taskInfo.LastTaskResult)" -ForegroundColor Gray
}

