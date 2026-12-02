# PocketPantry

**Course:** GIN528 – Mobile Programming  
**Student name:** [Your full name]  
**Student ID:** [Your student ID]

## Personalized rules

| Rule | Calculation from my student ID | Result |
| --- | --- | --- |
| A – Soon threshold | Last digit = 8 | 5 days |
| B – Sort order | Second-to-last digit = 9 (odd) | Name A–Z, ignoring case; same name: earliest expiry first |
| C – Extra field | Sum of digits = 29; 29 = 3 × 9 + 2 | Quantity and unit |

Quantity must be a positive whole number. The available units are `pcs`, `kg` and `L`.

The expiry status is calculated using calendar days between today and the expiry date:

| Days left | Status | Color |
| --- | --- | --- |
| Less than 0 | Expired | Red |
| 0 to 5 inclusive | Soon | Orange |
| More than 5 | OK | Green |

## About the application

PocketPantry is a mobile application that helps users keep track of food at home and reduce food waste by showing which products are approaching their expiry dates.

## Features

- View a sorted pantry list with the number of items, expiry status, remaining days and quantity with unit.
- Add and edit food items using a validated form and a date picker.
- Look up an optional barcode using the Open Food Facts API to automatically fill the product name.
- Display loading feedback and handle product-not-found and request failures.
- View item details and delete items after confirming in a dialog.
- Save and restore pantry items locally using SharedPreferences and JSON.

## Framework and technologies

I chose Flutter and Dart because Flutter allows me to build a mobile application with a single codebase, provides built-in UI widgets, and supports hot reload and automated testing.

- **Flutter / Dart:** application interface and logic.
- **SharedPreferences:** local data persistence.
- **HTTP package:** requests to the Open Food Facts API.
- **flutter_test:** automated tests.

## How to run the application

Prerequisites: Flutter SDK, Android SDK and an Android phone with USB debugging enabled (or an Android emulator).

```bash
git clone https://github.com/ChristBoz/pocket_pantry.git
cd pocket_pantry
flutter pub get
flutter devices
flutter run
```

Select the Android device if prompted. Internet access is required for barcode lookup; the other pantry features use local data.

To build the release APK:

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## How to run the tests

```bash
flutter pub get
flutter analyze
flutter test
```

The automated tests cover expiry boundaries, days text, alphabetical sorting, the expiry tie-breaker, JSON serialization, barcode lookup and widget behavior.

**Final verification:** 16 automated tests passed, Flutter analysis reported no issues, and the release APK was built and launched on a physical Android phone.

## Screenshots

Screenshots captured from the application running on an Android phone.

| Home screen | Add item screen |
| --- | --- |
| <img src="screenshots/home.jpg" alt="Home screen" width="260"> | <img src="screenshots/add.jpg" alt="Add item screen" width="260"> |

| Item details | Delete confirmation |
| --- | --- |
| <img src="screenshots/details.jpg" alt="Item details screen" width="260"> | <img src="screenshots/delete.jpg" alt="Delete confirmation dialog" width="260"> |

## Future improvement

I would add local notifications to remind users when a food item is approaching its expiry date, even when the application is closed.
