# 01 Login

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `lib/features/auth/screens/auth_landing.dart`, `lib/features/auth/screens/sign_in_screen.dart`
- **APIs (existentes / faltantes):** `POST /v1/auth/login`, `POST /v1/auth/social`, `POST /v1/auth/password/forgot`, `POST /v1/auth/password/reset`
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.user_identities`, `auth_core.sessions`, `auth_core.email_verification_codes`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Acceso para usuarios existentes con correo/contraseña o inicio de sesión social (Google/Apple vía Firebase Auth). Falta conectar el flujo *Forgot password?* con OTP por correo.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 23 KB |
