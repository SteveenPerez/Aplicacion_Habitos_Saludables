# Aplicación de Hábitos Saludables (Proyecto #23)

Aplicación móvil en **Flutter (Dart)** respaldada por **Firebase (Authentication y Cloud Firestore)** para la gestión diaria de hábitos saludables, check-ins con soporte offline y cálculo automático de rachas.

- **Programa / Ficha:** SENA — Tecnólogo en Análisis y Desarrollo de Software (ADSO), Ficha 3407799
- **Autor:** Steveen Pérez Polania
- **Proyecto Firebase:** `habitos-saludables-p23`
- **Metodología:** Scrum simplificado (4 sprints semanales)

## Documentación y artefactos del proyecto

| Sprint | Artefacto | Descripción |
| :--- | :--- | :--- |
| Sprint 1 — Análisis y diseño | [SRS_Habitos_Saludables.docx](docs/SRS_Habitos_Saludables.docx) | SRS v1.4 (ISO/IEC/IEEE 29148): requisitos `RF`/`RNF`, MER, mapeo Firestore, casos de uso, criterios de aceptación, Product Backlog (`HU-01` a `HU-24`) y prototipos UI. |
| Sprint 2 — Backend | [backend_api_contratos.md](docs/backend_api_contratos.md) | Contratos de servicios Firebase (`AuthService`, `HabitService`, `StreakCalculator`) trazados al SRS v1.4. |
| Sprint 2 — Seguridad | [firestore.rules](firestore.rules) | Reglas de aislamiento por propietario y validación documental (`HU-24`, `RNF-02`). |
| Sprint 2 — Índices | [firestore.indexes.json](firestore.indexes.json) | Índices compuestos de Firestore para `habits` y `habit_logs` (`RNF-07`). |

## Estado de avance por sprints

- **Semana 1 — Análisis y diseño:** ✅ Completo (SRS v1.4, Product Backlog de 24 HU y prototipos UI).
- **Semana 2 — Desarrollo del backend:** ✅ Completo en código, seguridad, pruebas y contratos (modelos, `AuthService`, `HabitService`, `StreakCalculator`, `firestore.rules`, `firestore.indexes.json` y 12 pruebas automatizadas).
- **Semana 3 — Desarrollo del frontend:** ⏳ Pendiente.
- **Semana 4 — Pruebas y despliegue:** ⏳ Pendiente.

## Comandos útiles

```powershell
# Instalar dependencias
flutter pub get

# Análisis estático de código
flutter analyze

# Ejecutar pruebas unitarias y de widget
flutter test

# Desplegar reglas e índices de Firestore (requiere sesión en Firebase CLI)
firebase deploy --only firestore
```
