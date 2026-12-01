# Changelog

All notable changes to the **Mechanix Music** application will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

### Added

* **Mechanix UI**: Player, All tracks, Playlists and Browse tabs with a mini player, built on the Mechanix design system (`MechanixAppBar`, `MechanixNavigationBar`, `MechanixListTile`, `MechanixSwipableList`, `MechanixBottomSheet`, `MechanixSnackbar`) and Geist typography.
* **Playlists**: create, rename, delete and reorder playlists, add tracks, and a fixed Favourites playlist. Playlists are `.m3u8` files in `~/.config/mechanix_apps/music/playlists/`; duplicate names are refused.
* **Playing next**: the queue can be edited (reorder, remove), and any track can be played next or added to the queue from its menu.
* **Sorting**: All tracks sorts by title, artist, date added or duration.
* **Search**: library search from the app bar, with recent searches.
* **Sleep timer**: pause after 5, 10, 15 or 30 minutes, or at the end of the current track.
* **Audio output**: pick the output device (PulseAudio).
* **MPRIS**: the player is published on D-Bus (`org.mpris.MediaPlayer2.mechanix_music`), so the shell and `playerctl` can show and control playback.
* **Keyboard**: Space plays/pauses, ←/→ seek 10 seconds, Ctrl+←/→ go to the previous/next track, Esc goes back, on every screen.
* **Library**: `~/Music` and its sub-folders are scanned and watched; added, changed, moved and deleted files are picked up, with scan progress shown.
* **Session restore**: the current track, position, repeat/shuffle and queue are saved continuously to `~/.config/mechanix_apps/music/` and restored, paused, at the next launch.
* **Browse**: browse Home, Downloads, Documents, the root folder, with the path as a breadcrumb in the app bar. Tapping a track plays the whole folder and shows the mini player; track details come from the library or, for other files, from their tags. Browsing never changes the library.
* Clear messages for library, playlist, playback and audio output failures, and empty states for an empty library, playlist or folder.

### Changed

* **Library in a Tantivy index**: the song library is stored in a Tantivy full-text index (`flutter_tantivy`) in `~/.config/mechanix_apps/music/music_index`, replacing ObjectBox.
* **Queue holds paths**: the queue keeps file paths instead of full songs, so memory stays flat with large libraries; a queue played from All tracks follows library changes and the current sort.
* Search moved from its own tab to a button in the app bar.
