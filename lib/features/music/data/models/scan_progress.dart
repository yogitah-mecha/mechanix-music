import 'package:equatable/equatable.dart';

/// Files scanned so far by a library sync.
class ScanProgress extends Equatable {
  const ScanProgress({required this.done, required this.total});

  final int done;
  final int total;

  double get fraction => total == 0 ? 0 : done / total;

  @override
  List<Object?> get props => [done, total];
}
