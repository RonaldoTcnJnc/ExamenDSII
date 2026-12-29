# Wallet UNSAAC — código base de la EPL-UII

Proyecto Flutter del curso **Desarrollo de Software II (IF616BIN)** de la
Escuela Profesional de Ingeniería Informática y de Sistemas de la UNSAAC.
Es el punto de partida de la **Evaluación Práctica de Laboratorio de la
Unidad II (EPL-UII)**: «Wallet UNSAAC: del prototipo al producto».

- **Versión:** `2.0.0+2` (release candidate 2).
- **Plataforma:** Android (`pe.edu.unsaac.wallet_unsaac`).
- **Entorno verificado:** Flutter 3.47.8 · Dart 3.13.7.
- **Estado RC2:** Firebase está configurado; `flutter analyze` no reporta
  observaciones, 48/48 pruebas base y 94/94 pruebas integrales pasan. Cobertura
  global: 1059/1447 líneas (73.19 %); `FirebaseAuthRepository`, 20/20 líneas.
  Las reglas de Firestore aprobaron 3/3 pruebas en el emulador local. En P8 el
  AAB se compiló con firma debug; no hay una clave release configurada.

El modo demo es el valor predeterminado y no requiere credenciales locales de
Firebase ni de firma Android. La configuración de publicación y la firma del
artefacto se describen en la sección **Firma Android y AAB**.

## Inicio rápido

Requisitos verificados: Flutter 3.47.8 (canal estable), Dart 3.13.7,
Android Studio con SDK de Android y un emulador/dispositivo; Git.

```bash
flutter pub get
flutter analyze
flutter test test/base
flutter test                    # suite integral
flutter test --coverage
flutter run                      # modo demo, sin Firebase
```

Credenciales del modo demo: `demo@unsaac.edu.pe` / `demo1234`.

### Modos de ejecución

| Modo | Comando | Comportamiento |
|---|---|---|
| Demo (por defecto) | `flutter run` | Auth y billetera en memoria; clima real de Open-Meteo. |
| Demo sin red | `flutter run --dart-define=USE_LIVE_WEATHER=false` | Clima de respaldo de Cusco. |
| Firebase | `flutter run --dart-define=USE_FIREBASE=true` | Firebase Auth + Cloud Firestore reales. Requiere `flutterfire configure`. |

Si `USE_FIREBASE=true` pero `lib/firebase_options.dart` conserva los
marcadores `REEMPLAZAR_...`, la app se detiene con un mensaje explícito.

## Arquitectura

El proyecto se organiza por funcionalidades y respeta la regla de dependencia
unidireccional:

```text
presentation  →  domain  ←  data
      │             │
      └──── core ───┘
```

- `domain`: entidades, contratos de repositorio, errores y cálculos puros. No
  importa Flutter, Firebase ni HTTP.
- `data`: adaptadores (memoria, Firestore, HTTP), mappers y excepciones de
  infraestructura. Implementan los contratos de `domain`.
- `presentation`: pantallas, widgets y blocs. No acceden a Firebase ni a
  `http`; leen repositorios inyectados.
- `core`: tema, rutas, configuración, utilidades y widgets transversales.
- `app.dart` y `app_dependencies.dart`: composición e inyección. El único lugar
  que decide entre demo y Firebase.

Mapa de carpetas:

```text
lib/
├── main.dart                      # bootstrap de dependencias y runApp
├── app.dart                       # providers, GoRouter y MaterialApp
├── app_dependencies.dart          # demo vs Firebase; clima real vs demo
├── firebase_options.dart          # plantilla de flutterfire configure
├── core/
│   ├── config/                    # AppConfig, FirebaseBootstrap
│   ├── router/                    # rutas, authRedirect, refresh stream
│   ├── theme/                     # Material 3 + ThemeCubit
│   └── utils/                     # formato de soles y fechas
├── features/
│   ├── auth/                      # entidad, repo, AuthBloc y pantallas
│   ├── wallet/                    # movimientos, resumen, BLoC y CRUD
│   ├── weather/                   # Open-Meteo, excepciones, WeatherBloc
│   ├── dashboard/                 # cálculo, filtros y gráficas
│   └── navigation/                # HomeShell con NavigationBar
├── firestore.rules                # reglas (inseguras al inicio)
├── firebase.json                  # emuladores y deploy de reglas
└── tool/verificar_entrega.sh      # verificación automática de la entrega
```

