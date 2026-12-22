# Contratos de Servicios Backend (BaaS Firebase) - v1.2.0-sprint3

> **Alineación arquitectónica (`SRS-ADSO-3407799-P23 v1.4`, Secciones 2.1 y 2.4):**  
> En lugar de exponer endpoints HTTP REST propios, el sistema opera bajo una arquitectura Serverless / BaaS sobre **Firebase Authentication** y **Cloud Firestore** (Plan Spark gratuito, comunicación cifrada HTTPS / TLS 1.2+), encapsulada en servicios Dart, complementada por recordatorios locales (Android) y en vivo (Web), y protegida en servidor mediante `firestore.rules`.

## 1. AuthService (`lib/services/auth_service.dart`)

### 1.1 Métodos y getters de sesión, perfil y correo localizado

| Método / Getter | Parámetros | Retorno | Colección / Servicio | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `authStateChanges` | Ninguno | `Stream<User?>` | Firebase Auth | `RF-02`, `RNF-01`, `HU-04` |
| `authUidChanges` | Ninguno | `Stream<String?>` | Firebase Auth | `RF-02`, `RNF-01`, `HU-04` |
| `currentUser` | Ninguno | `User?` | Firebase Auth | `RF-02`, `HU-04`, `HU-06` |
| `currentUid` | Ninguno | `String?` | Firebase Auth | `RF-02`, `HU-04`, `HU-06` |
| `obtenerPerfilUsuario` | `String uid` | `Future<UserModel?>` | `users/{uid}` | `RF-02`, `HU-04`, `HU-06` |
| `configurarIdioma` | `String codigoIdioma` | `Future<void>` | Firebase Auth (`setLanguageCode`, `es`/`en`/`pt`/`fr`) | `RF-03`, `RNF-03` |
| `registrarUsuario` | `nombre`, `email`, `password`, `codigoIdioma?` | `Future<UserModel>` | Auth (con envío no bloqueante de verificación de correo en el idioma indicado) + `users/{uid}` | `RF-01`, `RNF-03`, `HU-01`, `HU-02` |
| `iniciarSesion` | `email`, `password` | `Future<UserModel?>` | Auth + `users/{uid}` | `RF-02`, `RNF-03`, `HU-03` |
| `enviarRecuperacionPassword` | `email`, `codigoIdioma?` | `Future<void>` | Firebase Auth (correo localizado con `setLanguageCode`) | `RF-03`, `HU-05` |
| `actualizarPerfil` | `uid`, `nombre`, `email`, `fotoUrl?`, `codigoIdioma?` | `Future<UserModel>` | Auth (`updateDisplayName`, `updatePhotoURL(null)` si aplica, `verifyBeforeUpdateEmail` localizado) + `users/{uid}` | `RF-02`, `RNF-02`, `HU-06` |
| `cerrarSesion` | Ninguno | `Future<void>` | Firebase Auth | `RF-02`, `RNF-03`, `HU-06` |

### 1.2 Helpers estáticos de validación y foto de perfil (`Base64` / `preset`)

| Helper estático | Parámetros | Retorno | Validación / Propósito |
| :--- | :--- | :--- | :--- |
| `normalizarNombre` | `String nombre` | `String` | Recorta extremos y colapsa espacios múltiples internos |
| `detectarMimeImagen` | `Uint8List bytes` | `String?` | Inspecciona firma binaria (*magic bytes*) para `image/jpeg`, `image/png` o `image/webp` |
| `codificarImagenBase64` | `Uint8List bytes` | `String` | Valida no vacío, máx. `52000` bytes (`maxFotoBytes`), MIME real y Data URI máx. `70000` caracteres (`maxFotoDataUriLength`) |
| `validarFotoUrl` | `String? fotoUrl` | `String?` | Solo permite `null`, `preset:[a-z]+` (máx. 40 chars) o Data URI Base64 (`jpeg`/`jpg`/`png`/`webp`) con firma binaria válida y dentro del límite |
| `decodificarImagenBase64` | `String? fotoUrl` | `Uint8List?` | Extrae bytes de un Data URI `data:image/...` para renderizado seguro en UI sin lanzar excepciones |

