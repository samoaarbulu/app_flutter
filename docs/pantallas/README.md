# Índice Maestro de Pantallas & Brecha Técnica (`docs/pantallas`)

- **Fecha de auditoría:** `2026-12-02`
- **Total de carpetas documentadas:** `20`
- **Total de pantallas (`.png`) inventariadas:** `98`

> **Cómo usar este índice:** Cuando se reemplace o agregue un `.png` desde Figma, compara la columna **Última modif. PNG** contra **Última revisión**. Si la imagen es más reciente que la revisión, solo hace falta re-analizar esa carpeta.

## Mapa General de Flujos

| Carpeta / Flujo | PNGs | Última modif. PNG | Última revisión | Estado | Qué falta en Backend / App |
| :--- | ---: | :--- | :--- | :--- | :--- |
| [00 Presentación & Splash](./00%20Presentacion/README.md) | 1 | `2026-11-22 19:12` | `2026-12-02` | **Conectado** | Ninguno. |
| [01 Login](./01%20Login/README.md) | 1 | `2026-11-22 19:12` | `2026-12-02` | **Parcial** | Endpoints de recuperación de contraseña por OTP (`forgot` / `reset`). |
| [02 Crear cuenta (Registro & Perfil Inicial)](./02%20Crear%20cuenta/README.md) | 7 | `2026-11-22 19:12` | `2026-12-02` | **Conectado** | Ninguno en backend (solo permiso GPS nativo en `LocationPermissionScreen` si aún no se dispara en móvil). |
| [02.08 Duelos Iniciales (Onboarding Ranking)](./02%20Crear%20cuenta/08%20duelos/README.md) | 5 | `2026-11-22 19:12` | `2026-12-02` | **Conectado** | Ninguno. |
| [02.09 Permisos Opcionales & Sugerencias](./02%20Crear%20cuenta/09%20Permisos/README.md) | 2 | `2026-11-22 19:12` | `2026-12-02` | **Conectado** | Ninguno en backend. |
| [03 Home (Feed Principal)](./03%20Home/README.md) | 1 | `2026-11-30 15:50` | `2026-12-02` | **Parcial** | Tabla `auth_core.notifications` y endpoints del centro de notificaciones para la campana superior. |
| [03.02 Solicitar Recomendación](./03%20Home/02%20Recomendacion/README.md) | 3 | `2026-11-30 15:50` | `2026-12-02` | **Conectado** | Ninguno. |
| [03.03 Agregar Visita (Log & Share)](./03%20Home/03%20agregar%20visita/README.md) | 8 | `2026-11-30 15:50` | `2026-12-02` | **Parcial** | Endpoints `GET /v1/visits/me` y `PATCH /v1/visits/:visitId` para historial y edición posterior de visitas. |
| [03.03.09 Duelo Versus Post-Visita](./03%20Home/03%20agregar%20visita/09%20Versus/README.md) | 2 | `2026-11-30 15:50` | `2026-12-02` | **Conectado** | Ninguno. |
| [03.04 Agregar Favoritos (Bucket / Want to try)](./03%20Home/04%20agregar%20favoritos/README.md) | 1 | `2026-11-30 15:50` | `2026-12-02` | **Conectado** | Ninguno. |
| [03.05 Exploración con Mapas (Explore & Search)](./03%20Home/05%20exploracion%20con%20mapas/README.md) | 9 | `2026-11-30 15:50` | `2026-12-02` | **Parcial** | Búsqueda por `bbox` del mapa, vista de score público `>= 5` rankeadores, buscador de amigos (`/users/search`), alta rápida de lugar (`POST /v1/places`) e inscripción a eventos. |
| [03.06 Detalle del Lugar & Reportes](./03%20Home/06%20Detalle%20del%20lugar/README.md) | 5 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Endpoint `GET /v1/places/:placeId` (rating global regla >= 5, rating amigos, `% For You`, visitas/fotos, similares), `POST /v1/places/:placeId/report` y tabla `geo.place_reports`. |
| [03.07 Mi Perfil & Grafo Social](./03%20Home/07%20Mi%20perfil/README.md) | 8 | `2026-11-30 15:50` | `2026-12-02` | **Parcial / Mockeado** | Endpoints de perfil público (`:userId` con `tasteMatchPercent`), listas reales de `followers`/`following` y tabs `Activity` / `Monthly summary`. |
| [03.07.09 Editar Perfil](./03%20Home/07%20Mi%20perfil/09%20Editar%20Perfil/README.md) | 2 | `2026-11-30 15:50` | `2026-12-02` | **Parcial** | Columnas `instagram_handle` y `tiktok_handle` en `auth_core.users` y exposición en `GET /v1/auth/me` y `PATCH /v1/users/profile/setup`. |
| [03.07.10 Menú de Perfil, Ajustes & Privacidad](./03%20Home/07%20Mi%20perfil/10%20Menu%20Perfil/README.md) | 9 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Todas las APIs de ajustes/privacidad, bloqueos (requisito App Store), silenciados, cambio de contraseña, logout en servidor y eliminación de cuenta. |
| [03.07.11 Crear Club (Wizard desde Perfil)](./03%20Home/07%20Mi%20perfil/11%20Perfil%20Club/README.md) | 4 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Esquema `community`, tablas `clubs` + `club_members` y endpoint `POST /v1/clubs`. |
| [03.08 Mi Lista (Been, Want to Try, Recs)](./03%20Home/08%20Mi%20lista/README.md) | 5 | `2026-11-30 15:50` | `2026-12-02` | **Parcial** | Endpoint `GET /v1/visits/me` para unificar lugares rankeados y visitas sin duelos junto a favoritos. |
| [03.08.06 Guías Curadas (Guides & Top 10s)](./03%20Home/08%20Mi%20lista/06%20Guias/README.md) | 8 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Módulo `GuidesModule` completo y tablas `ranking.guides` + `ranking.guide_places`. |
| [03.09 Mis Clubes (Discover, Muro & Miembros)](./03%20Home/09%20Mis%20clubes/README.md) | 12 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Módulo `ClubsModule` completo (descubrimiento por GPS/categoría, detalle, membresías, administración de miembros y muro de posts). |
| [03.09.13 Agregar & Gestionar Eventos de Club](./03%20Home/09%20Mis%20clubes/13%20Agregar%20Evento/README.md) | 5 | `2026-11-30 15:50` | `2026-12-02` | **Mockeado / Pendiente** | Ampliación de `geo.events`, tabla `community.event_attendees` y endpoints CRUD/inscripción de eventos. |

