# 03.06 Detalle del Lugar & Reportes

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Mockeado / Pendiente**
- **Archivos Flutter:** `places/screens/place_detail_screen.dart`, `places/widgets/post_comments_sheet.dart`, `places/widgets/report_place_sheet.dart`
- **APIs (existentes / faltantes):** Faltante: `GET /v1/places/:placeId`, `POST /v1/places/:placeId/report`, `PATCH /v1/visits/:visitId`
- **Tablas BD involucradas:** `geo.places`, `views.v_place_public_stats` (nueva), `geo.place_reports` (nueva), `ranking.user_visits`, `ranking.user_favorites`
- **Brecha / Pendiente:** Endpoint `GET /v1/places/:placeId` (rating global regla >= 5, rating amigos, `% For You`, visitas/fotos, similares), `POST /v1/places/:placeId/report` y tabla `geo.place_reports`.

## Resumen funcional
Ficha completa del spot: horarios, contacto, score público vs. amigos, afinidad `% For You`, amigos que lo guardaron, reseñas y modal para reportar datos erróneos/cierre.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 50 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 56 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 24 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 27 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 20 KB |
