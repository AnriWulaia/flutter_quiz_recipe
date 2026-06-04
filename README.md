# Recipes

A production-ready Flutter recipe application built with Clean Architecture, Riverpod, Dio, Lottie, and Material 3.

## What It Includes

- Recipes list screen with animated cards, pull to refresh, and error/loading states
- Recipe details screen with hero transitions, responsive layout, and animated content
- Clean Architecture split into core, data, domain, and presentation layers
- Dio-based networking with explicit app-level exception handling
- Light and dark Material 3 themes with Google Fonts

## Folder Structure

```text
lib/
├── core/
│   ├── constants/
│   ├── network/
│   ├── theme/
│   └── utils/
├── features/
│   └── recipes/
│       ├── data/
│       │   ├── datasources/
│       │   ├── models/
│       │   └── repositories/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       └── presentation/
│           ├── providers/
│           ├── screens/
│           ├── state/
│           └── widgets/
└── main.dart
```

## Run It

```bash
flutter pub get
flutter run
```
# flutter_quiz_recipe
