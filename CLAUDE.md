# HostelEase — Claude Project Log

This file records every prompt, architectural decision, and change made to the HostelEase Flutter project.

---

## Project Overview

**App Name:** HostelEase  
**Type:** Hostel Management Application  
**Flutter Version:** Latest stable (3.x)  
**Backend:** Firebase (Auth, Firestore, Storage, Cloud Messaging, Functions)  
**State Management:** Riverpod (flutter_riverpod)  
**Routing:** go_router  
**Architecture:** Clean Architecture (Feature-first folder structure)  
**UI Theme:** Material Design 3, blue/white palette, Poppins font, dark mode support  

---

## User Roles

| Role | Registration | Auth Method |
|------|-------------|-------------|
| Student/Guest | Self-register | Email/Password or Google Sign-In |
| Staff/Warden | Created by Super Admin | Email/Password only |

Role is stored in Firestore `users/{uid}` under `role: "student"` or `role: "warden"`.

---

## Folder Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_constants.dart       # App-wide constants
│   │   ├── app_colors.dart          # Color palette
│   │   └── app_strings.dart         # String constants
│   ├── theme/
│   │   ├── app_theme.dart           # Material Design 3 theme
│   │   └── text_styles.dart         # Typography styles
│   ├── utils/
│   │   ├── validators.dart          # Form validators
│   │   ├── helpers.dart             # Helper utilities
│   │   └── extensions.dart          # Dart extensions
│   ├── error/
│   │   └── app_error.dart           # Error/failure classes
│   └── router/
│       └── app_router.dart          # GoRouter configuration + guards
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── dashboard/
│   ├── rooms/
│   ├── bookings/
│   ├── complaints/
│   ├── fees/
│   ├── notices/
│   ├── leave/
│   ├── mess/
│   └── profile/
├── models/
│   ├── user_model.dart
│   ├── room_model.dart
│   ├── booking_model.dart
│   ├── fee_model.dart
│   ├── complaint_model.dart
│   ├── notice_model.dart
│   ├── leave_request_model.dart
│   └── mess_menu_model.dart
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── storage_service.dart
│   └── notification_service.dart
├── providers/
│   ├── auth_provider.dart
│   ├── user_provider.dart
│   └── theme_provider.dart
├── widgets/
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   ├── shimmer_loading.dart
│   ├── empty_state.dart
│   ├── loading_overlay.dart
│   └── app_snackbar.dart
└── main.dart
```

---

## Firestore Collections

| Collection | Key Fields |
|-----------|-----------|
| `users/{uid}` | name, email, phone, role, profilePicUrl, roomId, registrationStatus, emergencyContact, createdAt |
| `rooms/{roomId}` | roomNumber, floor, type, capacity, currentOccupants[], status, amenities[], pricePerMonth, photos[] |
| `bookings/{bookingId}` | studentId, roomId, checkInDate, checkOutDate, status, createdAt |
| `fees/{feeId}` | studentId, month, year, rentAmount, messAmount, electricityAmount, totalAmount, paidAmount, status, dueDate, paymentHistory[] |
| `complaints/{complaintId}` | studentId, category, description, photoUrl, status, assignedTo, resolutionNote, createdAt, updatedAt |
| `notices/{noticeId}` | title, description, category, imageUrl, postedBy, createdAt, isUrgent |
| `leaveRequests/{leaveId}` | studentId, fromDate, toDate, reason, status, wardenRemarks, createdAt |
| `messMenu/{weekId}` | weekStartDate, menu: { monday: { breakfast, lunch, dinner }, ... } |

---

## Packages Used

```yaml
# Firebase
firebase_core: ^3.8.0
firebase_auth: ^5.3.0
cloud_firestore: ^5.5.0
firebase_storage: ^12.3.0
firebase_messaging: ^15.1.0

# State Management & Routing
flutter_riverpod: ^2.6.1
go_router: ^14.6.2

# UI & UX
fl_chart: ^0.69.0
shimmer: ^3.0.0
lottie: ^3.1.0
google_fonts: ^6.2.0
cached_network_image: ^3.4.1
flutter_svg: ^2.0.10+1

# Utilities
intl: ^0.19.0
uuid: ^4.5.1
connectivity_plus: ^6.1.0
image_picker: ^1.1.2
file_picker: ^8.1.2
pdf: ^3.11.1
printing: ^5.13.1

# Notifications
flutter_local_notifications: ^18.0.1

