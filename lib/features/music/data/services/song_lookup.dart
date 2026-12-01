import 'dart:async';

import 'package:mechanix_music/core/utils/app_logger.dart';
import 'package:mechanix_music/features/music/data/models/song_model.dart';

/// Songs by path for a queue that holds only paths: a small cache of
/// recently used songs, filled on demand.
///
/// Paths asked for in the same event-loop turn (e.g. the tiles of a list
/// being built) are fetched together in one call.
///
/// A list of files that need not be in the library (a browsed folder) can
/// be [provide]d with placeholder songs. Their details are filled in when
/// they are first asked for: from the library when the file is in it, else
/// from the file's tags ([readFiles]).
class SongLookup {
  SongLookup(this._fetch, {this.readFiles, this.capacity = 64}) {
    _library = _Batcher(_fetch, 'library');
    final read = readFiles;
    _files = read == null ? null : _Batcher(read, 'files');
  }

  /// Loads the songs at the given paths, skipping unknown ones (e.g.
  /// `SongRepository.getSongsByPaths`).
  final Future<List<SongModel>> Function(List<String> paths) _fetch;

  /// Reads the songs at the given paths from their files' tags, skipping
  /// unreadable ones (e.g. `SongRepository.readSongFiles`).
  final Future<List<SongModel>> Function(List<String> paths)? readFiles;

  /// Songs kept at most (each holds its artwork); the least recently used
  /// go first.
  final int capacity;

  /// In use order, least recent first (a map literal keeps insertion
  /// order).
  final _cache = <String, SongModel>{};

  late final _Batcher _library;
  late final _Batcher? _files;

  /// Songs of the list being played that may not be in the library (e.g.
  /// files of a browsed folder), kept while that list plays.
  var _provided = <String, SongModel>{};

  /// Provided songs whose details are not filled in yet.
  var _placeholders = <String>{};
  final _filling = <String, Future<SongModel?>>{};

  /// The song at [path] if it is known (a provided song may still be its
  /// placeholder).
  SongModel? peek(String path) {
    if (_provided[path] case final song?) return song;
    final song = _cache.remove(path);
    if (song != null) _cache[path] = song; // most recently used
    return song;
  }

  /// Whether the song at [path] is a placeholder whose details are not
  /// filled in yet.
  bool isPlaceholder(String path) => _placeholders.contains(path);

  /// The song at [path], or null when it is not in the library (or, for a
  /// provided song, its placeholder when its file cannot be read).
  Future<SongModel?> get(String path) {
    if (_placeholders.contains(path)) {
      return _filling[path] ??= _fill(path);
    }
    if (peek(path) case final song?) return Future.value(song);
    return _loadFromLibrary(path);
  }

  Future<SongModel?> _loadFromLibrary(String path) async {
    final song = await _library.get(path);
    if (song != null) put(song);
    return song;
  }

  /// Fills in a provided song: the library copy if the file is in the
  /// library, else the file's tags.
  Future<SongModel?> _fill(String path) async {
    try {
      var song = await _library.get(path);
      song ??= await _files?.get(path);
      if (song != null) put(song);
      _placeholders.remove(path);
      return song ?? _provided[path];
    } finally {
      _filling.remove(path);
    }
  }

  /// Keeps [songs] (the list being played) until the next call; they are
  /// found even when they are not in the library. With [placeholders] they
  /// are placeholders whose details are filled in when first asked for.
  void provide(Iterable<SongModel> songs, {bool placeholders = false}) {
    _provided = {for (final song in songs) song.path: song};
    _placeholders = placeholders ? _provided.keys.toSet() : <String>{};
  }

  /// Caches [song] (a newer copy replaces the old one).
  void put(SongModel song) {
    if (_provided.containsKey(song.path)) _provided[song.path] = song;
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

/// Collects the paths asked for in one event-loop turn and loads them with
/// one call.
class _Batcher {
  _Batcher(this._load, this._name);

  final Future<List<SongModel>> Function(List<String> paths) _load;
  final String _name;
  final _waiting = <String, Completer<SongModel?>>{};
  bool _scheduled = false;

  Future<SongModel?> get(String path) {
    final waiting = _waiting[path];
    if (waiting != null) return waiting.future;
    final completer = _waiting[path] = Completer<SongModel?>();
    if (!_scheduled) {
      _scheduled = true;
      scheduleMicrotask(_loadWaiting);
    }
    return completer.future;
  }

  Future<void> _loadWaiting() async {
    _scheduled = false;
    final batch = Map.of(_waiting);
    _waiting.clear();
    List<SongModel> songs;
    try {
      songs = await _load(batch.keys.toList());
    } catch (e) {
      AppLogger.e(
        '[SongLookup] Loading ${batch.length} song(s) ($_name) failed: $e',
      );
      songs = const [];
    }
    final byPath = {for (final song in songs) song.path: song};
    for (final MapEntry(key: path, value: completer) in batch.entries) {
      completer.complete(byPath[path]);
    }
  }
}
