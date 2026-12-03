# 🔌 06. Integración con Backend CREDS Core API — Hito 1 (Auth & Onboarding)

Este documento explica cómo quedó integrada la aplicación Flutter (`app_flutter`) con el backend oficial **CREDS Core API (NestJS + PostgreSQL `auth_core`)**, respetando al 100% el Design System y las pantallas aprobadas de Figma.

---

## 🎯 Principio de Diseño e Integración

* **Cero cambios visuales:** Ningún color (`AppColors`), tipografía (`AppTypography`), tamaño en `.rem`, borde ni animación fue modificado en las pantallas originales. Únicamente se conectó la capa `<script>` / lógica y navegación hacia la API.
* **Resiliencia Offline y en Widget Tests:** `CredsApiService` detecta cuando no hay servidor backend activo o cuando corre dentro de `flutter test` (`CredsApiException.isNetworkOrOfflineError == true`). En ese caso permite continuar la navegación visual sin bloquear las pruebas ni la revisión de UI, mientras que ante errores reales del servidor (`400`, `401`, `409`) muestra el mensaje exacto mediante `AppFeedback.showError(...)`.

---

## 🏗️ Archivos Principales Agregados / Conectados

| Archivo | Propósito |
| :--- | :--- |
| `lib/core/config/app_config.dart` | Expone `AppConfig.apiBaseUrl`: por defecto apunta a `https://api-dev.getcreds.co/v1` en `dev` (`https://api.getcreds.co/v1` en `prod`) y permite sobreescribir con `--dart-define=API_BASE_URL=...`. |
| `lib/core/services/creds_api_service.dart` | Cliente HTTP singleton (`CredsApiService.instance`), modelos DTO (`CredsUserProfile`, `CredsAuthResponse`, `CredsRegisterStartResponse`, `CredsActivityCatalogItem`, `CredsCheckUsernameResponse`) y manejo de tokens en memoria (`accessToken`, `refreshToken`). |
| `lib/features/auth/services/auth_service.dart` | Tras `signInWithGoogle()` o al restaurar sesión guardada de Firebase desde `PreloadingScreen` (`waitForRestoredUser()`), canjea el `idToken` contra `POST /v1/auth/social` vía `syncFirebaseUserWithBackend()` y limpia todo en `signOut()`. |
| `lib/features/onboarding/navigation/onboarding_navigator.dart` | Mapea `onboardingStep` del backend hacia la pantalla exacta de Flutter (`verify_email`, `add_photo`, `setup_profile`, `location_permission`, `activities`, `completed`). |
| `lib/features/auth/screens/sign_in_screen.dart` | Pantalla nueva **01B Sign in** conectada a `POST /v1/auth/login` y Google OAuth usando los componentes del Design System. |
| `lib/features/home/screens/home_screen.dart` | Pantalla destino al finalizar onboarding (`onboardingStep == 'completed'`), mostrando resumen del perfil y botón `Sign out`. |

---

## 📡 Endpoints Conectados (`/v1`)

Swagger interactivo del servidor DEV: https://api-dev.getcreds.co/docs (cabecera Bearer configurada como `access-token`).

