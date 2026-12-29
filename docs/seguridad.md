# Revisión de seguridad — Wallet UNSAAC RC 2

**Alcance:** revisión estática del cliente Flutter y de las reglas de Firestore, más las comprobaciones manuales descritas en el informe. No equivale a una auditoría profesional ni a una prueba de penetración.

## 1. Alcance y modelo de amenazas

Se consideran activos las credenciales de acceso y los movimientos financieros asociados a cada cuenta. Los riesgos revisados son acceso a datos ajenos, reglas abiertas, exposición accidental de secretos y mensajes de error que revelen información innecesaria. No se evaluaron dispositivos comprometidos, ingeniería inversa avanzada, tráfico mediante proxy ni controles internos de la infraestructura de Google.

## 2. Autenticación y sesión

| Control | Evidencia revisada | Resultado |
|---|---|---|
| Registro e inicio de sesión | `FirebaseAuthRepository` usa correo y contraseña; el modo demo se mantiene separado | Implementado; el flujo real se comprobó durante la integración Firebase |
| Observación de sesión | `authStateChanges()` alimenta el estado de autenticación y el enrutador | Revisado en código; no se hizo una prueba específica de expiración o revocación |
| Cierre de sesión | `signOut()` delega en Firebase Auth | Implementado; no se midió limpieza de almacenamiento interno del SDK |
| Rutas privadas | `auth_redirect.dart` y pruebas de aceptación de autenticación | Revisado junto con la suite; no se considera un control de acceso a Firestore |
| Mensajes de error | `AuthErrorMapper` transforma códigos a mensajes estables y agrupa credenciales inválidas | Adaptador cubierto por pruebas unitarias; la suite ejercita sesión, mapeo de identidad, alta, inicio y cierre |

`FirebaseAuthRepository` tiene **20/20 líneas instrumentadas cubiertas**. Las pruebas usan un `FirebaseAuth` simulado: verifican sesión nula y autenticada, transformación de identidad, correo recortado en inicio/registro, usuario ausente en la credencial y delegación de cierre. No simulan el transporte real ni prueban respuestas del servicio de Firebase; la integración manual con una cuenta se documenta por separado.

## 3. Reglas de Cloud Firestore

