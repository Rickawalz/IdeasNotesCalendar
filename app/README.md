# Ideas Notes Calendar (Flutter)

This repo contains a Flutter app under `app/`.

## Prereqs

- Flutter SDK installed locally

## Bootstrap platform files

This coding environment doesn't include Flutter/Dart tooling, so platform folders (Android/iOS/etc) aren't generated here.

On your machine:

1. `cd app`
2. Create a new Flutter app in a *separate* folder, then copy in this repo's `lib/` and merge `pubspec.yaml` dependencies.

Example:

```bash
mkdir -p /tmp/ideas_notes_calendar
cd /tmp/ideas_notes_calendar
flutter create --org com.rickawalz ideas_notes_calendar
cp -R /path/to/this/repo/app/lib /tmp/ideas_notes_calendar/ideas_notes_calendar/
```

Then update `/tmp/ideas_notes_calendar/ideas_notes_calendar/pubspec.yaml` to include the dependencies listed in this repo's `app/pubspec.yaml`, run `flutter pub get`, and launch with `flutter run`.

