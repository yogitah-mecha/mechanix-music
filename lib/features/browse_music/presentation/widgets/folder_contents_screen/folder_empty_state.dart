import 'package:flutter/material.dart';
import 'package:mechanix_music/core/utils/icons.dart';
import 'package:mechanix_music/l10n/music_localizations.dart';

/// Shown when the open folder has no sub-folders or audio files.
class FolderEmptyState extends StatelessWidget {
  const FolderEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ImageIcon(
            const AssetImage(MusicIcons.folderIcon),
            size: 64,
            color: color,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noFilesFound,
            style: theme.textTheme.bodyLarge?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
