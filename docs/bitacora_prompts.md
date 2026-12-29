# Bitácora de prompts — Wallet UNSAAC RC 2

> **Plantilla.** Registra aquí cada ejecución relevante. El informe incluye una
> versión resumida; conserva esta bitácora en el repositorio para trazabilidad.
> No pegues secretos ni datos personales.

| ID | Fecha | Herramienta / modelo | Hito | Prompt (resumen) | Respuesta de la IA (síntesis) | Decisión (aceptado / corregido / rechazado) | Verificación |
|---|---|---|---|---|---|---|---|
| P0 | 28/12/2026 | Codex | Exploración | Revisar el estado recibido en modo lectura | Mapa de capas, pendientes, riesgos y controles. Reglas abiertas y guardián incompleto. | Aceptado el 29/12. Las 30 pruebas base aprobadas y los 41 fallos de aceptación coinciden con la guía. Se conserva la arquitectura. | P0_mapa.md y base.sha256 |
| P1 | 28/12/2026 | Codex | Plan | Contrastar resultados iniciales y planificar H1–H5 | Análisis limpio, base 30/30 y aceptación 5/46. Plan de ocho casos nuevos. | Aceptado el 29/12. Verificar movimientos y sesión antes de integrar Firestore permite comprobar el aislamiento por usuario. | P1_plan.md, analyze.log, base.log y acceptance.log |
| P2 | 29/12/2026 | Codex | H1 · MovementsBloc | Síntesis técnica: implementar la edición y el manejo de errores del BLoC de movimientos, preservando el stream como fuente del resumen; agregar dos pruebas propias y verificar aceptación, base y análisis. Reformulación editorial, no cita literal. | Se implementó edición y manejo de errores; se mantuvo el stream como fuente de Ready y se agregaron dos pruebas propias. | Implementación y criterio del stream aceptados por el estudiante; decisión resumida editorialmente, sin cita literal. | Aceptación 6/6, base 32/32, analyze sin observaciones; evidencias B7a–B8 y `Informe/evidencias/H1/resultados.md`. Commit pendiente. |
| P3 | | | H2 | | | | |
| P4 | | | H3 | | | | |
| P5 | | | H4 | | | | |
| P6 | | | H4 | | | | |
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
