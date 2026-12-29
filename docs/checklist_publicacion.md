# Checklist de release — Wallet UNSAAC RC 2

Estado de revisión P8. La construcción y los archivos se verifican localmente; no se publica la aplicación en Google Play ni se declara listo para distribución.

## 1. Versión e identidad Android

- [x] `pubspec.yaml`: `version: 2.0.0+2`.
- [x] `applicationId`: `pe.edu.unsaac.wallet_unsaac`; se conservó el valor existente.
- [x] `android.permission.INTERNET` está en el manifiesto principal.
- [x] Sin `android/key.properties`, la demo por defecto y la compilación local no requieren configuración Firebase ni una firma release propia.
- [x] La configuración de firma release es condicional en `android/app/build.gradle.kts`.

## 2. Firma y AAB

- [x] `android/key.properties.example` contiene marcadores ficticios, sin contraseñas reales.
- [x] `.gitignore` excluye `android/key.properties`, `*.jks`, `*.keystore`, `android/app/google-services.json` y `.env`.
- [x] `flutter build appbundle --release` generó `build/app/outputs/bundle/release/app-release.aab` (aprox. 56.6 MB).
- [x] `keytool -printcert -jarfile` identificó el certificado `Android Debug`: este AAB no sirve para distribuir la app.
- [ ] No hay una clave release propia configurada. No se creó ninguna durante P8.
- [ ] `bundletool` no está instalado y no se instaló el AAB en un dispositivo. `keytool` confirmó el certificado Android Debug; `jarsigner` lo verificó como JAR, pero mostró advertencias de estructura propias del AAB. No se declara validación de distribución.
- [x] El AAB permanece en `build/`, excluido de Git.

Si se copia la plantilla a `android/key.properties`, se deben reemplazar los cuatro marcadores y guardar el keystore en la ruta declarada por `storeFile`. El build falla con un mensaje general cuando el archivo está incompleto o apunta a un keystore ausente; no imprime valores privados. Si falta `android/key.properties`, Gradle usa la clave debug para permitir la compilación local y advierte que el resultado no es distribuible.

En la revisión personal, el estudiante identificó que esa salida debug sirve
para probar la compilación, pero no para distribuir la aplicación.

## 3. Firebase y seguridad

- [x] Reglas de Firestore limitan la ruta de movimientos al `uid` autenticado.
- [x] No se encontraron `key.properties`, almacenes de firma ni cuentas de servicio en el índice de Git.
- [x] Configuración Firebase cliente excluida del detector de secretos privados; la regla de acceso sigue dependiendo de Auth y Firestore.
- [x] `tool/firestore_rules_tests/rules.test.mjs`: 3/3 pruebas dinámicas del emulador; propietario permitido, otra cuenta y sesión anónima denegadas.
- [x] `FirebaseAuthRepository`: 20/20 líneas instrumentadas cubiertas por pruebas unitarias con mocks.
- [x] `flutter analyze` terminó sin observaciones.

## 4. Evidencias P8

| Comprobación | Registro |
|---|---|
| Verificador antes de los cambios | `Informe/evidencias/H5/P8_verificador_antes.log` |
| Verificador final | `Informe/evidencias/H5/P8_verifier.log` · 0 fallos, 1 aviso (`lcov` ausente) |
| Análisis estático | `Informe/evidencias/H5/P8_analyze.log` · sin observaciones |
| Pruebas base y cobertura | `Informe/evidencias/H5/P8_test_base.log` · 41/41; `P8_coverage.log` · 87/87, 1041/1448 (71.89 %) |
| AAB | `build/app/outputs/bundle/release/app-release.aab` · build aprobado, firma debug |
| Certificado AAB | `Informe/evidencias/H5/P8_firma.log` · Android Debug |
| Captura del verificador | `Informe/evidencias/H5/P8_verificador.png` · 0 fallos, 1 aviso y `exit=0` |
| Captura del build AAB | `Informe/evidencias/H5/P8_aab.png` · AAB generado (56.6 MB); el filtro auxiliar no imprimió el certificado (`firma_exit=1`) |

## 5. Verificación P9 de autenticación y reglas

| Comprobación | Resultado | Registro |
|---|---|---|
| Adaptador Firebase Auth | 7 pruebas específicas; 20/20 líneas cubiertas (100 %) | `test/base/firebase_auth_repository_test.dart`; `Informe/evidencias/cierre/P9_flutter_test_coverage.log` |
| Suite Flutter completa | 94/94 aprobadas | `Informe/evidencias/cierre/P9_flutter_test_coverage.log` |
| Cobertura global actual | 1059/1447 líneas (73.19 %) | `coverage/lcov.info`; salida P9 anterior |
| Análisis estático | Sin observaciones | `Informe/evidencias/cierre/P9_flutter_analyze.log` |
| Reglas Firestore | 3/3 aprobadas en el emulador local; propietario permitido, usuario ajeno y anónimo denegados | `tool/firestore_rules_tests/rules.test.mjs`; `Informe/evidencias/cierre/P9_firestore_rules.log` |
| Build AAB final | Correcto, 56.6 MB; Android Debug, no distribuible | `Informe/evidencias/cierre/P9_aab_build.log`; `P9_aab_firma.log` |

Comando de reglas (requiere Node 20+, JDK 21+, Firebase CLI y dependencias npm instaladas):

```bash
firebase emulators:exec --only firestore --project demo-wallet-unsaac-rules \
  'npm test --prefix tool/firestore_rules_tests'
```

## 6. Alcance de publicación

- [x] README, seguridad, rendimiento y checklist describen estado y límites observados.
- [ ] AAB firmado con clave release propia y validado con `bundletool` o instalado en dispositivo.
- [ ] Publicación en pista interna, tienda o Google Play: fuera del alcance de este paso.
- [ ] Revisión y etiqueta final: corresponden a P9.
