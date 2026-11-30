import 'package:equatable/equatable.dart';
import 'package:mechanix_music/core/utils/enums.dart';
import 'package:mechanix_music/features/music/data/models/playlist.dart';

class PlaylistState extends Equatable {
  const PlaylistState({
    this.isLoading = true,
    this.playlists = const [],
    this.loadFailed = false,
    this.error,
  });

  final bool isLoading;

  /// The last load failed; the tab offers a retry.
  final bool loadFailed;

  /// The last change that failed, shown once; cleared by the next state.
  final PlaylistErrorType? error;

  /// All playlists, oldest first.
  final List<Playlist> playlists;

  Playlist? byId(String id) {
    for (final playlist in playlists) {
      if (playlist.id == id) return playlist;
    }
    return null;
  }

  /// Whether another playlist than [exceptId] is called [name] (trimmed,
  /// ignoring case). Includes Favourites.
  bool isNameTaken(String name, {String? exceptId}) {
    final wanted = name.trim().toLowerCase();
    return playlists.any(
      (p) => p.id != exceptId && p.name.trim().toLowerCase() == wanted,
    );
  }

  /// Clears [error] unless one is given.
  PlaylistState copyWith({
    bool? isLoading,
    List<Playlist>? playlists,
    bool? loadFailed,
    PlaylistErrorType? error,
  }) => PlaylistState(
    isLoading: isLoading ?? this.isLoading,
    playlists: playlists ?? this.playlists,
    loadFailed: loadFailed ?? this.loadFailed,
    error: error,
  );

  @override
  List<Object?> get props => [isLoading, playlists, loadFailed, error];
}
