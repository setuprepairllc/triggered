# 1. Variables
$TaskName   = "USB_Sentry_Monitor"
$ScriptPath = "C:\tools\triggered.ps1"  # <--- Update this path!

# 2. The Action (What to run)
# We add arguments to hide the window and bypass policy restrictions
$Action = New-ScheduledTaskAction `
    -Execute "powershell.exe" `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ScriptPath`""

# 3. The Trigger (When to run)
# 'AtStartup' is best for background monitors. 
# You can also use '-AtLogon' or '-Daily -At 9am'
$Trigger = New-ScheduledTaskTrigger -AtStartup

# 4. The Permissions (Who to run as)
# 'SYSTEM' ensures it has Admin rights and runs even if you aren't logged in.
$Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest

# 5. Register the Task
Register-ScheduledTask `
    -TaskName $TaskName `
    -Action $Action `
    -Trigger $Trigger `
    -Principal $Principal `
    -Force

Write-Host "Task '$TaskName' created successfully." -ForegroundColor Green