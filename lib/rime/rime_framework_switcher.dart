import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';

import '../common/view/icons.dart';
import '../l10n/l10n.dart';
import 'rime_model.dart';

/// A button displayed in the title bar that shows the current
/// input method framework and allows switching between detected ones.
class FrameworkSwitcher extends StatelessWidget with WatchItMixin {
  const FrameworkSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final rimeModel = di<RimeModel>();
    final currentFramework = watchPropertyValue(
      (RimeModel m) => m.currentFramework,
    );
    final isDeploying = watchPropertyValue((RimeModel m) => m.isDeploying);
    final installed = rimeModel.installedFrameworks;

    if (installed.length <= 1) {
      // Only one (or zero) framework — just show a label.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconz.keyboard, size: 16),
            const SizedBox(width: 6),
            Text(
              currentFramework.displayName,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            _DeployButton(isDeploying: isDeploying),
          ],
        ),
      );
    }

    return PopupMenuButton<String>(
      tooltip: context.l10n.switchFramework,
      position: PopupMenuPosition.under,
      onSelected: (name) {
        final framework = rimeModel.installedFrameworks.firstWhere(
          (f) => f.name == name,
        );
        rimeModel.setFramework(framework);
      },
      itemBuilder: (context) => installed
          .map(
            (f) => PopupMenuItem<String>(
              value: f.name,
              child: Row(
                children: [
                  Text(f.displayName),
                  const SizedBox(width: 8),
                  if (f == currentFramework)
                    Icon(Iconz.check, size: 16),
                ],
              ),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconz.keyboard, size: 16),
            const SizedBox(width: 6),
            Text(
              currentFramework.displayName,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(width: 4),
            Icon(Iconz.dropdown, size: 14),
            _DeployButton(isDeploying: isDeploying),
          ],
        ),
      ),
    );
  }
}

class _DeployButton extends StatelessWidget {
  const _DeployButton({required this.isDeploying});

  final bool isDeploying;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: isDeploying
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              icon: Icon(Iconz.refresh, size: 16),
              tooltip: context.l10n.deploy,
              onPressed: () => di<RimeModel>().deploy(),
            ),
    );
  }
}
