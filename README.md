# Contador de flexiones con ML Kit

Aplicación Flutter que procesa la cámara en tiempo real con
`google_mlkit_pose_detection` y suma una repetición al completar el ciclo
bajada → subida.

## Arquitectura

El feature completo está bajo `lib/src/features/pose_detection`:

- `domain`: entidades, contratos, `DetectPose` y conteo de flexiones.
- `data`: conversión de frames y adaptación concreta de Google ML Kit.
- `presentation`: ciclo de vida de cámara, estado, painter y UI.
- `pose_detection_dependencies.dart`: composición reemplazable del feature.

Para probar otro SDK de pose detection se implementa
`PoseDetectorRepository` en `data` y se cambia únicamente la composición de
dependencias. La presentación y el algoritmo de conteo no dependen de ML Kit.

El contador usa el ángulo hombro-codo-muñeca, valida la alineación
hombro-cadera-tobillo y exige tres frames estables por transición. Los umbrales
por defecto son 95° para la posición baja y 155° para la alta.

## Ejecutar

Se requiere un dispositivo Android físico (SDK 24+) para una prueba útil de
cámara y pose detection.

```sh
flutter pub get
flutter run
```

La cámara trasera es la predeterminada y puede alternarse desde la interfaz.