# Payments
razorpay_flutter: ^1.3.7
```

---

## Push Notification Triggers (FCM)

| Event | Target | Trigger |
|-------|--------|---------|
| Fee due reminder | Student | 3 days before due date (Cloud Function cron) |
| Complaint status changed | Student | When warden updates status |
| New urgent notice | All students | When warden posts urgent notice |
| Leave request approved/rejected | Student | When warden acts on request |

---

## Assets Structure

```
assets/
├── animations/      # Lottie JSON files
│   ├── splash.json
│   ├── empty.json
│   └── loading.json
├── images/          # PNG/JPEG illustrations
│   ├── onboarding_1.png
│   ├── onboarding_2.png
│   └── onboarding_3.png
└── icons/           # SVG icons
    └── app_logo.svg
```

---

## Prompt & Change Log

### Session 1 — 2026-04-06

**Prompt:**  
> Full project scaffold request — Complete HostelEase Flutter + Firebase app with Clean Architecture, Riverpod, GoRouter, Material Design 3.

**Changes Made:**
- Created `CLAUDE.md` (this file)
- Updated `pubspec.yaml` with all production dependencies
- Created `lib/core/constants/app_colors.dart`
- Created `lib/core/constants/app_constants.dart`
- Created `lib/core/constants/app_strings.dart`
- Created `lib/core/theme/app_theme.dart`
- Created `lib/core/theme/text_styles.dart`
- Created `lib/core/utils/validators.dart`
- Created `lib/core/utils/helpers.dart`
- Created `lib/core/utils/extensions.dart`
- Created `lib/core/error/app_error.dart`
- Created `lib/core/router/app_router.dart`
- Created all 8 Firestore data models in `lib/models/`
- Created `lib/services/auth_service.dart`
- Created `lib/services/firestore_service.dart`
- Created `lib/services/storage_service.dart`
- Created `lib/services/notification_service.dart`
- Created Riverpod providers in `lib/providers/`
- Created shared widgets in `lib/widgets/`
- Updated `lib/main.dart`

---

## Firebase Setup Instructions

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add project" → name it `HostelEase`
3. Enable Google Analytics (optional)

### 2. Add Android App
1. Package name: `com.hostelease.app`
2. Download `google-services.json` → place in `android/app/`
3. Update `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```
4. Update `android/build.gradle`:
   ```gradle
   classpath 'com.google.gms:google-services:4.4.0'
   ```

### 3. Add iOS App
1. Bundle ID: `com.hostelease.app`
2. Download `GoogleService-Info.plist` → place in `ios/Runner/`

### 4. Enable Firebase Services
- **Authentication:** Email/Password + Google Sign-In
- **Firestore:** Start in test mode, then apply security rules
- **Storage:** Enable with default rules
- **Cloud Messaging:** Enable FCM

### 5. Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read their own data; wardens can read all
    match /users/{userId} {
      allow read: if request.auth != null && 
        (request.auth.uid == userId || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden');
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Rooms: all authenticated users can read; only wardens can write
    match /rooms/{roomId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Bookings: students own their bookings; wardens can read all
    match /bookings/{bookingId} {
      allow read: if request.auth != null && 
        (resource.data.studentId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden');
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Fees
    match /fees/{feeId} {
      allow read: if request.auth != null && 
        (resource.data.studentId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden');
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Complaints
    match /complaints/{complaintId} {
      allow read: if request.auth != null && 
        (resource.data.studentId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden');
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Notices: all authenticated can read; only wardens can write
    match /notices/{noticeId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Leave requests
    match /leaveRequests/{leaveId} {
      allow read: if request.auth != null && 
        (resource.data.studentId == request.auth.uid || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden');
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
    
    // Mess Menu: all read; only wardens write
    match /messMenu/{weekId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'warden';
    }
  }
}
```

---

## Development Notes

- Always check user role from Firestore before rendering any warden-only screen
- GoRouter uses `redirect` callbacks as route guards
- All Firestore writes go through service classes — never call Firestore directly from UI
- Shimmer loading is the standard loading state for all list/card views
- Poppins is loaded via `google_fonts` package (no local font files needed)

---

# HostelEase Development Log

## Project Setup

* Flutter project initialized
* Clean Architecture with Riverpod + GoRouter
* Firebase integrated (Auth, Firestore)
* Android setup completed (Kotlin DSL, google-services.json, desugaring enabled)

## Firebase Configuration

* Authentication enabled (Email/Password, Google)
* Firestore database created (test mode)
* Storage postponed (not required yet)

## Fixes Applied

* Fixed Dart errors in notification_service.dart (added dart:async, removed invalid code)
* Updated Material 3 theme types (CardTheme → CardThemeData, TabBarTheme → TabBarThemeData)
* Fixed Android desugaring issue for flutter_local_notifications

