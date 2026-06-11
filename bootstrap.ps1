#Requires -Version 5.1
<#
  Odysseus - portable one-command bootstrap (Windows).

  Brings a fresh clone to a running workspace with a local model:
    1. Pulls the default local model through Ollama (if installed).
    2. Hands off to launch-windows.ps1 (venv, deps, first-time setup, server).

  Usage:
    powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1
    powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1 -Model llama3.1:8b -Port 7000
#>
param(
    [string]$Model = "llama3.1:8b",
    [int]$Port = 7000,
    [string]$BindHost = "127.0.0.1"
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

function Write-Step($msg) { Write-Host ""; Write-Host ("==> " + $msg) -ForegroundColor Cyan }

# 1. Local model via Ollama (optional - the app runs without it).
Write-Step ("Checking Ollama for model " + $Model)
$ollamaExe = $null
$cmd = Get-Command ollama -ErrorAction SilentlyContinue
if ($cmd) {
    $ollamaExe = $cmd.Source
} elseif (Test-Path (Join-Path $env:LOCALAPPDATA "Programs\Ollama\ollama.exe")) {
    $ollamaExe = Join-Path $env:LOCALAPPDATA "Programs\Ollama\ollama.exe"
}

if ($ollamaExe) {
    & $ollamaExe pull $Model
    if ($LASTEXITCODE -ne 0) {
        Write-Host "WARNING: 'ollama pull' failed - is the Ollama service running?" -ForegroundColor Yellow
        Write-Host "         Start Ollama, then pull manually: ollama pull $Model" -ForegroundColor Yellow
    }
} else {
    Write-Host "NOTE: Ollama not found - skipping local model download." -ForegroundColor Yellow
    Write-Host "      Install it from https://ollama.com/download, then run: ollama pull $Model" -ForegroundColor Yellow
    Write-Host "      The app still runs without it; add API/remote providers in Settings." -ForegroundColor Yellow
}

# 2. venv, dependencies, first-time setup, server (blocks until Ctrl+C).
Write-Step "Handing off to launch-windows.ps1"
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "launch-windows.ps1") -Port $Port -BindHost $BindHost
