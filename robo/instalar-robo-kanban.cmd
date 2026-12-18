@echo off
title Instalar o Robo do Kanban
echo Baixando o Robo do Kanban do painel...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $d=Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'RoboKanban'; New-Item -ItemType Directory -Force $d | Out-Null; $f=Join-Path $d 'robo-kanban.ps1'; Invoke-WebRequest -UseBasicParsing ('https://painel.dashuniformes.com.br/robo/robo-kanban.ps1?t='+[DateTime]::Now.Ticks) -OutFile $f; Unblock-File $f; & $f -Instalar"
if errorlevel 1 pause
