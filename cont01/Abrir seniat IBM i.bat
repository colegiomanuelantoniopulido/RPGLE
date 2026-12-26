@echo off
start "Tunel Seniat" powershell -NoExit -Command "ssh -p 2222 -o ServerAliveInterval=60 -L 8086:127.0.0.1:8086 josegarci@pub400.com"
timeout /t 12 /nobreak >nul
start "" "C:\Users\Usuario\Desktop\seniat.html"

