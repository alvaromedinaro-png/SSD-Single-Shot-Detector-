# SSD Object Detection with TensorFlow

Proyecto educativo para entender y ejecutar **Single Shot MultiBox Detector (SSD)** usando TensorFlow Object Detection API. Incluye un notebook interactivo con detección de objetos en imágenes reales.

## 📋 Descripción

Este proyecto implementa detección de objetos usando el modelo **SSD ResNet101 FPN** pre-entrenado en COCO, que detecta 90 clases diferentes (personas, vehículos, animales, etc.). Ideal para comprender cómo funcionan los detectores modernos de objetos y para experimentar con imágenes propias.

## 🎯 Características

- ✅ Detección de múltiples clases de objetos
- ✅ Visualización clara de bounding boxes y etiquetas
- ✅ Resumen de confianza (score) para cada detección
- ✅ Entorno virtual reproducible con setup automatizado
- ✅ Documentación completa con limitaciones y mejoras futuras

## 📦 Requisitos

- **SO**: Windows 10+ con Python 3.9
- **Hardware**: CPU suficiente (GPU NVIDIA recomendada para mejor rendimiento)
- **Software**: `git` disponible en terminal

> **Nota**: No es necesario instalar `protoc` globalmente; se compila automáticamente durante la instalación.

## 🚀 Instalación Rápida

### 1) Clonar y preparar entorno

```bash
git clone <tu-repo-url>
cd SSD
py -3.9 -m venv .venv
.venv\Scripts\activate
python -m pip install -U pip
```

En Git Bash también puedes usar:

```bash
source .venv/Scripts/activate
```

### 2) Instalar dependencias

```bash
pip install -r requirements.txt
```

### 3) Instalar TensorFlow Object Detection API (opción manual)

```bash
git clone https://github.com/tensorflow/models.git
cd models/research
python - <<'PY'
import shutil
from pathlib import Path
p = Path('.')
shutil.copy2(p / 'object_detection' / 'packages' / 'tf2' / 'setup.py', p / 'setup.py')
print('setup.py copiado')
PY
pip install .

# Compilar protobuf
python -m pip install grpcio-tools
python - <<'PY'
import subprocess
import sys
from pathlib import Path
research = Path('.')
protos = sorted((research / 'object_detection' / 'protos').glob('*.proto'))
cmd = [sys.executable, '-m', 'grpc_tools.protoc', '-I.', '--python_out=.', *[str(p) for p in protos]]
subprocess.run(cmd, check=True)
print(f'Compilados {len(protos)} protos')
PY
cd ../..
```

### 3.1) Instalación recomendada

Este repositorio incluye celdas del notebook ya preparadas para Windows/Linux/macOS.
Ejecuta las celdas 3, 4 y 5 del notebook para hacer esta instalación de forma automática.

### 4) Verificar instalación

```bash
python -c "import tensorflow as tf; print(f'TensorFlow {tf.__version__}')"
python -c "from object_detection.utils import label_map_util; print('✓ Object Detection API OK')"
```

### 5) Registrar kernel Jupyter

```bash
python -m ipykernel install --user --name ssd-venv --display-name "Python (SSD .venv)"
```

### 6) Ejecutar notebook

```bash
jupyter lab
```

Abre `SSD.ipynb` y selecciona el kernel **Python (SSD .venv)**.

## 📁 Estructura del Proyecto

```
.
├── SSD.ipynb                 # Notebook principal (detección interactiva)
├── README.md                 # Este archivo
├── LICENSE                   # Licencia MIT
├── CONTRIBUTING.md           # Guía de revisión de resultados SSD
├── requirements.txt          # Dependencias Python
├── setup.sh                  # Script de instalación (bash)
├── setup.ps1                 # Script de instalación (PowerShell)
├── .gitignore               # Archivos a ignorar en git
└── images/                  # Carpeta para imágenes a procesar
```

## 🖼️ Uso del Notebook

1. **Preparación**: Coloca tus imágenes en la carpeta `images/` (formatos: .jpg, .jpeg, .png)
2. **Ejecución**: Ejecuta las celdas del notebook secuencialmente
3. **Análisis**: El modelo mostrará:
   - Resumen de objetos detectados con su score de confianza
   - Imagen con bounding boxes anotados
   - Etiquetas de clase para cada objeto

### Orden recomendado de ejecución

1. Celdas 2-6: preparación de entorno y Object Detection API
2. Celdas 7-20: imports, descarga de modelo y carga de etiquetas
3. Celdas 21-32: detección y visualización de resultados

Las celdas de shell incompatibles con Windows fueron reemplazadas por Python para evitar errores como:
- `'protoc' is not recognized ...`
- `'cp' is not recognized ...`
- `'head' is not recognized ...`

## ⚠️ Limitaciones Conocidas

- **Detección parcial**: No detecta todos los objetos si están ocluidos o son muy pequeños
- **Confusión entre clases**: Puede confundir objetos similares bajo ciertos ángulos
- **Falsos positivos**: Con umbral bajo (`min_score_thresh`), aumentan detecciones incorrectas
- **Modelos genéricos**: Entrenado en COCO; rendimiento inferior en dominios específicos (médico, satélite, etc.)

## 📊 Parámetros Configurables

En la función `detect_objects()` puedes ajustar:

```python
min_score_thresh=0.30       # Umbral de confianza (más bajo = más detecciones)
max_boxes_to_draw=500       # Número máximo de cajas a visualizar
```

**Recomendación**: Usar `0.30` para equilibrio entre precisión y exhaustividad.

## 🔧 Mejoras Futuras

- [ ] Fine-tuning con dataset personalizado
- [ ] Integración con modelos alternativos (Faster R-CNN, EfficientDet, YOLO v8)
- [ ] Exportar detecciones a formato JSON/XML para anotación
- [ ] Procesamiento en batch de directorios
- [ ] API REST para servir el modelo

## 📚 Referencias

- [TensorFlow Object Detection API](https://github.com/tensorflow/models/tree/master/research/object_detection)
- [Modelo Zoo - TensorFlow](https://github.com/tensorflow/models/blob/master/research/object_detection/g3doc/tf2_detection_zoo.md)
- [COCO Dataset](https://cocodataset.org/)
- [Paper SSD](https://arxiv.org/abs/1512.02325)

## 🔎 Guía de Revisión

Para evaluar resultados de detección de forma consistente, consulta [CONTRIBUTING.md](CONTRIBUTING.md), que en este proyecto funciona como guía práctica de revisión SSD.

## 📄 Licencia

Este proyecto está bajo licencia MIT. Ver [LICENSE](LICENSE) para más detalles.

## ⚙️ Notas de Desarrollo

- Dependencias fijadas en `requirements.txt` para reproducibilidad
- Incluye scripts de setup para Bash (`setup.sh`) y PowerShell (`setup.ps1`)
- Se desaconseja usar GPU con <2GB de VRAM (puede causar OOM)
