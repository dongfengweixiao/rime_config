import 'package:yaml/yaml.dart';

/// Metadata for a Rime input schema, parsed from `*.schema.yaml`.
class RimeSchemaInfo {
  const RimeSchemaInfo({
    required this.schemaId,
    required this.name,
    this.version,
    this.authors = const [],
    this.description,
  });

  /// Parse from the `schema:` node inside a `*.schema.yaml` file.
  factory RimeSchemaInfo.fromYaml(YamlMap map) {
    final authorsRaw = map['author'];
    final authors = <String>[];
    if (authorsRaw is YamlList) {
      for (final a in authorsRaw) {
        if (a is String) authors.add(a);
      }
    }

    return RimeSchemaInfo(
      schemaId: map['schema_id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      version: map['version']?.toString(),
      authors: authors,
      description: map['description'] as String?,
    );
  }

  /// Unique identifier (e.g. `melt_eng`).
  final String schemaId;

  /// Human-readable name (e.g. `Easy English Nano`).
  final String name;

  /// Version string (e.g. `2026-01-30`).
  final String? version;

  /// Author credits.
  final List<String> authors;

  /// Schema description.
  final String? description;

  /// One-line author summary for display.
  String get authorSummary => authors.join(', ');
}
