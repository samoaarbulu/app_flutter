# 03.07.09 Editar Perfil

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Parcial**
- **Archivos Flutter:** `profile/screens/edit_profile_screen.dart`
- **APIs (existentes / faltantes):** Conectado: `PATCH /v1/users/profile/setup`, `POST /v1/media/presign`. Faltante: persistir `instagramHandle` y `tiktokHandle` en BD
- **Tablas BD involucradas:** `auth_core.users` (agregar `instagram_handle`, `tiktok_handle`)
- **Brecha / Pendiente:** Columnas `instagram_handle` y `tiktok_handle` en `auth_core.users` y exposición en `GET /v1/auth/me` y `PATCH /v1/users/profile/setup`.

## Resumen funcional
Edición de foto, nombre, `@username`, bio, ciudad principal y handles de redes sociales (Instagram / TikTok).

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