## 2. HabitService (`lib/services/habit_service.dart`)

| Método | Parámetros | Retorno | Colección Firestore | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `formatearFecha` | `DateTime fecha` | `String` (`yyyy-MM-dd`) | Utilidad (`StreakCalculator`) | `RF-08`, `HU-13` |
| `validarHabito` *(estático)* | `HabitModel habito` | `void` | Validación previa: título 3–50 chars, descripción ≤ 200 chars, 1–7 días únicos en `1..7`, categoría válida `RF-04` | `RF-04`, `RF-06`, `HU-07`, `HU-08` |
| `crearHabito` | `HabitModel habito` | `Future<String>` (`habitId`) | `habits` (valida con `validarHabito`, recorta texto y ordena `diasSemana`) | `RF-04`, `HU-07`, `HU-08` |
| `obtenerHabitosActivos` | `String userId` | `Stream<List<HabitModel>>` | `habits` (`userId` + `estadoActivo == true`) | `RF-05`, `HU-10` |
| `obtenerHabitosDeHoy` | `String userId` | `Stream<List<HabitModel>>` | `habits` (filtro `weekday` en `diasSemana`) | `RF-05`, `RNF-01`, `HU-09` |
| `obtenerTodosLosHabitos` | `String userId` | `Future<List<HabitModel>>` | `habits` (activos y archivados por `userId`) | `RF-07`, `RF-10`, `HU-19` |
| `actualizarHabito` | `HabitModel habito` | `Future<void>` | `habits/{id}` (valida con `validarHabito`, conserva rachas) | `RF-06`, `HU-11` |
| `archivarHabito` | `String habitId` | `Future<void>` | `habits/{id}` (`estadoActivo: false`) | `RF-07`, `HU-12` |
| `restaurarHabito` | `String habitId` | `Future<void>` | `habits/{id}` (`estadoActivo: true`, conserva historial) | `RF-07`, `HU-12` |
| `obtenerCategoriasPersonalizadas` | `String userId` | `Stream<List<CustomCategoryModel>>` | `users/{uid}/custom_categories` (ordenadas por `fechaCreacion`) | `RF-04`, `RNF-02` |
| `crearCategoriaPersonalizada` | `userId`, `nombre`, `iconoClave`, `colorIndex` | `Future<CustomCategoryModel>` | `users/{uid}/custom_categories` (valida 3–25 chars, máx. 8, sin duplicados) | `RF-04`, `RNF-02` |
| `eliminarCategoriaPersonalizada` | `userId`, `categoria` | `Future<int>` | Reasigna en `WriteBatch` los hábitos afectados a `'Otro'` (preservando rachas/logs) y elimina la categoría | `RF-04`, `RF-07`, `RNF-02` |
| `eliminarHabito` | `String habitId`, `{required String userId}` | `Future<void>` | Elimina en lotes (`WriteBatch`, máx. 400 ops) los `habit_logs` del usuario para ese hábito y el documento `habits/{id}` | `RF-07`, `RNF-02` |
| `obtenerLogsPorFecha` | `String userId`, `DateTime fecha` | `Stream<Map<String, bool>>` | `habit_logs` (`userId` + `fecha`) | `RF-08`, `RNF-07`, `HU-13` |
| `obtenerLogsPorRango` | `String userId`, `DateTime desde`, `DateTime hasta` | `Future<List<HabitLogModel>>` | `habit_logs` (`userId` + rango `fecha`) | `RF-10`, `RNF-07`, `HU-18`, `HU-19` |
| `registrarCheckIn` | `habito`, `fecha`, `completado` | `Future<void>` | `habit_logs/{habitId}_{fecha}` (`timestampRegistro`) + recálculo de rachas en `habits/{id}` | `RF-08`, `RF-09`, `RNF-05`, `HU-13`..`HU-17` |
| `sincronizarRachasVencidas` | `List<HabitModel> habitos`, `{DateTime? referenciaHoy}` | `Future<void>` | `habit_logs` + `habits/{id}` (reinicia `rachaActual` a `0` al abrir la app si hubo días programados incumplidos, preservando `mejorRacha`) | `RF-09`, `HU-15`, `HU-16` |

