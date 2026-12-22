# Arquitectura y Documentación del Frontend (Flutter Web / Android) - v1.2.0-sprint3

> **Alineación arquitectónica (`SRS-ADSO-3407799-P23 v1.4`, Sección 3.3.1):**  
> Interfaz multiplataforma (Web y Android) construida en **Flutter (Dart)** con **Material Design 3**, gestión de estado reactiva mediante **Provider**, visualización estadística con **fl_chart**, sistema visual cyber-botánico con soporte de **modo claro / oscuro**, internacionalización en **4 idiomas** (`es`, `en`, `pt`, `fr`) y arquitectura responsiva desde `360x640 dp` hasta pantallas de escritorio (`1280x800+`).

---

## 1. Punto de entrada y ciclo de vida (`lib/main.dart`, `web/index.html`)

### 1.1 Arranque de la aplicación (`lib/main.dart`)

* **Inicialización segura:** `WidgetsFlutterBinding.ensureInitialized()`, captura global de excepciones con `FlutterError.onError` y `PlatformDispatcher.instance.onError`, e inicialización de Firebase mediante `DefaultFirebaseOptions.currentPlatform`.
* **Persistencia offline protegida:** habilita caché local ilimitada en Cloud Firestore (`persistenceEnabled: true`, `CACHE_SIZE_UNLIMITED`) envuelta en `try/catch` para evitar bloqueos en ventanas de incógnito o sesiones multipestaña.
* **Recordatorios:** ejecuta `NotificationService.instance.inicializar()` antes de renderizar la interfaz.
* **`HabitosSaludablesApp`:**
  * Inyecta `MultiProvider` con `AuthProvider`, `HabitProvider` y `SettingsProvider` (aceptando instancias opcionales para pruebas de integración).
  * Configura `MaterialApp` con `locale: Locale(settings.codigoIdioma)`, `supportedLocales` (`es`, `en`, `pt`, `fr`), `localizationsDelegates: GlobalMaterialLocalizations.delegates`, `theme: AppTheme.lightTheme`, `darkTheme: AppTheme.darkTheme` y `themeMode` reactivo.
  * Envuelve toda la jerarquía en `GlobalReminderToastHost` mediante el parámetro `builder`, garantizando notificaciones flotantes unificadas en cualquier pantalla.
* **`_AuthGate`:**
  * Sincroniza la identidad activa con `HabitProvider.vincularUsuario(uid)` en post-frame cuando cambia el usuario.
  * Mientras `!auth.inicializado`, presenta una pantalla de carga con emblema verde neón sobre `OrganicGlowBackground`.
  * Al autenticar, activa `WelcomeGreetingOverlay` saludando al usuario por su primer nombre antes de mostrar `HomeShellScreen`; sin sesión activa, redirige a `AuthScreen`.

### 1.2 Splash inicial y blindaje Web (`web/index.html`)

* **Splash HTML/CSS instantáneo:** capa `#app-splash` (`#03110B` + emblema verde neón y spinner CSS) que se desvanece al dispararse el evento `flutter-first-frame` (con fallback de 12 s).
* **Viewport seguro:** `<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">`.
* **Protección contra traductor automático del navegador:** `<html lang="es" translate="no">`, `<meta name="google" content="notranslate">` y `<body class="notranslate">`, evitando que Chrome sobrescriba los textos gestionados por `AppStrings`.

---

## 2. Catálogo de pantallas (`lib/screens/`)

