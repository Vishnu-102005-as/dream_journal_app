# Dream Journal

A private, offline-first Flutter dream journaling app (**v1.0**) with a midnight indigo-and-lavender aesthetic, 6-digit passcode lock, freeform **Canvas Journal**, and date-organized **Spots On** timeline and calendar views.

## Features

- **App Lock & Passcode Settings**
  - Protects your journal with a 6-digit passcode stored via `flutter_secure_storage`.
  - Toggle App Lock on/off and change your passcode (with current-passcode verification) in Settings.
- **Home Dashboard**
  - Displays a time-of-day greeting, recent dreams loaded from local SQLite storage, quick access to Canvas Journal and Spots On, and bottom navigation.
- **Canvas Journal**
  - Manage multiple canvases from **All Canvases** (via the bottom bar `Canvas` tab) and create new canvases with `+`.
  - Freely place, drag, pan, and zoom (`InteractiveViewer`) pinned dream fragments—**Photos**, **Videos**, **Voice Notes**, and **Text Notes**—connected by dashed curves.
  - Record real audio voice notes, play them back inline, and preview photos and videos fullscreen.
- **Spots On (Timeline & Calendar)**
  - Browse stories by month in a timeline archive or switch to the **Calendar** view (via the bottom bar `Spots On` tab) to see days with recorded dreams.
  - Create stories with a date picker and optional photo, video, or voice attachments.
  - View, edit, delete, and play back media in **Dream Story** detail view.
- **100% Local Storage**
  - Persists canvases, entries, and media metadata in SQLite (`dream_journal.db`) and copies imported media files into private app storage.

## Project Structure

```text
lib/
├── app.dart                         # App root, lock gate, and navigation wiring
├── main.dart                        # App entry point and LocalJournalStore init
├── core/theme/                      # Colors, theme, and responsive ScreenSize helpers
├── data/local/                      # SQLite store (LocalJournalStore) & models
└── features/
    ├── lock/                        # 6-digit passcode lock screen & secure storage
    ├── home/                        # Home dashboard
    ├── CanvasJournal/               # All canvases, freeform canvas, voice recorder, story detail
    ├── Spots/                       # Timeline archive, calendar view, and add story
    └── settings/                    # App lock toggle & passcode management
```

## Key Dependencies

- `sqflite`, `path`, `path_provider`, `uuid` — local SQLite database and media file storage
- `flutter_secure_storage` — encrypted passcode and lock state persistence
- `image_picker`, `video_player` — gallery photo/video picking and playback
- `record`, `audioplayers` — microphone voice recording and audio playback
- `google_fonts` — typography (`Cormorant Garamond`, `Inter`, `Caveat`)

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Run static analysis and widget tests
flutter analyze
flutter test

# Build a release APK
flutter build apk --release
```
