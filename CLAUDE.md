# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```
flutter pub get                      # install dependencies
flutter run                          # run on a connected device/emulator (Android is the primary target)
flutter test                         # run all tests
flutter test test/widget_test.dart   # run a single test file
flutter analyze                      # static analysis / lint (uses flutter_lints via analysis_options.yaml)
flutter build apk                    # build a release Android APK
```

There is no separate lint/format config beyond `package:flutter_lints/flutter.yaml` (see `analysis_options.yaml`).

Note: `.tooling/flutter/` is a vendored checkout of the Flutter SDK itself, not project code — ignore it when exploring the app.

## Architecture

This is a Flutter tablet-first kiosk app (with phone support) for an event photo booth. Local capture/preview and Bluetooth thermal printing are implemented; Supabase-backed QR downloads are still stubbed with a placeholder token.

**Product context** — read `PROJECT_SCOPE.md` and `PROJECT_PLAN.md` for the full intended feature set and milestone breakdown before making architectural decisions; they describe where each screen is headed (e.g. printing, QR downloads, themes) beyond what's currently implemented.

### Screen flow (guest journey)

`lib/guest/` implements the linear guest session, each page pushing the next via `Navigator` (route names in `lib/shared/route_names.dart`):

```
landing_page → choose_layout_page → camera_capture_page → theme_effects_page → (printing_dialog | qr_download_page)
```

Every guest page (plus `settings_page.dart`) is constructor-injected with both `settings` (`SettingsController`) and `printer` (`BluetoothPrinterController`, see below) and threads them down to whichever child page needs them — same pattern as `SettingsController`, no global/singleton.

- `landing_page.dart`: full-bleed branded background image, a "Tap to Start" call to action (the whole screen is one tap target — there's no button), and a hidden owner-settings icon button that pushes `PinGatePage` then `SettingsPage`.
- `choose_layout_page.dart`: guest picks a print layout (solo/classic4/trio/sixStrip — 1, 4, 3, or 6 shots — see `lib/shared/layout_options.dart`) up front, since that count determines how many photos the camera captures next.
- `camera_capture_page.dart`: drives the device camera (`package:camera`, front camera by default) and captures exactly `layoutShots` photos before advancing — there's no flip-camera/auto-effects toggle, no inline gallery, and no retake. The live preview and capture frame are a 2:3 portrait crop.
- `theme_effects_page.dart`: one screen that combines theme choice, the live `PrintPreviewCard` preview (draggable/pinch-zoomable per photo to align it in its frame — see `PhotoTransform`/`_TransformablePhoto` in `print_preview_card.dart`), copy count, and the Print/QR/Finish actions. Theme choices are text-only buttons; only themes whose `WindowedTemplate.shotCount` matches the capture count are offered (see below), and switching themes resets any pan/zoom since a different template has different photo windows.
- `print_preview_card.dart`: the shared composed print widget, reused by both `theme_effects_page.dart`'s live editable preview and `qr_download_page.dart`'s read-only one (pass `onTransformsChanged: null` for read-only). Two render paths:
  - **Windowed templates** (`windowedTemplates` map — Onepiece, Filmstrip, Birthday1/2/3): a fixed PNG design (`assets/images/templates/`) with one or more photo windows; each window's bounding box is hand-measured as fractions of the source image and stored in `WindowedTemplate.photoRects`. Only offered when the capture count equals `shotCount`.
  - **Fallback plain strip**: used whenever no windowed template matches the shot count (e.g. Six Strip's 6 photos) — just header/photos/footer/date/QR, no border or overlay options (those were removed).
- `printing_dialog.dart`: sends the print to the paired Bluetooth printer and shows live per-copy progress (see `lib/printing/`). `qr_download_page.dart`: simulated download link/QR (no real upload backend yet).

### Printing (`lib/printing/`)

- `bluetooth_printer_controller.dart` (`BluetoothPrinterController`): a `ChangeNotifier` wrapping `package:print_bluetooth_thermal` — lists paired devices, connects/disconnects, and `printImage()`/`printTestPage()` build ESC/POS bytes via `package:esc_pos_utils_plus` and write them over the active connection. `printImage()` rasterizes the PNG to the paper's dot width (384 dots @58mm / 576 @80mm, standard 203dpi thermal heads) via `package:image` before generating the raster command.
- `print_image_capture.dart` (`capturePng`): rasterizes whatever's wrapped in a given `RepaintBoundary`/`GlobalKey` into full-resolution PNG bytes — `theme_effects_page.dart` wraps its `PrintPreviewCard` in one so the Print button can capture exactly what the guest composed (theme + pan/zoom) and hand it to the printer.
- `lib/settings/printer_setup_page.dart`: owner-only pairing screen (reachable from `settings_page.dart`'s Printing tab or bottom-nav Printers destination) — lists OS-paired devices, connects, shows live status via `AnimatedBuilder`, and sends a text-only test print. The chosen device's address/name persist on `BoothSettings.printerAddress`/`printerName`.
- Guest-facing printing has no pairing UI — if `BluetoothPrinterController.isConnected` is false when a guest taps Print, they see a "no printer connected, ask venue staff" message rather than being routed into owner setup.

### Settings

`lib/settings/` holds the owner-only admin flow, gated by `pin_gate_page.dart` (PIN checked against `BoothSettings.adminPin`).

- `settings_controller.dart`: a `ChangeNotifier` that owns the current `BoothSettings`, persists it to `SharedPreferences` as JSON on every `update()`, and is threaded by reference through every screen (constructor-injected, not a global/singleton). Widgets rebuild via `AnimatedBuilder`/direct listening rather than a state-management package — there is no Provider/Riverpod/Bloc in this codebase.
- `settings_page.dart`: owner-facing form for branding, session/capture count, print layout, image treatment, and security (PIN); each field writes through `SettingsController.update`.

### Data model

`lib/models/booth_settings.dart` (`BoothSettings`) is the single source of truth for configurable booth behavior — branding text/logo, admin PIN, capture count, paper width, print speed, brightness/contrast, kiosk mode, print-output toggles (date/QR/border/gallery-save), and the paired printer's `printerAddress`/`printerName`. It's an immutable value class with `copyWith`/`toJson`/`fromJson`; any new owner-configurable setting should be added here and threaded through `settings_page.dart`. `printerAddress`/`printerName` are nullable (no printer paired yet) — `copyWith`'s `clearPrinter: true` is the only way to null them back out, since a `null` argument to those params otherwise means "leave unchanged".

### Not yet implemented

Per `PROJECT_PLAN.md`, the local print queue/retry-on-disconnect and the Supabase upload/QR-download service are future milestones — don't assume supporting infrastructure exists beyond what's read above. Windowed photo templates (Onepiece, Filmstrip, Birthday1/2/3) are implemented; adding a new one only requires an asset + a `WindowedTemplate` entry in `print_preview_card.dart`, no new widget class. Bluetooth printing (see above) currently prints straight through with no queue — a failed write surfaces as an error dialog with Retry, it isn't queued for later.
