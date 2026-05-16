$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectRoot

if (-not (Get-Command py -ErrorAction SilentlyContinue)) {
    Write-Error "No se encontro el launcher 'py'. Instala Python para Windows primero."
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "No se encontro 'git' en PATH. Instala Git primero."
}

if (-not (Test-Path ".venv")) {
    Write-Host "[INFO] Creando entorno virtual en .venv"
    py -m venv .venv
}

$pythonExe = Join-Path $projectRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $pythonExe)) {
    Write-Error "No se encontro python dentro de .venv"
}

& $pythonExe -m pip install --upgrade pip
& $pythonExe -m pip install -r requirements.txt

if (-not (Test-Path "models")) {
    Write-Host "[INFO] Clonando tensorflow/models"
    git clone https://github.com/tensorflow/models.git
}

$researchDir = Join-Path $projectRoot "models\research"
if (-not (Test-Path $researchDir)) {
    Write-Error "No existe models/research"
}

$setupSrc = Join-Path $researchDir "object_detection\packages\tf2\setup.py"
$setupDst = Join-Path $researchDir "setup.py"
Copy-Item -Path $setupSrc -Destination $setupDst -Force

Push-Location $researchDir
& $pythonExe -m pip install .

# Compila todos los .proto con grpc_tools (ya instalado via requirements.txt)
$protoFiles = Get-ChildItem -Path (Join-Path $researchDir "object_detection\protos") -Filter *.proto | Sort-Object Name
if ($protoFiles.Count -eq 0) {
    Write-Error "No se encontraron archivos .proto"
}

$relativeProtos = @()
foreach ($file in $protoFiles) {
    $relativeProtos += [System.IO.Path]::GetRelativePath($researchDir, $file.FullName).Replace("\", "/")
}

$protocArgs = @("-m", "grpc_tools.protoc", "-I.", "--python_out=.") + $relativeProtos
& $pythonExe @protocArgs
Pop-Location

& $pythonExe -m ipykernel install --user --name ssd-venv --display-name "Python (SSD .venv)"

Write-Host "[OK] Entorno SSD preparado."
Write-Host "[OK] Activa el entorno con: .\.venv\Scripts\Activate.ps1"
Write-Host "[OK] Luego ejecuta: jupyter lab"