## 3. NotificationService y Puente Web

### 3.1 `NotificationService` (`lib/services/notification_service.dart`)

Servicio unificado de recordatorios diarios para **Android** (`flutter_local_notifications` + `timezone`) y **Web** (verificación periódica cada 20 s y emisión de eventos en vivo hacia la interfaz).

| Miembro / Método | Parámetros | Retorno | Plataforma / Comportamiento |
| :--- | :--- | :--- | :--- |
| `recordatoriosEnVivo` | Ninguno | `Stream<HabitReminderEvent>` | Emite avisos en tiempo real (`habitId`, `titulo`, `categoria`, `hora`) |
| `inicializar` | Ninguno | `Future<void>` | Configura zona horaria local, canal Android `habitos_recordatorios` (`Importance.high`) y timer periódico en Web |
| `solicitarPermisos` | Ninguno | `Future<bool>` | Solicita permiso de notificaciones en Web o Android (incluye intento de `requestExactAlarmsPermission`) |
| `obtenerEstadoPermisos` | Ninguno | `Future<NotificationPermissionStatus>` | Retorna `granted`, `pending`, `denied` o `unsupported` según plataforma |
| `sincronizarRecordatorios` | `List<HabitModel> habitos`, `{Map<String, bool> logsHoy}` | `Future<void>` | Android: cancela y reprograma con `zonedSchedule` semanal (`exactAllowWhileIdle` con fallback `inexactAllowWhileIdle`). Web: actualiza lista y logs activos |
| `verificarRecordatoriosEn` | `DateTime ahora` | `void` | Evalúa hábitos pendientes con `ReminderScheduler.debeDispararAhora`, evita duplicados por minuto, dispara notificación Web y evento en vivo |
| `mostrarNotificacionPrueba` | `titulo`, `cuerpo`, `tituloHabito?`, `categoria?`, `hora = ''` | `Future<bool>` | Envía aviso de prueba en Android/Web (si hay permiso) y emite evento en `recordatoriosEnVivo` |
| `cancelarTodos` | Ninguno | `Future<void>` | Limpia memoria, claves disparadas y cancela alarmas en Android |
| `dispose` | Ninguno | `void` | Cancela el timer Web y cierra el `StreamController` |

### 3.2 Puente condicional Web (`lib/services/web_notification_bridge.dart`)

Exporta `web_notification_bridge_web.dart` cuando está disponible `dart.library.js_interop` y `web_notification_bridge_stub.dart` en otras plataformas.

| Función / Getter | Parámetros | Retorno | Descripción |
| :--- | :--- | :--- | :--- |
| `isWebNotificationSupported` | Ninguno | `bool` | Indica si el navegador soporta la API `Notification` |
| `getWebNotificationPermissionStatus` | Ninguno | `String` | Retorna el estado del permiso (`granted`, `denied`, `default` o `unsupported`) |
| `requestWebNotificationPermission` | Ninguno | `Future<bool>` | Solicita permiso de notificaciones del navegador |
| `showWebNotification` | `title`, `body` | `bool` | Muestra una notificación nativa del navegador |
| `setWebDocumentLang` | `String langCode` | `void` | Sincroniza el atributo `<html lang>` con el idioma seleccionado |

## 4. Motores Puros de Lógica (`lib/services/`)

### 4.1 `StreakCalculator` (`lib/services/streak_calculator.dart`)

| Método | Parámetros | Retorno | Naturaleza | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `formatearFecha` | `DateTime fecha` | `String` (`yyyy-MM-dd`) | Función pura Dart | `RF-08`, `HU-13` |
| `calcular` | `diasSemana`, `fechasCompletadas`, `referenciaHoy?` | `StreakResult` (`rachaActual`, `mejorRacha`) | Función pura testeable (`RSK-02`) | `RF-09`, `HU-14`, `HU-15`, `HU-16` |

