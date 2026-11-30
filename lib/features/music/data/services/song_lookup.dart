import 'dart:async';

import 'package:mechanix_music/core/utils/app_logger.dart';
import 'package:mechanix_music/features/music/data/models/song_model.dart';

/// Songs by path for a queue that holds only paths: a small cache of
/// recently used songs, filled on demand.
///
/// Paths asked for in the same event-loop turn (e.g. the tiles of a list
/// being built) are fetched together in one call.
class SongLookup {
  SongLookup(this._fetch, {this.capacity = 64});

  /// Loads the songs at the given paths, skipping unknown ones (e.g.
  /// `SongRepository.getSongsByPaths`).
  final Future<List<SongModel>> Function(List<String> paths) _fetch;

  /// Songs kept at most (each holds its artwork); the least recently used
  /// go first.
  final int capacity;

  /// In use order, least recent first (a map literal keeps insertion
  /// order).
  final _cache = <String, SongModel>{};
  final _waiting = <String, Completer<SongModel?>>{};
  bool _scheduled = false;

  /// The song at [path] if it is cached.
  SongModel? peek(String path) {
    final song = _cache.remove(path);
    if (song != null) _cache[path] = song; // most recently used
    return song;
  }

  /// The song at [path], or null when it is not in the library.
  Future<SongModel?> get(String path) {
    if (peek(path) case final song?) return Future.value(song);
    final waiting = _waiting[path];
    if (waiting != null) return waiting.future;
    final completer = _waiting[path] = Completer<SongModel?>();
    if (!_scheduled) {
      _scheduled = true;
      scheduleMicrotask(_fetchWaiting);
    }
    return completer.future;
  }

  Future<void> _fetchWaiting() async {
    _scheduled = false;
    final batch = Map.of(_waiting);
    _waiting.clear();
    List<SongModel> songs;
    try {
      songs = await _fetch(batch.keys.toList());
    } catch (e) {
      AppLogger.e('[SongLookup] Loading ${batch.length} song(s) failed: $e');
      songs = const [];
    }
    for (final song in songs) {
      put(song);
    }
    for (final MapEntry(key: path, value: completer) in batch.entries) {
      completer.complete(_cache[path]);
    }
  }

  /// Caches [song] (a newer copy replaces the old one).
  void put(SongModel song) {
    _cache.remove(song.path);
    _cache[song.path] = song;
    while (_cache.length > capacity) {
      _cache.remove(_cache.keys.first);
    }
  }

  /// Forgets the songs at [paths].
  void remove(Iterable<String> paths) {
    for (final path in paths) {
      _cache.remove(path);
    }
  }
}
