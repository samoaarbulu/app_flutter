# 03.05 Exploración con Mapas (Explore & Search)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Parcial**
- **Archivos Flutter:** `lib/features/explore/screens/explore_tab.dart`, `lib/features/explore/screens/explore_search_and_filters_screens.dart`
- **APIs (existentes / faltantes):** Conectado: `GET /v1/places/nearby`, `GET /v1/places/search`, `GET /v1/places/events/nearby`. Faltante: `GET /v1/places/bbox`, `GET /v1/users/search?q=`, `POST /v1/places`, `POST|DELETE /v1/events/:eventId/register`
- **Tablas BD involucradas:** `geo.places`, `geo.events`, `views.v_place_public_stats` (nueva vista con regla >= 5), `community.event_attendees` (nueva)
- **Brecha / Pendiente:** Búsqueda por `bbox` del mapa, vista de score público `>= 5` rankeadores, buscador de amigos (`/users/search`), alta rápida de lugar (`POST /v1/places`) e inscripción a eventos.

## Resumen funcional
Mapa interactivo con pines de spots, eventos cercanos, filtros por categoría/radio, búsqueda de lugares y pestaña de búsqueda de amigos.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01-a.png` | `2026-11-23 07:35` | `2026-12-02` | 33 KB |
| `01-b.png` | `2026-11-23 07:35` | `2026-12-02` | 33 KB |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 30 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 19 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 32 KB |
| `06.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `07.png` | `2026-11-30 15:50` | `2026-12-02` | 11 KB |
