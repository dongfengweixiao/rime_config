import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:intl/intl.dart';
import 'package:yaru/yaru.dart';

import '../../common/page_ids.dart';
import '../../common/view/adaptive_container.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/icons.dart';
import '../../common/view/ui_constants.dart';
import '../../l10n/l10n.dart';
import '../../rime/installation_info.dart';
import '../../rime/rime_model.dart';
import '../../rime/user_info.dart';
import '../../rime/view/default_config_page.dart';
import '../../settings/view/settings_page.dart';
import 'master_item.dart';

Iterable<MasterItem> getAllMasterItems() => [
      ...permanentMasterItems,
      if (settingsMasterItem != null) settingsMasterItem!,
    ];

Iterable<MasterItem> permanentMasterItems = [
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.home),
    iconBuilder: (selected) => Icon(selected ? Iconz.homeFilled : Iconz.home),
    pageBuilder: (_) => const HomePage(),
    pageId: PageIDs.homePage,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.defaultConfig),
    iconBuilder: (selected) =>
        Icon(selected ? Iconz.keyboard : Iconz.keyboard),
    pageBuilder: (_) => const DefaultConfigPage(),
    pageId: PageIDs.defaultConfig,
  ),
];

MasterItem? settingsMasterItem = MasterItem(
  titleBuilder: (context) => Text(context.l10n.settings),
  iconBuilder: (selected) =>
      Icon(selected ? Iconz.settingsFilled : Iconz.settings),
  pageBuilder: (_) => const SettingsPage(),
  pageId: PageIDs.settings,
);

// =============================================================================
// Home page
// =============================================================================

class HomePage extends StatefulWidget with WatchItStatefulWidgetMixin {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rimeModel = di<RimeModel>();
      if (rimeModel.hasInstalledFramework &&
          rimeModel.installationInfo == null &&
          !rimeModel.isLoading) {
        rimeModel.loadConfig();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasFramework = watchPropertyValue(
      (RimeModel m) => m.hasInstalledFramework,
    );

    return Scaffold(
      appBar: HeaderBar(
        adaptive: true,
        title: Text(context.l10n.home),
      ),
      body: hasFramework ? const _RimeInfoContent() : const _NoFrameworkPage(),
    );
  }
}

// =============================================================================
// Info content (framework detected)
// =============================================================================

class _RimeInfoContent extends StatelessWidget with WatchItMixin {
  const _RimeInfoContent();

  @override
  Widget build(BuildContext context) {
    final isLoading = watchPropertyValue((RimeModel m) => m.isLoading);
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final installationInfo = watchPropertyValue(
      (RimeModel m) => m.installationInfo,
    );
    final userInfo = watchPropertyValue((RimeModel m) => m.userInfo);

    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: getAdaptiveHorizontalPadding(
          constraints: constraints,
          limit: 600,
          min: 0,
        ).copyWith(bottom: kLargestSpace),
        children: [
          if (installationInfo != null)
            _InstallationInfoSection(info: installationInfo)
          else
            const _MissingFileSection(title: 'installation.yaml'),
          if (userInfo != null)
            _UserInfoSection(info: userInfo)
          else
            const _MissingFileSection(title: 'user.yaml'),
        ],
      ),
    );
  }
}

// =============================================================================
// Installation info section
// =============================================================================

class _InstallationInfoSection extends StatelessWidget {
  const _InstallationInfoSection({required this.info});

  final InstallationInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return YaruSection(
      margin: const EdgeInsets.all(kLargestSpace),
      headline: Text(l10n.installationInfo),
      child: Column(
        children: [
          YaruListTile(
            title: Text(l10n.distributionCodeName),
            trailing: Text(info.distributionCodeName),
          ),
          YaruListTile(
            title: Text(l10n.distributionVersion),
            trailing: Text(info.distributionVersion),
          ),
          YaruListTile(
            title: Text(l10n.installTime),
            trailing: Text(_formatDateTime(context, info.installTime)),
          ),
          YaruListTile(
            title: Text(l10n.installationId),
            trailing: Text(info.installationId),
          ),
          YaruListTile(
            title: Text(l10n.rimeVersion),
            trailing: Text(info.rimeVersion),
          ),
          YaruListTile(
            title: Text(l10n.updateTime),
            trailing: Text(_formatDateTime(context, info.updateTime)),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// User info section
// =============================================================================

class _UserInfoSection extends StatelessWidget {
  const _UserInfoSection({required this.info});

  final UserInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final lastBuildDt = info.lastBuildTime > 0
        ? DateTime.fromMillisecondsSinceEpoch(info.lastBuildTime * 1000)
        : null;

    final tiles = <Widget>[
      YaruListTile(
        title: Text(l10n.lastBuildTime),
        trailing: Text(_formatDateTime(context, lastBuildDt)),
      ),
      YaruListTile(
        title: Text(l10n.previouslySelectedSchema),
        trailing: Text(
          info.previouslySelectedSchema.isEmpty
              ? l10n.notAvailable
              : info.previouslySelectedSchema,
        ),
      ),
    ];

    if (info.schemaAccessTime.isNotEmpty) {
      final sorted = info.schemaAccessTime.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      for (final entry in sorted) {
        final dt = DateTime.fromMillisecondsSinceEpoch(entry.value * 1000);
        tiles.add(
          YaruListTile(
            title: Text(entry.key),
            trailing: Text(_formatDateTime(context, dt)),
          ),
        );
      }
    }

    return YaruSection(
      margin: const EdgeInsets.symmetric(horizontal: kLargestSpace),
      headline: Text(l10n.deploymentInfo),
      child: Column(children: tiles),
    );
  }
}

// =============================================================================
// Missing file fallback
// =============================================================================

class _MissingFileSection extends StatelessWidget {
  const _MissingFileSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return YaruSection(
      margin: const EdgeInsets.all(kLargestSpace),
      headline: Text(title),
      child: YaruListTile(
        title: Text(
          '$title not found',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Iconz.warning,
          size: 20,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}

// =============================================================================
// Shared helpers
// =============================================================================

String _formatDateTime(BuildContext context, DateTime? dt) {
  if (dt == null) return context.l10n.notAvailable;
  final locale = Localizations.localeOf(context);
  final date = DateFormat.yMMMd(locale.toString()).format(dt);
  final time = DateFormat.Hms(locale.toString()).format(dt);
  return '$date $time';
}

// =============================================================================
// Empty state (no framework detected)
// =============================================================================

class _NoFrameworkPage extends StatelessWidget {
  const _NoFrameworkPage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconz.warning,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.noFrameworkTitle,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.noFrameworkDescription,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _ConfigPathList(),
          ],
        ),
      ),
    );
  }
}

class _ConfigPathList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paths = {
      'IBus': '~/.config/ibus/rime/',
      'Fcitx4': '~/.config/fcitx/rime/',
      'Fcitx5': '~/.local/share/fcitx5/rime/',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: paths.entries
              .map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          e.key,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          e.value,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