## Current Phase

* Auth system complete. Next: Student Dashboard + Warden Dashboard.

## Updates Log

### [2026-04-06] Development log & ongoing tracking

* **Feature name:** Root development log (`Claude.md`)
* **What was implemented:** Added structured **HostelEase Development Log** (setup, Firebase, fixes, current phase) and an append-only **Updates Log** for future prompts.
* **Files affected:** Root log file (`Claude.md`; same path as `CLAUDE.md` on case-insensitive filesystems)
* **Decisions:** Only append under **Updates Log** from now on; keep entries short, dated, and chronological; do not remove prior sections.

### [2026-04-06] Splash Screen with role-based routing

* **Feature:** Production-ready Splash Screen with animated logo and role-based navigation.
* **Files created:**
  * `lib/features/auth/presentation/splash_provider.dart` — `FutureProvider<String>` that checks `FirebaseAuth.currentUser`, fetches `users/{uid}` from Firestore, returns destination route string; signs out + redirects to role-select on missing doc or DB error.
  * `lib/features/auth/presentation/splash_screen.dart` — `ConsumerStatefulWidget` with animated logo (scale + fade-in via `AnimationController`), Poppins typography, full-screen blue gradient, `CircularProgressIndicator`; listens to `splashNavigationProvider` and calls `context.go()` once.
* **Files modified:**
  * `lib/core/router/app_router.dart` — Wired `SplashScreen` to the `/` route (removed `_SplashPlaceholder`); fixed redirect bug where `user == null` on splash stayed forever — now always redirects unauthenticated users to `/role-select` (except onboarding/auth screens).
* **Architecture decisions:**
  * Splash screen owns its own navigation (imperative `context.go`) via `splashNavigationProvider`; router redirect acts as a secondary guard for subsequent auth changes.
  * `_hasNavigated` flag prevents double-navigation if both the splash provider and router redirect resolve simultaneously.
  * `FutureProvider.autoDispose` used so the auth check reruns if the screen is re-entered.

### [2026-04-06] Splash Screen + Role-Based Routing

* **Feature Overview:** Implemented a production-ready splash screen with Firebase authentication check and role-based navigation using Riverpod and GoRouter.

* **Implementation Details:**
  * Created `splash_provider.dart` using `FutureProvider.autoDispose<String>`
  * Handles authentication state and Firestore user role fetching
  * Navigation logic:
    * If user is null → redirect to `/role-select`
    * If role is `"student"` → `/student/dashboard`
    * If role is `"warden"` → `/warden/dashboard`
    * On Firestore error or missing user → sign out and redirect to `/role-select`

* **UI Implementation:**
  * Created `splash_screen.dart` (`ConsumerStatefulWidget`)
  * Features:
    * Full-screen gradient background (`AppColors.primaryGradient`)
    * Animated logo using `AnimationController` (scale + opacity)
    * App name and tagline using Poppins font
    * `CircularProgressIndicator` for loading state
  * Uses `ref.listen` for navigation trigger
  * Prevents duplicate navigation using `_hasNavigated` guard and `addPostFrameCallback`

* **Routing Changes:**
  * Updated `app_router.dart`:
    * Replaced splash placeholder with `SplashScreen()`
    * Fixed redirect issue where unauthenticated users were stuck on splash
    * Now correctly redirects unauthenticated users to `/role-select`

* **Navigation Flow:**
  * App launch → `SplashScreen` (`/`)
  * If not logged in → `/role-select`
  * If student → `/student/dashboard`
  * If warden → `/warden/dashboard`
  * If Firestore fails → sign out → `/role-select`

### [2026-04-06] Complete Authentication System

* **Feature:** Production-ready auth system — role selection, student login (email + Google), and student registration with full validation.

* **Files created:**
  * `lib/widgets/app_snackbar.dart` — Static snackbar helper (`showError`, `showSuccess`, `showInfo`); used by all auth screens for consistent error display.
  * `lib/features/auth/presentation/providers/auth_provider.dart` — Feature-level barrel that re-exports `authNotifierProvider`, `AuthNotifier`, `authStateProvider`, `currentUserProvider`, `currentUserRoleProvider`, `authServiceProvider` from the global providers file. Auth screens import from here to keep feature imports self-contained.
  * `lib/features/auth/presentation/role_select_screen.dart` — Landing screen for unauthenticated users. Shows two tappable cards: Student → `/student/login`, Staff/Warden → `/warden/login`. Replaces `_RoleSelectPlaceholder`.
  * `lib/features/auth/presentation/login_screen.dart` — Student login with email/password and Google Sign-In. Uses `AppTextField` (show/hide built-in), `AppButton` (loading spinner), `_GoogleSignInButton`. Error handling via `ref.listen` + `AppSnackbar`. On success, navigates to `/` (splash) so role-check re-runs and routes to correct dashboard.
  * `lib/features/auth/presentation/register_screen.dart` — Student self-registration. Collects name, email, phone, password, confirm password. `Validators.confirmPassword` evaluated at validation time (not build time) via inline closure. Pending-approval info banner shown. On success, navigates to `/` (splash).

