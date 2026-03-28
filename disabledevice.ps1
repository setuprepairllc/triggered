### USB Flap Sentry ###
# This script monitors for a specific 'Unknown Device' and disables it immediately.

# The exact ID from your log
$TargetInstanceID = "USB\VID_0000&PID_0002\5&B1D74CE&0&6"

Write-Host "Sentry Active. Waiting for device: $TargetInstanceID" -ForegroundColor Cyan

$query = "SELECT * FROM __InstanceOperationEvent WITHIN 1 WHERE TargetInstance ISA 'Win32_PnPEntity' AND TargetInstance.DeviceID = '$TargetInstanceID'"

Register-WmiEvent -Query $query -SourceIdentifier "USBKiller" -Action {
    $evt = $Event.SourceEventArgs.NewEvent
    $device = $evt.TargetInstance

    # If the device is trying to connect (Creation) or Update (Modification)
    if ($evt.Path.Class -match "__InstanceCreationEvent|__InstanceModificationEvent") {
        Write-Host "[DETECTED] Flapping Device Found!" -ForegroundColor Yellow
        
        # Check if it is already disabled to avoid spamming the command
        # Status 'Error', 'Disabled', or specific ConfigManagerErrorCode can indicate state
        # But force disabling is usually safest for flapping devices.
        
        Try {
            Write-Host "   Attempting to DISABLE..." -NoNewline
            Disable-PnpDevice -InstanceId $device.DeviceID -Confirm:$false -ErrorAction Stop
            Write-Host " SUCCESS." -ForegroundColor Green
        }
        Catch {
            Write-Host " FAILED." -ForegroundColor Red
            Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host "   (Did you run PowerShell as Administrator?)" -ForegroundColor Magenta
        }
    }
}

Write-Host "Monitoring... (Press Ctrl+C to pause, but you must run 'Unregister-Event USBKiller' to fully stop)"