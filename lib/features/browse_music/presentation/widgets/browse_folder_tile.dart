import 'package:flutter/material.dart';
import 'package:widgets/widgets.dart';

/// A quick-access folder or drive of the Browse tab.
class BrowseFolderTile extends StatelessWidget {
  const BrowseFolderTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MechanixListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      leadingWidgets: [Icon(icon, size: 24, color: colorScheme.onSurface)],
      label: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      trailingWidgets: [
        Icon(
          Icons.chevron_right,
          size: 24,
          color: colorScheme.onSurfaceVariant,
        ),
      ],
      onTap: onTap,
    );
  }
}
