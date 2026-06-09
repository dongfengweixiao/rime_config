import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:yaru/yaru.dart';

import '../../common/view/ui_constants.dart';
import '../../l10n/l10n.dart';
import '../default_config_model.dart';

/// A tile showing the `__include` setting with a dropdown of available configs.
class IncludeTile extends StatelessWidget with WatchItMixin {
  const IncludeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final model = di<DefaultConfigModel>();

    final availableIncludes = watchPropertyValue(
      (DefaultConfigModel m) => m.availableIncludes,
    );
    final selectedId = watchPropertyValue(
      (DefaultConfigModel m) => m.selectedIncludeId,
    );

    return YaruSection(
      headline: Text(l10n.includeConfig),
      margin: const EdgeInsets.all(kSmallestSpace),
      child: YaruListTile(
        title: Text(l10n.includeConfigTitle),
        subtitle: Text(l10n.includeConfigDescription),
        trailing: DropdownButton<String?>(
          value: selectedId,
          hint: Text(l10n.noInclude),
          underline: const SizedBox.shrink(),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l10n.noInclude),
            ),
            for (final id in availableIncludes)
              DropdownMenuItem<String?>(
                value: id,
                child: Text(id),
              ),
          ],
          onChanged: (value) => model.setInclude(value),
        ),
      ),
    );
  }
}
