import 'dart:io';

import 'package:path/path.dart' as p;

/// Supported Rime input method frameworks on Linux.
enum RimeFramework {
  ibus(
    displayName: 'IBus',
    configSubpath: '.config/ibus/rime',
  ),
  fcitx4(
    displayName: 'Fcitx4',
    configSubpath: '.config/fcitx/rime',
  ),
  fcitx5(
    displayName: 'Fcitx5',
    configSubpath: '.local/share/fcitx5/rime',
  );

  const RimeFramework({
    required this.displayName,
    required this.configSubpath,
  });

  /// Human-readable name for display in the UI.
  final String displayName;

  /// Path segment relative to the user's home directory.
  final String configSubpath;

  /// Returns the absolute configuration directory path.
  String get configPath => p.join(Platform.environment['HOME'] ?? '', configSubpath);

  /// Whether this framework's configuration directory exists on disk.
  bool get isInstalled => Directory(configPath).existsSync();

  /// Returns all frameworks whose configuration directories exist.
  static List<RimeFramework> get installed =>
      RimeFramework.values.where((f) => f.isInstalled).toList();
}