| Método | Ruta Backend | Método en `CredsApiService` | Pantalla(s) conectada(s) |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/auth/me` | `getMe()` (con auto-refresh en 401) | `PreloadingScreen` (validación de sesión activa al arrancar) |
| `POST` | `/v1/auth/refresh` | `refreshTokens()` | Renovación silenciosa automática |
| `POST` | `/v1/auth/register/start` | `registerStart(...)` | `CreateAccountScreen` (`Send code`) |
| `POST` | `/v1/auth/resend-otp` | `resendOtp(...)` | `VerifyEmailScreen` (`Resend code`) |
| `POST` | `/v1/auth/verify-otp` | `verifyOtp(...)` | `VerifyEmailScreen` (`Verify email`) |
| `POST` | `/v1/auth/login` | `login(...)` | `SignInScreen` (`Sign in`) |
| `POST` | `/v1/auth/social` | `socialAuth(...)` | `AuthService.signInWithGoogle()` (`AuthLandingScreen` / `SignInScreen`) |
| `GET` | `/v1/users/check-username` | `checkUsernameAvailability(...)` | Disponible para verificación anticipada de `@username` |
| `GET` | `/v1/users/activities/catalog` | `getActivitiesCatalog()` | `ActivitiesScreen` (`initState`) |
| `PATCH` | `/v1/users/profile/setup` | `setupProfile(...)` | `SetupProfileScreen` y `EditProfileScreen` (`07 Mi perfil`) |
| `PATCH` | `/v1/users/preferences` | `updatePreferences(...)` | `LocationPermissionScreen`, `ActivitiesScreen` y `UsefulPermissionsScreen` |
| `POST` | `/v1/users/me/devices` | `registerDeviceToken(...)` | `PushNotificationService` (registro FCM) |
| `DELETE` | `/v1/users/me/devices` | `unregisterDeviceToken(...)` | `PushNotificationService` (logout / baja FCM) |
| `GET` | `/v1/places/search` | `searchPlaces(...)` | `YourPlacesScreen` (buscador unificado) |
| `POST` | `/v1/users/onboarding/duels/prepare` | `prepareOnboardingDuels(...)` | `YourPlacesScreen` |
| `POST` | `/v1/users/onboarding/ranking` | `submitOnboardingRanking(...)` / `skipOnboardingRanking()` | `ComparePlacesScreen` / `YourPlacesScreen` |
| `GET` | `/v1/users/me/ranking` | `getUserRanking()` | `MyProfileTab` y `ProfilePlacesScreen` (*Visited places*) |
| `GET` | `/v1/users/suggestions` | `getSuggestions()` | `FollowSuggestionsScreen` y `FollowersFollowingScreen` |
| `POST` | `/v1/users/onboarding/follows` | `completeOnboardingFollows(...)` | `FollowSuggestionsScreen` |
| `POST` | `/v1/users/{targetUserId}/follow` | `followUser(...)` | `FollowersFollowingScreen` (`07 Mi perfil`) |
| `DELETE` | `/v1/users/{targetUserId}/follow` | `unfollowUser(...)` | `FollowersFollowingScreen` (`07 Mi perfil`) |
| `GET` | `/v1/users/invite-link` | `getInviteLink()` | `FollowSuggestionsScreen` e `InviteFriendsScreen` |
| `POST` | `/v1/users/contacts/match` | `matchContacts(...)` | `FollowSuggestionsScreen` e `InviteFriendsScreen` |
| `POST` | `/v1/users/invites` | `createUserInvite(...)` | `FollowSuggestionsScreen` e `InviteFriendsScreen` |
| `POST` | `/v1/media/presign` | `presignMediaUpload(...)` / `uploadAvatarImage(...)` / `uploadVisitImage(...)` | `AddPhotoScreen`, `EditProfileScreen` y `AddVisitSheet` |
| `DELETE` | `/v1/media` | `deleteMedia(...)` | Disponible para limpieza en Cloudflare R2 |
| `GET` | `/v1/feed` | `getFeed(...)` | `HomeScreen` |
| `POST` | `/v1/feed/{targetType}/{targetId}/like` | `likeFeedItem(...)` | `HomeScreen`, `PlaceDetailScreen` y `PostCommentsSheet` |
| `DELETE` | `/v1/feed/{targetType}/{targetId}/like` | `unlikeFeedItem(...)` | `HomeScreen`, `PlaceDetailScreen` y `PostCommentsSheet` |
| `GET` | `/v1/feed/{targetType}/{targetId}/comments` | `getFeedComments(...)` | `PostCommentsSheet` (`06/05.png`) |
| `POST` | `/v1/feed/{targetType}/{targetId}/comments` | `addFeedComment(...)` | `PostCommentsSheet` (`06/05.png`) |
| `POST` | `/v1/recommendations` | `createRecommendation(...)` | `NewRecommendationScreen` (*Ask your people*) |
| `GET` | `/v1/visits/tags` | `getVisitTags(...)` | `AddVisitSheet` y `AddFavoriteSheet` |
| `GET` | `/v1/visits/lists/catalog` | `getVisitListsCatalog()` | `AddVisitSheet` y `AddFavoriteSheet` |
| `POST` | `/v1/visits` | `createVisit(...)` | `AddVisitSheet` |
| `POST` | `/v1/visits/{visitId}/versus` | `submitVisitVersus(...)` | `AddVisitSheet` (paso *Versus*) |
| `GET` | `/v1/favorites` | `getFavorites()` | `MyProfileTab` y `ProfilePlacesScreen` (*Favorites*) |
| `POST` | `/v1/favorites` | `upsertFavorite(...)` | `AddFavoriteSheet` |
| `DELETE` | `/v1/favorites/{placeId}` | `removeFavorite(...)` | `AddFavoriteSheet` (*Remove from favorites*) |

---

## 🏋️ Catálogo Oficial de 22 Actividades (`activity_types`)

`ActivitiesScreen` incluye como respaldo offline exactamente los mismos 22 códigos oficiales sincronizados desde PostgreSQL (`auth_core.activity_types`) y los actualiza en caliente al consultar `GET /v1/users/activities/catalog`:

| # | `code` | `label` | `iconKey` |
| :---: | :--- | :--- | :--- |
| 1 | `strength_training` | Strength training | `dumbbell` |
| 2 | `hiit` | HIIT | `flame` |
| 3 | `pilates` | Pilates | `reformer` |
| 4 | `yoga` | Yoga | `lotus` |
| 5 | `running` | Running | `runner` |
| 6 | `walking` | Walking | `footprints` |
| 7 | `dance` | Dance | `music_note` |
| 8 | `padel` | Padel | `padel_racquet` |
| 9 | `tennis` | Tennis | `tennis_ball` |
| 10 | `boxing` | Boxing | `boxing_glove` |
| 11 | `meditation` | Meditation | `sparkles` |
| 12 | `breathwork` | Breathwork | `wind` |
| 13 | `soundbath` | Soundbath | `sound_wave` |
| 14 | `ice_plunge` | Ice plunge | `snowflake` |
| 15 | `sauna` | Sauna | `thermometer_hot` |
| 16 | `golf` | Golf | `golf_flag` |
| 17 | `barre` | Barre | `ballet` |
| 18 | `cycling` | Cycling | `bike` |
| 19 | `bootcamp` | Bootcamp | `whistle` |
| 20 | `cross_fit` | CrossFit | `kettlebell` |
| 21 | `martial_arts` | Martial arts | `martial_arts` |
| 22 | `recovery` | Recovery | `heart_pulse` |

---

## 🚀 Cómo Ejecutar y Probar App Flutter + Backend DEV

```powershell
# 1. Por defecto apunta directamente al servidor remoto DEV (https://api-dev.getcreds.co/v1)
flutter run

