# Aplicación de Hábitos Saludables (Proyecto #23)

Aplicación móvil en **Flutter (Dart)** con gestión de estado mediante **Provider**, gráficos estadísticos con **fl_chart** y respaldo en la nube con **Firebase (Authentication y Cloud Firestore)** para la gestión diaria de hábitos saludables, check-ins con soporte offline y cálculo automático de rachas.

- **Programa / Ficha:** SENA — Tecnólogo en Análisis y Desarrollo de Software (ADSO), Ficha 3407799
- **Autor:** Steveen Pérez Polania
- **Proyecto Firebase:** `habitos-saludables-p23`
- **Aplicación en vivo (Firebase Hosting):** https://habitos-saludables-p23.web.app
- **Metodología:** Scrum simplificado (4 sprints semanales)

## Documentación y artefactos del proyecto

| Sprint | Artefacto | Descripción |
| :--- | :--- | :--- |
| Sprint 1 — Análisis y diseño | [SRS_Habitos_Saludables.docx](docs/SRS_Habitos_Saludables.docx) | SRS v1.4 (ISO/IEC/IEEE 29148): requisitos `RF`/`RNF`, MER, mapeo Firestore, casos de uso, criterios de aceptación, Product Backlog (`HU-01` a `HU-24`) y prototipos UI. |
| Sprint 2 — Backend | [backend_api_contratos.md](docs/backend_api_contratos.md) | Contratos de servicios Firebase (`AuthService`, `HabitService`, `StreakCalculator`, `StatsCalculator`) trazados al SRS v1.4. |
| Sprint 2 — Seguridad | [firestore.rules](firestore.rules) | Reglas de aislamiento por propietario y validación documental (`HU-24`, `RNF-02`). |
| Sprint 2 — Índices | [firestore.indexes.json](firestore.indexes.json) | Índices compuestos de Firestore para `habits` y `habit_logs` (`RNF-07`). |
| Sprint 3 — Frontend | [frontend_arquitectura.md](docs/frontend_arquitectura.md) | Arquitectura Flutter Web/Android: pantallas, `Provider`, sistema de diseño claro/oscuro, widgets neón, i18n (`es`/`en`/`pt`/`fr`), responsividad y pruebas UI. |
| Sprint 4 — Despliegue | [firebase.json](firebase.json) | Configuración de Firebase Hosting (SPA + caché optimizada) publicada en https://habitos-saludables-p23.web.app. |

## Estado de avance por sprints

- **Semana 1 — Análisis y diseño:** ✅ Completo (SRS v1.4, Product Backlog de 24 HU y prototipos UI).
- **Semana 2 — Desarrollo del backend:** ✅ Completo (modelos, `AuthService`, `HabitService`, `StreakCalculator`, `firestore.rules`, `firestore.indexes.json` y contratos API).
- **Semana 3 — Desarrollo del frontend:** ✅ Completo (estética cyber-botánica verde neón, modo claro y modo oscuro sincronizados, internacionalización en 4 idiomas `es`/`en`/`pt`/`fr` con correos Firebase localizados, saludo animado al ingresar, sugerencias rápidas de hábitos, selector de hora 12h AM/PM, subida local gratuita de foto de perfil en Base64, recordatorios diarios programados en Android y Web con insignia de estado y tarjetas neón, hitos de racha estilo TikTok y sincronización automática de rachas vencidas, navegación responsiva con barra lateral en escritorio, filtro por categoría, categoría `Otro` y categorías personalizadas con 84 íconos en 3 páginas (7×4) y sugerencia automática inteligente, restauración de hábitos archivados y 54 pruebas automatizadas).
- **Semana 4 — Pruebas y despliegue:** ✅ Completo (54 pruebas automatizadas, pruebas funcionales y de usabilidad, despliegue en vivo en Firebase Hosting `https://habitos-saludables-p23.web.app`, APK universal Android y documentación/sustentación).

## Comandos útiles

```powershell
# Instalar dependencias
flutter pub get

# Análisis estático de código
flutter analyze

# Ejecutar pruebas unitarias, de widget e integración
flutter test

# Desplegar reglas e índices de Firestore (requiere sesión en Firebase CLI)
firebase deploy --only firestore
```