### 4.2 `StatsCalculator` (`lib/services/stats_calculator.dart`)

| Método | Parámetros | Retorno | Naturaleza | Trazabilidad (SRS v1.4) |
| :--- | :--- | :--- | :--- | :--- |
| `calcularPeriodo` | `dias`, `todosLosHabitos`, `logsDelPeriodo`, `referenciaHoy?` | `PeriodStatsResult` (`porcentajeGlobal`, `diasPerfectos`, `promedioCompletadosPorDia`, `puntosDiarios`) | Función pura testeable (7 y 30 días, incluye hábitos archivados) | `RF-10`, `RF-07`, `HU-18`, `HU-19` |

### 4.3 `ReminderScheduler` (`lib/services/reminder_scheduler.dart`)

| Método | Parámetros | Retorno | Naturaleza / Descripción |
| :--- | :--- | :--- | :--- |
| `parsearHora` | `String? horaStr` | `({int hour, int minute})?` | Interpreta formatos `12h AM/PM` (ej. `08:00 AM`, `07:30 PM`) y `24h` (ej. `19:30`) |
| `notificationId` | `String habitId`, `int weekday` | `int` | Hash FNV-1a determinístico positivo de 31 bits por `(habitId, weekday)` |
| `proximaOcurrencia` | `diasSemana`, `horaRecordatorio`, `referencia?` | `DateTime?` | Calcula la próxima fecha/hora local válida dentro de los siguientes 7 días |
| `claveDisparo` | `String habitId`, `DateTime momento` | `String` | Clave `{habitId}_{YYYY-MM-DD}_{HH}:{mm}` para impedir alertas duplicadas en el mismo minuto |
| `debeDispararAhora` | `habito`, `ahora`, `yaCompletadoHoy`, `disparados` | `bool` | Verifica estado activo, día programado, hora exacta, no completado hoy y no disparado |

### 4.4 `StreakMilestone` (`lib/services/streak_milestone.dart`)

| Método | Parámetros | Retorno | Descripción |
| :--- | :--- | :--- | :--- |
| `esHito` | `int racha` | `bool` | Retorna `true` en el día `10` y en cada centena desde `100` (`100`, `200`, `300`...) |
| `estiloParaRacha` | `int racha` | `StreakTierStyle` | Asigna paleta evolutiva por tramo (`0`, `1–9`, `10–99` y ciclos de centenas: magenta, púrpura, cian, esmeralda neón y dorado) |

## 5. Reglas de Seguridad e Índices (`firestore.rules`, `firestore.indexes.json`)

- **Aislamiento de propietario (`RNF-02`, `HU-24`, `RSK-03`):**
  - Helpers `isSignedIn()` e `isOwner(userId)` (`request.auth != null && request.auth.uid == userId`) aplicados en `users/{userId}`, `habits/{habitId}` y `habit_logs/{logId}`.
  - Regla de cierre global por defecto: `match /{document=**} { allow read, write: if false; }`.
