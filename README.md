# NutriMind AI 🥗

A Flutter nutrition app with an AI assistant that analyzes meal photos, builds a personal calorie/macro plan, and tracks water, weight, and weekly progress — in English and Arabic (RTL).

Built as my final project for graduating from the ITI (Information Technology Institute) Cross-Platform Mobile App Development using Flutter program.

## Screenshots

| Home | Chat | History | Settings |
|---|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Chat](docs/screenshots/chat.png) | ![History](docs/screenshots/history.png) | ![Settings](docs/screenshots/settings.png) |

## Features

- **AI nutrition chat (Gemini)** — restricted to nutrition, health, and app topics only; off-topic questions are politely refused in the user's language
- **Meal photo analysis** — snap a meal, get calories, protein, carbs, fat, and a health score
- **My Plan** — Mifflin–St Jeor calorie/macro targets from goal, age, height, weight, activity, and pace, with manual override
- **Daily tracking** — calorie ring, macro remaining, water glasses, weight log, 7-day chart
- **Meal history** — per-user saved meals with edit/delete and manual entry
- **Weekly report**, meal reminders (local notifications), units (kg/cm or lb/ft)
- **English + Arabic** with full RTL support
- **Firebase Auth** with per-user local persistence (secure storage keyed by user ID)
- Premium Fresh design: deep green + lime, floating pill navigation, custom logo

## Tech stack

- Flutter / Dart, Material 3
- State management: flutter_bloc (Cubit)
- Firebase: Auth, AI Logic (Gemini `gemini-3.5-flash-lite`), App Check
- easy_localization, flutter_secure_storage, flutter_local_notifications, image_picker

## Quality

- `flutter analyze`: no issues
- 31 unit/widget tests passing
- Release build: R8 minified, arm64 APK ≈ 21 MB

## Getting started

1. Install Flutter (stable) and run `flutter pub get`
2. Create a Firebase project, enable **Authentication (Email/Password)**, **AI Logic (Gemini)**, and **App Check**
3. Register the Android app in Firebase and place `google-services.json` in `android/app/`
4. Run: `flutter run`

> Note: this is my ITI graduation final project, not published on Google Play. Chat history is kept in memory; meals, plan, weight, and water are saved per user on-device.

## Author

**Ahmed Elgohary** — Flutter developer
[GitHub](https://github.com/ahmed-1-elsayed) · [LinkedIn](https://www.linkedin.com/in/elgohary-ahmed)
