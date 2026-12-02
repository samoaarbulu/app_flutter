# 03.09 Mis Clubes (Discover, Muro & Miembros)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Mockeado / Pendiente**
- **Archivos Flutter:** `clubs/screens/clubs_tab.dart`
- **APIs (existentes / faltantes):** Faltante: `GET /v1/clubs`, `GET /v1/clubs/:clubId`, `PATCH|DELETE /v1/clubs/:clubId`, `POST /v1/clubs/:clubId/join`, `DELETE /v1/clubs/:clubId/leave`, `GET /v1/clubs/:clubId/members`, `DELETE /v1/clubs/:clubId/members/:userId`, `GET|POST /v1/clubs/:clubId/posts`
- **Tablas BD involucradas:** `community.clubs` (nueva), `community.club_members` (nueva), `community.club_posts` (nueva), `ranking.feed_likes`, `ranking.feed_comments`
- **Brecha / Pendiente:** Módulo `ClubsModule` completo (descubrimiento por GPS/categoría, detalle, membresías, administración de miembros y muro de posts).

## Resumen funcional
Exploración de clubes cercanos (`NearbyClubs`), mis clubes, detalle con muro de publicaciones/reacciones y gestión de miembros.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 29 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 51 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 48 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 48 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 50 KB |
| `06.png` | `2026-11-30 15:50` | `2026-12-02` | 37 KB |
| `07.png` | `2026-11-30 15:50` | `2026-12-02` | 30 KB |
| `08.png` | `2026-11-30 15:50` | `2026-12-02` | 42 KB |
| `09.png` | `2026-11-30 15:50` | `2026-12-02` | 19 KB |
| `10.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `11.png` | `2026-11-30 15:50` | `2026-12-02` | 36 KB |
| `12.png` | `2026-11-30 15:50` | `2026-12-02` | 23 KB |
