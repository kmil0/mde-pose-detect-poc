# Contador de flexiones con ML Kit

Aplicación Flutter que procesa la cámara en tiempo real con `pose_detection`
(YOLOv8 + BlazePose sobre TFLite) y suma una repetición al completar el ciclo
bajada → subida.

## Arquitectura

El feature completo está bajo `lib/src/features/pose_detection`:

- `domain`: entidades, contratos, `DetectPose` y conteo de flexiones.
- `data`: conversión de frames YUV420 y adaptación concreta de TFLite.
- `presentation`: ciclo de vida de cámara, estado, painter y UI.
- `pose_detection_dependencies.dart`: composición reemplazable del feature.

Para probar otro SDK de pose detection se implementa
`PoseDetectorRepository` en `data` y se cambia únicamente la composición de
dependencias. La presentación y el algoritmo de conteo no dependen del SDK.

El contador usa el ángulo hombro-codo-muñeca, valida la alineación
hombro-cadera-tobillo y exige tres frames estables por transición. Los umbrales
por defecto son 95° para la posición baja y 155° para la alta.

## Ejecutar

Se requiere un dispositivo Android físico (SDK 24+) para una prueba útil de
cámara y pose detection.

El primer build tarda más porque `pose_detection` compila sus native assets de
OpenCV. Para ejecutar tests de Flutter en macOS, CMake debe estar disponible en
el `PATH`.

```sh
flutter pub get
flutter run
```

La cámara trasera es la predeterminada y puede alternarse desde la interfaz.
