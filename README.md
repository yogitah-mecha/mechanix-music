# Mechanix Music

A music player built with Flutter Elinux for Mechanix OS. It plays the music in `~/Music`, keeps playlists and favourites, browses any folder and picks up where you left off.

## ✨ Features

- **Library**: scans `~/Music` and its sub-folders at startup and watches them, so added, changed, moved and deleted files are picked up. Song details (title, artist, album, duration, artwork) are read from the files' tags.
- **Player**: play, pause, seek, next/previous, repeat and shuffle, with a mini player on the other tabs.
- **All tracks**: the whole library, sorted by title, artist, date added or duration.
- **Playing next**: reorder or remove upcoming songs; play any track next or add it to the queue from its menu.
- **Playlists**: create, rename, delete and reorder playlists and add tracks to them, plus a fixed Favourites playlist.
- **Search**: search the library from the app bar, with recent searches.
- **Browse**: browse Home, Recents, Downloads, Documents, the root folder. Tapping a track plays the whole folder and shows the mini player; tracks outside the library get their details from their tags. Browsing never changes the library.
- **Session restore**: the current track, position, repeat/shuffle and queue are saved continuously and restored, paused, at the next launch.
- **Sleep timer**: pause after 5, 10, 15 or 30 minutes, or at the end of the current track.
- **Audio output**: pick the output device.
- **System media controls**: the player is published over MPRIS, so the shell and `playerctl` can show and control it.
- **Keyboard**: Space plays/pauses, ←/→ seek 10 seconds, Ctrl+←/→ go to the previous/next track, Esc goes back.
- **Modern UI**: built on the Mechanix design system (`mechanix.dart` widgets and theme).
- **Localization**: English (default), extensible to other languages through ARB files.

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## 📁 Data and services

Everything the app keeps is under `~/.config/mechanix_apps/music/`:

| Path | Contents |
| --- | --- |
| `music_index/` | The song library: a [Tantivy](https://github.com/quickwit-oss/tantivy) full-text index (via `flutter_tantivy`). |
| `playlists/*.m3u8` | Playlists, as standard `.m3u8` files. |
| `playlists/favourites.m3u8` | The Favourites playlist. |
| `recent_searches.m3u8` | Recent searches. |
| `session.json`, `session_queue.json` | The last session: track, position and modes; the queue. |

The app also uses:

- **PulseAudio** (libpulse) to list and switch audio outputs;
- the **D-Bus session bus** to publish the player as `org.mpris.MediaPlayer2.mechanix_music` (MPRIS).

## 🚀 Getting Started

### Prerequisites

- [Flutter-Elinux SDK](https://github.com/flutter-elinux/flutter-elinux)
- [Dart SDK](https://dart.dev/get-dart)
- [Rust toolchain](https://rustup.rs) (`rustup`, `cargo`): `flutter_tantivy` builds its Rust library during the Flutter build
- PulseAudio client library (`libpulse`) and a D-Bus session bus (present on Mechanix OS)

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/mecha-org/mechanix-music
   ```

2. Navigate to the project directory:

   ```bash
   cd mechanix-music
   ```

3. Get dependencies:

   ```bash
   flutter-elinux pub get
   ```

### Running the App

To run the app on your connected device or emulator:

```bash
flutter-elinux run
```

Put some music in `~/Music` first; the library is built from it on the first start.

## 🧪 Testing

### Unit and Widget Tests

To run the unit, BLoC and widget tests:

```bash
flutter-elinux test
```

### Run Integration Tests

```bash
flutter-elinux test integration_test/<test-file-name>
```

For example `integration_test/browse_test.dart`. Some steps only run when `~/Music` or `~/` contain music files.

## 🛠 Tech Stack

- **Framework**: [flutter-elinux](https://github.com/flutter-elinux/flutter-elinux)
- **UI**: [mechanix.dart](https://github.com/mecha-org/mechanix.dart) widgets and theme
- **State Management**: [Bloc (flutter_bloc)](https://pub.dev/packages/flutter_bloc)
- **Playback**: [audioplayers](https://pub.dev/packages/audioplayers) with the eLinux backend
- **Tags**: [audio_metadata_reader](https://pub.dev/packages/audio_metadata_reader)
- **Audio outputs**: [pulseaudio](https://pub.dev/packages/pulseaudio)
- **MPRIS**: [dbus](https://pub.dev/packages/dbus)
- **Localization**: [flutter_localizations](https://api.flutter.dev/flutter/flutter_localizations/flutter_localizations-library.html)