* **Files modified:**
  * `lib/core/router/app_router.dart` — Added imports for `LoginScreen`, `RegisterScreen`, `RoleSelectScreen`; wired these to `/student/login`, `/student/register`, `/role-select` routes; removed `_RoleSelectPlaceholder` class.

* **Architecture decisions:**
  * Post-auth navigation goes to `AppRoutes.splash` (`/`), not directly to a dashboard. The `splashNavigationProvider` re-fetches the Firestore role and routes correctly. This avoids a race condition where `currentUserRoleProvider` is null immediately after registration (new doc not yet in the Firestore stream cache).
  * `ref.read(authNotifierProvider.notifier).reset()` called in both `initState` (via `addPostFrameCallback`) and `dispose` to ensure stale error states never bleed between screens.
  * `ref.listen` only surfaces snackbar errors when `previous?.isLoading == true`, preventing false triggers on initial build.
  * Confirm-password validator closure is an inline lambda (not `Validators.confirmPassword(controller.text)`) so it captures the live controller text at validation time, not at build time.
  * `AppTextField.obscureText: true` already handles the show/hide toggle internally — no extra state needed in the screen.

* **Navigation flow:**
  * `/` (Splash) → role-check → unauthenticated → `/role-select`
  * `/role-select` → Student → `/student/login`
  * `/role-select` → Warden → `/warden/login`
  * `/student/login` → success → `/` → role-check → `/student/dashboard`
  * `/student/register` → success → `/` → role-check → `/student/dashboard`
  * Any auth screen → error → snackbar shown, stays on current screen

* **Files affected:**
  * `lib/features/auth/presentation/splash_provider.dart` (new)
  * `lib/features/auth/presentation/splash_screen.dart` (new)
  * `lib/core/router/app_router.dart` (modified)

---

## Project Status Audit — [2026-04-08]

Full codebase scan performed. Summary of what is built vs. what remains.

### ✅ Built & Complete

| Layer | Files |
|---|---|
| `core/constants/` | `app_colors.dart`, `app_constants.dart`, `app_strings.dart` |
| `core/theme/` | `app_theme.dart`, `text_styles.dart` |
| `core/utils/` | `validators.dart`, `helpers.dart`, `extensions.dart` |
| `core/error/` | `app_error.dart` |
| `core/router/` | `app_router.dart` (all routes defined; auth routes wired to real screens) |
| `models/` | All 8 models: `user_model`, `room_model`, `booking_model`, `fee_model`, `complaint_model`, `notice_model`, `leave_request_model`, `mess_menu_model` |
| `services/` | `auth_service`, `firestore_service`, `storage_service`, `notification_service` |
| `providers/` | `auth_provider`, `theme_provider` |
| `widgets/` | `custom_button`, `custom_text_field`, `app_snackbar`, `empty_state`, `shimmer_loading` |
| `features/auth/presentation/` | `splash_screen`, `splash_provider`, `role_select_screen`, `login_screen`, `register_screen`, `providers/auth_provider` |
| `main.dart` | Complete |

### ❌ Missing Files (planned but never created)

* `lib/providers/user_provider.dart` — not created
* `lib/widgets/loading_overlay.dart` — not created
* `assets/animations/splash.json`, `empty.json`, `loading.json` — Lottie files absent
* `assets/images/onboarding_1.png`, `onboarding_2.png`, `onboarding_3.png` — absent
* `assets/icons/app_logo.svg` — absent
* All `lib/features/auth/data/` and `lib/features/auth/domain/` files — folders empty
* All feature presentation layers below are completely empty (0 files)

### 🔲 Screens Still Placeholder (`_PlaceholderScreen` in router)

**Auth**
* `/warden/login` — Warden Login screen
* `/forgot-password` — Forgot Password screen
* `/onboarding` — Onboarding 3-slide flow

