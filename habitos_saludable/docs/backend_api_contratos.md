# Contratos de Servicios Backend (BaaS Firebase) - v0.3.0-sprint2

## 1. AuthService (`lib/services/auth_service.dart`)
| Metodo / Getter | Parametros | Retorno | Coleccion / Servicio | Trazabilidad |
| :--- | :--- | :--- | :--- | :--- |
| `authStateChanges` | Ninguno | `Stream<User?>` | Firebase Auth | `RF-02`, `HU-02` |
| `currentUser` | Ninguno | `User?` | Firebase Auth | `RF-02`, `HU-02` |
| `registrarUsuario` | `nombre`, `email`, `password` | `Future<UserModel>` | Auth + `users/{uid}` | `RF-01`, `HU-01` |
| `iniciarSesion` | `email`, `password` | `Future<UserModel?>` | Auth + `users/{uid}` | `RF-02`, `HU-02` |
| `enviarRecuperacionPassword` | `email` | `Future<void>` | Firebase Auth | `RF-03`, `HU-03` |
| `cerrarSesion` | Ninguno | `Future<void>` | Firebase Auth | `RF-02`, `HU-04` |

## 2. HabitService (`lib/services/habit_service.dart`)
| Metodo | Parametros | Retorno | Coleccion Firestore | Trazabilidad |
| :--- | :--- | :--- | :--- | :--- |
| `formatearFecha` | `DateTime fecha` | `String` (`yyyy-MM-dd`) | N/A (Utilidad) | `RF-07`, `HU-12` |
| `crearHabito` | `HabitModel habito` | `Future<String>` (`habitId`) | `habits` (create) | `RF-04`, `HU-07` |
| `obtenerHabitosActivos` | `String userId` | `Stream<List<HabitModel>>` | `habits` (read stream) | `RF-05`, `HU-08` |
| `obtenerHabitosDeHoy` | `String userId` | `Stream<List<HabitModel>>` | `habits` (filtro `weekday`) | `RF-07`, `HU-11` |
| `actualizarHabito` | `HabitModel habito` | `Future<void>` | `habits/{id}` (update) | `RF-06`, `HU-09` |
| `archivarHabito` | `String habitId` | `Future<void>` | `habits/{id}` (`estadoActivo: false`) | `RF-06`, `HU-10` |
| `obtenerLogsPorFecha` | `String userId`, `DateTime fecha` | `Stream>` | `habit_logs` (read stream) | `RF-07`, `HU-12` |
| `registrarCheckIn` | `habito`, `fecha`, `completado` | `Future<void>` | `habit_logs/{habitId}_{fecha}` + `habits/{id}` | `RF-07`, `RF-08`, `HU-12`..`HU-16` |

## 3. Reglas de Seguridad (`firestore.rules`)
- **Aislamiento de propietario (`RNF-02`):** Lectura/escritura restringida a `request.auth != null && request.auth.uid == userId`.
- **Integridad de documentos:** Bloqueo de creacion/edicion si `userId` o `habitId` no coinciden con el propietario autenticado.
