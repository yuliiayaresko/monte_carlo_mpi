$ErrorActionPreference = 'Stop'

chcp 65001 | Out-Null

Write-Host "=== MPI Monte Carlo Pi ===" -ForegroundColor Cyan
Write-Host ""

# Запит кількості процесів
do {
    $procInput = Read-Host "Enter number of MPI processes (1-16)"
    $procs = 0
    [int]::TryParse($procInput, [ref]$procs) | Out-Null
} while ($procs -le 0 -or $procs -gt 16)

# Запит кількості точок
do {
    $nInput = Read-Host "Enter number of points N"
    $n = [long]0
    [long]::TryParse($nInput, [ref]$n) | Out-Null
} while ($n -le 0)

Write-Host ""
Write-Host "Running: mpiexec -n $procs monte_carlo_mpi.exe $n" -ForegroundColor Yellow
Write-Host ""

$exePath = Join-Path $PSScriptRoot 'x64\Release\monte_carlo_mpi.exe'

if (-not (Test-Path $exePath)) {
    Write-Host "ERROR: $exePath not found." -ForegroundColor Red
    Write-Host "Build the project in Release mode first." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

& mpiexec -n $procs $exePath $n

Write-Host ""
Read-Host "Press Enter to exit"
