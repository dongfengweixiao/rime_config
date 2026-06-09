import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:yaru/yaru.dart';

import '../../common/view/icons.dart';
import '../../common/view/ui_constants.dart';
import '../../l10n/l10n.dart';
import '../default_config_model.dart';

/// A tile showing the `menu/page_size` setting with a slider, value display,
/// and a reset button when the value has been customized.
class PageSizeTile extends StatelessWidget with WatchItMixin {
  const PageSizeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final model = di<DefaultConfigModel>();

    final compiledPageSize = watchPropertyValue(
      (DefaultConfigModel m) => m.compiledPageSize,
    );
    final defaultPageSize = watchPropertyValue(
      (DefaultConfigModel m) => m.defaultPageSize,
    );
    final isCustomized = watchPropertyValue(
      (DefaultConfigModel m) => m.isPageSizeCustomized,
    );

    final currentValue = compiledPageSize ?? defaultPageSize ?? 5;

    return YaruSection(
      headline: Text(l10n.menuSettings),
      margin: const EdgeInsets.all(kSmallestSpace),
      child: YaruListTile(
        title: Text(
          l10n.pageSizeTitle,
          style: isCustomized
              ? TextStyle(color: Theme.of(context).colorScheme.primary)
              : null,
        ),
        subtitle: isCustomized
            ? Text(
                l10n.customizedValue(
                  defaultPageSize?.toString() ?? l10n.notAvailable,
                ),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              child: Slider(
                value: currentValue.toDouble(),
                min: 1,
                max: 9,
                divisions: 8,
                label: currentValue.toString(),
                onChanged: (v) => model.setPageSize(v.round()),
              ),
            ),
            SizedBox(
              width: 24,
              child: Text(
                '$currentValue',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
            if (isCustomized)
              IconButton(
                icon: Icon(Iconz.replay, size: 18),
                tooltip: l10n.resetToDefault,
                onPressed: () => model.resetPageSize(),
              ),
          ],
        ),
      ),
    );
  }
}
