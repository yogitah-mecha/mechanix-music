import 'package:flutter_test/flutter_test.dart';
import 'package:mechanix_music/features/music/bloc/player/player_state.dart';
import 'package:mechanix_music/features/music/data/models/song_model.dart';

SongModel song(String id) =>
    SongModel(id: id, path: '/$id.mp3', title: 'Title $id', artist: 'a');

void main() {
  final list = List.generate(4, (i) => song('$i'));
  final order = [for (final s in list) s.path];
  final queued = song('queued');

  test('nothing playing: the whole order is to come', () {
    final queue = PlaybackState(order: order).queue;
    expect(queue.paths, order);
    expect(queue.currentIndex, -1);
  });

  test('played songs stay in the queue before the current one', () {
    final queue = PlaybackState(
      song: list[2],
      order: order,
      currentIndex: 2,
      playNext: [queued.path],
    ).queue;
    expect(queue.paths, [order[0], order[1], order[2], queued.path, order[3]]);
    expect(queue.currentIndex, 2);
  });

  test('while a "play next" song plays, the anchor counts as played', () {
    final queue = PlaybackState(
      song: queued,
      order: order,
      currentIndex: 1,
      anchorPath: list[1].path,
    ).queue;
    expect(queue.paths, [order[0], order[1], queued.path, order[2], order[3]]);
    expect(queue.currentIndex, 2);
  });

  test('a current song outside the order comes first', () {
    final queue = PlaybackState(
      song: queued,
      order: order,
      currentIndex: -1,
    ).queue;
    expect(queue.paths, [queued.path, ...order]);
    expect(queue.currentIndex, 0);
  });
}
