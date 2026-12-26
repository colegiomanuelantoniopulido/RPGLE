@echo off
title Tunel SSH - Proyecto ISLR IBM i (Puerto 8088)
echo Conectando a PUB400 y abriendo tunel en puerto 8088...
start "" "islr.html"
ssh -p 2222 -o ServerAliveInterval=30 -L 8088:localhost:8088 josegarci@pub400.com "bash /home/JOSEGARCI/rpgle_repo/ISLR/iniciar_api_islr.sh && sleep 86400"
pause