**Student Screens**
* `/student/dashboard` — Student Dashboard (stats, quick actions, notices, fee status)
* `/student/rooms` — Room listing with filters
* `/student/rooms/:roomId` — Room detail
* `/student/rooms/:roomId/book` — Book room
* `/student/my-room` — Current room + roommates
* `/student/fees` — Fee list
* `/student/fees/:feeId` — Fee detail + Razorpay payment
* `/student/complaints` — Complaint list
* `/student/complaints/new` — Raise complaint (with photo upload)
* `/student/complaints/:complaintId` — Complaint detail
* `/student/notices` — Notice board
* `/student/notices/:noticeId` — Notice detail
* `/student/leave` — Leave request list
* `/student/leave/new` — Apply for leave
* `/student/mess` — Weekly mess menu
* `/student/profile` — Profile view
* `/student/profile/edit` — Edit profile (with photo upload)

**Warden Screens**
* `/warden/dashboard` — Warden Dashboard (fl_chart stats)
* `/warden/students` — Student management list
* `/warden/students/:studentId` — Student detail + approve/reject
* `/warden/rooms` — Room management list
* `/warden/rooms/add` — Add room
* `/warden/rooms/:roomId` — Room detail (warden view)
* `/warden/fees` — Fee management list
* `/warden/fees/:feeId` — Fee detail (create / mark paid)
* `/warden/complaints` — All complaints list
* `/warden/complaints/:complaintId` — Complaint detail + status update
* `/warden/notices` — Notice management list
* `/warden/notices/new` — Post notice
* `/warden/leave` — Leave approval queue
* `/warden/mess` — Edit weekly mess menu
* `/warden/reports` — Reports & analytics (fl_chart)
* `/warden/profile` — Warden profile

### 🔲 Integrations Not Started

* **Razorpay** — fee payment flow in student fees screen
* **Firebase Storage** — photo uploads for complaints and profile pictures
* **PDF generation** — fee receipt download (`pdf` + `printing` packages)
* **FCM Cloud Functions** — fee due reminders (cron), complaint/leave/notice push triggers

### [2026-04-08] Student Dashboard

* **Feature:** Production-ready Student Dashboard with real-time Firestore data, shimmer loading, pull-to-refresh, and role-based quick actions.

* **Files created:**
  * `lib/features/dashboard/domain/dashboard_data.dart` — Immutable `DashboardData` model aggregating `UserModel?`, `FeeModel?` (latest fee), `pendingComplaintsCount`, `latestNotices` (max 3), `totalNoticesCount`.
  * `lib/features/dashboard/presentation/providers/dashboard_provider.dart` — Three private `StreamProvider.autoDispose.family` providers (`studentFeesStreamProvider`, `studentComplaintsStreamProvider`, `noticesStreamProvider`) combined into a single `Provider<AsyncValue<DashboardData>>` (`dashboardProvider`). All `ref.watch` calls are unconditional. Empty-string UID sentinel used for unauthenticated state.
  * `lib/features/dashboard/presentation/student_dashboard_screen.dart` — `ConsumerWidget` with `_DashboardAppBar` (floating SliverAppBar + avatar), `_WelcomeCard` (gradient card), `_StatsGrid` (2×2 — fee status, pending complaints, notices count, room status), `_QuickActionsSection` (2×2 — Pay Fee, Raise Issue, Notices, Request Leave), `_NoticesPreview` (latest 3 notices + See All), `_DashboardShimmer` (skeleton), `_NoticeCard` (urgent badge, category chip, date).

* **Files modified:**
  * `lib/core/router/app_router.dart` — Replaced `_PlaceholderScreen` for `/student/dashboard` with `StudentDashboardScreen()`.

* **Architecture decisions:**
  * `dashboardProvider` is `Provider<AsyncValue<DashboardData>>` (not `StreamProvider`) — all four async sources composed synchronously via `ref.watch`, avoids rxdart, keeps real-time updates via underlying `StreamProvider`s.
  * Pull-to-refresh calls `ref.invalidate` on the three stream sub-providers.
  * Room status on dashboard derived from `user.roomId` (no extra Firestore read needed).
  * Shimmer skeletons mirror exact layout for zero layout shift.

---

### Recommended Build Order

```
Phase 1 — Complete Auth
  Warden login → Forgot password → Onboarding

Phase 2 — Student Features
  ✅ Dashboard → Fees → Complaints → Notices → Leave → Mess → Profile → Rooms

Phase 3 — Warden Features
  Dashboard → Student mgmt → Complaints → Notices → Leave → Rooms → Fees → Mess → Reports

Phase 4 — Integrations
  Razorpay → Firebase Storage (photos) → PDF receipts → FCM Cloud Functions
```

---

### [2026-04-08] Dashboard Refactor

