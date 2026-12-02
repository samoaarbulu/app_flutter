# 01 Login

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Parcial**
- **Archivos Flutter:** `lib/features/auth/screens/auth_landing.dart`, `lib/features/auth/screens/sign_in_screen.dart`
- **APIs (existentes / faltantes):** Conectado: `POST /v1/auth/login`, `POST /v1/auth/social`. Faltante: `POST /v1/auth/password/forgot`, `POST /v1/auth/password/reset`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.user_identities`, `auth_core.sessions`, `auth_core.email_verification_codes` (`purpose = 'password_reset'`)
- **Brecha / Pendiente:** Endpoints de recuperación de contraseña por OTP (`forgot` / `reset`).

## Resumen funcional
Acceso para usuarios existentes con correo/contraseña o inicio de sesión social (Google/Apple vía Firebase Auth). Falta conectar el flujo *Forgot password?* con OTP por correo.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 23 KB |
