@echo off
title Instalar o Robo do Kanban
echo Baixando o Robo do Kanban do painel...
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $f=Join-Path $env:TEMP 'robo-kanban.ps1'; Invoke-WebRequest -UseBasicParsing ('https://painel.dashuniformes.com.br/robo/robo-kanban.ps1?t='+[DateTime]::Now.Ticks) -OutFile $f; & $f -Instalar"
if errorlevel 1 pause
