@echo off
start "" "C:\Users\Usuario\Desktop\Inventario.html"
powershell -NoExit -Command "ssh -p 2222 -o ServerAliveInterval=60 -L 8085:127.0.0.1:8085 josegarci@pub400.com"