| Pantalla | Archivo | Ancho máx. | Responsabilidades y funciones clave |
| :--- | :--- | :--- | :--- |
| **`AuthScreen`** | `lib/screens/auth_screen.dart` | `440 dp` | Inicio de sesión y registro en una sola vista con pestañas animadas, indicador de fortaleza de contraseña, modal de **Términos y Condiciones**, envío con tecla **`Enter`** (login, registro y diálogo de recuperación) y correo de recuperación localizado en el idioma activo. |
| **`HomeShellScreen`** | `lib/screens/home_shell_screen.dart` | Fluido (`100%`) | Contenedor principal responsivo: en escritorio (`width >= 1024 dp`) muestra `_GlassSideNavRail` (sincronizado con modo claro/oscuro, animación hover verde neón y botón `+ Nuevo hábito`); en móvil/tablet renderiza barra inferior flotante (se oculta si el teclado está abierto o `height < 480 dp`). Incluye FAB en la pestaña *Inicio* y escucha `HabitProvider.hitosEnVivo` para lanzar `StreakMilestoneOverlay`. |
| **`HomeScreen`** | `lib/screens/home_screen.dart` | `720 dp` (`960 dp` desde `700 dp`) | Saludo contextual, `ProgressSummaryCard`, filtro segmentado `Hoy` / `Todos`, **filtro por categoría** (`Todas` + 5 categorías con ícono, color e iluminación), grilla de **2 columnas** desde `width >= 680 dp`, esqueleto animado `HabitListSkeleton` durante carga y tarjetas `HabitCard` interactivas. |
| **`HabitFormScreen`** | `lib/screens/habit_form_screen.dart` | `640 dp` | Creación, edición y **eliminación permanente** de hábitos: chips de **sugerencias rápidas**, 6 categorías predeterminadas (`RF-04` + **`Otro`**), **categorías personalizadas** (`+ Nueva categoría` con menú de **84 íconos vectoriales en 3 páginas (7×4) con sugerencia automática inteligente** y eliminación con doble aviso que reasigna hábitos a `Otro`), selector de frecuencia semanal iniciando sin días seleccionados con botón toggle **`Todos los días`**, recordatorio diario con selector de hora **`12h AM/PM`** de anillo único y botón **`Probar aviso`**, validaciones en vivo, botón/acción de eliminar en modo edición y `PopScope` ante cambios sin guardar. |
| **`StatsScreen`** | `lib/screens/stats_screen.dart` | `720 dp` (`960 dp` desde `900 dp`) | Alternador de periodo (`7 días` / `30 días`), tarjeta de adherencia global, gráfico `AdherenceBarChart` con `fl_chart`, **mapa de consistencia interactivo** (número de día, letra en vista 7 días, panel de detalle al tocar cada día) y ranking de mejores rachas por hábito. |
| **`ProfileScreen`** | `lib/screens/profile_screen.dart` | `720 dp` (`860 dp` desde `900 dp`) | Tarjeta de usuario y edición de perfil con subida local gratuita de foto (`JPG`/`PNG`/`WEBP` comprimida a Base64 ≤ 50 KB o avatares `preset`), métricas rápidas (activos, mejor racha, estado offline), tarjeta *Apariencia e Idioma* (`Modo oscuro`, selector de 4 idiomas con checkmark contrastado e insignia de estado de permisos de recordatorios), **gestor de hábitos archivados** (restaurar o eliminar), modales informativos (Privacidad, Acerca de, Términos) y cierre de sesión con confirmación. |

---

## 3. Gestión de estado (`lib/providers/`)

| Provider | Archivo | Estado principal | Persistencia / Eventos |
| :--- | :--- | :--- | :--- |
| **`AuthProvider`** | `lib/providers/auth_provider.dart` | `usuario`, `uid`, `inicializado`, `cargando`, `error`, `estaAutenticado` | Escucha `authUidChanges` de Firebase Auth; expone `registrar`, `iniciarSesion`, `recuperarPassword`, `actualizarPerfil`, `sincronizarIdioma` y `cerrarSesion`. |
| **`HabitProvider`** | `lib/providers/habit_provider.dart` | `habitosActivos`, `habitosDeHoy`, `logsHoy`, `soloHoy`, `estadisticas`, `diasEstadisticas`, `todosLosHabitos`, `mejorRachaGlobal` | Suscripción en tiempo real a Firestore (`obtenerHabitosActivos`, `obtenerLogsPorFecha`); optimismo UI en `toggleCheckIn` con reversión ante error; sincronización de recordatorios y rachas vencidas (una vez al día); stream `hitosEnVivo` (`StreakMilestoneEvent`). |
| **`SettingsProvider`** | `lib/providers/settings_provider.dart` | `modoOscuro`, `codigoIdioma`, `textos` (`AppStrings`) | Persistencia local en `SharedPreferences` (`app_modo_oscuro`, `app_codigo_idioma`) y sincronización automática con `<html lang>` mediante `setWebDocumentLang`. |

---

## 4. Sistema de diseño y widgets reutilizables (`lib/theme/`, `lib/widgets/`)

### 4.1 Tokens y temas (`lib/theme/app_theme.dart`)

* **Tipografía base:** `Poppins` con Material Design 3 (`useMaterial3: true`).
* **Identidad neón cyber-botánica:** `fondoObsidiana` (`#03110B`), `superficieGlass` (`#072116`), `neonVerde` (`#00FF87`), `neonLima` (`#39FF14`), `neonMenta` (`#00E676`).
* **Modo claro (`lightTheme`):** superficies luminosas (`#FAF8F4` / blanco puro en tarjetas y panel lateral), acentos `verdeBosque` (`#1B4332`) y `esmeralda` (`#2E7D5B`), hover con brillo neón.
* **Modo oscuro (`darkTheme`):** negro carbón (`#070E0B` / `#0D1712` / `#13221B`) con bordes `bordeOscuroNeon` (`#1F4B36`) y acentos verde neón de alto contraste.
* **Paleta e íconos por categoría (`RF-04` + `Otro` + personalizadas):** `Hidratación` (`#0284C7`), `Ejercicio` (`#EA580C`), `Alimentación` (`#059669`), `Sueño` (`#4F46E5`), `Bienestar Mental` (`#9333EA`), **`Otro`** (`#0D9488` turquesa) y hasta 8 categorías personalizadas con **84 íconos en 3 páginas (7×4) con sugerencia automática inteligente** (`CustomCategoryModel`) y 8 colores automáticos.

### 4.2 Catálogo de componentes (`lib/widgets/`)

