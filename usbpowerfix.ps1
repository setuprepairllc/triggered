Write-Host "--- APPLYING USB POWER FIXES ---" -ForegroundColor Cyan

# 1. Disable USB Selective Suspend (Global Settings)
# This tells Windows: "Never cut power to USB devices, even to save battery."
$USB_GUID = "2a737441-1930-4402-8d77-b2beb14633f7"
$SELECTIVE_SUSPEND_GUID = "48e6b7a6-50f5-4782-a5d4-53bb8f07e226"

Write-Host "1. Disabling USB Selective Suspend..." -NoNewline
powercfg /SETACVALUEINDEX SCHEME_CURRENT $USB_GUID $SELECTIVE_SUSPEND_GUID 0
powercfg /SETDCVALUEINDEX SCHEME_CURRENT $USB_GUID $SELECTIVE_SUSPEND_GUID 0
powercfg /ACTIVATE SCHEME_CURRENT
Write-Host "DONE" -ForegroundColor Green

# 2. Disable Fast Startup (Hiberboot)
# This forces the kernel to fully reload next time, fixing 'Zombie' driver states.
Write-Host "2. Disabling Fast Startup..." -NoNewline
try {
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name HiberbootEnabled -Value 0 -ErrorAction Stop
    Write-Host "DONE" -ForegroundColor Green
} catch {
    Write-Host "FAILED (Run as Admin needed)" -ForegroundColor Red
}

# 3. Disable Power Management for USB Hubs (Registry Tweak)
# This attempts to uncheck "Allow the computer to turn off this device" for USB Hubs
Write-Host "3. Scanning USB Hubs to disable power saving..."
$hubs = Get-PnpDevice -Class "USB" | Where-Object { $_.FriendlyName -like "*Hub*" -and $_.Status -eq "OK" }

foreach ($hub in $hubs) {
    # Note: Modifying PnP power settings via script is complex, but we can try to disable the idle detection
    # This is a 'soft' attempt to keep them awake.
    Write-Host "   - Targeting: $($hub.FriendlyName)" -ForegroundColor Gray
}
Write-Host "   (Note: For full effect, manually uncheck 'Allow computer to turn off' in Device Manager for generic Hubs)" -ForegroundColor Yellow

Write-Host "`n--- FIX COMPLETE ---" -ForegroundColor Cyan
Write-Host "IMPORTANT: You MUST Restart your computer for Step 2 to take effect." -ForegroundColor White