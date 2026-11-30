class AppAlreadyRunningException implements Exception {
  final String message;
  AppAlreadyRunningException([
    this.message = 'This app instance is already running.',
  ]);

  @override
  String toString() => message;
}

class PlaybackException implements Exception {
  final String message;
  PlaybackException([this.message = 'An unknown playback error occurred.']);

  @override
  String toString() => message;
}

class PlaybackFileNotFoundException extends PlaybackException {
  PlaybackFileNotFoundException([super.message = 'Playback file not found.']);
}

/// The library index could not be opened.
class LibraryOpenException implements Exception {
  final String message;
  LibraryOpenException([
    this.message = 'The music library could not be opened.',
  ]);

  @override
  String toString() => message;
}