| Archivo | Componentes públicos | Propósito |
| :--- | :--- | :--- |
| `lib/widgets/animated_ui.dart` | `OrganicGlowBackground`, `FadeSlideIn`, `HoverGlowCard`, `GlowButtonWrapper`, `HoverPillButton`, `HabitListSkeleton`, `WelcomeGreetingOverlay`, `AppToastEvent`, `GlobalReminderToastHost`, `StreakMilestoneOverlay` | Fondo aurora neón, microinteracciones hover/brillo, skeletons de carga, saludo animado multilingüe, sistema unificado de **tarjetas toast rectangulares neón** en la esquina inferior derecha (verde para éxito/recordatorios, coral para errores, reemplazando `SnackBar`) y overlay celebratorio de hitos de racha (`10`, `100`, `200`, `300`...). |
| `lib/widgets/habit_card.dart` | `HabitCard` | Tarjeta de hábito con estado completado estilizado **sin tachar el título**, insignia de racha con color evolutivo por nivel, recordatorio programado, menú editar/archivar/eliminar y etiquetas `Semantics`. |
| `lib/widgets/progress_summary_card.dart` | `ProgressSummaryCard` | Resumen diario con anillo de progreso circular, contador de hábitos pendientes/completados y mensaje motivacional. |
| `lib/widgets/adherence_bar_chart.dart` | `AdherenceBarChart` | Gráfico de barras responsivo construido con `fl_chart` para adherencia semanal (7 días) y mensual (30 días). |

---

## 5. Internacionalización (`lib/l10n/app_strings.dart`)

* **Idiomas soportados:** Español (`es`), English (`en`), Português (`pt`) y Français (`fr`).
* **Cobertura:** títulos de pantallas, botones, etiquetas de formulario, sugerencias de hábitos, categorías, mensajes motivacionales, diálogos de confirmación, estados de permiso de recordatorios y traducción de errores de autenticación (`traducirErrorAuth`).
* **Sincronización integral:** al cambiar idioma en Perfil, se actualizan simultáneamente la UI, los delegates nativos de Flutter (`GlobalMaterialLocalizations.delegates`), el atributo `<html lang>` (`setWebDocumentLang`) y el idioma de correos de Firebase Auth (`AuthService.configurarIdioma`).

---

## 6. Responsividad, accesibilidad y pruebas de interfaz

### 6.1 Puntos de quiebre verificados

| Breakpoint | Archivo(s) | Comportamiento |
| :--- | :--- | :--- |
| **`360x640 dp`** | Toda la app | Ancho móvil mínimo (`RNF-04`) verificado sin *overflow*, incluso con escala de texto **`1.4x`**. |
| **`< 340 dp`** | `profile_screen.dart` | Ajuste adaptativo de la fila de perfil/acciones ante texto ampliado o contenedores estrechos. |
| **`< 480 dp` (alto)** | `home_shell_screen.dart` | Oculta la barra flotante inferior en modo horizontal compacto para maximizar el área de contenido. |
| **`>= 680 dp`** | `home_screen.dart` | Lista de hábitos cambia de 1 a **2 columnas**. |
| **`>= 900 dp`** | `stats_screen.dart`, `profile_screen.dart` | Contenedor central se amplía (`960 dp` en Estadísticas, `860 dp` en Perfil). |
| **`>= 1024 dp`** | `home_shell_screen.dart` | Reemplaza la barra inferior flotante por `_GlassSideNavRail` lateral con acceso directo `+ Nuevo hábito`. |

### 6.2 Accesibilidad y rendimiento de animaciones

* Etiquetas `Semantics` en controles principales (`HabitCard`, encabezado de Perfil y tarjetas de métricas).
* Todas las animaciones de overlay (`WelcomeGreetingOverlay`, `StreakMilestoneOverlay`) son finitas y se cierran limpiamente sin bucles `repeat()` infinitos, permitiendo compatibilidad total con `pumpAndSettle()` en pruebas.

### 6.3 Pruebas automatizadas que cubren el frontend

* `test/widget_test.dart` (**9 pruebas**): renderizado y validaciones de `AuthScreen`, envío con tecla **`Enter`**, fortaleza de contraseña, diálogo de recuperación y modal de Términos y Condiciones.
* `test/app_integration_test.dart` (**9 pruebas**): flujo E2E completo (Registro → CRUD → Check-in/Racha → Estadísticas `fl_chart` → Archivado → Perfil), layout `360x640 dp` sin overflow (`RNF-04`), perfil interactivo, seguridad/validaciones, escritorio `1280x800` con rail lateral + móvil `1.4x`, nuevas funciones (saludo multilingüe, sugerencias, modo oscuro e idioma), eliminación permanente, mapa de consistencia interactivo, modales traducidos, filtro por categoría, restauración de archivados y categorías personalizadas con paso automático a `Otro`.
* `test/streak_milestone_test.dart` (**5 pruebas**): incluye verificación visual y cierre limpio de `StreakMilestoneOverlay`.
* `test/reminder_scheduler_test.dart` (**9 pruebas**): incluye prueba de widget del host de tarjetas toast de recordatorio.
