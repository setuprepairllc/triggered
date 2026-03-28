# Keep the script running forever so the event watcher survives
while ($true) {
.\usb.ps1
.\unreg.ps1
.\dis.ps1
.\disabledevice.ps1
.\disablealerts.ps1
.\usbpowerfix.ps1
cat usb_flap_log.txt
.\logs.ps1
start-sleep -seconds 5
}