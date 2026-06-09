import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../common/view/adaptive_container.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/ui_constants.dart';
import '../../l10n/l10n.dart';
import '../../rime/rime_model.dart';
import '../default_config_model.dart';
import 'include_tile.dart';
import 'page_size_tile.dart';
import 'schema_list_section.dart';

/// Page for editing Rime's default configuration (`default.yaml`).
class DefaultConfigPage extends StatefulWidget with WatchItStatefulWidgetMixin {
  const DefaultConfigPage({super.key});

  @override
  State<DefaultConfigPage> createState() => _DefaultConfigPageState();
}

class _DefaultConfigPageState extends State<DefaultConfigPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rimeModel = di<RimeModel>();
      if (!rimeModel.hasInstalledFramework) return;

      final model = di<DefaultConfigModel>();
      if (model.compiledPageSize == null && !model.isLoading) {
        model.loadDefaultConfig();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = watchPropertyValue((DefaultConfigModel m) => m.isLoading);

    return Scaffold(
      appBar: HeaderBar(
        adaptive: true,
        title: Text(context.l10n.defaultConfig),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: getAdaptiveHorizontalPadding(
              constraints: constraints,
              limit: 600,
              min: 0,
            ).copyWith(bottom: kLargestSpace),
            children: const [
              IncludeTile(),
              SchemaListSection(),
              PageSizeTile(),
            ],
          );
        },
      ),
    );
  }
}
