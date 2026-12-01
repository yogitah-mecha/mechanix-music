import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mechanix_music/core/utils/icons.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_bloc.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_event.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_state.dart';
import 'package:mechanix_music/features/browse_music/data/repository/browse_repository_impl.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/breadcrumbs_header.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_content_body.dart';
import 'package:mechanix_music/features/music/bloc/player/player_bloc.dart';
import 'package:mechanix_music/features/music/bloc/player/player_state.dart';
import 'package:mechanix_music/features/music/presentation/widgets/music/music_mini_player.dart';
import 'package:path/path.dart' as p;
import 'package:widgets/widgets.dart';

/// A folder opened from the Browse tab: the breadcrumb path (in the app
/// bar) and its sub-folders and audio files. Back goes up a folder, then
/// back to the Browse tab. The mini player shows the song that is playing;
/// tapping it opens the player.
class FolderContentsScreen extends StatefulWidget {
  final String initialPath;
  final String folderName;

  const FolderContentsScreen({
    super.key,
    required this.initialPath,
    required this.folderName,
  });

  @override
  State<FolderContentsScreen> createState() => _FolderContentsScreenState();
}

class _FolderContentsScreenState extends State<FolderContentsScreen> {
  late final BrowseFolderBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = BrowseFolderBloc(
      repository: BrowseRepositoryImpl(),
      directoryPath: widget.initialPath,
      folderName: widget.folderName,
    )..add(const BrowseFolderLoad());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  /// Goes up a folder, or back to the Browse tab from the opened folder.
  void _back(BrowseFolderState state) {
    if (state.directoryPath == widget.initialPath) {
      Navigator.pop(context);
    } else {
      _bloc.add(BrowseFolderNavigate(p.dirname(state.directoryPath)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider<BrowseFolderBloc>.value(
      value: _bloc,
      child: BlocBuilder<BrowseFolderBloc, BrowseFolderState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: theme.colorScheme.surfaceContainerLowest,
            appBar: MechanixAppBar.small(
              primary: false,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              leading: MechanixIconButton.standard(
                key: const ValueKey('browse_folder_back_button'),
                type: IconButtonType.rounded,
                icon: Image.asset(
                  MusicIcons.backIcon,
                  color: theme.colorScheme.onSurface,
                  width: 24,
                  height: 24,
                ),
                onPressed: () => _back(state),
              ),
              title: BreadcrumbsHeader(
                key: const ValueKey('browse_folder_title'),
                currentPath: state.directoryPath,
                initialPath: widget.initialPath,
                rootTitle: widget.folderName,
                onNavigate: (newPath) {
                  _bloc.add(BrowseFolderNavigate(newPath));
                },
                onPop: () => Navigator.pop(context),
              ),
            ),
            body: FolderContentsBody(state: state),
            bottomNavigationBar:
                BlocSelector<PlaybackBloc, PlaybackState, bool>(
                  selector: (playback) => playback.song != null,
                  builder: (context, hasSong) => hasSong
                      ? const MusicMiniPlayer()
                      : const SizedBox.shrink(),
                ),
          );
        },
      ),
    );
  }
}
