#Requires -RunAsAdministrator
#Requires -Version 5.1

<#
.SYNOPSIS
    Uninstall COM Port Monitor Daemon
.DESCRIPTION
    Stops and removes the COM Port Monitor scheduled task
.NOTES
    Must be run as Administrator
#>

$ErrorActionPreference = "Stop"

$TaskName = "COMPortMonitor"

Write-Host "Uninstalling COM Port Monitor..." -ForegroundColor Cyan

# Check if task exists
$task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue

if ($task) {
    # Stop the task if running
    Write-Host "Stopping task..." -ForegroundColor Yellow
    Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    
    # Wait a moment for it to stop
    Start-Sleep -Seconds 2
    
    # Remove the task
    Write-Host "Removing scheduled task..." -ForegroundColor Yellow
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    
    Write-Host "✓ COM Port Monitor has been uninstalled successfully" -ForegroundColor Green
    
    # Ask about log file
    $logPath = "$env:TEMP\COMPortMonitor.log"
    if (Test-Path $logPath) {
        Write-Host ""
        $response = Read-Host "Delete log file at $logPath? (Y/N)"
        if ($response -eq 'Y' -or $response -eq 'y') {
            Remove-Item $logPath -Force
            Write-Host "✓ Log file deleted" -ForegroundColor Green
        }
    }
} else {
    Write-Host "COM Port Monitor task not found. Nothing to uninstall." -ForegroundColor Yellow
}
