$ErrorActionPreference = 'Stop'
chcp 65001 | Out-Null

Write-Host "=== MPI Monte Carlo Pi: ALL CONFIGURATIONS ===" -ForegroundColor Cyan
Write-Host ""

$exePath = Join-Path $PSScriptRoot 'x64\Release\monte_carlo_mpi.exe'

if (-not (Test-Path $exePath)) {
    Write-Host "ERROR: $exePath not found." -ForegroundColor Red
    Write-Host "Build the project in Release mode first." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Configurations
$Ns = @(10000, 100000, 500000, 1000000, 2000000)
$Ps = @(1, 2, 4, 8)

foreach ($p in $Ps) {
    foreach ($n in $Ns) {
        Write-Host ""
        Write-Host "===================================================" -ForegroundColor Yellow
        Write-Host " mpiexec -n $p monte_carlo_mpi.exe $n" -ForegroundColor Yellow
        Write-Host "===================================================" -ForegroundColor Yellow
        & mpiexec -n $p $exePath $n
    }
}

Write-Host ""
Write-Host "=== DONE ===" -ForegroundColor Green
Read-Host "Press Enter to exit"
