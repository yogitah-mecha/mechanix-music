/// Events for the folder contents browser bloc.
sealed class BrowseFolderEvent {
  const BrowseFolderEvent();
}

/// Load the initial page of entries for the directory.
class BrowseFolderLoad extends BrowseFolderEvent {
  const BrowseFolderLoad();
}

/// Load the next page of entries (pagination).
class BrowseFolderLoadMore extends BrowseFolderEvent {
  const BrowseFolderLoadMore();
}

/// Navigate to a different directory path.
class BrowseFolderNavigate extends BrowseFolderEvent {
  final String path;
  const BrowseFolderNavigate(this.path);
}
