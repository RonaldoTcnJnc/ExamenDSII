# Pruebas de reglas Firestore

Estas pruebas ejecutan `firestore.rules` en Firestore Emulator; no usan el proyecto Firebase real.

## Requisitos

- Node.js 20 o superior.
- Firebase CLI.
- JDK 21 o superior (Firebase CLI 15 lo requiere).

## Ejecución

Instala las dependencias una vez:

```bash
npm install --prefix tool/firestore_rules_tests
```

Ejecuta el emulador local y las pruebas con un proyecto de demostración:

```bash
firebase emulators:exec --only firestore --project demo-wallet-unsaac-rules \
  'npm test --prefix tool/firestore_rules_tests'
```

La suite comprueba CRUD del propietario, denegación de lectura/creación/actualización para otro uid y denegación de lectura/escritura sin autenticación.

En sistemas donde Java predeterminado sea anterior a 21, configura `JAVA_HOME` y `PATH` para usar un JDK compatible antes de ejecutar Firebase CLI.
