# Guia de Revision de Resultados SSD

Este documento define como revisar de forma consistente los resultados del notebook de deteccion SSD.

## Objetivo

Evaluar si las detecciones son utiles y coherentes para el analisis visual, identificando:
- falsos positivos
- falsos negativos
- etiquetas confundidas
- problemas por umbral de confianza

## Flujo de Revision Recomendado

1. Coloca las imagenes en la carpeta `images/`.
2. Ejecuta el notebook en orden.
3. Revisa para cada imagen:
   - resumen textual de objetos detectados y su score
   - cajas dibujadas sobre la imagen
4. Registra observaciones con el formato de la seccion "Plantilla de Revision".

## Criterios de Calidad

### 1) Precision de clase
- Correcto: la etiqueta coincide con el objeto real.
- Error: la etiqueta no representa el objeto (ejemplo: jirafa detectada como persona).

### 2) Cobertura
- Correcto: detecta la mayoria de objetos relevantes.
- Error: falta detectar objetos evidentes (ejemplo: 2 personas visibles y detecta solo 1).

### 3) Calidad de caja
- Correcto: la caja cubre razonablemente el objeto.
- Error: caja demasiado desplazada o incompleta.

### 4) Confianza
- Correcto: score alto en objetos claramente visibles.
- Error: score alto en detecciones incorrectas o score bajo en objetos claros.

## Parametros que Afectan la Revision

En la funcion de deteccion se usan principalmente:
- `min_score_thresh`: filtra detecciones por confianza.
- `max_boxes_to_draw`: limite de cajas mostradas.

Recomendacion para este proyecto:
- usar `min_score_thresh = 0.30` como punto de equilibrio.
- si hay ruido visual, subir a `0.40` o `0.50`.
- si faltan objetos, bajar temporalmente a `0.20` solo para diagnostico.

## Errores Comunes Esperables

- Objetos parcialmente ocluidos no detectados.
- Objetos lejanos o pequenos no detectados.
- Confusiones semanticas entre clases similares.
- Detecciones espurias en fondos con textura compleja.

Estos errores no siempre implican fallo de implementacion; muchas veces son limitaciones del modelo preentrenado en COCO.

## Plantilla de Revision

Usa este formato por imagen:

```text
Imagen: nombre_archivo.jpg
Objetos esperados: persona(2), coche(1), semaforo(1)
Objetos detectados: persona(1, 0.87), coche(1, 0.76), mochila(1, 0.34)

Resultado:
- TP (aciertos): persona(1), coche(1)
- FN (faltantes): persona(1), semaforo(1)
- FP (errores): mochila(1)

Observaciones:
- La segunda persona esta parcialmente ocluida.
- La mochila corresponde a una region de fondo sin objeto claro.

Accion sugerida:
- Mantener umbral 0.30 para uso general.
- Probar modelo alternativo si el caso requiere alta precision en personas.
```

## Conclusiones Esperadas

Una revision correcta debe terminar con:
- resumen de fortalezas del modelo en tus imagenes
- lista de fallos repetitivos
- decision de uso: valido para demo/exploracion o requiere modelo mas preciso

## Cuando Escalar a Otro Modelo

Si en varias imagenes se repiten errores criticos (por ejemplo, personas no detectadas o clases mal asignadas), se recomienda probar:
- Faster R-CNN (mas precision, menos velocidad)
- EfficientDet (equilibrio)
- YOLOv8 (rapido y competitivo en precision)
