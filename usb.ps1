### USB Flap Monitor & Logger ###
# Set your log file path here
$LogFile = "c:\tools\USB_Flap_Log.txt" 

$query = "SELECT * FROM __InstanceOperationEvent WITHIN 1 WHERE TargetInstance ISA 'Win32_PnPEntity'"

Register-WmiEvent -Query $query -SourceIdentifier "USBWatch" -Action {
    # We need to access the log file path from the main scope
    $logPath = $Event.MessageData 

    $evt = $Event.SourceEventArgs.NewEvent
    $device = $evt.TargetInstance
    $type = "UNKNOWN"
    
    if ($evt.Path.Class -match "__InstanceCreationEvent") { $type = "CONNECTED   " }
    elseif ($evt.Path.Class -match "__InstanceDeletionEvent") { $type = "DISCONNECTED" }

    # Filter to only show USB or HID devices
    if ($device.DeviceID -match "USB") {
        # 1. Create the formatted string with timestamp
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $outputLine = "[$timestamp] [$type] $($device.Name) ($($device.DeviceID))"

        # 2. Write to Console (with Color)
        Write-Host $outputLine -ForegroundColor Cyan

        # 3. Write to File (The "Tee")
        # -Force ensures it creates the file if it doesn't exist
        Add-Content -Path $logPath -Value $outputLine -Force
    }
} -MessageData $LogFile

Write-Host "Monitoring USB events and logging to $LogFile..."
Write-Host "Run 'Unregister-Event USBWatch' to stop." -ForegroundColor Yellow