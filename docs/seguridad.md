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
| Mensajes de error | `AuthErrorMapper` transforma códigos a mensajes estables y agrupa credenciales inválidas | Revisado en código; el adaptador Firebase no tiene cobertura de pruebas |

Firebase Auth permanece sin cobertura en la medición global: **0 de 21 líneas instrumentadas**. Sus errores de red, credenciales inválidas y otras ramas no quedan verificados por pruebas unitarias del adaptador. Este es un límite conocido, aunque las pruebas generales hayan aprobado.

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

La condición exige sesión y coincidencia del `uid` de la sesión con el propietario indicado en la ruta. `test/acceptance/hito3_rules_test.dart` comprueba estáticamente la presencia de estas condiciones y que no exista un comodín global abierto. Esas pruebas **no ejecutan** el motor de reglas.

| Caso | Comprobación disponible | Resultado |
|---|---|---|
| Operaciones desde la sesión propietaria | Escritura, lectura y persistencia tras cerrar y volver a iniciar sesión | Comprobado manualmente para una cuenta de prueba |
| Lectura desde una segunda cuenta | No ejecutada con el emulador de Firestore ni con una segunda sesión controlada | Pendiente |
| Escritura en una ruta ajena | No ejecutada con el emulador de Firestore ni con una segunda sesión controlada | Pendiente |
| Solicitud sin sesión | La condición de reglas exige `request.auth != null`; solo se comprobó estáticamente | Esperado denegado; falta prueba dinámica |

Por lo anterior, la aplicación no declara demostrada la denegación entre usuarios. La regla expresa esa restricción, pero falta una comprobación dinámica del acceso cruzado.

## 4. Secretos y configuración

| Archivo o configuración | Estado en Git | Evaluación |
|---|---|---|
| `lib/firebase_options.dart` | Versionado | Contiene parámetros de identificación de la app Firebase. La API key de cliente no es una clave privada; no debe usarse como mecanismo de autorización. |
| `android/app/google-services.json` | No versionado; exclusión local en `.git/info/exclude` | No se encontró en el índice de Git. La inicialización Android actual usa `FirebaseOptions` explícitas. |
| `android/key.properties` | No versionado; ignorado por `android/.gitignore` | No se encontró en el índice de Git. |
| `*.jks` / `*.keystore` | No versionados; ignorados por `android/.gitignore` | No se encontró un almacén de firma en el índice de Git. |
| Clave privada o cuenta de servicio | No se detectaron patrones evidentes en archivos revisados | Resultado de búsqueda estática, no garantía frente a cualquier secreto codificado. |

Comprobaciones realizadas: inspección de `git ls-files`, revisión de las reglas de exclusión locales y del manifiesto Android, además de `./tool/verificar_entrega.sh --coverage`. El verificador detectó cuatro pendientes de preparación de firma/exclusiones en P8; por ello no se afirma que la configuración de publicación esté completa. También marcó la cadena de API key en `lib/firebase_options.dart` y en el `google-services.json` local. El archivo JSON no aparece en el índice de Git y la opción Dart es configuración cliente, no una clave privada; el script no distingue esos casos. La presencia de exclusiones dentro de `android/.gitignore` no satisface los patrones concretos que comprueba el verificador desde la raíz del repositorio.

## 5. Revisión orientativa de controles

| Área | Evidencia y valoración |
|---|---|
| Autenticación | Firebase Auth administra el acceso real; el repositorio traduce usuarios a una entidad de dominio. Cobertura insuficiente del adaptador Firebase. |
| Sesión | La app escucha cambios de autenticación y el cierre invoca `signOut`; no se verificaron expiración, revocación ni persistencia interna del SDK. |
| Transporte | El cliente usa Firebase SDK y el endpoint HTTPS de Open-Meteo. No se inspeccionó tráfico en red ni se probó pinning. |
| Almacenamiento | No se encontró almacenamiento propio de contraseñas o claves privadas en el código revisado. La persistencia administrada por SDK no se auditó en el dispositivo. |
| Privacidad | Los movimientos se ubican bajo la ruta del `uid`; la regla limita su acceso por propietario. No se evaluó retención ni eliminación de cuentas desde consola. |
| Errores | `AuthErrorMapper` evita mostrar directamente mensajes crudos y agrupa credenciales incorrectas; falta cobertura del adaptador Firebase. |
| Código y plataforma | `flutter analyze` terminó sin observaciones. El manifiesto declara `INTERNET`; la verificación de empaquetado y firma queda para P8. |

## 6. Hallazgos

| N.º | Hallazgo | Riesgo académico | Acción / estado |
|---|---|---|---|
| 1 | El adaptador de Firebase Auth registra 0/21 líneas cubiertas | Medio | Documentado; las ramas de error siguen pendientes de prueba. |
| 2 | No se ejecutó una prueba dinámica de lectura o escritura entre dos usuarios | Medio | Documentado; la comprobación de reglas disponible es estática. |
| 3 | El verificador señala cuatro pendientes de firma y exclusiones de Git | Bajo para el uso actual; relevante para publicar | Asignado a P8; no se declara listo para publicación. |

## 7. Conclusión

La revisión encontró una regla de Firestore acotada a la sesión propietaria y no detectó secretos privados evidentes en el contenido versionado revisado. Sin embargo, el aislamiento no se probó dinámicamente entre cuentas y el adaptador Firebase Auth carece de cobertura. El riesgo residual se considera **medio para una evaluación académica** hasta cerrar esas comprobaciones. Esta valoración no constituye certificación ni garantiza la seguridad del servicio desplegado.

**Responsable:** Ronaldo Ticona Jancco (211816), revisión de código y evidencias con asistencia de herramientas de desarrollo.
