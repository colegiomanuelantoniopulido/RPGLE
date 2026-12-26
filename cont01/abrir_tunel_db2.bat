@echo off
title Tunel SSH PUB400 - Puerto 8086
echo Conectando e iniciando API Db2 en PUB400 (puerto 2222 -> 8086)...
echo Ingresa tu contrasena de josegarci y deja esta ventana abierta.
echo.

start /b "" cmd /c "timeout /t 10 /nobreak >nul && start "" "%USERPROFILE%\Desktop\editor_db2.html""
ssh -t -p 2222 -L 8086:localhost:8086 josegarci@pub400.com "bash /home/JOSEGARCI/rpgle_repo/iniciar_api_seniat.sh && sleep 86400"
pause


