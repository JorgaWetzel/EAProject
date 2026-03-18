@echo off
cd /d C:\EAProject
powershell -ExecutionPolicy Bypass -File "C:\EAProject\scripts\ea-worker-loop.ps1"