* **Goal:** Fix architectural issues in the Student Dashboard — incorrect `Provider` usage, unsafe UID fallback, multiple stream listeners, and UI-level data aggregation.

* **Files modified:**
  * `lib/services/firestore_service.dart` — Added `getDashboardData(String uid)` method. Combines `watchUser`, `watchFeesForStudent`, `watchComplaintsForStudent`, and `watchNotices` into a single `Stream<DashboardData>` using a `StreamController` + 4 `.listen` subscriptions. Waits for all four sources to emit before first push (no partial data). Each stream's `onError` falls back to empty/null defaults — UI never crashes on a partial Firestore failure. Cancelled cleanly via `controller.onCancel`.
  * `lib/features/dashboard/presentation/providers/dashboard_provider.dart` — Replaced the old `Provider<AsyncValue<DashboardData>>` (wrapping 3 separate `StreamProvider.family` providers + 1 `StreamProvider`) with a single `StreamProvider.autoDispose<DashboardData>`. Reads `FirebaseAuth.instance.currentUser` directly; throws `Exception('User not authenticated')` if null (router guard handles redirect before screen is shown). Removed `studentFeesStreamProvider`, `studentComplaintsStreamProvider`, and `noticesStreamProvider` entirely.
  * `lib/features/dashboard/presentation/student_dashboard_screen.dart` — Removed `authStateProvider` import (no longer needed). Replaced error-retry and pull-to-refresh callbacks from three separate `ref.invalidate(provider(uid))` calls to a single `ref.invalidate(dashboardProvider)`.

* **Architecture decisions:**
  * Data aggregation moved to the service layer (`FirestoreService`) — UI → Provider → Service → Firestore is now a clean, unidirectional chain.
  * Single `StreamProvider` replaces the old `Provider<AsyncValue<...>>` anti-pattern; `.when(data/loading/error)` still works identically in the UI.
  * Unsafe `uid ?? ''` sentinel removed — auth failure is an exceptional state, not a normal flow.
  * Reduced open Firestore listeners from 4 (separate) to 1 coordinated `StreamController` managing 4 sub-subscriptions internally.

---

### [2026-04-08] Student Fees Feature

* **Feature:** Production-ready Student Fees listing and detail screens with atomic Firestore payment recording and Razorpay test-mode integration.

* **Files created:**
  * `lib/features/fees/presentation/providers/fees_provider.dart` — `feesStreamProvider` (`StreamProvider.autoDispose<List<FeeModel>>`) streams the current student's fee history from Firestore. `FeesNotifier` (`StateNotifier<AsyncValue<void>>`) handles the payment action and exposes `payFee()` returning a `bool` success indicator. `feesNotifierProvider` scoped `autoDispose` so state clears on screen exit.
  * `lib/features/fees/presentation/fees_screen.dart` — `ConsumerWidget` with `CustomScrollView` + `SliverAppBar` (gradient). Shows a `_FeeCard` per record: month/year title, status badge (Paid/Partial/Unpaid), overdue indicator, and three amount chips (Total / Paid / Due). Shimmer skeleton mirrors exact card layout. `EmptyStateWidget` when no fees. Pull-to-refresh via `ref.invalidate(feesStreamProvider)`. Tap navigates to `FeeDetailScreen` passing `FeeModel` via GoRouter `extra`.
  * `lib/features/fees/presentation/fee_detail_screen.dart` — `ConsumerStatefulWidget`. Owns Razorpay lifecycle (`initState` → `.on()` registrations; `dispose` → `.clear()`). Gradient `SliverAppBar` shows month/year. Three cards: `_SummaryCard` (gradient, total/paid/due/due-date), `_BreakdownCard` (rent, mess, electricity, maintenance with icons), `_PaymentHistoryCard` (reversed history list with transaction IDs). `AppButton` "Pay Now" shows due amount, disabled while processing. `_PaidBanner` shown instead of button when fully paid. Live Firestore updates reflected via `feesStreamProvider` watch — UI stays fresh post-payment without navigation.

* **Files modified:**
  * `lib/services/firestore_service.dart` — Added `payFee({feeId, amount, transactionId})` method. Uses `_db.runTransaction` for atomicity. Reads current `paidAmount` and `totalAmount` inside the transaction; clamps `effectiveAmount` to prevent overpayment (`remaining = totalAmount − currentPaid`; throws `ValidationFailure` if already fully paid). Calculates `newPaidAmount`, derives `status` ('paid'/'partial'/'unpaid'), and appends payment entry to `paymentHistory` via `FieldValue.arrayUnion`. Re-throws `AppFailure` subtypes directly so callers get typed errors.
  * `lib/core/router/app_router.dart` — Replaced `_PlaceholderScreen` for `/student/fees` with `FeesScreen()`. Replaced placeholder for `/student/fees/:feeId` with `FeeDetailScreen(fee: state.extra as FeeModel)`. Added imports for `FeesScreen`, `FeeDetailScreen`, `FeeModel`.

