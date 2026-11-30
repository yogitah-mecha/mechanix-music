import 'dart:convert';
import 'dart:io';

import 'package:mechanix_music/core/utils/app_logger.dart';
import 'package:mechanix_music/core/utils/constants.dart';
import 'package:mechanix_music/features/music/data/models/playback_session.dart';
import 'package:path/path.dart' as p;

/// Keeps the last playback session in two JSON files: the player (song,
/// position, modes), saved often, and the queue, saved when it changes.
///
/// Each file is written to a temporary file and renamed over the old one,
/// so a crash while writing leaves the previous session intact.
class SessionStore {
  SessionStore({String? playerPath, String? queuePath})
    : _playerPath = playerPath ?? _inHome(Constants.sessionFilePath),
      _queuePath = queuePath ?? _inHome(Constants.sessionQueueFilePath);

  /// Files of another version are ignored (a fresh start).
  static const version = 1;

  final String _playerPath;
  final String _queuePath;

  /// The last write of each file: writes of a file run one at a time.
  final _writes = <String, Future<void>>{};

  static String _inHome(String relative) =>
      p.join(Platform.environment['HOME'] ?? '/home', relative);

  /// The saved session, or null when there is none or it can't be read.
  Future<PlaybackSession?> load() async {
    final player = await _read(_playerPath);
    if (player == null) return null;
    try {
      final queue = await _read(_queuePath);
      return PlaybackSession(
        player: SessionPlayer.fromJson(player),
        queue: queue == null ? null : SessionQueue.fromJson(queue),
      );
    } catch (e) {
      AppLogger.e('[SessionStore] Ignoring an unreadable session: $e');
      return null;
    }
  }

  Future<void> savePlayer(SessionPlayer player) =>
      _write(_playerPath, player.toJson());

  Future<void> saveQueue(SessionQueue queue) =>
      _write(_queuePath, queue.toJson());

  /// The JSON object in [path] if it is of this [version].
  Future<Map<String, Object?>?> _read(String path) async {
    final file = File(path);
    try {
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, Object?> || json['version'] != version) {
        AppLogger.i('[SessionStore] Ignoring $path: other version');
        return null;
      }
      return json;
    } catch (e) {
      AppLogger.e('[SessionStore] Could not read $path: $e');
      return null;
    }
  }

  Future<void> _write(String path, Map<String, Object?> json) {
    final previous = _writes[path] ?? Future<void>.value();
    return _writes[path] = previous.then((_) => _writeNow(path, json));
  }

  Future<void> _writeNow(String path, Map<String, Object?> json) async {
    final temp = File('$path.tmp');
    try {
      await temp.parent.create(recursive: true);
      await temp.writeAsString(
        jsonEncode({'version': version, ...json}),
        flush: true,
      );
      await temp.rename(path);
    } catch (e) {
      AppLogger.e('[SessionStore] Could not save $path: $e');
    }
  }
}
