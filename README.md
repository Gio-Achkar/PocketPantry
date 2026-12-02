# PocketPantry

- **Name:** Gio Joseph Al Achkar
- **Student ID:** 202400847
- **Course:** GIN528 Mobile Programming, Final Exam Part 1 (take-home)

PocketPantry lets you record the food you have at home and shows what expires soon, so you use it in time.

**Links:**
[Android APK](https://drive.google.com/file/d/1cFxuC1iGTUInLSWJQCcYSRwIcCXo_KZN/view?usp=sharing) ·
[Screen recording](https://drive.google.com/file/d/1qjetU07_RdRikYw3xw6tR9K1kjVnLpzn/view?usp=sharing)

## My three rules

| Rule | How I got it from my ID (202400847) | My rule |
|---|---|---|
| **A. Soon threshold** | The last digit is **7**. In the table, "2 or 7" gives 4 days. | **4 days** |
| **B. Sort order** | The second-to-last digit is **4**, which is even. | **By expiry date**: fewest days left first; items with the same days left in A–Z name order |
| **C. Extra field** | 2+0+2+4+0+0+8+4+7 = **27**, and 27 ÷ 3 = 9 remainder **0**. | **Price**: a number ≥ 0, shown with two decimals and the currency, e.g. `3.50 USD` |

So an item's status is:

- `daysLeft < 0` → **Expired** (red)
- `0 ≤ daysLeft ≤ 4` → **Soon** (orange)
- `daysLeft > 4` → **OK** (green)

where `daysLeft` is the expiry date minus today, counted in calendar days.

## Framework: Flutter

I chose **Flutter** (Dart) because:

- one codebase runs on Android and iOS, and `flutter build apk` builds the Android APK locally;
- the Material 3 widgets (forms with validators, date picker, dialogs, cards) cover every screen of this app
  without extra UI libraries;
- `flutter test` runs unit tests on plain Dart code with no device needed, so the status and sort rules are easy to test;
- hot reload makes building the UI fast.

Packages: `shared_preferences` (saving items on the phone), `http` (barcode lookup), `intl` (date formatting).
Dev-only tool: `flutter_launcher_icons` (generated the app icon in every size from one image).

## Features

- **List**: name, colored status label, days text ("in 3 days", "today", "2 days ago") and price, sorted by
  expiry date (ties A–Z). The title shows the count, e.g. `PocketPantry (8)`, and a small summary in the header
  counts the Expired / Soon / OK items. An empty pantry shows *Your pantry is empty*.
- **Add / Edit form**: name (required, at most 40 characters), expiry date from a date picker, price
  (required, a number from 0 to 10000 with at most 2 decimals; a comma is accepted as decimal point).
  Every invalid field shows its own message and nothing is saved until the form is valid.
- **Past dates are allowed on purpose only when editing, never when adding.** The rule asks that the date cannot
  be in the past *when adding*. When editing, a past date must stay possible: otherwise an item that has already
  expired could never be edited again (for example to correct its name or price), because its own date would fail
  the check.
- **Barcode lookup**: an optional barcode and a *Look up* button that calls
  `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name` and fills the name.
  While waiting the button is disabled and shows a progress indicator. Messages: *Product not found* (status 0
  or no name) and *No connection, try again* (no internet or failed request).
  Found: `3017624010701` (Nutella). Not found: `4006381333932`.
- **Detail**: all fields, *Edit*, and *Delete* with the dialog *Delete &lt;name&gt;?* (*Cancel* / *Delete*).
- **Persistence**: items are saved with `shared_preferences` and are still there after closing the app.

## Screenshots

| List | Add (validation errors) | Edit |
|:---:|:---:|:---:|
| <img src="screenshots/01-list.png" width="250"> | <img src="screenshots/02-add-form-errors.png" width="250"> | <img src="screenshots/03-edit-form.png" width="250"> |

| Detail | Delete dialog | Empty pantry |
|:---:|:---:|:---:|
| <img src="screenshots/04-detail.png" width="250"> | <img src="screenshots/05-delete-dialog.png" width="250"> | <img src="screenshots/06-empty.png" width="250"> |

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

The tests do not need a phone or emulator. They cover:

- **Status rule** (`test/expiry_rules_test.dart`): −1 day → Expired, 0 → Soon, 4 (my threshold) → Soon,
  5 (threshold + 1) → OK, and `daysLeft` counting calendar days (time of day ignored).
- **Sort rule** (`test/expiry_rules_test.dart`): fewest days left first, and the tie-break (same days left → A–Z).
- **Validation** (`test/validators_test.dart`): name, expiry date and price messages.
- **Barcode lookup** (`test/barcode_service_test.dart`): the exact URL, found, not found and no connection,
  using a fake HTTP client instead of the internet.
- **Persistence** (`test/pantry_store_test.dart`) and **screens** (`test/app_flow_test.dart`): empty list, sorted
  list, form errors, adding an item, and the delete dialog (Cancel keeps the item, Delete removes it).

## Project structure

```
lib/
  main.dart                     app start: loads the saved items, then shows the list
  theme.dart                    colors and theme (teal), status colors
  models/pantry_item.dart       the item and its JSON conversion
  logic/expiry_rules.dart       my rules A, B, C: status, sort order, days text, price format
  logic/validators.dart         form validation messages
  data/pantry_storage.dart      saves / loads items with shared_preferences
  data/pantry_store.dart        holds the items while the app runs (ChangeNotifier)
  services/barcode_service.dart Open Food Facts lookup
  screens/                      list, add/edit form, detail
  widgets/                      status label, summary chips
test/                           unit and widget tests
```

## One thing I would improve

I would add a **search bar** on the list screen to find an item by name. With many items, scrolling to find
one is slow; typing part of the name would show only the matching items, still sorted by expiry date and with
the same status colors.
