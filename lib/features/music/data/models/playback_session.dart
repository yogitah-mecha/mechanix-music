import 'package:equatable/equatable.dart';
import 'package:mechanix_music/core/utils/enums.dart';

/// The song, position and modes of the last session. Small: saved every
/// few seconds while playing.
class SessionPlayer extends Equatable {
  const SessionPlayer({
    this.songPath,
    this.position = Duration.zero,
    this.repeatMode = RepeatMode.off,
    this.isShuffled = false,
  });

  /// The song that was playing or paused; null when nothing was.
  final String? songPath;
  final Duration position;
  final RepeatMode repeatMode;
  final bool isShuffled;

  Map<String, Object?> toJson() => {
    'songPath': songPath,
    'positionMs': position.inMilliseconds,
    'repeat': repeatMode.name,
    'shuffled': isShuffled,
  };

  /// Throws on a malformed [json].
  factory SessionPlayer.fromJson(Map<String, Object?> json) => SessionPlayer(
    songPath: json['songPath'] as String?,
    position: Duration(milliseconds: json['positionMs'] as int? ?? 0),
    repeatMode: RepeatMode.values.byName(json['repeat'] as String? ?? 'off'),
    isShuffled: json['shuffled'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [songPath, position, repeatMode, isShuffled];
}

/// The queue of the last session, as paths. A library queue keeps no
/// order: it is read from the library again on restore.
class SessionQueue extends Equatable {
  const SessionQueue({
    this.followsLibrary = true,
    this.order = const [],
    this.shuffledOrder = const [],
    this.playNext = const [],
    this.anchorPath,
    this.movedToQueue = const {},
  });

  final bool followsLibrary;

  /// The play order of a playlist, folder, search or edited queue; empty
  /// for a library queue.
  final List<String> order;

  /// The shuffled [order]; empty for a library queue (shuffled again).
  final List<String> shuffledOrder;
  final List<String> playNext;
  final String? anchorPath;
  final Set<String> movedToQueue;

  Map<String, Object?> toJson() => {
    'followsLibrary': followsLibrary,
    'order': order,
    'shuffledOrder': shuffledOrder,
    'playNext': playNext,
    'anchorPath': anchorPath,
    'movedToQueue': movedToQueue.toList(),
  };

  /// Throws on a malformed [json].
  factory SessionQueue.fromJson(Map<String, Object?> json) {
    List<String> strings(String key) => [
      for (final value in json[key] as List? ?? const []) value as String,
    ];
    return SessionQueue(
      followsLibrary: json['followsLibrary'] as bool? ?? true,
      order: strings('order'),
      shuffledOrder: strings('shuffledOrder'),
      playNext: strings('playNext'),
      anchorPath: json['anchorPath'] as String?,
      movedToQueue: strings('movedToQueue').toSet(),
    );
  }

  @override
  List<Object?> get props => [
    followsLibrary,
    order,
    shuffledOrder,
    playNext,
    anchorPath,
    movedToQueue,
  ];
}

/// What [SessionStore] restores: the player, and the queue when one was
/// saved.
class PlaybackSession extends Equatable {
  const PlaybackSession({required this.player, this.queue});

  final SessionPlayer player;
  final SessionQueue? queue;

  @override
  List<Object?> get props => [player, queue];
}