* **Architecture decisions:**
  * Razorpay checkout is opened only on `_openRazorpay()` — Firestore is never touched before `EVENT_PAYMENT_SUCCESS`. Payment ID (`response.paymentId`) is used as the `transactionId` stored in Firestore.
  * `FeeDetailScreen` reads the live fee from `feesStreamProvider` at payment time (via `_liveFee` getter), not from the constructor argument, so it always pays the current `dueAmount` even if it changed while the screen was open.
  * Overpayment is blocked at the service layer (transaction), not just the UI — both defences are active.
  * `feesNotifierProvider` is `autoDispose` to avoid stale `AsyncValue.error` state bleeding into subsequent payment attempts.
  * GoRouter `extra` used to pass `FeeModel` from list → detail to avoid a redundant Firestore read on navigation.

* **Razorpay test key:** Placeholder `rzp_test_XXXXXXXXXXXXXXXX` in `fee_detail_screen.dart:35`. Replace with the actual test key from the Razorpay Dashboard before running.

---

### [2026-04-09] Fees Payment Safety Refactor

* **Goal:** Harden the fees payment flow — no UI trust, idempotency, key security, and reliable loading state management. No UI or schema changes.

* **Files modified:**

  * `lib/services/firestore_service.dart`
    * Added `import 'dart:math' show min;`.
    * **Idempotency:** inside `runTransaction`, reads the current `paymentHistory` array from the document snapshot and checks if any entry's `transactionId` matches the incoming one. If a match is found, the transaction returns early without any write — safe to retry after a network hiccup or double Razorpay callback.
    * **Safe amount:** renamed `effectiveAmount` → `safeAmount`; computed as `min(amount, remainingDue)` using `dart:math`. The `amount` passed from the UI is treated as an upper-bound suggestion, not a trusted value. The authoritative remaining balance is always re-read from Firestore inside the transaction.
    * Both guards coexist: idempotency check runs first, then the overpayment clamp, so every code path is protected.

  * `lib/features/fees/presentation/providers/fees_provider.dart`
    * Added `bool _isProcessing` instance flag to `FeesNotifier`. A second `payFee()` call while one is already in-flight returns `false` immediately, preventing concurrent Firestore transactions from the same session.
    * Wrapped the service call in `try/catch/finally`. The `finally` block always clears `_isProcessing = false` — loading state can never get stuck, even if an unexpected exception escapes the service layer.
    * `catch (e, st)` sets `AsyncValue.error(e, st)` for any unclassified exception, so the UI always gets feedback rather than silently hanging.
    * `state = const AsyncValue.loading()` at the start of each call clears any previous error state, so the user can retry after a failure without calling `reset()` manually.

  * `lib/features/fees/presentation/fee_detail_screen.dart`
    * **Removed** hardcoded `static const String _razorpayTestKey = 'rzp_test_XXXXXXXXXXXXXXXX'`.
    * **Added** `static const String _razorpayKey = String.fromEnvironment('RAZORPAY_KEY', defaultValue: '')`. Key is now injected at build time via `--dart-define=RAZORPAY_KEY=rzp_test_...` and never stored in source.
    * `_openRazorpay()` checks `_razorpayKey.isEmpty` before opening the checkout — shows a user-facing error snackbar if the key was not provided, rather than crashing or silently submitting with an invalid key.
    * Added `if (_isProcessing) return;` re-entry guard at the top of `_openRazorpay()`. The button is already disabled via `isLoading` in `build()`, but this is a hard backstop for the edge case where Razorpay fires a callback before the next frame renders.

* **Architecture decisions:**
  * All four safety fixes are independent layers — any one layer catching an issue is sufficient; multiple layers catching the same event (e.g. both UI guard and provider guard) is safe and intentional.
  * The Firestore transaction is the only place where amounts are computed authoritatively — UI amounts are treated as hints only.
  * `String.fromEnvironment` with `defaultValue: ''` ensures the app compiles and runs without the define; the empty-key check at runtime provides a clear developer/ops signal rather than an opaque Razorpay SDK crash.

---

### [2026-05-02] Complete App Build — All Screens Implemented

* **Feature:** Full implementation of all remaining 27+ placeholder screens across Auth, Student, and Warden flows.

