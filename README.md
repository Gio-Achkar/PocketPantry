# PocketPantry

**Name:** Gio Joseph Al Achkar
**Student ID:** 202400847
**Course:** GIN528 Mobile Programming, Final Exam Part 1 (take-home)

PocketPantry lets you record the food you have at home and shows what expires soon, so you use it in time.

## My three rules

| Rule | How I got it from my ID (202400847) | My rule |
|---|---|---|
| **A. Soon threshold** | The last digit is **7**. In the table, "2 or 7" gives 4 days. | **4 days** |
| **B. Sort order** | The second-to-last digit is **4**, which is even. | **By expiry date**: fewest days left first; items with the same days left in A–Z name order |
| **C. Extra field** | 2+0+2+4+0+0+8+4+7 = **27**, and 27 ÷ 3 = 9 remainder **0**. | **Price**: a number ≥ 0, shown with two decimals and the currency, e.g. `3.50 USD` |

So an item's status is:

- `daysLeft < 0` → **Expired** (red)
- `0 ≤ daysLeft ≤ 4` → **Soon** (amber/orange)
- `daysLeft > 4` → **OK** (green)

where `daysLeft` is the expiry date minus today, counted in calendar days.

## Framework: Flutter

I chose **Flutter** (Dart) because:

- one codebase runs on Android and iOS, and `flutter build apk` builds the Android APK locally;
- the Material 3 widgets (forms with validators, date picker, dialogs, cards) cover every screen of this app
  without extra UI libraries, including light and dark themes;
- `flutter test` runs unit tests on plain Dart code with no device needed, so the status and sort rules are easy to test;
- hot reload makes building the UI fast.

Packages: `shared_preferences` (saving items on the phone), `http` (barcode lookup), `intl` (date formatting).

## How to run the app

Requirements: the Flutter SDK (stable channel, Dart ≥ 3.13) and an Android emulator or phone.

```bash
git clone https://github.com/Gio-Achkar/PocketPantry.git
cd PocketPantry
flutter pub get
flutter run
```

To build the Android APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

## How to run the tests

```bash
flutter test
```
