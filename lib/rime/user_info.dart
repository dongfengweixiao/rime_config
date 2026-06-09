import 'package:librime/librime_dart.dart';

/// Parsed content of Rime's `user.yaml` (the `var` section),
/// read via librime's user config accessor.
class UserInfo {
  UserInfo({
    required this.lastBuildTime,
    required this.previouslySelectedSchema,
    required this.schemaAccessTime,
  });

  /// Read user info from librime's user config accessor.
  factory UserInfo.fromRimeConfig(RimeConfigAccessor config) {
    final lastBuildTime = config.getInt('var/last_build_time') ?? 0;
    final previouslySelectedSchema =
        config.getString('var/previously_selected_schema') ?? '';

    // Iterate the schema_access_time map to collect schema → timestamp pairs.
    final schemaAccessTimeRaw = config.getMap('var/schema_access_time');
    final schemaAccessTime = <String, int>{};
    for (final entry in schemaAccessTimeRaw.entries) {
      final value = config.getInt('var/schema_access_time/${entry.key}');
      if (value != null) {
        schemaAccessTime[entry.key] = value;
      }
    }

    return UserInfo(
      lastBuildTime: lastBuildTime,
      previouslySelectedSchema: previouslySelectedSchema,
      schemaAccessTime: schemaAccessTime,
    );
  }

  /// Last deployment timestamp (Unix seconds).
  final int lastBuildTime;

  /// The schema that was last selected.
  final String previouslySelectedSchema;

  /// Schema access times: schema name → Unix timestamp.
  final Map<String, int> schemaAccessTime;
}
