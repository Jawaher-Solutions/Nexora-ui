# Nexora Flutter App - Progress & Context (Claude's Brain)

This file maintains the state of the project so that work can be resumed instantly without rereading all the code.

## 📌 Current Status
- **Target Platform:** iOS + Android (Flutter 3.x)
- **Completed Phases:** Phase 1, Phase 2, Phase 3, Phase 4
- **Next Up:** **Phase 5 (Feed Feature)**

## 🏗 Architecture Decisions
- **Clean Architecture (Feature-First):** `lib/features/<feature_name>/` containing `data/`, `domain/`, and `presentation/`.
- **State Management:** Riverpod 2.x (`AsyncNotifier` for complex state, `Provider` for DI).
- **Navigation:** `go_router` (`^13.x`). `routerProvider` in `core/router/router.dart` handles auth redirection and uses `StatefulShellRoute` for bottom navigation.
- **Network:** `dio` with custom `JwtInterceptor` that automatically refreshes tokens on 401 errors. `ApiClient` handles all endpoints manually (no code gen).
- **Models:** Built using `freezed` and `json_serializable`. Command `flutter pub run build_runner build --delete-conflicting-outputs` is required after model changes.
- **Storage:** `flutter_secure_storage` for tokens & private keys, `hive` for E2EE session keys and caching.

## 🔑 Available Providers (`core/providers/providers.dart`)
When working on new features, inject these instead of creating new instances:
- `secureStorageProvider`: Secure storage wrapper.
- `dioClientProvider`: Dio instance with interceptors.
- `apiClientProvider`: Typed REST API client.
- `e2eeServiceProvider`: Signal Protocol cryptographic operations.
- `authRepositoryProvider`: API calls for authentication.
- `authNotifierProvider`: Manages `User?` state (login, register, logout).
- `currentUserProvider`: Synchronously reads the current `User?`.
- `connectivityProvider` (in `shared/providers/`): Stream of `bool` for internet connection.

## 🛡 Security & E2EE Implementation Status
- E2EE uses `cryptography` package (X25519, AES-GCM).
- **Registration Flow:** Generates Identity Key, Signed Pre-Key, and 10 One-Time Pre-Keys. Public keys are sent to the backend. Private keys never leave the device and are stored in secure storage.
- **Phase 10 Stubs:** `deriveSessionKey`, `encryptMessage`, and `decryptMessage` in `E2eeService` are stubs waiting for Phase 10. Do not implement message encryption logic yet.

## 🎨 Theme & Shared UI
- **Theme:** Configured in `AppTheme`, `AppColors`, and `AppTextStyles` (Inter font). Uses Material 3.
- **Shared Widgets:** `AppButton`, `AppTextField`, `AppAvatar`, `AppErrorWidget`, `AppEmptyState`, `LoadingOverlay`. Use these instead of native Flutter widgets to maintain the design system.
- **Main Shell Screen:** Handles BottomNavigationBar. Tab indexes: 0(Feed), 1(Search), 2(Upload - pushed as a full-screen route), 3(Alerts), 4(Profile).

## 🚀 Next Steps: Phase 5 — Feed Feature
1. **Goal:** Users can scroll through video feeds (Short + Long).
2. Create `VideoModel` (freezed) and `Video` entity in `features/feed/`.
3. Create `FeedRepository` abstract and `FeedRepositoryImpl` (calls `GET /videos/feed`).
4. Create `shortFeedProvider` (paginated `AsyncNotifierProvider`) and `longFeedProvider`.
5. Create UI widgets: `FeedSkeleton`, `VideoCard`.
6. Create `ShortFeedScreen` (`PageView.builder` vertical, infinite scroll).
7. Create `LongFeedScreen` (`ListView`).
8. Update `router.dart` to point `/feed` to `ShortFeedScreen`.