- **Validación estricta de esquema en servidor:**
  - **`users/{userId}` (`isValidUserData`) y subcolección `custom_categories/{categoryId}` (`isValidCustomCategoryData`):** lista blanca exacta (`uid`, `nombre`, `email`, `fotoUrl` opcional, `fechaCreacion`); `nombre` de 3–60 chars; `email` válido (5–120 chars); `fotoUrl` restringido a `null`, `preset:[a-z]+` (≤ 40 chars) o Data URI Base64 (`jpeg`/`jpg`/`png`/`webp`, ≤ 70,000 chars); `uid` y `fechaCreacion` inmutables al actualizar. En `custom_categories`, solo el propietario puede leer/crear/editar/borrar (`userId == userId`, `nombre` validado por `isValidCategoria`, `iconoClave` 2–24 chars, `colorIndex` 0–15).
  - **`habits/{habitId}` (`isValidHabitData`):** lista blanca exacta (`userId`, `titulo`, `descripcion`, `categoria`, `diasSemana`, `horaRecordatorio`, `rachaActual`, `mejorRacha`, `estadoActivo`, `fechaCreacion`); `titulo` de 3–50 chars; `descripcion` ≤ 200 chars; 6 categorías predeterminadas (`Hidratación`, `Ejercicio`, `Alimentación`, `Sueño`, `Bienestar Mental`, `Otro`) o categoría personalizada segura (3–25 chars sin caracteres peligrosos); `diasSemana` lista de 1 a 7 elementos; `horaRecordatorio` `null` o texto ≤ 16 chars; `rachaActual` y `mejorRacha` enteros `>= 0`; `userId` y `fechaCreacion` inmutables al actualizar.
  - **`habit_logs/{logId}` (`isValidLogData`):** lista blanca exacta (`habitId`, `userId`, `fecha` ISO `YYYY-MM-DD`, `completado`, `timestampRegistro`); clave determinística `logId == habitId + '_' + fecha`; al crear exige existencia y propiedad del hábito padre mediante `exists(...)` y `get(...).data.userId == request.auth.uid`; `userId`, `habitId` y `fecha` inmutables al actualizar.
- **Índices compuestos (`RNF-07`):**
  - `habits`: `userId (ASC)` + `estadoActivo (ASC)`
  - `habit_logs`: `userId (ASC)` + `fecha (ASC)`
  - `habit_logs`: `userId (ASC)` + `habitId (ASC)`
- **Despliegue:** `firebase deploy --only firestore`

## 6. Validación Automatizada (54 pruebas en 8 archivos)

Pruebas ejecutables sin conexión a Firebase mediante `flutter test`:

- `test/models_test.dart` (4 pruebas): serialización de `UserModel`, `HabitModel` (5 categorías `RF-04`) y `HabitLogModel` (`timestampRegistro` y legado `fechaRegistro`).
- `test/streak_calculator_test.dart` (6 pruebas): motor de rachas consecutivas (`CA-04`, `HU-14`, `HU-15`, `HU-16`).
- `test/stats_calculator_test.dart` (4 pruebas): adherencia semanal/mensual, días programados e inclusión de hábitos archivados (`HU-18`, `HU-19`, `CA-03`, `CU-04`).
- `test/habit_validation_test.dart` (8 pruebas): invariantes de negocio de hábitos, normalización de nombre, validación/codificación de foto de perfil Base64 y `preset`, y sugerencia inteligente de ícono (`CustomCategoryModel.sugerirIcono` con 84 íconos en 3 páginas 7×4).
- `test/reminder_scheduler_test.dart` (9 pruebas): parseo de horas `12h AM/PM` y `24h`, cálculo de próxima ocurrencia, IDs determinísticos, disparo único por minuto y sincronización desde `HabitProvider`.
- `test/streak_milestone_test.dart` (5 pruebas): detección de hitos (`10`, `100`, `200`, `300`...), paletas progresivas, overlay animado sin ciclos infinitos y sincronización automática de rachas vencidas.
- `test/widget_test.dart` (9 pruebas): renderizado y validaciones de `AuthScreen`, envío con tecla `Enter`, indicador de fortaleza de contraseña, recuperación de contraseña y modal de Términos y Condiciones.
- `test/app_integration_test.dart` (9 pruebas): flujo completo E2E, layout responsivo `360x640 dp` sin overflow (`RNF-04`), perfil interactivo, seguridad/validaciones, rail lateral en escritorio (`1280x800`) con texto `1.4x` en móvil, nuevas funciones (saludo multilingüe, sugerencias rápidas, modo oscuro e idioma), eliminación permanente de hábitos, mapa de consistencia interactivo y modales traducidos, filtro por categoría + restauración de hábitos archivados, y categorías personalizadas (crear con 84 íconos en 3 páginas 7×4 y sugerencia automática inteligente, filtrar, eliminar con doble aviso y paso automático a `'Otro'`).
