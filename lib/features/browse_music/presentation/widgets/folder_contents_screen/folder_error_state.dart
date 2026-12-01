import 'package:flutter/material.dart';
import 'package:mechanix_music/l10n/music_localizations.dart';
import 'package:widgets/widgets.dart';

/// Shown when the open folder could not be listed, with a retry button.
class FolderErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const FolderErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            MechanixButton.outline(
              key: const ValueKey('browse_folder_retry'),
              size: ButtonSize.medium,
              labelText: Text(
                AppLocalizations.of(context)!.retry.toUpperCase(),
              ),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
