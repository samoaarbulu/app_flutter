# 02 Crear cuenta (Registro & Perfil Inicial)

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `create_account_screen.dart`, `verify_email_screen.dart`, `add_photo_screen.dart`, `setup_profile_screen.dart`, `location_permission_screen.dart`, `activities_screen.dart`
- **APIs (existentes / faltantes):** `POST /v1/auth/register-start`, `POST /v1/auth/resend-otp`, `POST /v1/auth/verify-otp`, `POST /v1/media/presign`, `GET /v1/users/check-username`, `PATCH /v1/users/profile/setup`, `GET /v1/users/activities/catalog`, `PATCH /v1/users/preferences`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.email_verification_codes`, `auth_core.sessions`, `auth_core.activity_types`, `auth_core.user_activities`
- **Brecha / Pendiente:** Ninguno en backend (solo permiso GPS nativo en `LocationPermissionScreen` si aún no se dispara en móvil).

## Resumen funcional
Flujo secuencial completo de alta (`01.png`–`07.png`): registro con email, verificación OTP, foto de perfil en Cloudflare R2, `@username` único, permiso de ubicación y selección de disciplinas deportivas.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 20 KB |
| `02.png` | `2026-11-22 19:12` | `2026-12-02` | 21 KB |
| `03.png` | `2026-11-22 19:12` | `2026-12-02` | 22 KB |
| `04.png` | `2026-11-22 19:12` | `2026-12-02` | 16 KB |
| `05.png` | `2026-11-22 19:12` | `2026-12-02` | 21 KB |
| `06.png` | `2026-11-22 19:12` | `2026-12-02` | 18 KB |
| `07.png` | `2026-11-22 19:12` | `2026-12-02` | 30 KB |
