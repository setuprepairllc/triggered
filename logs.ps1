# Set the file path
$LogFile = "c:\tools\System_Report_$(Get-Date -Format 'yyyy-MM-dd').txt"
$TargetUSB = "USB\VID_0000&PID_0002" # The ghost device signature

Write-Host "Generating combined report..." -ForegroundColor Cyan

# 1. Define the Query
$Events = Get-WinEvent -FilterHashtable @{
    LogName   = 'System', 'Application'
    StartTime = (Get-Date).Date
} -ErrorAction SilentlyContinue | Where-Object { 
    # Keep it if it is Critical(1)/Error(2) 
    ($_.Level -le 2) -or 
    # FIX: Use -like with asterisks (*) instead of -match. 
    # This treats the backslash as a normal character.
    ($_.Message -like "*$TargetUSB*")
}

# 2. Format and Tee to File
$Events | 
Select-Object TimeCreated, LogName, LevelDisplayName, Id, @{N='Message';E={$_.Message.Trim()}} | 
Format-Table -AutoSize -Wrap | 
Out-String -Stream | 
Tee-Object -FilePath $LogFile