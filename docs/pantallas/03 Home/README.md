# 03 Home (Feed Principal)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `lib/features/home/screens/home_screen.dart`, `lib/features/home/models/home_feed_item.dart`
- **APIs (existentes / faltantes):** `GET /v1/feed`, `POST|DELETE /v1/feed/like`, `GET|POST /v1/feed/comments`, `GET /v1/notifications`, `PATCH /v1/notifications/:id/read`, `POST /v1/notifications/read-all`
- **Tablas BD involucradas:** `ranking.user_visits`, `ranking.recommendation_requests`, `ranking.feed_likes`, `ranking.feed_comments`, `auth_core.notifications`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Feed social de actividad de amigos (visitas, rankings, recomendaciones) con likes y comentarios, más acceso rápido a crear visita/recomendación y centro de notificaciones.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 35 KB |
