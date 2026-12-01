import 'package:flutter/material.dart';
import 'package:mechanix_music/core/utils/helper.dart';
import 'package:mechanix_music/features/browse_music/data/models/file_system_entry.dart';
import 'package:widgets/widgets.dart';

/// A row of the open folder: an icon, the name and the modified date.
class FolderEntryTile extends StatelessWidget {
  const FolderEntryTile({
    super.key,
    required this.entry,
    required this.leading,
    required this.onTap,
    this.trailing,
  });

  final FileSystemEntry entry;
  final Widget leading;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final trailing = this.trailing;

    return MechanixListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      leadingWidgets: [leading],
      label: Text(
        entry.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      supportingText: formatDate(
        entry.modifiedDate,
        locale: Localizations.localeOf(context).toString(),
      ),
      trailingWidgets: [?trailing],
      onTap: onTap,
    );
  }
}
