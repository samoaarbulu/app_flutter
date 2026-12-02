# 03.07 Mi Perfil & Grafo Social

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Parcial / Mockeado**
- **Archivos Flutter:** `profile/screens/my_profile_tab.dart`, `profile/screens/profile_social_screens.dart`
- **APIs (existentes / faltantes):** Conectado: `GET /v1/auth/me`, `GET /v1/users/me/ranking`. Faltante: `GET /v1/users/:userId`, `GET /v1/users/me/followers`, `GET /v1/users/me/following`, `GET /v1/users/me/activity`, `GET /v1/users/me/monthly-summary`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.user_follows`, `auth_core.user_places`, `ranking.user_visits`
- **Brecha / Pendiente:** Endpoints de perfil público (`:userId` con `tasteMatchPercent`), listas reales de `followers`/`following` y tabs `Activity` / `Monthly summary`.

## Resumen funcional
Perfil propio y de terceros con contadores de seguidores, posición en ranking, sub-tabs de actividad y resumen mensual.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 43 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 30 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 31 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 32 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 26 KB |
| `06.png` | `2026-11-30 15:50` | `2026-12-02` | 21 KB |
| `07.png` | `2026-11-30 15:50` | `2026-12-02` | 28 KB |
| `08.png` | `2026-11-30 15:50` | `2026-12-02` | 26 KB |
