# Define the Registry Paths for the specific sounds
$SoundPaths = @{
    "Connect"    = "HKCU:\AppEvents\Schemes\Apps\.Default\DeviceConnect\.Current"
    "Disconnect" = "HKCU:\AppEvents\Schemes\Apps\.Default\DeviceDisconnect\.Current"
    "Fail"       = "HKCU:\AppEvents\Schemes\Apps\.Default\DeviceFail\.Current"
}

# Define the Default Windows Sound Files (for restoration)
$DefaultSounds = @{
    "Connect"    = "C:\Windows\media\Windows Hardware Insert.wav"
    "Disconnect" = "C:\Windows\media\Windows Hardware Remove.wav"
    "Fail"       = "C:\Windows\media\Windows Hardware Fail.wav"
}

function Silence-USBSounds {
    Write-Host "Silencing USB Audio..." -ForegroundColor Yellow
    foreach ($key in $SoundPaths.Keys) {
        if (Test-Path $SoundPaths[$key]) {
            # Setting the (Default) value to an empty string silences it
            Set-Item -Path $SoundPaths[$key] -Value "" -Force
        }
    }
    Write-Host "USB Sounds Muted." -ForegroundColor Green
}

function Restore-USBSounds {
    Write-Host "Restoring USB Audio..." -ForegroundColor Cyan
    foreach ($key in $SoundPaths.Keys) {
        if (Test-Path $SoundPaths[$key]) {
            Set-Item -Path $SoundPaths[$key] -Value $DefaultSounds[$key] -Force
        }
    }
    Write-Host "USB Sounds Restored." -ForegroundColor Green
}

# Usage:
# Run 'Silence-USBSounds' to kill the noise.
# Run 'Restore-USBSounds' when you are done troubleshooting.