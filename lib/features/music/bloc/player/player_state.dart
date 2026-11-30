import 'package:equatable/equatable.dart';
import 'package:mechanix_music/core/utils/enums.dart';
import 'package:mechanix_music/features/music/data/models/song_model.dart';

/// The player and its queue. The queue holds song paths only (a whole
/// library is a few hundred KB of paths); the songs themselves are loaded
/// when needed (see `SongLookup`).
class PlaybackState extends Equatable {
  static const _unset = Object();

  final PlaybackStatus status;

  /// The song playing (or paused, or loading).
  final SongModel? song;

  /// The play order: the library in the All tracks sort, or a playlist,
  /// folder or search result.
  final List<String> order;

  /// Index of [song] in [order] (-1 when the song is not in it).
  final int currentIndex;
  final PlaybackErrorType? errorType;
  final Duration songDuration;

  /// What happens when a song ends.
  final RepeatMode repeatMode;

  /// Whether songs play in [shuffledOrder] instead of [order].
  final bool isShuffled;

  /// The paths of [order] in shuffled play order. Only used while
  /// [isShuffled] is true.
  final List<String> shuffledOrder;

  /// Songs the user chose to "play next", played before continuing the
  /// play order.
  final List<String> playNext;

  /// While a song from [playNext] plays, the path of the last song played
  /// from the play order (the place to continue from). Null otherwise.
  final String? anchorPath;

  /// Active sleep timer, if any.
  final SleepTimerOption? sleepTimer;

  /// Whether [order] is the library and follows its changes (false while a
  /// playlist, a folder or an edited queue is playing).
  final bool followsLibrary;

  /// Songs moved from the rest of the play order into [playNext], so they
  /// play once. Library updates keep them out of the order.
  final Set<String> movedToQueue;

  const PlaybackState({
    this.status = PlaybackStatus.initial,
    this.song,
    this.order = const [],
    this.currentIndex = 0,
    this.errorType,
    this.songDuration = Duration.zero,
    this.repeatMode = RepeatMode.off,
    this.isShuffled = false,
    this.shuffledOrder = const [],
    this.playNext = const [],
    this.anchorPath,
    this.sleepTimer,
    this.followsLibrary = true,
    this.movedToQueue = const {},
  });

  /// The order songs are played in: shuffled or not.
  List<String> get playOrder => isShuffled ? shuffledOrder : order;

  /// Position of the current song in [playOrder]. Matches [currentIndex]
  /// when not shuffled; looked up by path when shuffled.
  int get orderIndex {
    if (!isShuffled) return currentIndex;
    final path = anchorPath ?? song?.path;
    if (path == null) return 0;
    return shuffledOrder.indexOf(path);
  }

  /// The song that plays after the current one: the first "play next" song,
  /// otherwise [nextInOrder].
  String? get nextPath => playNext.isNotEmpty ? playNext.first : nextInOrder;

  /// The next song of the play order, if any. Wraps to the first song when
  /// [repeatMode] is [RepeatMode.all].
  String? get nextInOrder {
    final order = playOrder;
    if (order.isEmpty) return null;
    final index = orderIndex;
    if (index < order.length - 1) return order[index + 1];
    return repeatMode == RepeatMode.all ? order.first : null;
  }

  /// The song before the current one in [playOrder], if any.
  String? get previousPath {
    final index = orderIndex;
    return index > 0 ? playOrder[index - 1] : null;
  }

  bool get hasNext => nextPath != null;
  bool get hasPrevious => previousPath != null;

  /// Songs that will play after the current one: the "play next" songs,
  /// then the rest of the play order. When nothing is playing yet, the whole
  /// order.
  List<String> get upNext {
    final order = playOrder;
    if (song == null) return [...playNext, ...order];
    final index = orderIndex;
    final rest = index < 0 || index >= order.length
        ? order
        : order.sublist(index + 1);
    return [...playNext, ...rest];
  }

  /// The whole queue for "Playing next", so nothing disappears as songs
  /// play: the songs already played from the play order, the current song,
  /// the "play next" songs, then the rest of the order.
  ({List<String> paths, int currentIndex}) get queue {
    final order = playOrder;
    final current = song;
    if (current == null) {
      return (paths: [...playNext, ...order], currentIndex: -1);
    }
    final index = orderIndex;
    if (index < 0 || index >= order.length) {
      // The current song is not in the order (e.g. a folder song).
      return (paths: [current.path, ...playNext, ...order], currentIndex: 0);
    }
    // While a "play next" song plays, the order's song at [index] (the
    // anchor) was already played.
    final played = order.sublist(0, anchorPath != null ? index + 1 : index);
    return (
      paths: [
        ...played,
        current.path,
        ...playNext,
        ...order.sublist(index + 1),
      ],
      currentIndex: played.length,
    );
  }

  PlaybackState copyWith({
    PlaybackStatus? status,
    SongModel? song,
    List<String>? order,
    int? currentIndex,
    PlaybackErrorType? errorType,
    Duration? songDuration,
    RepeatMode? repeatMode,
    bool? isShuffled,
    List<String>? shuffledOrder,
    List<String>? playNext,
    Object? anchorPath = _unset,
    Object? sleepTimer = _unset,
    bool? followsLibrary,
    Set<String>? movedToQueue,
  }) => PlaybackState(
    status: status ?? this.status,
    song: song ?? this.song,
    order: order ?? this.order,
    currentIndex: currentIndex ?? this.currentIndex,
    errorType: errorType ?? this.errorType,
    songDuration: songDuration ?? this.songDuration,
    repeatMode: repeatMode ?? this.repeatMode,
    isShuffled: isShuffled ?? this.isShuffled,
    shuffledOrder: shuffledOrder ?? this.shuffledOrder,
    playNext: playNext ?? this.playNext,
    anchorPath: anchorPath == _unset ? this.anchorPath : anchorPath as String?,
    sleepTimer: sleepTimer == _unset
        ? this.sleepTimer
        : sleepTimer as SleepTimerOption?,
    followsLibrary: followsLibrary ?? this.followsLibrary,
    movedToQueue: movedToQueue ?? this.movedToQueue,
  );

  @override
  List<Object?> get props => [
    status,
    song,
    order,
    currentIndex,
    errorType,
    songDuration,
    repeatMode,
    isShuffled,
    shuffledOrder,
    playNext,
    anchorPath,
    sleepTimer,
    followsLibrary,
    movedToQueue,
  ];
}
