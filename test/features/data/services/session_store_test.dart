import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mechanix_music/core/utils/enums.dart';
import 'package:mechanix_music/features/music/data/models/playback_session.dart';
import 'package:mechanix_music/features/music/data/services/session_store.dart';

void main() {
  late Directory dir;
  late SessionStore store;
  late String playerPath;
  late String queuePath;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('session_store_test_');
    playerPath = '${dir.path}/music/session.json';
    queuePath = '${dir.path}/music/session_queue.json';
    store = SessionStore(playerPath: playerPath, queuePath: queuePath);
  });

  tearDown(() => dir.delete(recursive: true));

  const player = SessionPlayer(
    songPath: '/m/b.mp3',
    position: Duration(seconds: 83),
    repeatMode: RepeatMode.all,
    isShuffled: true,
  );
  const queue = SessionQueue(
    followsLibrary: false,
    order: ['/m/a.mp3', '/m/b.mp3', '/m/c.mp3'],
    shuffledOrder: ['/m/c.mp3', '/m/b.mp3', '/m/a.mp3'],
    playNext: ['/m/x.mp3'],
    anchorPath: '/m/a.mp3',
    movedToQueue: {'/m/x.mp3'},
  );

  test('nothing saved: no session', () async {
    expect(await store.load(), isNull);
  });

  test('saves and loads the player and the queue', () async {
    await store.savePlayer(player);
    await store.saveQueue(queue);

    expect(
      await store.load(),
      const PlaybackSession(player: player, queue: queue),
    );
  });

  test('a player without a queue loads without one', () async {
    await store.savePlayer(player);

    expect(await store.load(), const PlaybackSession(player: player));
  });

  test('leaves no temporary file behind', () async {
    await store.savePlayer(player);
    await store.saveQueue(queue);

    expect(File('$playerPath.tmp').existsSync(), isFalse);
    expect(File('$queuePath.tmp').existsSync(), isFalse);
  });

  test('the last of quick saves wins', () async {
    await Future.wait([
      for (var s = 1; s <= 5; s++)
        store.savePlayer(SessionPlayer(position: Duration(seconds: s))),
    ]);

    final session = await store.load();
    expect(session!.player.position, const Duration(seconds: 5));
  });

  test('a damaged file is ignored', () async {
    await store.savePlayer(player);
    await File(playerPath).writeAsString('{"version": 1, "song');

    expect(await store.load(), isNull);
  });

  test('a file of another version is ignored', () async {
    await store.savePlayer(player);
    final json = jsonDecode(await File(playerPath).readAsString()) as Map;
    await File(playerPath).writeAsString(jsonEncode({...json, 'version': 99}));

    expect(await store.load(), isNull);
  });

  test('a damaged queue keeps the player', () async {
    await store.savePlayer(player);
    await store.saveQueue(queue);
    await File(queuePath).writeAsString('not json');

    expect(await store.load(), const PlaybackSession(player: player));
  });
}
