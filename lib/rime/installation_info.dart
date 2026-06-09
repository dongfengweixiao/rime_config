import 'package:intl/intl.dart';
import 'package:librime/librime_dart.dart';

/// Parsed content of Rime's `installation.yaml`, read via librime.
class InstallationInfo {
  InstallationInfo({
    required this.distributionCodeName,
    required this.distributionName,
    required this.distributionVersion,
    required this.installTime,
    required this.installationId,
    required this.rimeVersion,
    required this.updateTime,
  });

  /// Read installation info from librime's user config accessor.
  ///
  /// [rimeVersion] is obtained separately via `RimeApi.getVersion()`
  /// because the version is a librime runtime property, not a config value.
  factory InstallationInfo.fromRimeConfig(
    RimeConfigAccessor config, {
    required String rimeVersion,
  }) {
    return InstallationInfo(
      distributionCodeName:
          config.getString('distribution_code_name') ?? '',
      distributionName: config.getString('distribution_name') ?? '',
      distributionVersion:
          config.getString('distribution_version') ?? '',
      installTime: _parseTimeString(config.getString('install_time')),
      installationId: config.getString('installation_id') ?? '',
      rimeVersion: rimeVersion,
      updateTime: _parseTimeString(config.getString('update_time')),
    );
  }

  /// Parse time strings like `"Sun Mar 30 18:27:32 2025"` into DateTime?.
  static DateTime? _parseTimeString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return DateFormat('EEE MMM dd HH:mm:ss yyyy').parse(raw);
    } on FormatException {
      return null;
    }
  }

  final String distributionCodeName;
  final String distributionName;
  final String distributionVersion;
  final DateTime? installTime;
  final String installationId;
  final String rimeVersion;
  final DateTime? updateTime;
}
