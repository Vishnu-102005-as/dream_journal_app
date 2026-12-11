# Dream Journal v1.0.0

**Release Date:** December 2026  
**Version:** 1.0  

Welcome to the first release of **Dream Journal** — a private, offline-first dream journaling app built with Flutter.

---

## What's Included

### Security & Privacy
- **6-Digit App Lock:** Protect your journal with a local passcode stored securely on-device via `flutter_secure_storage`.
- **Settings:** Enable or disable App Lock anytime and update your passcode with current-passcode verification.

### Home Dashboard
- Time-of-day greeting (`Good morning`, `Good afternoon`, `Good evening`).
- Quick preview of your most recent dreams loaded directly from local SQLite storage.
- Mode switcher and bottom navigation for **Home**, **Canvas**, **Spots On**, and **Settings**.

### Canvas Journal
- **All Canvases:** Create, browse, and manage multiple dream canvases.
- **Freeform Interactive Canvas:** Pan and zoom (`InteractiveViewer`), drag pinned cards anywhere on the canvas, and connect fragments with dashed curves.
- **Rich Dream Fragments:** Add **Photos**, **Videos**, **Voice Notes**, and **Text Notes** from the bottom bar or `+` popup.
- **Built-in Voice Recorder & Media Previews:** Record real audio voice notes with live waveform feedback, play them inline, and preview photos and videos fullscreen.

### Spots On (Timeline & Calendar)
- **Timeline Archive:** Browse your dream stories organized by month and date.
- **Calendar View:** Spot days with recorded dreams at a glance and view or add stories for any selected date.
- **Story Detail & Editor:** Read full stories, play attached voice recordings, browse attached photos/videos, and edit or delete stories.

### Local-First Storage
- All canvases, entries, and media metadata are stored locally in SQLite (`dream_journal.db`), with imported photos, videos, and audio saved in private app storage.

---

## Installation (Android)
1. Download `app-release.apk` from the **Assets** section below.
2. Open the APK on your Android device and allow installation from your browser/file manager if prompted.
3. Launch **Dream Journal** and set your 6-digit passcode.
