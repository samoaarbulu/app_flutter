# 00 Presentación & Splash

- **Última revisión (código / análisis):** `2026-12-02`
- **Última modificación de imagen en carpeta:** `2026-11-22 19:12`
- **Estado de integración:** **Conectado**
- **Archivos Flutter:** `lib/features/splash/screens/preloading_screen.dart`, `lib/features/splash/screens/presentacion.dart`
- **APIs (existentes / faltantes):** `GET /v1/auth/me` (validación de sesión y ruteo automático según `onboardingStep`)
- **Tablas BD involucradas:** `auth_core.users`, `auth_core.sessions`
- **Brecha / Pendiente:** Ninguno.

## Resumen funcional
Pantalla de carga inicial (`PreloadingScreen`) que verifica si existe JWT válido y redirige a `HomeScreen` o al paso pendiente del onboarding; y pantalla de bienvenida (`Presentacion`) con el copy oficial *"Where your people go"* y acceso a registro o login.

## Inventario de pantallas (`.png`)

| Imagen | Última modif. archivo | Última revisión | Tamaño |
| :--- | :--- | :--- | ---: |
| `01.png` | `2026-11-22 19:12` | `2026-12-02` | 14 KB |
