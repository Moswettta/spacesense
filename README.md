# SpaceSense

SpaceSense is a Flutter app for Android and iOS that checks whether your phone is running low on storage and warns you before it fills up.

## Features
- Shows total, used, and available storage
- Displays a low-storage warning when free space drops below a threshold
- Uses native storage APIs on Android and iOS
- Built as a lightweight MVP for the "phone is about to get full" idea

## Getting started

1. Install Flutter: https://flutter.dev/docs/get-started/install
2. Clone this repo
3. Run:

```bash
flutter pub get
flutter run
```

## Notes
- iOS limits what apps can read from the system, so this version reports available storage and low-warning status while keeping access minimal and safe.
- Android gets better access to filesystem stats than iOS.

## App idea
This MVP is meant to help users avoid sudden low-storage issues by surfacing warnings before the phone becomes unusable.
