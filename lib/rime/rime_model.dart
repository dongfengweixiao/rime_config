import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:librime/librime_dart.dart';
import 'package:safe_change_notifier/safe_change_notifier.dart';

import '../common/logging.dart';
import '../settings/shared_preferences_keys.dart';
import '../settings/settings_service.dart';
import 'installation_info.dart';
import 'rime_framework.dart';
import 'user_info.dart';

/// Manages the currently selected Rime input method framework
/// and loads configuration data via the librime FFI API.
class RimeModel extends SafeChangeNotifier {
  RimeModel({required SettingsService service}) : _service = service {
    _propertiesChangedSub ??= _service.propertiesChanged.listen(
      (_) => notifyListeners(),
    );
  }

  final SettingsService _service;
  StreamSubscription<bool>? _propertiesChangedSub;

  RimeApi? _rimeApi;
  bool _disposed = false;

  /// Expose the librime API for read-only config access by dependent models.
  RimeApi? get rimeApi => _rimeApi;

  // ---------------------------------------------------------------------------
  // Framework selection
  // ---------------------------------------------------------------------------

  /// All frameworks detected on the current system.
  List<RimeFramework> get installedFrameworks => RimeFramework.installed;

  /// Whether at least one framework is installed.
  bool get hasInstalledFramework => installedFrameworks.isNotEmpty;

  /// Whether librime is available on the system.
  bool get hasLibrime => _rimeApi != null;

  /// The currently selected framework, persisted across sessions.
  RimeFramework get currentFramework {
    final savedName = _service.getString(SPKeys.rimeFramework);
    if (savedName != null) {
      final saved = RimeFramework.values.where(
        (f) => f.name == savedName,
      );
      if (saved.isNotEmpty && saved.first.isInstalled) {
        return saved.first;
      }
    }
    final installed = installedFrameworks;
    if (installed.isNotEmpty) {
      return installed.first;
    }
    return RimeFramework.ibus;
  }

  /// Switch to a different framework and persist the choice.
  void setFramework(RimeFramework framework) {
    if (framework == currentFramework) return;
    _service.setValue(SPKeys.rimeFramework, framework.name);
    _installationInfo = null;
    _userInfo = null;
    _finalizeRime();
    notifyListeners();
  }

  /// The absolute path to the active Rime configuration directory.
  String get configPath => currentFramework.configPath;

  // ---------------------------------------------------------------------------
  // Data loading via librime
  // ---------------------------------------------------------------------------

  InstallationInfo? _installationInfo;
  InstallationInfo? get installationInfo => _installationInfo;

  UserInfo? _userInfo;
  UserInfo? get userInfo => _userInfo;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDeploying = false;
  bool get isDeploying => _isDeploying;

  /// Load `installation.yaml` and `user.yaml` via the librime API.
  Future<void> loadConfig() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      // Attempt to load librime.
      final rime = RimeApi.load();
      if (rime == null) {
        printMessageInDebugMode('librime not available on this system');
        return;
      }
      _rimeApi = rime;

      // Finalize any previous session before re-initializing.
      rime.finalize();

      // Setup and initialize with the current framework's paths.
      final traits = calloc<RimeTraits>();
      rimeStructInit(traits);
      traits.ref.sharedDataDir = '/usr/share/rime-data'.toNativeUtf8();
      traits.ref.userDataDir = configPath.toNativeUtf8();
      rime.setup(traits);
      rime.initialize(traits);
      calloc.free(traits);

      // Read installation info via librime config accessor.
      final installConfig = rime.userConfigOpen('installation');
      if (installConfig != null) {
        try {
          _installationInfo = InstallationInfo.fromRimeConfig(
            installConfig,
            rimeVersion: rime.getVersion(),
          );
        } finally {
          installConfig.close();
        }
      }

      // Read user/deployment info via librime config accessor.
      final userConfig = rime.userConfigOpen('user');
      if (userConfig != null) {
        try {
          _userInfo = UserInfo.fromRimeConfig(userConfig);
        } finally {
          userConfig.close();
        }
      }
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Deployment
  // ---------------------------------------------------------------------------

  /// Trigger a full Rime deployment via librime.
  ///
  /// Ensures librime is initialized with the current framework paths,
  /// then calls `deploy()` and waits for the maintenance thread to complete.
  Future<bool> deploy() async {
    if (_isDeploying) return false;
    _isDeploying = true;
    notifyListeners();

    try {
      var rime = _rimeApi;
      if (rime == null) {
        rime = RimeApi.load();
        if (rime == null) {
          printMessageInDebugMode('librime not available for deployment');
          return false;
        }
        _rimeApi = rime;
      }

      final traits = calloc<RimeTraits>();
      rimeStructInit(traits);
      traits.ref.sharedDataDir = '/usr/share/rime-data'.toNativeUtf8();
      traits.ref.userDataDir = configPath.toNativeUtf8();
      rime.setup(traits);
      rime.deployerInitialize(traits);
      calloc.free(traits);

      final ok = rime.deploy();
      rime.joinMaintenanceThread();
      return ok;
    } on Exception catch (e, s) {
      printMessageInDebugMode(e, trace: s);
      return false;
    } finally {
      _isDeploying = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void _finalizeRime() {
    _rimeApi?.finalize();
    _rimeApi = null;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _propertiesChangedSub?.cancel();
    _finalizeRime();
    RimeApi.dispose();
    super.dispose();
  }
}
