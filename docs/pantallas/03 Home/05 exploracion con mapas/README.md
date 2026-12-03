# 03.05 Exploración con Mapas (Explore & Search)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `lib/features/explore/screens/explore_tab.dart`, `lib/features/explore/screens/explore_search_and_filters_screens.dart`
- **APIs (existentes / faltantes):** `GET /v1/places/nearby`, `GET /v1/places/bbox`, `GET /v1/places/search`, `GET /v1/places/events/nearby`, `GET /v1/users/search`, `POST /v1/events/:eventId/register` (+ `MapWidget` de `mapbox_maps_flutter`)
- **Tablas BD involucradas:** `geo.places`, `geo.events`, `views.v_place_public_stats`, `community.event_attendees`
- **Brecha / Pendiente:** Opcional futuro: botón UI para `POST /v1/places` (`createPlace` ya disponible en `CredsApiService`).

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
