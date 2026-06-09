import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:safe_change_notifier/safe_change_notifier.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

import '../common/logging.dart';
import 'rime_model.dart';
import 'rime_schema_info.dart';

/// Shared data directory constant — same value used in [RimeModel.loadConfig].
const _sharedDataDir = '/usr/share/rime-data';

/// Manages the Rime default configuration (`default.yaml` / `default.custom.yaml`).
///
/// Reads the **compiled** value via librime (merged `default.yaml` +
/// `default.custom.yaml`), reads the **upstream default** from
/// `/usr/share/rime-data/default.yaml`, and writes user customizations
/// directly to `default.custom.yaml` in the user data directory.
///
/// When writing, [YamlEditor] is used so that only the targeted field is
/// modified — all other content (including comments and sibling keys) is
/// preserved.
class DefaultConfigModel extends SafeChangeNotifier {
  DefaultConfigModel({required RimeModel rimeModel}) : _rimeModel = rimeModel;

  final RimeModel _rimeModel;

  // ---------------------------------------------------------------------------
  // State: page_size
  // ---------------------------------------------------------------------------

  int? _compiledPageSize;
  int? _defaultPageSize;

  int? get compiledPageSize => _compiledPageSize;
  int? get defaultPageSize => _defaultPageSize;

  bool get isPageSizeCustomized =>
      _compiledPageSize != null &&
      _defaultPageSize != null &&
      _compiledPageSize != _defaultPageSize;

  // ---------------------------------------------------------------------------
  // State: __include
  // ---------------------------------------------------------------------------

  List<String> _availableIncludes = [];
  String? _customInclude;

  List<String> get availableIncludes => _availableIncludes;
  String? get customInclude => _customInclude;

  String? get selectedIncludeId {
    final v = _customInclude;
    if (v == null || v.isEmpty) return null;
    return v.endsWith(':/') ? v.substring(0, v.length - 2) : v;
  }

  // ---------------------------------------------------------------------------
  // State: schema_list
  // ---------------------------------------------------------------------------

  List<RimeSchemaInfo> _availableSchemas = [];
  List<String> _selectedSchemaIds = [];

  List<RimeSchemaInfo> get availableSchemas => _availableSchemas;
  List<String> get selectedSchemaIds => _selectedSchemaIds;

