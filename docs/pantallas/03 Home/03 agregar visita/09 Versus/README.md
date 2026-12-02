# 03.03.09 Duelo Versus Post-Visita

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `lib/features/home/widgets/add_visit_sheet.dart` (flujo Versus)
- **APIs (existentes / faltantes):** `POST /v1/visits/:visitId/versus`
- **Tablas BD involucradas:** `ranking.user_visits`, `auth_core.user_places`, `auth_core.user_place_duels`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Duelos binarios A/B tras registrar una visita (máx. 4 comparaciones) para recalcular el ranking personal y actualizar `visit_status` a `ranked` con score 0–10.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 28 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 19 KB |
