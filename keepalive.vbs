Set oShell = CreateObject("WScript.Shell")
oShell.Run "wsl.exe -d Ubuntu -e bash -c ""while true; do sleep 3600; done""", 0, False