* **Phase 1 — Auth Completion:**
  * `lib/features/auth/presentation/warden_login_screen.dart` — Email/password only login for wardens with info banner about admin-created accounts.
  * `lib/features/auth/presentation/forgot_password_screen.dart` — Password reset via Firebase with success state UI showing email confirmation.

* **Phase 2 — Student Features (11 screens):**
  * **Complaints:** `complaints_screen.dart` (list with category icons, status badges), `new_complaint_screen.dart` (form with image picker + Firebase Storage upload), `complaint_detail_screen.dart` (status card, timeline, resolution note display).
  * **Notices:** `notices_screen.dart` (list with category filter chips, urgent badges), `notice_detail_screen.dart` (gradient header, full content display).
  * **Leave:** `leave_screen.dart` (list with duration display, warden remarks), `new_leave_screen.dart` (date pickers with duration calculator).
  * **Mess Menu:** `mess_menu_screen.dart` (weekly menu with day cards, TODAY highlight, meal icons).
  * **Profile:** `profile_screen.dart` (gradient header with avatar, personal info, emergency contact, logout), `edit_profile_screen.dart` (form with name, phone, emergency contact editing).
  * **Rooms:** `rooms_screen.dart` (grid layout with status filters, price display), `room_detail_screen.dart` (amenities, booking CTA), `book_room_screen.dart` (date selection, booking confirmation), `my_room_screen.dart` (assigned room details with occupancy info).

* **Phase 3 — Warden Features (13 screens):**
  * **Dashboard:** `warden_dashboard_screen.dart` (stats grid, 8 quick action buttons, logout).
  * **Student Management:** `warden_students_screen.dart` (list with status filters), `warden_student_detail_screen.dart` (profile view with approve/reject actions for pending students).
  * **Complaints:** `warden_complaints_screen.dart` (all complaints with status filters), `warden_complaint_detail_screen.dart` (update status to In Progress/Resolved with resolution notes).
  * **Notices:** `warden_notices_screen.dart` (management list), `new_notice_screen.dart` (post notice with category, urgent toggle).
  * **Leave:** `warden_leave_screen.dart` (approval queue with inline approve/reject + remarks per card).
  * **Rooms:** `warden_rooms_screen.dart` (management list), `add_room_screen.dart` (form with amenity chips), `warden_room_detail_screen.dart` (status change buttons).
  * **Fees:** `warden_fees_screen.dart` (all fees with status filter), `warden_fee_detail_screen.dart` (breakdown + payment history with PaymentRecord typed access).
  * **Mess:** `warden_mess_screen.dart` (editable weekly menu with 7×3 text fields, save to Firestore).
  * **Reports:** `warden_reports_screen.dart` (fl_chart pie chart for room occupancy, stats overview with occupancy rate).
  * **Profile:** `warden_profile_screen.dart` (gradient header, contact info, logout).

* **Providers created:**
  * `complaints_provider.dart` — `studentComplaintsProvider`, `CreateComplaintNotifier`
  * `notices_provider.dart` — `noticesStreamProvider`
  * `leave_provider.dart` — `studentLeaveProvider`, `CreateLeaveNotifier`
  * `mess_provider.dart` — `messMenuProvider`
  * `profile_provider.dart` — `ProfileNotifier`
  * `rooms_provider.dart` — `roomsStreamProvider`, `filteredRoomsProvider`, `BookRoomNotifier`
  * `warden_dashboard_provider.dart` — `wardenStatsProvider`

* **Bug Fixes:**
  * Fixed `splash_provider.dart` — missing `app_error.dart` import for `ResultX` extension (`isSuccess`, `data` getters).
  * Fixed `fees_provider.dart` — missing `app_error.dart` import for `fold` method.
  * Fixed all new provider/screen files to include `app_error.dart` import where `Result.fold()` is used.
  * Fixed `warden_fee_detail_screen.dart` — `PaymentRecord` is a typed class, not a `Map`; changed `p['amount']` to `p.amount`, etc.
  * Fixed `warden_dashboard_provider.dart` — removed unnecessary type casts on `Future.wait` results.

* **Router Update:**
  * `app_router.dart` — Replaced all 27 `_PlaceholderScreen` instances with real screen widgets. All routes now pass model objects via GoRouter `extra`. Removed `_PlaceholderScreen` class entirely; only `_OnboardingPlaceholder` remains.

* **Build Status:** `flutter analyze` reports **0 errors** in app code (only pre-existing `test/widget_test.dart` references non-existent `MyApp`). Warnings are limited to unused imports and `withOpacity` deprecation notices from pre-existing code.
