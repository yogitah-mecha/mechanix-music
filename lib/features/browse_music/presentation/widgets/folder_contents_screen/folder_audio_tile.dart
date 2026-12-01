import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mechanix_music/core/utils/app_logger.dart';
import 'package:mechanix_music/core/utils/icons.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_bloc.dart';
import 'package:mechanix_music/features/browse_music/data/models/file_system_entry.dart';
import 'package:mechanix_music/features/music/bloc/player/player_bloc.dart';
import 'package:mechanix_music/features/music/bloc/player/player_event.dart';
import 'package:mechanix_music/features/music/data/models/song_model.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_entry_tile.dart';
import 'package:mechanix_music/l10n/music_localizations.dart';
import 'package:path/path.dart' as p;

class FolderAudioTile extends StatelessWidget {
  final FileSystemEntry entry;

  const FolderAudioTile({super.key, required this.entry});

  /// Plays the file with all the audio files of the folder (not only the
  /// loaded pages) as the queue. The songs start as placeholders (file
  /// name); the player fills in their details from the library or the
  /// file's tags.
  Future<void> _playFile(BuildContext context) async {
    final bloc = context.read<BrowseFolderBloc>();
    final playback = context.read<PlaybackBloc>();
    final l10n = AppLocalizations.of(context)!;
    final folderName = bloc.state.folderName;

    final paths = await bloc.audioFiles();
    if (!paths.contains(entry.path)) paths.insert(0, entry.path);

    SongModel placeholder(String path) => SongModel(
      id: path,
      path: path,
      title: p.basenameWithoutExtension(path),
      artist: l10n.localFile,
      album: folderName,
    );

    final songs = [for (final path in paths) placeholder(path)];
    final selected = songs.firstWhere((song) => song.path == entry.path);

    AppLogger.i(
      'Folder Playback: playing ${selected.title} with ${songs.length} '
      'folder song(s)',
    );

    // Stays in the folder; the mini player shows the song.
    playback.add(PlaybackPlayFromSongs(selected, songs));
  }

  @override
  Widget build(BuildContext context) {
    return FolderEntryTile(
      entry: entry,
      leading: ImageIcon(
        const AssetImage(MusicIcons.musicNote),
        size: 24,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      onTap: () => _playFile(context),
    );
  }
}
