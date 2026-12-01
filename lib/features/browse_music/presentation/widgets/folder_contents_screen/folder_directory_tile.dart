import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mechanix_music/core/utils/icons.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_bloc.dart';
import 'package:mechanix_music/features/browse_music/bloc/browse_folder_event.dart';
import 'package:mechanix_music/features/browse_music/data/models/file_system_entry.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_entry_tile.dart';

/// A sub-folder of the open folder: opens it.
class FolderDirectoryTile extends StatelessWidget {
  final FileSystemEntry entry;

  const FolderDirectoryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FolderEntryTile(
      entry: entry,
      leading: ImageIcon(
        const AssetImage(MusicIcons.folderIcon),
        size: 24,
        color: colorScheme.onSurface,
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 24,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: () => context.read<BrowseFolderBloc>().add(
        BrowseFolderNavigate(entry.path),
      ),
    );
  }
}
