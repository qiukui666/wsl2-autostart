@echo off
echo Waiting for proxy...
for /L %%i in (1,1,40) do (
    powershell -Command "Test-NetConnection -ComputerName 127.0.0.1 -Port 7897 -WarningAction SilentlyContinue | Select-Object -ExpandProperty TcpTestSucceeded" 2>nul | findstr "True" >nul 2>&1 && goto :proxy_ready
    timeout /t 2 /nobreak >nul
)
:proxy_ready
echo Starting Hermes services...
wsl -d Ubuntu -e bash -c "cd /home/qiukui/hermes-agent && nohup ./venv/bin/python -m gateway.run > /home/qiukui/hermes-agent/nohup.out 2>&1 &"
timeout /t 5 /nobreak >nul
wsl -d Ubuntu -e bash -c "cd /home/qiukui/hermes-agent && nohup ./venv/bin/python run_agent.py --model=MiniMax-M2.7 --base_url=https://api.minimaxi.com/v1 > /home/qiukui/hermes-agent/run_agent.log 2>&1 &"
timeout /t 3 /nobreak >nul
wsl -d Ubuntu -e bash -c "DISPLAY=:0 nohup /tmp/aionui-extract/opt/AionUi/AionUi --no-sandbox > /dev/null 2>&1 &"
echo Waiting 30 seconds then restarting Hermes for Telegram...
timeout /t 30 /nobreak >nul
wsl -d Ubuntu -e bash -c "pkill -f 'gateway.run' || true && sleep 2 && cd /home/qiukui/hermes-agent && nohup ./venv/bin/python -m gateway.run > /home/qiukui/hermes-agent/nohup.out 2>&1 &"
echo Done!