Decisiones relevantes:

1. **Repositorio reactivo.** `WalletRepository.watchSummary()` emite el estado
   vigente y cada cambio; las escrituras no devuelven el resumen. El bloc usa
   `emit.forEach` y el stream es la fuente de verdad.
2. **BLoC por encima de la UI.** La pantalla no calcula saldos ni filtros; el
   dominio (`WalletSummary`, `DashboardCalculator`) lo hace y se prueba sin
   widgets.
3. **Rutas protegidas declarativas.** `authRedirect` es una función pura y
   `GoRouter` la reevalúa con `refreshListenable`; el cierre de sesión expulsa
   del área privada sin navegación manual.
4. **Firestore aislado por usuario.** La ruta `users/{uid}/transactions` se
   deriva de la sesión; las reglas exigen autenticación y
   `request.auth.uid == uid`.
5. **Modo demo primero.** El laboratorio debe poder ejecutarse sin credenciales
   ni conexión; los adaptadores reales se activan por `--dart-define`.
6. **Inyección por constructor.** Blocs y repositorios reciben sus dependencias
   por constructor, lo que permite pruebas deterministas con `bloc_test`,
   `mocktail` y `fake_cloud_firestore`.

## Mapa de trabajo (TODOs y pruebas de aceptación)

| Hito | Sesiones | Qué falta | Archivos clave | Pruebas de aceptación |
|---|---|---|---|---|
| H1 · Arquitectura y BLoC | S1–S2, S6 | Cerrado: edición y manejo de errores del flujo | `movements_bloc.dart` | `test/acceptance/hito1_movements_bloc_test.dart` · 6/6 |
| H2 · Acceso y rutas | S3–S4 | Cerrado: restauración, errores y redirecciones por sesión | `auth_bloc.dart`, `auth_error_mapper.dart`, `auth_redirect.dart`, `app_router.dart` | `test/acceptance/hito2_auth_router_test.dart` · 12/12 |
| H3 · Firestore y reglas | S5–S6 | Cerrado; falta validación real de reglas en emulador | `firestore_wallet_repository.dart`, `firestore.rules`, `movement_mapper.dart` | Repositorio 8/8; reglas estáticas 2/2; `test/base/h3_regresion_test.dart` · 2/2 · `c982c13` |
| H4 · REST y panel | S7–S8 | Manejo de errores HTTP, reintento, cálculo de panel y gráficas | `http_weather_repository.dart`, `weather_bloc.dart`, `dashboard_calculator.dart`, `category_chart.dart`, `monthly_chart.dart` | `test/acceptance/hito4_weather_test.dart`, `test/acceptance/hito4_dashboard_test.dart` |
| H5 · Calidad y release | S9–S10 | Pruebas nuevas, cobertura, manifest, firma, documentación y checklist | `AndroidManifest.xml`, `build.gradle.kts`, `.gitignore`, `docs/`, `README.md` | `tool/verificar_entrega.sh` + evidencias |

> La guía de la EPL-UII asigna un prompt efectivo (P0–P9) a cada hito. No
> empieces a programar sin leer el contexto y los criterios de aceptación.

### Estado actual de las pruebas

```text
test/base/       48 pruebas  ✓
P2 · movimientos             6/6
P3 · autenticación           12/12
P4 · Firestore               8/8; reglas estáticas 2/2
P5 · clima                   7/7
P6 · panel                  11/11
Suite completa               94/94
Cobertura de líneas    1059/1447 (73.19 %)
FirebaseAuthRepository        20/20 (100 %)
Reglas Firestore (emulador)     3/3
```

La configuración Firebase se probó con una cuenta y la regla de Firestore se
ejecutó además en el emulador local: propietario permitido, otra cuenta
denegada y sesión anónima denegada. Consulta `docs/seguridad.md` para el alcance
de las pruebas.

Para repetir las pruebas dinámicas de reglas se requiere Node 20+, JDK 21+,
Firebase CLI y las dependencias de `tool/firestore_rules_tests/`:

