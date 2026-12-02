# 02.08 Duelos Iniciales (Onboarding Ranking)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `first_ranking_screen.dart`, `compare_places_screen.dart`, `your_places_screen.dart`
- **APIs (existentes / faltantes):** `GET /v1/places/search`, `POST /v1/users/onboarding/duels/prepare`, `POST /v1/users/onboarding/ranking`, `GET /v1/users/me/ranking`
- **Tablas BD involucradas:** `geo.places`, `auth_core.user_places`, `auth_core.user_place_duels`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Selección de los primeros lugares (`≥ 3`), ejecución de duelos binarios A/B sobre fondo `Ink` (`#111114`) y cálculo de score 0–10 con empate estándar (`1, 1, 3` / `1, 2, 2`).

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 29 KB |
| `02.png` | `2026-11-22 19:12` | `2026-12-02` | 23 KB |
| `03.png` | `2026-11-22 19:12` | `2026-12-02` | 23 KB |
| `04.png` | `2026-11-22 19:12` | `2026-12-02` | 23 KB |
| `05.png` | `2026-11-22 19:12` | `2026-12-02` | 24 KB |
