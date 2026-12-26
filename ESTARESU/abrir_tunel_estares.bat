@echo off
title Tunel SSH PUB400 - DBSQL03 (Puerto 8087)
echo Conectando e iniciando API DBSQL03 en PUB400 (puerto 2222 -> 8087)...
echo Ingresa tu contrasena de josegarci y deja esta ventana abierta.
echo.

start /b "" cmd /c "timeout /t 10 /nobreak >nul && start "" "%USERPROFILE%\Desktop\estado_resultados.html""
ssh -t -o ServerAliveInterval=30 -p 2222 -L 8087:localhost:8087 josegarci@pub400.com "bash /home/JOSEGARCI/rpgle_repo/ESTARESU/iniciar_api_estares.sh && sleep 86400"
pause