```bash
npm install --prefix tool/firestore_rules_tests
firebase emulators:exec --only firestore --project demo-wallet-unsaac-rules \
  'npm test --prefix tool/firestore_rules_tests'
```

## Verificación de la entrega

```bash
./tool/verificar_entrega.sh              # analyze + tests + comprobaciones
./tool/verificar_entrega.sh --coverage   # además mide cobertura
./tool/verificar_entrega.sh --skip-tests # solo comprobaciones estáticas
```

El script verifica, entre otros:

- `flutter analyze` sin observaciones y suite completa en verde;
- `firestore.rules` sin comodín global ni `if true`, con aislamiento por uid;
- `android.permission.INTERNET` en el manifiesto principal;
- `android/key.properties.example`, firma condicional en Gradle y `.gitignore`;
- existencia y contenido mínimo de los documentos de release, seguridad y
  rendimiento;
- ausencia de patrones de credenciales evidentes (`AIza...`, claves privadas).

La cobertura se genera con `flutter test --coverage`; el resumen se obtiene con
`lcov --summary coverage/lcov.info` (si `lcov` está instalado) o revisando
`coverage/lcov.info`. Objetivo de la evaluación: **≥ 70 % de líneas** y pruebas
significativas en los flujos críticos.

La detección de `AIza...` puede señalar parámetros públicos de configuración
Firebase en `lib/firebase_options.dart`; el script no determina por sí solo si
la cadena es una credencial privada. Revisa el índice de Git y las reglas de
Firestore antes de interpretar ese hallazgo.

## Firma Android y AAB

`android/app/build.gradle.kts` lee la configuración local opcional
`android/key.properties`. Si ese archivo contiene las cuatro propiedades
requeridas y el keystore existe, la variante `release` utiliza la firma
configurada. Sin ese archivo, la compilación usa la clave debug para permitir
pruebas locales; un AAB así firmado **no es apto para distribución**. Si la
configuración existe pero está incompleta o apunta a un archivo ausente, Gradle
detiene la compilación con un mensaje que no expone valores privados.

Para preparar una firma propia, copia `android/key.properties.example` a
`android/key.properties` y sustituye los marcadores por datos locales. El
keystore debe quedar en la ruta indicada por `storeFile`. Nunca subas
`key.properties`, el keystore ni credenciales reales a Git. El archivo de
ejemplo contiene solo marcadores ficticios.

```bash
flutter build appbundle --release
```

El AAB generado queda bajo `build/app/outputs/bundle/release/`, excluido de
Git. Comprueba en los mensajes de Gradle si usó firma release o debug y
documenta esa diferencia antes de considerar el artefacto para distribución.

En P8 se generó el AAB local sin `android/key.properties`. La inspección del
certificado identificó la firma `Android Debug`; por eso el artefacto sirve
solo para validar la construcción, no para distribuir la app. `bundletool` no
está instalado y no se probó la instalación del AAB en un dispositivo.

## Firebase (H3 y H5)

1. Crea el proyecto en <https://console.firebase.google.com/>.
2. Registra la app Android con `applicationId` `pe.edu.unsaac.wallet_unsaac`.
3. Habilita **Authentication → Correo electrónico/contraseña**.
4. Crea **Cloud Firestore** en modo producción.
5. Ejecuta `flutterfire configure` y selecciona el proyecto y Android. Esto
   reemplaza `lib/firebase_options.dart` y puede generar
   `android/app/google-services.json`.
6. Despliega las reglas: `firebase deploy --only firestore:rules` (requiere
   `firebase-tools` y sesión iniciada). También puedes pegarlas en la consola.
7. Ejecuta `flutter run --dart-define=USE_FIREBASE=true`.

Modelo de datos:

```text
users/{uid}/transactions/{txId}
  title:    string
  category: string
  amount:   number (siempre positivo)
  type:     "income" | "expense"
  date:     Timestamp
```

No se versionan `android/app/google-services.json`, `android/key.properties`,
`*.jks`, `*.keystore`, cuentas de servicio ni contraseñas. `firebase_options.dart`
contiene claves públicas de identificación; la autorización real vive en las
reglas y en Firebase Auth.

