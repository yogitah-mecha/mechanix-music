import 'package:flutter/material.dart';
import 'package:mechanix_music/core/utils/browse_folder_options.dart';
import 'package:mechanix_music/features/browse_music/data/models/browse_folder_item.dart';
import 'package:mechanix_music/features/browse_music/data/repository/browse_repository.dart';
import 'package:mechanix_music/features/browse_music/data/repository/browse_repository_impl.dart';
import 'package:mechanix_music/features/browse_music/presentation/screens/folder_contents_screen.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/browse_folder_tile.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/browse_section_header.dart';
import 'package:mechanix_music/l10n/music_localizations.dart';

class BrowseMusic extends StatefulWidget {
  const BrowseMusic({super.key});

  @override
  State<BrowseMusic> createState() => _BrowseMusicState();
}

class _BrowseMusicState extends State<BrowseMusic> {
  final BrowseRepository _repository = BrowseRepositoryImpl();

  List<BrowseFolderItem> _drives = const [];

  @override
  void initState() {
    super.initState();
    _loadDrives();
  }

  Future<void> _loadDrives() async {
    final drives = await _repository.getMountedDrives();
    if (mounted) {
      setState(() => _drives = drives);
    }
  }

  void _onFolderTap(BrowseFolderItem item, {String? title}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FolderContentsScreen(
          initialPath: item.path,
          folderName: title ?? item.title,
        ),
      ),
    );
  }

  Widget _driveTile(BrowseFolderItem drive, AppLocalizations localizations) {
    // The repository names the root in English; show it localised.
    final title = drive.path == '/' ? localizations.rootDrive : drive.title;
    return BrowseFolderTile(
      icon: drive.icon,
      title: title,
      onTap: () => _onFolderTap(drive, title: title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final quickAccessFolders = buildBrowseFolderOptions(localizations);

    return ListView(
      key: const ValueKey('browse_music_list'),
      padding: EdgeInsets.zero,
      children: [
        // Quick-access folders
        for (final folder in quickAccessFolders)
          BrowseFolderTile(
            icon: folder.icon,
            title: folder.title,
            onTap: () => _onFolderTap(folder),
          ),

        // Hard Drive section
        if (_drives.isNotEmpty) ...[
          BrowseSectionHeader(title: localizations.hardDrive),
          for (final drive in _drives) _driveTile(drive, localizations),
        ],
      ],
    );
  }
}
