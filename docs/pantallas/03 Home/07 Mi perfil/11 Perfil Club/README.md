# 03.07.11 Crear Club (Wizard desde Perfil)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Mockeado / Pendiente**
- **Archivos Flutter:** `profile/screens/create_club_wizard_screen.dart`
- **APIs (existentes / faltantes):** Faltante: `POST /v1/clubs`, `POST /v1/media/presign` (avatar club)
- **Tablas BD involucradas:** `community.clubs` (nueva), `community.club_members` (nueva)
- **Brecha / Pendiente:** Esquema `community`, tablas `clubs` + `club_members` y endpoint `POST /v1/clubs`.

## Resumen funcional
Wizard paso a paso para fundar un club (nombre, iniciales, categoría, zona, tags, ubicación geográfica, privacidad y avatar).

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 31 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 21 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 21 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 27 KB |