La versión desplegada y versionada de `firestore.rules` protege la ruta de transacciones así:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/transactions/{txId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

La condición exige sesión y coincidencia del `uid` de la sesión con el propietario indicado en la ruta. `test/acceptance/hito3_rules_test.dart` comprueba estáticamente la presencia de estas condiciones y que no exista un comodín global abierto. Además, `tool/firestore_rules_tests/rules.test.mjs` ejecuta el motor real de reglas en Firestore Emulator con contextos autenticados y anónimos.

| Caso | Comprobación disponible | Resultado |
|---|---|---|
| Operaciones desde la sesión propietaria | Crear, leer, actualizar y eliminar en la ruta propia mediante Firestore Emulator; además, persistencia real documentada en B10d–B10e | Aprobado |
| Lectura desde una segunda cuenta | `bob` intenta leer `users/alice/transactions/tx-1` en Firestore Emulator | Denegado, aprobado |
| Escritura en una ruta ajena | `bob` intenta crear/actualizar en la ruta de `alice` | Denegado, aprobado |
| Solicitud sin sesión | Contexto anónimo intenta leer y escribir un movimiento | Denegado, aprobado |

Las tres pruebas dinámicas pasaron en el proyecto local de demostración `demo-wallet-unsaac-rules`; no se conectaron al proyecto de producción. La ejecución queda reproducible con `firebase emulators:exec --only firestore --project demo-wallet-unsaac-rules 'npm test --prefix tool/firestore_rules_tests'` y el JDK 21 o superior.

## 4. Secretos y configuración

| Archivo o configuración | Estado en Git | Evaluación |
|---|---|---|
| `lib/firebase_options.dart` | Versionado | Contiene parámetros de identificación de la app Firebase. La API key de cliente no es una clave privada; no debe usarse como mecanismo de autorización. |
| `android/app/google-services.json` | Excluido en `.gitignore` y no versionado | La inicialización Android usa `FirebaseOptions` explícitas. |
| `android/key.properties` | Ignorado por `.gitignore`; no existe localmente | No se creó configuración de firma real. |
| `android/key.properties.example` | Versionado | Contiene marcadores ficticios, no credenciales funcionales. |
| `*.jks` / `*.keystore` | Ignorados por `.gitignore` | No se creó ni versionó un almacén de firma release. |
| Clave privada o cuenta de servicio | No se detectaron patrones evidentes en archivos revisados | Resultado de búsqueda estática, no garantía frente a cualquier secreto codificado. |

Comprobaciones realizadas: inspección de `git ls-files`, `git check-ignore -v`, revisión del manifiesto y `./tool/verificar_entrega.sh --coverage`. El verificador finalizó con 0 fallos y un aviso: `lcov` no está instalado, por lo que la cobertura se calculó desde `lcov.info` con `awk`. El detector de patrones excluye los dos archivos de configuración cliente Firebase y continúa buscando claves privadas y cuentas de servicio. El AAB local quedó firmado con `Android Debug`, no con una clave release; por tanto, no sirve para distribuir.

## 5. Revisión orientativa de controles

| Área | Evidencia y valoración |
|---|---|
| Autenticación | Firebase Auth administra el acceso real; el repositorio traduce usuarios a una entidad de dominio. Cobertura insuficiente del adaptador Firebase. |
| Sesión | La app escucha cambios de autenticación y el cierre invoca `signOut`; no se verificaron expiración, revocación ni persistencia interna del SDK. |
| Transporte | El cliente usa Firebase SDK y el endpoint HTTPS de Open-Meteo. No se inspeccionó tráfico en red ni se probó pinning. |
| Almacenamiento | No se encontró almacenamiento propio de contraseñas o claves privadas en el código revisado. La persistencia administrada por SDK no se auditó en el dispositivo. |
| Privacidad | Los movimientos se ubican bajo la ruta del `uid`; la regla limita su acceso por propietario. No se evaluó retención ni eliminación de cuentas desde consola. |
| Errores | `AuthErrorMapper` evita mostrar directamente mensajes crudos y agrupa credenciales incorrectas; el adaptador está cubierto en pruebas unitarias con mocks. |
| Código y plataforma | `flutter analyze` terminó sin observaciones. El manifiesto declara `INTERNET`; el AAB de prueba usa Android Debug y no es distribuible. |

## 6. Hallazgos

| N.º | Hallazgo | Riesgo académico | Acción / estado |
|---|---|---|---|
| 1 | El adaptador Firebase Auth no se probó contra transporte o respuestas reales del servicio | Bajo | Sus 20 líneas instrumentadas están cubiertas con mocks; la integración real se comprobó por separado. |
| 2 | Las reglas se probaron en el emulador, sin ensayo de penetración ni auditoría de producción | Bajo | 3/3 casos dinámicos aprobaron: propietario permitido, otra cuenta denegada y anónimo denegado. |
| 3 | El AAB local usa la clave Android Debug y no se validó con `bundletool` | Bajo para la prueba local; impide distribución | Documentado en P8; la clave release y validación de distribución siguen pendientes. |

## 7. Conclusión

La revisión encontró una regla de Firestore acotada a la sesión propietaria y no detectó secretos privados evidentes en el contenido versionado revisado. Las reglas aprobaron pruebas dinámicas en el emulador y el adaptador de autenticación tiene cobertura unitaria completa de sus líneas instrumentadas. El AAB local conserva una firma Android Debug y no sirve para distribuir. Esta revisión no es una auditoría de penetración ni certifica el servicio desplegado.

**Responsable:** Ronaldo Ticona Jancco (211816), revisión de código y evidencias con asistencia de herramientas de desarrollo.
