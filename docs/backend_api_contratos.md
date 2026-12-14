# Contratos de Servicios Backend (BaaS Firebase) - v1.1.0-sprint3

> **Alineación arquitectónica (`SRS-ADSO-3407799-P23 v1.4`, Secciones 2.1 y 2.4):**  
> En lugar de exponer endpoints HTTP REST propios, el sistema opera bajo una arquitectura Serverless / BaaS sobre **Firebase Authentication** y **Cloud Firestore** (Plan Spark gratuito, comunicación cifrada HTTPS / TLS 1.2+), encapsulada en servicios Dart y protegida en servidor mediante `firestore.rules`.

## 1. AuthService (`lib/services/auth_service.dart`)

| Método / Getter | Parámetros | Retorno | Colección / Servicio | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `authStateChanges` | Ninguno | `Stream<User?>` | Firebase Auth | `RF-02`, `RNF-01`, `HU-04` |
| `authUidChanges` | Ninguno | `Stream<String?>` | Firebase Auth | `RF-02`, `RNF-01`, `HU-04` |
| `currentUser` | Ninguno | `User?` | Firebase Auth | `RF-02`, `HU-04`, `HU-06` |
| `currentUid` | Ninguno | `String?` | Firebase Auth | `RF-02`, `HU-04`, `HU-06` |
| `obtenerPerfilUsuario` | `String uid` | `Future<UserModel?>` | `users/{uid}` | `RF-02`, `HU-04`, `HU-06` |
| `registrarUsuario` | `nombre`, `email`, `password` | `Future<UserModel>` | Auth + `users/{uid}` | `RF-01`, `RNF-03`, `HU-01`, `HU-02` |
| `iniciarSesion` | `email`, `password` | `Future<UserModel?>` | Auth + `users/{uid}` | `RF-02`, `RNF-03`, `HU-03` |
| `enviarRecuperacionPassword` | `email` | `Future<void>` | Firebase Auth | `RF-03`, `HU-05` |
| `cerrarSesion` | Ninguno | `Future<void>` | Firebase Auth | `RF-02`, `RNF-03`, `HU-06` |

## 2. HabitService (`lib/services/habit_service.dart`)

| Método | Parámetros | Retorno | Colección Firestore | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `formatearFecha` | `DateTime fecha` | `String` (`yyyy-MM-dd`) | Utilidad (`StreakCalculator`) | `RF-08`, `HU-13` |
| `crearHabito` | `HabitModel habito` | `Future<String>` (`habitId`) | `habits` (create; valida título, `diasSemana` y categoría `RF-04`) | `RF-04`, `HU-07`, `HU-08` |
| `obtenerHabitosActivos` | `String userId` | `Stream<List<HabitModel>>` | `habits` (`userId` + `estadoActivo == true`) | `RF-05`, `HU-10` |
| `obtenerHabitosDeHoy` | `String userId` | `Stream<List<HabitModel>>` | `habits` (filtro `weekday` en `diasSemana`) | `RF-05`, `RNF-01`, `HU-09` |
| `obtenerTodosLosHabitos` | `String userId` | `Future<List<HabitModel>>` | `habits` (activos y archivados por `userId`) | `RF-07`, `RF-10`, `HU-19` |
| `actualizarHabito` | `HabitModel habito` | `Future<void>` | `habits/{id}` (update conservando rachas) | `RF-06`, `HU-11` |
| `archivarHabito` | `String habitId` | `Future<void>` | `habits/{id}` (`estadoActivo: false`) | `RF-07`, `HU-12` |
| `obtenerLogsPorFecha` | `String userId`, `DateTime fecha` | `Stream<Map<String, bool>>` | `habit_logs` (`userId` + `fecha`) | `RF-08`, `RNF-07`, `HU-13` |
| `obtenerLogsPorRango` | `String userId`, `DateTime desde`, `DateTime hasta` | `Future<List<HabitLogModel>>` | `habit_logs` (`userId` + rango `fecha`) | `RF-10`, `RNF-07`, `HU-18`, `HU-19` |
| `registrarCheckIn` | `habito`, `fecha`, `completado` | `Future<void>` | `habit_logs/{habitId}_{fecha}` (`timestampRegistro`) + `habits/{id}` | `RF-08`, `RF-09`, `RNF-05`, `HU-13`..`HU-17` |

## 3. Motores Puros de Lógica (`lib/services/`)

### `StreakCalculator` (`lib/services/streak_calculator.dart`)
| Método | Parámetros | Retorno | Naturaleza | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `formatearFecha` | `DateTime fecha` | `String` (`yyyy-MM-dd`) | Función pura Dart | `RF-08`, `HU-13` |
| `calcular` | `diasSemana`, `fechasCompletadas`, `referenciaHoy?` | `StreakResult` (`rachaActual`, `mejorRacha`) | Función pura testeable (`RSK-02`) | `RF-09`, `HU-14`, `HU-15`, `HU-16` |

### `StatsCalculator` (`lib/services/stats_calculator.dart`)
| Método | Parámetros | Retorno | Naturaleza | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `calcularPeriodo` | `dias`, `todosLosHabitos`, `logsDelPeriodo`, `referenciaHoy?` | `PeriodStatsResult` (`porcentajeGlobal`, `diasPerfectos`, `puntosDiarios`) | Función pura testeable (7 y 30 días, incluye archivados) | `RF-10`, `RF-07`, `HU-18`, `HU-19` |

## 4. Reglas de Seguridad e Índices (`firestore.rules`, `firestore.indexes.json`)

- **Aislamiento de propietario (`RNF-02`, `HU-24`, `RSK-03`):** Lectura y escritura restringidas a usuarios autenticados propietarios (`request.auth != null && request.auth.uid == ...`) en `users/{userId}`, `habits/{habitId}` y `habit_logs/{logId}`, con bloqueo por defecto (`allow read, write: if false`) para cualquier otra ruta.
- **Integridad documental:** Validación de coincidencia `uid`/`userId` en creación y actualización, campos obligatorios en `habits` (`titulo` no vacío y `diasSemana` con al menos un día), clave determinística `{habitId}_{fecha}` en `habit_logs` y verificación de pertenencia del hábito padre.
- **Índices compuestos (`RNF-07`):**
  - `habits`: `userId (ASC)` + `estadoActivo (ASC)`
  - `habit_logs`: `userId (ASC)` + `fecha (ASC)` y `userId (ASC)` + `habitId (ASC)`
- **Despliegue:** `firebase deploy --only firestore`

## 5. Validación Automatizada (19 pruebas)

Pruebas ejecutables sin conexión a Firebase mediante `flutter test`:
- `test/models_test.dart` (4 pruebas): serialización de `UserModel`, `HabitModel` (categorías `RF-04`) y `HabitLogModel` (`timestampRegistro`).
- `test/streak_calculator_test.dart` (6 pruebas): motor de rachas (`CA-04`, `HU-14`, `HU-15`, `HU-16`).
- `test/stats_calculator_test.dart` (4 pruebas): cumplimiento semanal/mensual e inclusión de archivados (`HU-18`, `HU-19`, `CA-03`).
- `test/widget_test.dart` (3 pruebas): carga inicial, validaciones y recuperación de contraseña en `AuthScreen`.
- `test/app_integration_test.dart` (2 pruebas): flujo completo E2E (Registro → CRUD → Check-in/Racha → Estadísticas `fl_chart` → Archivado → Perfil/Cierre de sesión) y layout responsivo `360x640 dp` sin overflow (`RNF-04`).
