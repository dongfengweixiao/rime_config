import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @useYaruThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Yaru theme'**
  String get useYaruThemeTitle;

  /// No description provided for @useYaruThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the Yaru theme for the application.'**
  String get useYaruThemeDescription;

  /// No description provided for @selectIconThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select icon theme'**
  String get selectIconThemeTitle;

  /// No description provided for @selectIconThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon theme for the application.'**
  String get selectIconThemeDescription;

  /// No description provided for @useCustomThemeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Use custom accent color'**
  String get useCustomThemeColorTitle;

  /// No description provided for @useCustomThemeColorDescription.
  ///
  /// In en, this message translates to:
  /// **'Use a custom accent color for the current theme.'**
  String get useCustomThemeColorDescription;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select color'**
  String get selectColor;

  /// No description provided for @selectColorShade.
  ///
  /// In en, this message translates to:
  /// **'Select color shade'**
  String get selectColorShade;

  /// No description provided for @selectColorAndItsShades.
  ///
  /// In en, this message translates to:
  /// **'Select a color and its shades'**
  String get selectColorAndItsShades;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @contributors.
  ///
  /// In en, this message translates to:
  /// **'Contributors'**
  String get contributors;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @dependencies.
  ///
  /// In en, this message translates to:
  /// **'Dependencies'**
  String get dependencies;

  /// No description provided for @acknowledgementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements'**
  String get acknowledgementsTitle;

  /// No description provided for @copyrightNotice.
  ///
  /// In en, this message translates to:
  /// **'Copyright by Dee HY - all rights reserved.'**
  String get copyrightNotice;

  /// No description provided for @noFrameworkTitle.
  ///
  /// In en, this message translates to:
  /// **'No Input Method Framework Detected'**
  String get noFrameworkTitle;

  /// No description provided for @noFrameworkDescription.
  ///
  /// In en, this message translates to:
  /// **'No Rime configuration directory was found. Please install an input method framework (IBus, Fcitx4, or Fcitx5) with Rime support first.'**
  String get noFrameworkDescription;

  /// No description provided for @currentFramework.
  ///
  /// In en, this message translates to:
  /// **'Current Framework'**
  String get currentFramework;

  /// No description provided for @switchFramework.
  ///
  /// In en, this message translates to:
  /// **'Switch Framework'**
  String get switchFramework;

  /// No description provided for @installationInfo.
  ///
  /// In en, this message translates to:
  /// **'Installation Info'**
  String get installationInfo;

  /// No description provided for @distributionCodeName.
  ///
  /// In en, this message translates to:
  /// **'Distribution Code Name'**
  String get distributionCodeName;

  /// No description provided for @distributionVersion.
  ///
  /// In en, this message translates to:
  /// **'Distribution Version'**
  String get distributionVersion;

  /// No description provided for @installTime.
  ///
  /// In en, this message translates to:
  /// **'Install Time'**
  String get installTime;

  /// No description provided for @installationId.
  ///
  /// In en, this message translates to:
  /// **'Installation ID'**
  String get installationId;

  /// No description provided for @rimeVersion.
  ///
  /// In en, this message translates to:
  /// **'Rime Version'**
  String get rimeVersion;

  /// No description provided for @updateTime.
  ///
  /// In en, this message translates to:
  /// **'Update Time'**
  String get updateTime;

  /// No description provided for @deploymentInfo.
  ///
  /// In en, this message translates to:
  /// **'Deployment Info'**
  String get deploymentInfo;

  /// No description provided for @lastBuildTime.
  ///
  /// In en, this message translates to:
  /// **'Last Build Time'**
  String get lastBuildTime;

  /// No description provided for @previouslySelectedSchema.
  ///
  /// In en, this message translates to:
  /// **'Last Selected Schema'**
  String get previouslySelectedSchema;

  /// No description provided for @schemaAccessTime.
  ///
  /// In en, this message translates to:
  /// **'Schema Access Time'**
  String get schemaAccessTime;

  /// No description provided for @schema.
  ///
  /// In en, this message translates to:
  /// **'Schema'**
  String get schema;

  /// No description provided for @accessTime.
  ///
  /// In en, this message translates to:
  /// **'Access Time'**
  String get accessTime;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @defaultConfig.
  ///
  /// In en, this message translates to:
  /// **'Default Config'**
  String get defaultConfig;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuSettings;

  /// No description provided for @pageSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Candidates per page'**
  String get pageSizeTitle;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get resetToDefault;

  /// No description provided for @customizedValue.
  ///
  /// In en, this message translates to:
  /// **'Customized (default: {defaultValue})'**
  String customizedValue(String defaultValue);

  /// No description provided for @includeConfig.
  ///
  /// In en, this message translates to:
  /// **'Include Config'**
  String get includeConfig;

  /// No description provided for @includeConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Include config'**
  String get includeConfigTitle;

  /// No description provided for @includeConfigDescription.
  ///
  /// In en, this message translates to:
  /// **'Include patches from another configuration file.'**
  String get includeConfigDescription;

  /// No description provided for @noInclude.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noInclude;

  /// No description provided for @schemaList.
  ///
  /// In en, this message translates to:
  /// **'Schema List'**
  String get schemaList;

  /// No description provided for @addSchema.
  ///
  /// In en, this message translates to:
  /// **'Add Schema'**
  String get addSchema;

  /// No description provided for @removeSchema.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeSchema;

  /// No description provided for @noSchemasSelected.
  ///
  /// In en, this message translates to:
  /// **'No schemas selected'**
  String get noSchemasSelected;

  /// No description provided for @availableSchemas.
  ///
  /// In en, this message translates to:
  /// **'Available Schemas'**
  String get availableSchemas;

  /// No description provided for @selectSchemas.
  ///
  /// In en, this message translates to:
  /// **'Select schemas to add'**
  String get selectSchemas;

  /// No description provided for @deploy.
  ///
  /// In en, this message translates to:
  /// **'Deploy'**
  String get deploy;

  /// No description provided for @deploying.
  ///
  /// In en, this message translates to:
  /// **'Deploying…'**
  String get deploying;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
