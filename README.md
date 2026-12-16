# TotalX Flutter Test Case (2026)

Flutter application built for the **TotalX Software** Flutter Test Case.  
It implements mobile OTP login, add user (with image), user search by name/phone, age-category sorting, and a lazy-loaded user list.

---

## Tech Stack & Architecture

- **Framework:** Flutter (Dart 3 / Material 3)
- **State Management:** `flutter_bloc` + `equatable`
- **Architecture:** MVVM + Feature-first BLoC (`core/`, `data/`, `features/`)
- **Networking:** `http` (for MSG91 backend proxy structure)
- **Auth SDK:** `sendotp_sdk` + backend proxy contract (see MSG91 section)
- **Image Picker:** `image_picker`

### Folder Structure

```text
lib/
├── core/
│   └── theme/
│       └── app_theme.dart
├── data/
│   ├── datasources/
│   │   └── user_mock_datasource.dart
│   ├── models/
│   │   └── user.dart
│   └── repositories/
│       ├── auth_repository.dart
│       └── user_repository.dart
├── features/
│   ├── auth/
│   │   ├── bloc/
│   │   │   ├── auth_bloc.dart
│   │   │   ├── auth_event.dart
│   │   │   └── auth_state.dart
│   │   └── presentation/
│   │       └── login_screen.dart
│   └── user/
│       ├── bloc/
│       │   ├── add_user_bloc.dart
│       │   ├── add_user_event.dart
│       │   ├── add_user_state.dart
│       │   ├── user_list_bloc.dart
│       │   ├── user_list_event.dart
│       │   └── user_list_state.dart
│       └── presentation/
│           ├── add_user_screen.dart
│           └── user_list_screen.dart
└── main.dart