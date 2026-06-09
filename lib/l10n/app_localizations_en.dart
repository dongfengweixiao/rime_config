// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get useYaruThemeTitle => 'Use Yaru theme';

  @override
  String get useYaruThemeDescription =>
      'Use the Yaru theme for the application.';

  @override
  String get selectIconThemeTitle => 'Select icon theme';

  @override
  String get selectIconThemeDescription =>
      'Choose an icon theme for the application.';

  @override
  String get useCustomThemeColorTitle => 'Use custom accent color';

  @override
  String get useCustomThemeColorDescription =>
      'Use a custom accent color for the current theme.';

  @override
  String get selectColor => 'Select color';

  @override
  String get selectColorShade => 'Select color shade';

  @override
  String get selectColorAndItsShades => 'Select a color and its shades';

  @override
  String get version => 'Version';

  @override
  String get contributors => 'Contributors';

  @override
  String get license => 'License';

  @override
  String get dependencies => 'Dependencies';

  @override
  String get acknowledgementsTitle => 'Acknowledgements';

  @override
  String get copyrightNotice => 'Copyright by Dee HY - all rights reserved.';

  @override
  String get noFrameworkTitle => 'No Input Method Framework Detected';

  @override
  String get noFrameworkDescription =>
      'No Rime configuration directory was found. Please install an input method framework (IBus, Fcitx4, or Fcitx5) with Rime support first.';

  @override
  String get currentFramework => 'Current Framework';

  @override
  String get switchFramework => 'Switch Framework';

  @override
  String get installationInfo => 'Installation Info';

  @override
  String get distributionCodeName => 'Distribution Code Name';

  @override
  String get distributionVersion => 'Distribution Version';

  @override
  String get installTime => 'Install Time';

  @override
  String get installationId => 'Installation ID';

  @override
  String get rimeVersion => 'Rime Version';

  @override
  String get updateTime => 'Update Time';

  @override
  String get deploymentInfo => 'Deployment Info';

  @override
  String get lastBuildTime => 'Last Build Time';

  @override
  String get previouslySelectedSchema => 'Last Selected Schema';

  @override
  String get schemaAccessTime => 'Schema Access Time';

  @override
  String get schema => 'Schema';

  @override
  String get accessTime => 'Access Time';

  @override
  String get notAvailable => 'N/A';

  @override
  String get loading => 'Loading…';

  @override
  String get defaultConfig => 'Default Config';

  @override
  String get menuSettings => 'Menu';

  @override
  String get pageSizeTitle => 'Candidates per page';

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String customizedValue(String defaultValue) {
    return 'Customized (default: $defaultValue)';
  }

  @override
  String get includeConfig => 'Include Config';

  @override
  String get includeConfigTitle => 'Include config';

  @override
  String get includeConfigDescription =>
      'Include patches from another configuration file.';

  @override
  String get noInclude => 'None';

  @override
  String get schemaList => 'Schema List';

  @override
  String get addSchema => 'Add Schema';

  @override
  String get removeSchema => 'Remove';

  @override
  String get noSchemasSelected => 'No schemas selected';

  @override
  String get availableSchemas => 'Available Schemas';

  @override
  String get selectSchemas => 'Select schemas to add';

  @override
  String get deploy => 'Deploy';

  @override
  String get deploying => 'Deploying…';
}
