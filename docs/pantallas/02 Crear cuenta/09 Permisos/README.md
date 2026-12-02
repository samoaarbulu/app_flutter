# 02.09 Permisos Opcionales & Sugerencias

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `useful_permissions_screen.dart`, `follow_suggestions_screen.dart`
- **APIs (existentes / faltantes):** `PATCH /v1/users/preferences`, `POST /v1/users/me/devices`, `GET /v1/users/suggestions`, `POST /v1/users/:targetUserId/follow`, `POST /v1/users/onboarding/follows`, `GET /v1/users/invite-link`, `POST /v1/users/contacts/match`, `POST /v1/users/invites`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.user_devices`, `auth_core.user_follows`, `auth_core.user_invites`
- **Brecha / Pendiente:** Ninguno en backend.

## Resumen funcional
Activación de permisos de Contactos y Notificaciones Push (guardado de `fcmToken`), sugerencias de usuarios a seguir y match/invitación de contactos.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 21 KB |
| `02.png` | `2026-11-22 19:12` | `2026-12-02` | 27 KB |
