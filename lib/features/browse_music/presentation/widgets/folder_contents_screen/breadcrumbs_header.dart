import 'package:flutter/material.dart';
import 'package:mechanix_music/l10n/music_localizations.dart';
import 'package:path/path.dart' as p;

/// "Browse music / Home / Albums": the path from the Browse tab to the open
/// folder, shown as the folder screen's app bar title. Tapping a segment
/// goes back to it; the open folder is kept in view.
class BreadcrumbsHeader extends StatefulWidget {
  final String currentPath;
  final String initialPath;
  final String rootTitle;
  final ValueChanged<String> onNavigate;
  final VoidCallback onPop;

  const BreadcrumbsHeader({
    super.key,
    required this.currentPath,
    required this.initialPath,
    required this.rootTitle,
    required this.onNavigate,
    required this.onPop,
  });

  @override
  State<BreadcrumbsHeader> createState() => _BreadcrumbsHeaderState();
}

class _BreadcrumbsHeaderState extends State<BreadcrumbsHeader> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _showOpenFolder();
  }

  @override
  void didUpdateWidget(covariant BreadcrumbsHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPath != widget.currentPath) _showOpenFolder();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls to the end after layout, so the open folder (the last
  /// segment) is visible when the path is wider than the app bar.
  void _showOpenFolder() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final browseMusicText = localizations!.browseMusicBreadcrumb;
    final rootText = localizations.root;

    final segments = <({String name, String path})>[];
    segments.add((name: browseMusicText, path: 'pop'));

    if (widget.currentPath.startsWith(widget.initialPath)) {
      final relative = widget.currentPath.substring(widget.initialPath.length);
      final parts = relative.split('/').where((s) => s.isNotEmpty).toList();

      segments.add((name: widget.rootTitle, path: widget.initialPath));

      String current = widget.initialPath;
      for (final part in parts) {
        current = p.join(current, part);
        segments.add((name: part, path: current));
      }
    } else {
      segments.add((name: rootText, path: '/'));
      if (widget.currentPath != '/') {
        final parts = widget.currentPath
            .split('/')
            .where((s) => s.isNotEmpty)
            .toList();
        String current = '';
        for (final part in parts) {
          current += '/$part';
          segments.add((name: part, path: current));
        }
      }
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(segments.length, (index) {
          final segment = segments[index];
          final isLast = index == segments.length - 1;
          final style = theme.textTheme.titleLarge?.copyWith(
            color: isLast
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
            fontWeight: isLast ? FontWeight.w500 : FontWeight.w400,
          );

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: isLast
                    ? null
                    : () {
                        if (segment.path == 'pop') {
                          widget.onPop();
                        } else {
                          widget.onNavigate(segment.path);
                        }
                      },
                child: Text(segment.name, style: style),
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '/',
                    style: style?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}
