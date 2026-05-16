#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

if ! command -v py >/dev/null 2>&1; then
  echo "[ERROR] No se encontro el launcher 'py'. Instala Python para Windows primero."
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "[ERROR] No se encontro 'git' en PATH. Instala Git primero."
  exit 1
fi

if [[ ! -d ".venv" ]]; then
  echo "[INFO] Creando entorno virtual en .venv"
  py -m venv .venv
fi

source .venv/Scripts/activate

python -m pip install -U pip
python -m pip install -r requirements.txt

if [[ ! -d "models" ]]; then
  echo "[INFO] Clonando tensorflow/models"
  git clone https://github.com/tensorflow/models.git
fi

cd models/research
python - <<'PY'
import shutil
from pathlib import Path

research = Path('.')
src = research / 'object_detection' / 'packages' / 'tf2' / 'setup.py'
dst = research / 'setup.py'

if not src.exists():
    raise FileNotFoundError(f'No se encontro {src}')

shutil.copy2(src, dst)
print('[INFO] setup.py copiado correctamente')
PY

python -m pip install .

python - <<'PY'
import subprocess
import sys
from pathlib import Path

research = Path('.')
protos = sorted((research / 'object_detection' / 'protos').glob('*.proto'))
if not protos:
    raise FileNotFoundError('No se encontraron archivos .proto')

cmd = [
    sys.executable,
    '-m',
    'grpc_tools.protoc',
    '-I.',
    '--python_out=.',
    *[str(p) for p in protos],
]
subprocess.run(cmd, check=True)
print(f'[INFO] Protos compilados correctamente: {len(protos)} archivos')
PY
cd ../..

python -m ipykernel install --user --name ssd-venv --display-name "Python (SSD .venv)"

echo "[OK] Entorno SSD preparado. Ejecuta: source .venv/Scripts/activate && jupyter lab"
