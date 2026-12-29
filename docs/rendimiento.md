# Informe breve de rendimiento — Wallet UNSAAC RC 2

## Entorno de medición

| Elemento | Valor |
|---|---|
| Dispositivo | Emulador Medium Phone API 37.0 |
| Android | Android 17, API 37 |
| Flutter / Dart | Flutter 3.47.8 / Dart 3.13.7 |
| Modo | Profile |
| Escenario | Abrir el panel y recorrer las gráficas de categoría y saldo mensual |
| Evidencia | `Informe/evidencias/H5/P7_devtools.png` |

## Resultado observado

DevTools Performance informa un promedio de 60 FPS durante el intervalo capturado. La gráfica también marca varios frames lentos en rojo. El promedio no elimina esos picos; por eso no se concluye que todas las interacciones se mantengan bajo el presupuesto de 16.7 ms por frame. El dato corresponde al emulador y al intervalo visible, no a una medición en dispositivo físico.

## Limitaciones

La captura conserva el resumen y los frames lentos, pero no una selección individual con su análisis detallado. No se hizo comparación antes/después ni medición en hardware físico. No se atribuye causa a los frames marcados sin inspeccionar su análisis individual.

## Compilación de release registrada en P8

`flutter build appbundle --release` terminó correctamente y generó localmente `build/app/outputs/bundle/release/app-release.aab` (56.6 MB). El AAB se firmó con el certificado Android Debug porque no existe `android/key.properties`; este resultado solo acredita la compilación y no se considera apto para distribuir. No se usó este build para las métricas de rendimiento: la observación de 60 FPS corresponde al modo profile descrito arriba. `bundletool` no está instalado y el AAB no se probó en un dispositivo.
