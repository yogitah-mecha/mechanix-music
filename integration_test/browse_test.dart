import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mechanix_music/features/browse_music/presentation/screens/folder_contents_screen.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/browse_folder_tile.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_audio_tile.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_content_body.dart';
import 'package:mechanix_music/features/browse_music/presentation/widgets/folder_contents_screen/folder_directory_tile.dart';
import 'package:mechanix_music/features/music/presentation/widgets/music/music_mini_player.dart';

import 'test_helper.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Scoped finders: the same texts also appear elsewhere (e.g. the
  // navigation bar labels, the Browse list under the folder screen).
  final tabTitle = find.byKey(const ValueKey('music_app_bar_title'));
  final breadcrumb = find.byKey(const ValueKey('browse_folder_title'));
  final backButton = find.byKey(const ValueKey('browse_folder_back_button'));
  final folderScreen = find.byType(FolderContentsScreen);

  Finder inBreadcrumb(String text) =>
      find.descendant(of: breadcrumb, matching: find.text(text));

  /// Waits until the open folder has finished loading.
  Future<void> waitForFolder(WidgetTester tester, String reason) =>
      TestHelper.pumpUntil(
        tester,
        () =>
            folderScreen.evaluate().isNotEmpty &&
            find
                .descendant(
                  of: find.byType(FolderContentsBody),
                  matching: find.byType(CircularProgressIndicator),
                )
                .evaluate()
                .isEmpty,
        reason: reason,
      );

  Future<void> openHome(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(BrowseFolderTile),
        matching: find.text('Home'),
      ),
    );
    await waitForFolder(tester, 'Home to open');
  }

  group('Browse tab', () {
    testWidgets('full browse flow', (tester) async {
      // ── Launch & open the Browse tab ──────────────────────────────────
      await TestHelper.launchApp(tester);
      await TestHelper.openBrowse(tester);

      // The key is on the title Text itself.
      expect(tester.widget<Text>(tabTitle).data, 'Browse music folders');
      for (final name in ['Home', 'Recents', 'Downloads', 'Documents']) {
        expect(
          find.descendant(
            of: find.byType(BrowseFolderTile),
            matching: find.text(name),
          ),
          findsOneWidget,
          reason: '$name shortcut',
        );
      }

      // ── Open Home: breadcrumb in the app bar ───────────────────────────
      await openHome(tester);
      expect(folderScreen, findsOneWidget);
      expect(inBreadcrumb('Browse music'), findsOneWidget);
      expect(inBreadcrumb('Home'), findsOneWidget);
      expect(backButton, findsOneWidget);

      // ── Into a sub-folder and back up ──────────────────────────────────
      final dirTiles = find.byType(FolderDirectoryTile);
      if (dirTiles.evaluate().isNotEmpty) {
        final dirName = tester
            .widget<FolderDirectoryTile>(dirTiles.first)
            .entry
            .name;

        await tester.tap(dirTiles.first);
        await TestHelper.pumpUntil(
          tester,
          () => inBreadcrumb(dirName).evaluate().isNotEmpty,
          reason: 'sub-folder $dirName to open',
        );
        await waitForFolder(tester, 'sub-folder to load');

        // Back goes up one folder, not out of the screen.
        await tester.tap(backButton);
        await TestHelper.pumpUntil(
          tester,
          () => inBreadcrumb(dirName).evaluate().isEmpty,
          reason: 'back up to Home',
        );
        expect(folderScreen, findsOneWidget);
        expect(inBreadcrumb('Home'), findsOneWidget);
      }

      // ── Playing a file keeps the folder open, with the mini player ─────
      final audioTiles = find.byType(FolderAudioTile);
      if (audioTiles.evaluate().isNotEmpty) {
        await tester.tap(audioTiles.first);
        await TestHelper.pumpUntil(
          tester,
          () => find
              .descendant(
                of: folderScreen,
                matching: find.byType(MusicMiniPlayer),
              )
              .evaluate()
              .isNotEmpty,
          reason: 'mini player to appear',
        );
        expect(folderScreen, findsOneWidget);
      }

      // ── Back at the opened folder returns to the Browse tab ────────────
      await tester.tap(backButton);
      await TestHelper.pumpUntil(
        tester,
        () => folderScreen.evaluate().isEmpty,
        reason: 'back to the Browse tab',
      );
      expect(find.byKey(const ValueKey('browse_music_list')), findsOneWidget);
    });
  });
}
