@echo off
title Tunel SSH - Proyecto ISLR IBM i (Puerto 8088)
echo Conectando a PUB400 y abriendo tunel en puerto 8088...

:: Abre islr.html en segundo plano tras 6 segundos (mientras pones tu clave)
start /b "" cmd /c "timeout /t 12 /nobreak >nul && start "" "%~dp0islr.html""

:: Mantiene abierto el tunel SSH en puerto 8088
ssh -t -o ServerAliveInterval=30 -p 2222 -L 8088:localhost:8088 josegarci@pub400.com "bash /home/JOSEGARCI/rpgle_repo/ISLR/iniciar_api_islr.sh && sleep 86400"
pause
