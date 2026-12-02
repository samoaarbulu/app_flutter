# 03.09.13 Agregar & Gestionar Eventos de Club

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Mockeado / Pendiente**
- **Archivos Flutter:** `clubs/screens/club_events_screens.dart`
- **APIs (existentes / faltantes):** Faltante: `POST /v1/clubs/:clubId/events`, `GET /v1/events/:eventId`, `PATCH /v1/events/:eventId`, `POST|DELETE /v1/events/:eventId/register`, `GET /v1/events/:eventId/attendees`, `DELETE /v1/events/:eventId/attendees/:userId`
- **Tablas BD involucradas:** `geo.events` (enriquecer con `club_id`, `created_by`, `description`, `duration_label`, `max_capacity`), `community.event_attendees` (nueva)
- **Brecha / Pendiente:** Ampliación de `geo.events`, tabla `community.event_attendees` y endpoints CRUD/inscripción de eventos.

## Resumen funcional
Wizard para publicar eventos de un club, ficha del evento, botón `Register` (desde club o mapa) y control de asistentes por el administrador.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 24 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 23 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 21 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 25 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 29 KB |