## Verificación de Brecha Global (Tablas y APIs Faltantes)

Tras cruzar las 20 carpetas anteriores con `D:\proyectos\creds\backend` (19 tablas actuales en `geo`, `auth_core`, `ranking` y 42 endpoints), **se confirma que el análisis previo cubre todos los flujos salvo 2 ajustes menores convenientes para no dejar huecos**:

1. **En `auth_core.user_places` / `ranking.user_visits` (`GET /v1/visits/me`):** ya está contemplado en Paso 2 para unificar en `Mi Lista` las visitas sin duelo (`visit_status = 'visited'`) junto a los rankings.
2. **En `03 Home/05 exploracion con mapas` (`NearbyEvents`) y `03 Home/09 Mis clubes/13 Agregar Evento`:** en `community.event_attendees` conviene incluir `registered_at` e índice por `(user_id, event_id)` para devolver `isRegisteredByMe` tanto en `GET /v1/places/events/nearby` como en `GET /v1/events/:eventId`.
3. **En `03 Home/07 Mi perfil/10 Menu Perfil` (`Blocked` / `Muted`):** aplicar el filtro de `user_blocks` (bidireccional) y `user_mutes` (unidireccional en feed) dentro de `FeedService`, `UsersService` (`/search`, `/:userId`, `/suggestions`) y `PlaceDetail` (reseñas de visitas).