### Emulador opcional

Si tienes Firebase CLI y Java:

```bash
firebase emulators:start --only auth,firestore
```

El archivo `firebase.json` ya declara los puertos de Auth (9099), Firestore
(8080) y UI (4000). Para conectar la app al emulador debes agregar la
inicialización de emuladores en `main.dart` o en una variante de bootstrap;
no es obligatorio para la evaluación.

## Clima (H4)

Se usa la API pública de Open-Meteo, sin API key:

```text
GET https://api.open-meteo.com/v1/forecast
  ?latitude=-13.5318
  &longitude=-71.9675
  &current=temperature_2m,wind_speed_10m,weather_code
  &timezone=America/Lima
```

La documentación oficial está en <https://open-meteo.com/en/docs>. El cliente
`HttpWeatherRepository` recibe `http.Client` y `timeout` por constructor para
poder probarse con `MockClient`. La tarjeta del panel muestra carga, éxito y
error con acción de reintento.

## Flujo de trabajo Git sugerido

```bash
# Si el repositorio aún no está inicializado:
git init
git add .
git commit -m "chore: línea base del release candidate 2.0"

git switch -c release/2.0-rc2
# commits atómicos por hito; mensajes en imperativo y con alcance
git commit -m "feat(wallet): implementa MovementUpdated y manejo de errores"
# ...
git tag -a v2.0.0-rc2 -m "Release candidate 2 de Wallet UNSAAC"
git push origin release/2.0-rc2 --tags
```

El informe debe poder rastrear cada cambio a un commit, un prompt y una prueba.
Evita un único commit gigante: impide evaluar el proceso y la autoría.

## Documentación de apoyo

- `docs/ARQUITECTURA.md`: mapa detallado de capas, flujos y decisiones.
- `docs/checklist_publicacion.md`: checklist de release y estado P8.
- `docs/seguridad.md`: revisión de seguridad, reglas y límites verificados.
- `docs/rendimiento.md`: medición de DevTools y registro del AAB local.
- `docs/bitacora_prompts.md`: registro de prompts y decisiones.
- `../01_Guia_Evaluacion/`: guía con el método Devin, prompts P0–P9 y
  criterios de aceptación.
- `../02_Plantilla_Informe/`: formato común del informe.
- `../04_Rubrica/`: rúbrica analítica de 100 puntos.

## Estado actual y limitaciones conocidas

- H1 implementa la edición y el manejo de errores del BLoC; la aceptación pasó
  6/6.
- H2 restaura la sesión, traduce los errores y protege rutas privadas; la
  aceptación pasó 12/12.
- H3 integra Firebase Auth y Firestore real. La persistencia se comprobó con
  una cuenta y las reglas pasaron 3/3 pruebas en Firestore Emulator, incluidas
  denegaciones de acceso cruzado y de solicitudes anónimas.
- H4 clasifica errores de clima y dibuja el panel filtrado. En la comprobación
  manual, el reintento del clima respondió después de iniciar sesión de nuevo.
- H5 tiene 94/94 pruebas aprobadas y 73.19 % de cobertura. `FirebaseAuthRepository`
  tiene 20/20 líneas instrumentadas cubiertas por pruebas unitarias.
- El manifiesto declara `INTERNET`. El AAB local de P8 se firmó con Android
  Debug porque no hay una clave release configurada; no es distribuible.
- No hay claves privadas ni credenciales de firma versionadas. La configuración
  Firebase cliente identifica el proyecto; las reglas y Auth controlan acceso.

El checklist de release registra las comprobaciones P8 y el estado de firma.
Las pruebas de Firebase están en `tool/firestore_rules_tests/`.

## Uso de IA

La evaluación permite Devin (devin.ai, Cognition) u otra IA generativa. No se
califica la marca, sino el método: contexto, alcance, criterios verificables,
iteración y revisión humana. Guarda cada prompt relevante, la respuesta
resumida, lo que aceptaste o rechazaste y cómo lo verificaste. La plantilla de
informe tiene una sección y una bitácora para ello. No pegues secretos,
credenciales ni datos personales en un chat de IA.
