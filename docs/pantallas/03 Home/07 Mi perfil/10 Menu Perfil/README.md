# 03.07.10 Menú de Perfil, Ajustes & Privacidad

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-30 15:50`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `profile/screens/profile_settings_screens.dart`
- **APIs (existentes / faltantes):** `POST /v1/auth/logout`, `PATCH /v1/users/me/password`, `PATCH /v1/users/me/settings`, `GET /v1/users/me/restricted`, `DELETE /v1/users/:targetUserId/block`, `DELETE /v1/users/:targetUserId/mute`, `DELETE /v1/users/me`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.user_blocks`, `auth_core.user_mutes`, `auth_core.sessions`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Menú de configuración: privacidad de perfil, 5 toggles granulares de notificaciones, cuentas bloqueadas/silenciadas, cambio de contraseña, cierre de sesión y borrado de cuenta.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-30 15:50` | `2026-12-02` | 26 KB |
| `02.png` | `2026-11-30 15:50` | `2026-12-02` | 30 KB |
| `03.png` | `2026-11-30 15:50` | `2026-12-02` | 20 KB |
| `04.png` | `2026-11-30 15:50` | `2026-12-02` | 22 KB |
| `05.png` | `2026-11-30 15:50` | `2026-12-02` | 17 KB |
| `06.png` | `2026-11-30 15:50` | `2026-12-02` | 16 KB |
| `07.png` | `2026-11-30 15:50` | `2026-12-02` | 16 KB |
| `08.png` | `2026-11-30 15:50` | `2026-12-02` | 25 KB |
| `09.png` | `2026-11-30 15:50` | `2026-12-02` | 16 KB |