# 2. (Opcional) Si en algún momento corres backend local en Chrome / iOS / Windows
flutter run --dart-define=API_BASE_URL=http://localhost:3000/v1

# 3. (Opcional) Backend local desde Emulador Android
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1

# 4. Compilar apuntando a Producción (https://api.getcreds.co/v1)
flutter run --dart-define=ENV=prod
```

> **Tip QA en Desarrollo:** Cuando el backend corre fuera de producción (`NODE_ENV !== 'production'`), `POST /v1/auth/register/start` y `POST /v1/auth/resend-otp` incluyen el campo opcional `devOtpCode`. `CreateAccountScreen` lo imprime en consola (`debugPrint`) y lo pre-carga automáticamente en `VerifyEmailScreen` para agilizar pruebas manuales sin esperar SMTP.

---

## 🗺️ Endpoints M2 Conectados (Feed, Visitas, Favoritos, Perfil y Mapa)

| Módulo | Endpoint Backend (`/v1`) | Método en `CredsApiService` | Pantalla / Widget |
| :--- | :--- | :--- | :--- |
| **Feed** | `GET /v1/feed`, `POST/DELETE /v1/feed/{type}/{id}/like`, `GET/POST /v1/feed/{type}/{id}/comments` | `getFeed`, `likeFeedItem`, `unlikeFeedItem`, `getFeedComments`, `addFeedComment` | `HomeScreen`, `PostCommentsSheet` |
| **Recomendaciones** | `POST /v1/recommendations` | `createRecommendation` | `NewRecommendationScreen` |
| **Visitas & Versus** | `GET /v1/visits/tags`, `GET /v1/visits/lists/catalog`, `POST /v1/visits`, `POST /v1/visits/{id}/versus` | `getVisitTags`, `getVisitListsCatalog`, `createVisit`, `submitVisitVersus` | `AddVisitSheet` |
| **Favoritos** | `GET /v1/favorites`, `POST /v1/favorites`, `DELETE /v1/favorites/{placeId}` | `getFavorites`, `upsertFavorite`, `removeFavorite` | `AddFavoriteSheet`, `MyListsTab` |
| **Social & Perfil** | `POST/DELETE /v1/users/{id}/follow`, `GET /v1/users/me/ranking`, `POST /v1/users/invites`, `GET /v1/users/check-username`, `POST /v1/media/presign`, `DELETE /v1/media` | `followUser`, `unfollowUser`, `getUserRanking`, `createUserInvite`, `checkUsernameAvailability`, `uploadAvatarImage`, `uploadVisitImage`, `deleteMedia` | `MyProfileTab`, `EditProfileScreen`, `InviteFriendsScreen`, `ExploreSearchScreen` |
| **Exploración (Mapa)** | `GET /v1/places/nearby`, `GET /v1/places/events/nearby`, `GET /v1/places/search` | `getNearbyPlaces`, `getNearbyEvents`, `searchPlaces` | `ExploreTab`, `ExploreSearchScreen` |

---

## 🧩 Endpoints M3 Conectados (Ajustes, Notificaciones, Detalle, Guías y Clubes)

*Última verificación en código (`dart analyze lib/` = 0 errores): `2026-12-02`.*

| Módulo | Endpoint Backend (`/v1`) | Método en `CredsApiService` | Pantalla / Widget conectada |
| :--- | :--- | :--- | :--- |
| **Auth Recuperación & Logout** | `POST /v1/auth/password/forgot`, `POST /v1/auth/password/reset`, `POST /v1/auth/logout` | `forgotPassword`, `resetPassword`, `logout` | `SignInScreen` (*Forgot your password?*), `LogOutScreen` |
| **Notificaciones In-App** | `GET /v1/notifications`, `PATCH /v1/notifications/{id}/read`, `POST /v1/notifications/read-all` | `getNotifications`, `markNotificationRead`, `markAllNotificationsRead` | `HomeScreen` (campana superior) |
| **Perfil, Social & Resumen** | `PATCH /v1/users/profile/setup` (IG/TikTok), `GET /v1/users/me/followers`, `GET /v1/users/me/following`, `GET /v1/users/me/activity`, `GET /v1/users/me/monthly-summary`, `GET /v1/users/search` | `setupProfile`, `getMyFollowers`, `getMyFollowing`, `getMyActivity`, `getMonthlySummary`, `searchUsers` | `EditProfileScreen`, `FollowersFollowingScreen`, `MyProfileTab`, `ExploreSearchScreen` (*Friends*) |
| **Ajustes, Privacidad & Cuenta** | `PATCH /v1/users/me/settings`, `PATCH /v1/users/me/password`, `GET /v1/users/me/restricted`, `DELETE /v1/users/{id}/block`, `DELETE /v1/users/{id}/mute`, `DELETE /v1/users/me` | `updateUserSettings`, `changePassword`, `getRestrictedAccounts`, `unblockUser`, `unmuteUser`, `deleteMyAccount` | `NotificationsSettingsScreen`, `PrivacySettingsScreen`, `RestrictedAccountsScreen`, `SettingsScreen`, `DeleteAccountScreen` |
| **Detalle de Lugar & Reportes** | `GET /v1/places/{placeId}`, `POST /v1/places/{placeId}/report`, `GET /v1/places/bbox`, `PATCH /v1/visits/{visitId}` | `getPlaceDetail`, `reportPlace`, `getPlacesBbox`, `updateVisit` | `PlaceDetailScreen`, `ReportPlaceSheet`, `ExploreTab` |
| **Visitas & Guías** | `GET /v1/visits/me`, `GET /v1/guides`, `GET /v1/guides/{id}`, `POST /v1/guides`, `PATCH /v1/guides/{id}`, `DELETE /v1/guides/{id}`, `PUT /v1/guides/{id}/places` | `getMyVisits`, `getGuides`, `getGuideDetail`, `createGuide`, `updateGuide`, `deleteGuide`, `setGuidePlaces` | `MyListsTab`, `CreateGuideWizardScreen`, `GuideDetailScreen` |
| **Perfil Público, Bloqueos** | `GET /v1/users/{userId}`, `POST /v1/users/{id}/block`, `POST /v1/users/{id}/mute` | `getPublicUserProfile`, `blockUser`, `muteUser` | `FollowersFollowingScreen` (sheet de perfil público) |
| **Clubes & Eventos** | `GET /v1/clubs`, `GET /v1/clubs/{id}`, `POST /v1/clubs`, `POST /v1/clubs/{id}/join`, `DELETE /v1/clubs/{id}/leave`, `GET/POST /v1/clubs/{id}/posts`, `POST /v1/clubs/{id}/events`, `GET /v1/events/{id}/attendees`, `POST/DELETE /v1/events/{id}/register` | `getClubs`, `getClubDetail`, `createClub`, `joinClub`, `leaveClub`, `getClubPosts`, `createClubPost`, `createClubEvent`, `getEventAttendees`, `registerToEvent`, `unregisterFromEvent` | `CreateClubWizardScreen`, `ClubsTab` (`ClubDetailScreen`), `ExploreTab`, `AddEventWizardScreen`, `EventDetailScreen` |

---

## 🔜 Pendientes de Infraestructura Móvil (Opcional)

1. **Persistencia local de tokens entre reinicios:** Almacenar `accessToken` y `refreshToken` con `flutter_secure_storage` y cargarlos en `CredsApiService.instance.setSession(...)` al iniciar la app.
2. **Alta de spot nuevo (`POST /v1/places`):** Método `createPlace(...)` ya disponible en `CredsApiService` para cuando se habilite el botón *"Add missing spot"* en el buscador.
