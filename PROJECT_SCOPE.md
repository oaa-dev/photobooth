# Photobooth App — Product Scope

## Product goal

A tablet-first mobile photobooth application that also works on phones. Guests take one or more photos, apply a branded template, print the result, and optionally scan a QR code to download the digital copy.

## Guest experience

1. Branded landing page with a configurable logo and a **Start** button.
2. Choose a photo layout: 1, 2, 3, or 4 shots.
3. Choose a theme, such as a border, overlay, or animated design.
4. Take photos through the device camera, with a three-second countdown between shots.
5. View the exact final print design, including header, footer, theme, and optional date, QR code, and border.
6. Optionally retake the session when enabled by the owner.
7. Select the number of copies.
8. Print, show a QR code for download, or finish.
9. Return to the landing page automatically after a configurable inactivity timeout.

## Print and download

- Bluetooth printer discovery, selection, connection status, and a test-print action.
- 58 mm and 80 mm receipt-paper profiles.
- A print queue that shows progress, reconnects/retries when safe, and reports failures clearly.
- Separate **Thermal Receipt** profile (fast, black-and-white) and **Photo Printer** profile (colour, for supported photo printers).
- Optional digital-only mode when no printer is available.
- QR code links to a private download page for the final image.
- The final image and its download token are automatically deleted after 24 hours.
- Offline capture and printing; upload the digital copy once the connection returns.
- Brief guest privacy notice explaining the 24-hour deletion period.

## Themes and photo treatment

- Template selection: 1, 2, 3, or 4 shot layouts.
- Theme packs with borders, overlays, backgrounds, and optional animated elements.
- Header and footer styles, text, logo, event name, hashtag, date, and location.
- Adjustable quality, brightness, and contrast.
- Optional automatic face framing/cropping.
- Countdown animation, flash effect, shutter sound, and guest prompt.
- Optional short timelapse/Boomerang video as a separate capture mode.

## Owner settings (protected by an admin PIN)

- Kiosk/full-screen mode to keep guests inside the app.
- Select Bluetooth printer and paper width (58 mm or 80 mm).
- Set print speed and configure the number of copies.
- Create and edit templates; position logo, QR code, header, footer, and date.
- Change header/footer values and choose suggested designs.
- Configure landing-page logo from upload or sample logos.
- Change quality, brightness, contrast, and save-to-gallery preference.
- Show/hide date, QR code, and image border in printouts.
- Turn retakes, session timeout, camera effects, offline mode, and digital-only mode on or off.
- Camera test, printer test, reconnect controls, and storage-cleanup status.

## Owner dashboard

- Number of photo sessions and prints today.
- QR downloads/scans.
- Current printer connection and error status.
- Paper-use estimate and maintenance alerts.

## Initial release priority

Build first: camera capture, 1–4 shot templates, editable branding, Bluetooth thermal printing, QR-based 24-hour downloads, gallery save, admin settings, and kiosk mode.

Add next: retry queue/offline upload, template editor, owner dashboard, photo-printer support, advanced themes, and video mode.