  /// Look up schema metadata by [schemaId].
  RimeSchemaInfo? schemaById(String schemaId) {
    for (final s in _availableSchemas) {
      if (s.schemaId == schemaId) return s;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Common state
  // ---------------------------------------------------------------------------

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  /// Load compiled, default, include, and schema-list values.
  Future<void> loadDefaultConfig() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      if (!_rimeModel.hasLibrime) {
        await _rimeModel.loadConfig();
      }

      _compiledPageSize = _readCompiledPageSize();
      _defaultPageSize = _readDefaultPageSize();
      _availableIncludes = await _scanAvailableIncludes();
      _customInclude = _readCustomInclude();
      _availableSchemas = await _scanAvailableSchemas();
      _selectedSchemaIds = _readSelectedSchemaIds();
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Writing: page_size
  // ---------------------------------------------------------------------------

  Future<void> setPageSize(int value) async {
    if (value == _compiledPageSize) return;
    await _writeCustomYaml(pageSize: value);
    _compiledPageSize = value;
    notifyListeners();
  }

  Future<void> resetPageSize() async {
    if (_defaultPageSize == null) return;
    await _writeCustomYaml(pageSize: _defaultPageSize!);
    _compiledPageSize = _defaultPageSize;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Writing: __include
  // ---------------------------------------------------------------------------

  Future<void> setInclude(String? configId) async {
    final newValue = (configId != null) ? '$configId:/' : null;
    if (newValue == _customInclude) return;
    await _writeCustomYaml(include: newValue);
    _customInclude = newValue;
    // Refresh schema list — the include source may have changed.
    _selectedSchemaIds = _readSelectedSchemaIds();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Writing: schema_list
  // ---------------------------------------------------------------------------

  /// Append a schema to the end of the selected list.
  Future<void> addSchema(String schemaId) async {
    if (_selectedSchemaIds.contains(schemaId)) return;
    _selectedSchemaIds = [..._selectedSchemaIds, schemaId];
    await _writeCustomYaml(schemaList: _selectedSchemaIds);
    notifyListeners();
  }

  /// Remove a schema from the selected list.
  Future<void> removeSchema(String schemaId) async {
    _selectedSchemaIds = _selectedSchemaIds.where((id) => id != schemaId).toList();
    await _writeCustomYaml(schemaList: _selectedSchemaIds);
    notifyListeners();
  }

  /// Reset the schema_list: remove it from `default.custom.yaml` so the
  /// upstream (included or default) value takes effect.
  Future<void> resetSchemaList() async {
    await _writeCustomYaml(schemaList: []);
    _selectedSchemaIds = _readSelectedSchemaIds();
    notifyListeners();
  }

  /// Move a schema from [oldIndex] to [newIndex] in the selected list.
  Future<void> reorderSchema(int oldIndex, int newIndex) async {
    final list = [..._selectedSchemaIds];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    _selectedSchemaIds = list;
    await _writeCustomYaml(schemaList: _selectedSchemaIds);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Internal: reading
  // ---------------------------------------------------------------------------

  int? _readCompiledPageSize() {
    final rime = _rimeModel.rimeApi;
    if (rime == null) return null;

    final config = rime.configOpen('default');
    if (config == null) return null;

    try {
      return config.getInt('menu/page_size');
    } finally {
      config.close();
    }
  }

  int? _readDefaultPageSize() {
    final file = File(p.join(_sharedDataDir, 'default.yaml'));
    if (!file.existsSync()) return null;

    try {
      final doc = loadYaml(file.readAsStringSync());
      if (doc is YamlMap && doc['menu'] is YamlMap) {
        final val = (doc['menu'] as YamlMap)['page_size'];
        return val is int ? val : null;
      }
    } on Exception catch (e, s) {
      printMessageInDebugMode('Failed to parse default.yaml', trace: s);
    }
    return null;
  }

  Future<List<String>> _scanAvailableIncludes() async {
    final configs = <String>{};

    for (final dir in [Directory(_sharedDataDir), Directory(_rimeModel.configPath)]) {
      if (!dir.existsSync()) continue;
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        if (!entity.path.endsWith('.yaml')) continue;
        if (entity.path.endsWith('.custom.yaml')) continue;
        if (entity.path.endsWith('.schema.yaml')) continue;

        final name = p.basenameWithoutExtension(entity.path);
        try {
          final doc = loadYaml(entity.readAsStringSync());
          if (doc is YamlMap && doc.containsKey('config_version')) {
            configs.add(name);
          }
        } on Exception catch (_) {}
      }
    }

    return configs.toList()..sort();
  }

  String? _readCustomInclude() {
    final file = File(p.join(_rimeModel.configPath, 'default.custom.yaml'));
    if (!file.existsSync()) return null;

    try {
      final doc = loadYaml(file.readAsStringSync());
      if (doc is YamlMap) {
        final patch = doc['patch'];
        if (patch is YamlMap) {
          final val = patch['__include'];
          if (val is String && val.isNotEmpty) return val;
        }
      }
    } on Exception catch (_) {}
    return null;
  }

  /// Scan `*.schema.yaml` files and parse their `schema:` section.
  Future<List<RimeSchemaInfo>> _scanAvailableSchemas() async {
    final schemas = <String, RimeSchemaInfo>{};

    for (final dir in [Directory(_sharedDataDir), Directory(_rimeModel.configPath)]) {
      if (!dir.existsSync()) continue;
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        if (!entity.path.endsWith('.schema.yaml')) continue;

        try {
          final doc = loadYaml(entity.readAsStringSync());
          if (doc is YamlMap) {
            final schemaNode = doc['schema'];
            if (schemaNode is YamlMap) {
              final info = RimeSchemaInfo.fromYaml(schemaNode);
              if (info.schemaId.isNotEmpty) {
                schemas[info.schemaId] = info;
              }
            }
          }
        } on Exception catch (_) {}
      }
    }

    final list = schemas.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Read the schema_list to display, with priority:
  /// 1. `patch.schema_list` from `default.custom.yaml` (highest)
  /// 2. `schema_list` from the included config's yaml file
  /// 3. `schema_list` from `/usr/share/rime-data/default.yaml` (fallback)
  List<String> _readSelectedSchemaIds() {
    // Priority 1: default.custom.yaml → patch.schema_list
    final customList = _readSchemaListFromYaml(
      File(p.join(_rimeModel.configPath, 'default.custom.yaml')),
      path: ['patch', 'schema_list'],
    );
    if (customList != null) return customList;

    // Priority 2: included config file → schema_list
    final includeId = _customInclude;
    if (includeId != null && includeId.isNotEmpty) {
      final configName = includeId.endsWith(':/')
          ? includeId.substring(0, includeId.length - 2)
          : includeId;
      // Look in user data dir first, then shared data dir.
      for (final dir in [_rimeModel.configPath, _sharedDataDir]) {
        final includedList = _readSchemaListFromYaml(
          File(p.join(dir, '$configName.yaml')),
          path: ['schema_list'],
        );
        if (includedList != null) return includedList;
      }
    }

    // Priority 3: shared default.yaml → schema_list
    final defaultList = _readSchemaListFromYaml(
      File(p.join(_sharedDataDir, 'default.yaml')),
      path: ['schema_list'],
    );
    return defaultList ?? [];
  }

  /// Parse a YAML file and extract a schema_list at [path].
  /// Returns `null` if the file doesn't exist, can't be parsed, or the list
  /// is absent/empty. Returns the list of schema IDs on success.
  static List<String>? _readSchemaListFromYaml(
    File file, {
    required List<String> path,
  }) {
    if (!file.existsSync()) return null;

    try {
      final doc = loadYaml(file.readAsStringSync());
      dynamic current = doc;
      for (final key in path) {
        if (current is! YamlMap) return null;
        current = current[key];
      }
      if (current is YamlList && current.isNotEmpty) {
        return current
            .whereType<YamlMap>()
            .map((m) => m['schema'] as String?)
            .whereType<String>()
            .toList();
      }
    } on Exception catch (_) {}
    return null;
  }

  // ---------------------------------------------------------------------------
  // Internal: writing (preserves existing file content via yaml_edit)
  // ---------------------------------------------------------------------------

  /// Edit `default.custom.yaml` in place.
  ///
  /// At most one of the named parameters should be non-null per call.
  Future<void> _writeCustomYaml({
    int? pageSize,
    String? include,
    List<String>? schemaList,
  }) async {
    final filePath = p.join(_rimeModel.configPath, 'default.custom.yaml');
    final file = File(filePath);

    String content;
    if (file.existsSync()) {
      content = await file.readAsString();
    } else {
      content = 'patch:\n';
    }

    final editor = YamlEditor(content);

    if (pageSize != null) {
      _applyPageSize(editor, pageSize);
    } else if (include != null) {
      _applyInclude(editor, include);
    } else if (schemaList != null) {
      _applySchemaList(editor, schemaList);
    }

    await file.writeAsString(editor.toString());
  }

  void _applyPageSize(YamlEditor editor, int pageSize) {
    if (pageSize == _defaultPageSize) {
      editor.remove(['patch', 'menu', 'page_size']);
      _removeEmptyAncestors(editor, ['patch', 'menu']);
    } else {
      _ensureMapAtPath(editor, ['patch', 'menu']);
      editor.update(['patch', 'menu', 'page_size'], pageSize);
    }
  }

  void _applyInclude(YamlEditor editor, String? include) {
    _ensureMapAtPath(editor, ['patch']);
    if (include != null && include.isNotEmpty) {
      editor.update(['patch', '__include'], include);
    } else {
      editor.remove(['patch', '__include']);
    }
  }

  void _applySchemaList(YamlEditor editor, List<String> schemaIds) {
    _ensureMapAtPath(editor, ['patch']);
    if (schemaIds.isEmpty) {
      editor.remove(['patch', 'schema_list']);
    } else {
      final list = schemaIds
          .map((id) => <String, Object?>{'schema': id})
          .toList();
      editor.update(
        ['patch', 'schema_list'],
        wrapAsYamlNode(list, collectionStyle: CollectionStyle.BLOCK),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Internal: yaml_edit helpers
  // ---------------------------------------------------------------------------

  static void _ensureMapAtPath(YamlEditor editor, List<Object> path) {
    for (var i = 1; i <= path.length; i++) {
      final subPath = path.sublist(0, i);
      try {
        final node = editor.parseAt(subPath);
        if (node.value == null) {
          editor.update(
            subPath,
            wrapAsYamlNode(
              <String, Object?>{},
              collectionStyle: CollectionStyle.BLOCK,
            ),
          );
        }
      } on Object {
        editor.update(
          subPath,
          wrapAsYamlNode(
            <String, Object?>{},
            collectionStyle: CollectionStyle.BLOCK,
          ),
        );
      }
    }
  }

  static void _removeEmptyAncestors(YamlEditor editor, List<Object> path) {
    for (var i = path.length; i >= 1; i--) {
      final subPath = path.sublist(0, i);
      try {
        final node = editor.parseAt(subPath);
        if (node is YamlMap && node.isEmpty) {
          editor.remove(subPath);
        }
      } on Object {
        break;
      }
    }
  }
}
