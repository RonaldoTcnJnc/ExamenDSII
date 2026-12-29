# Bitácora de prompts — Wallet UNSAAC RC 2

> **Plantilla.** Registra aquí cada ejecución relevante. El informe incluye una
> versión resumida; conserva esta bitácora en el repositorio para trazabilidad.
> No pegues secretos ni datos personales.

| ID | Fecha | Herramienta / modelo | Hito | Prompt (resumen) | Respuesta de la IA (síntesis) | Decisión (aceptado / corregido / rechazado) | Verificación |
|---|---|---|---|---|---|---|---|
| P0 | 28/12/2026 | Codex | Exploración | Revisar el estado recibido en modo lectura | Mapa de capas, pendientes, riesgos y controles. Reglas abiertas y guardián incompleto. | Aceptado el 29/12. Las 30 pruebas base aprobadas y los 41 fallos de aceptación coinciden con la guía. Se conserva la arquitectura. | P0_mapa.md y base.sha256 |
| P1 | 28/12/2026 | Codex | Plan | Contrastar resultados iniciales y planificar H1–H5 | Análisis limpio, base 30/30 y aceptación 5/46. Plan de ocho casos nuevos. | Aceptado el 29/12. Verificar movimientos y sesión antes de integrar Firestore permite comprobar el aislamiento por usuario. | P1_plan.md, analyze.log, base.log y acceptance.log |
| P2 | 29/12/2026 | Codex | H1 · MovementsBloc | Síntesis técnica: implementar la edición y el manejo de errores del BLoC de movimientos, preservando el stream como fuente del resumen; agregar dos pruebas propias y verificar aceptación, base y análisis. Reformulación editorial, no cita literal. | Se implementó edición y manejo de errores; se mantuvo el stream como fuente de Ready y se agregaron dos pruebas propias. | Implementación y criterio del stream aceptados por el estudiante; decisión resumida editorialmente, sin cita literal. | Aceptación 6/6, base 32/32, analyze sin observaciones; evidencias B7a–B8. Commit `b47cefd` publicado. |
| P3 | 29/12/2026 | Codex | H2 · AuthBloc y rutas | Síntesis técnica: restaurar/sincronizar sesión, mapear errores, proteger rutas según el estado y verificar actualización del router; agregar pruebas propias | AuthStarted usa emit.forEach; authRedirect aplica la matriz; AuthErrorMapper traduce códigos conocidos. | El estudiante validó la protección de rutas durante la restauración: las privadas redirigen a /login en estado inicial o de carga; /wallet se permite al confirmar sesión autenticada; sin sesión o ante error, permanece protegida. Reformulación editorial, no cita literal. | Aceptación 12/12, regresiones propias 3/3, base 35/35, analyze sin observaciones; capturas B9a–B9c; commit `a3e8006` publicado en `origin/release/2.0-rc2`. |
| P4 | 29/12/2026 | Codex | H3 · Firestore y reglas | Síntesis técnica: completar CRUD y escucha por usuario, proteger la ruta y verificar aislamiento y mapeo | Repositorio por uid, snapshots ordenados, escrituras/borrado en lotes y regla de propietario autenticado. | El estudiante validó que el filtro del cliente puede omitirse y que Firestore verifica sesión y uid propietario en cada operación. Reformulación editorial, no cita literal. | Repositorio 8/8, reglas estáticas 2/2, regresiones propias 2/2, base 37/37 y analyze sin observaciones. FakeFirebaseFirestore, reglas estáticas; B10a–B10c. Emulador no ejecutado. Commit `c982c13` publicado en `origin/release/2.0-rc2`. |
| P4-R1 | 29/12/2026 | Codex | H3 · integración Firebase real | Síntesis técnica: configurar la app Android existente con el proyecto Firebase registrado, desplegar reglas y validar escritura/lectura autenticada desde la app con movimientos de prueba; conservar modo demo y distinguir la comprobación manual de una prueba de aislamiento entre usuarios. Reformulación editorial, no cita literal. | FlutterFire generó las opciones Android; Firebase CLI publicó `firestore.rules`; la app compiló con `USE_FIREBASE=true`. Cinco movimientos de prueba actualizaron la lista y los totales de una cuenta; permanecieron tras cerrar y volver a iniciar sesión. | Se aceptó usar movimientos identificados como prueba. La configuración mantiene inicialización por `FirebaseOptions` y el modo demo por defecto. La autorización entre dos cuentas no se declara verificada. | B10d–B10e; proyecto `wallet-unsaac-bb1b5`; build aprobado; despliegue de reglas confirmado; ingresos S/ 7,720.00, egresos S/ 159.40, saldo S/ 7,560.60 tras reingreso. Sin prueba de acceso cruzado; configuración versionada por separado. |
| P5 | 29/12/2026 | Codex | H4 · Clima | Síntesis técnica: distinguir errores HTTP, timeout, conectividad y formato; repetir la consulta desde el BLoC y agregar una prueba MockClient | Se implementó el mapeo a excepciones de dominio y el evento de reintento reutiliza la consulta. | El estudiante validó que HTTP 500 se identifica por el estado y explicó que HTTP 200 con JSON de nivel superior tipo lista no satisface la estructura meteorológica, por lo que debe producir `WeatherFormatException`. | Aceptación 7/7, prueba propia 1/1, base 38/38, analyze sin observaciones; capturas B11a–B11b. Limitación manual: tras fallar el botón Reintentar, el servicio respondió después de iniciar sesión nuevamente. |
| P6 | 29/12/2026 | Codex | H4 · Panel | Síntesis técnica: aplicar filtros inclusivos, agrupar categorías y saldos mensuales por año-mes e integrar ambas gráficas | Se implementó cálculo filtrado, gráficas y regresión propia para diciembre de 2025 y enero de 2026. | El estudiante explicó que la clave compuesta por año y mes mantiene separados meses homónimos de años distintos. P6 aceptado; capturas B12a–B12d. | Aceptación 11/11, prueba propia 1/1, base 39/39, analyze sin observaciones. Registros en `Informe/evidencias/H4/`. |
| P7 | | | H5 | | | | |
| P8 | | | H5 | | | | |
| P9 | | | Cierre | | | | |
| R1 | | | Corrección | | | | |
| R2 | | | Corrección | | | | |

P0 y P1 corresponden a una sola interacción de inicio. Evidencias locales en Informe/evidencias/inicio del espacio de trabajo.

## Notas de iteración

- **Fallo detectado:**
- **Cómo se diagnosticó:**
- **Prompt de reparación usado:**
- **Prueba de regresión agregada:**
- **Aprendizaje:**
