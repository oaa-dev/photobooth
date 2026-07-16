# Photobooth App — Build Plan

## Working decisions

- **First platform:** Android tablet, with a responsive layout that also supports phones.
- **App framework:** Flutter, so the product can later support iOS without rebuilding the interface.
- **First printer type:** Bluetooth thermal receipt printers using 58 mm and 80 mm paper.
- **Cloud service:** Supabase for private image storage, QR-download records, and automatic 24-hour expiry.
- **Initial release:** Photo booth only. Timelapse/video, advanced theme animation, colour photo printers, and analytics come later.

## MVP success criteria

A guest can complete a 1–4-shot session without owner help, see an accurate receipt-style preview, print it through a paired Bluetooth thermal printer, and download the final strip by QR code. The owner can brand the booth and configure it safely using an admin PIN.

## Architecture

```text
Flutter tablet app
  ├─ Guest kiosk screens
  ├─ Camera and local image compositor
  ├─ Bluetooth printer adapter + local print queue
  ├─ Local settings and offline-session store
  └─ Supabase client
       ├─ private final-image storage
       ├─ session/download-token records
       └─ scheduled 24-hour cleanup

QR code → branded download page → verifies token/expiry → short-lived private image URL
```

## Milestone 1 — Foundation

- Create the Flutter project and tablet/phone responsive design system.
- Establish feature folders: `guest`, `settings`, `camera`, `templates`, `printing`, `downloads`, and `shared`.
- Add local data models for booth settings, themes, sessions, printer state, and print jobs.
- Implement persistent local settings and an owner-only PIN gate.
- Build a branded landing page with a configurable logo and Start action.

**Exit check:** The app opens directly into a polished landing page, retains settings after restart, and protects owner settings with a PIN.

## Milestone 2 — Guest photo flow

- Layout picker for 1, 2, 3, and 4 photos.
- Theme picker using a small built-in starter theme pack.
- Let the owner configure how many photos a guest takes in a session (for example, 10 captures).
- After capture, show every captured image in a selection gallery. The guest selects the exact number of photos required by the chosen layout—for example, choose their best 4 from 10 captures for a 4-shot template—and selects the template and visual effects (theme, border, or overlay) for the final design.
- Display a live selection counter, such as **“Select 4 photos — 2 of 4 selected,”** and prevent Continue until the exact required number has been selected.
- Compose captured images into a single final print canvas.
- Preview the canvas at the exact selected receipt width.

### Final guest journey

1. Branded landing page → **Start**.
2. Session instruction, such as **“Take 10 photos.”**
3. Capture all configured photos.
4. Show the captured-image gallery.
5. Select a 1-, 2-, 3-, or 4-shot layout.
6. Select the best images required by that layout.
7. Select the template and visual effects: theme, border, and overlay.
8. Show the final print preview.
9. Select the number of copies.
10. **Print**, **Show QR Code**, or **Finish**.

**Exit check:** A complete multi-shot session creates a stable final image locally, with accurate header/footer/date/border options.

## Milestone 3 — Printing and gallery save

- Discover and pair with supported Bluetooth printers.
- Printer test page and clear connection/error state.
- Convert final images to the monochrome raster format required by the selected thermal printer.
- Support 58 mm and 80 mm output profiles, copy count, print speed, and print progress.
- Implement a persistent local print queue with safe retry behavior.
- Save final images to the device gallery when enabled.

**Exit check:** The target tablet reliably prints 1–4 shot layouts to the selected real printer and recovers gracefully from a temporary disconnection.

## Milestone 4 — QR download service

- Create a Supabase project with private storage and database tables for sessions/download tokens.
- Upload only the final generated image, not the individual camera shots, unless the owner later chooses otherwise.
- Generate a cryptographically random token and embed the download-page URL in the QR code.
- Create a small branded download page that validates the token and provides a short-lived signed download link.
- Run scheduled cleanup to delete expired files and records every hour.
- Queue uploads locally when offline and complete them after connectivity returns.

**Exit check:** A guest can scan a QR code, download only their own image for 24 hours, and receives an expired message after deletion.

## Milestone 5 — Owner controls and hardening

- Complete settings for branding, headers/footers, quality, brightness, contrast, gallery save, date/QR/border visibility, paper size, copy count, and print speed.
- Add camera and printer diagnostics, reconnect control, and cleanup status.
- Enable Android kiosk/full-screen behavior and inactivity return to landing page.
- Add privacy notice and test permission-denied, printer-offline, camera-failure, upload-failure, and storage-expiry states.
- Test on the actual target tablet, printer model, and network.

**Exit check:** The app is usable by guests at an event without exposing settings or losing a session because of normal device/printer interruptions.

## Post-MVP roadmap

1. Owner dashboard: sessions, prints, QR scans, printer status, and paper estimate.
2. Template editor: place logo, text, QR code, date, and decoration freely.
3. More theme packs, overlays, face framing, and animated designs.
4. Colour photo-printer integrations for supported models.
5. Separate Boomerang/timelapse video experience and its storage rules.

## Decisions needed before implementation begins

- Exact Android tablet model(s) and Android version.
- Exact Bluetooth printer make/model; ESC/POS support is especially important for the thermal profile.
- Whether the first launch is thermal receipt-only or also requires a particular colour photo printer.
- Brand name, logo, colors, and the initial 3–5 template designs.
- Whether the app is for one owner/operator or needs separate businesses/accounts.
