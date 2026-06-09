import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:yaru/yaru.dart';

import '../../common/view/icons.dart';
import '../../common/view/ui_constants.dart';
import '../../l10n/l10n.dart';
import '../default_config_model.dart';
import '../rime_schema_info.dart';

/// A section for managing the `schema_list` in `default.custom.yaml`.
///
/// Shows selected schemas in a reorderable list, with add/remove capabilities.
class SchemaListSection extends StatelessWidget with WatchItMixin {
  const SchemaListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final model = di<DefaultConfigModel>();

    final selectedIds = watchPropertyValue(
      (DefaultConfigModel m) => m.selectedSchemaIds,
    );

    return YaruSection(
      headline: Row(
        children: [
          Text(l10n.schemaList),
          const Spacer(),
          IconButton(
            icon: Icon(Iconz.replay, size: 18),
            tooltip: l10n.resetToDefault,
            onPressed: () => model.resetSchemaList(),
          ),
        ],
      ),
      margin: const EdgeInsets.all(kSmallestSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (selectedIds.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.noSchemasSelected,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            _ReorderableSchemaList(selectedIds: selectedIds),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: OutlinedButton.icon(
              onPressed: () => _showAddDialog(context, model, selectedIds),
              icon: Icon(Iconz.plus, size: 16),
              label: Text(l10n.addSchema),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(
    BuildContext context,
    DefaultConfigModel model,
    List<String> selectedIds,
  ) {
    final selectedSet = selectedIds.toSet();
    final available = model.availableSchemas
        .where((s) => !selectedSet.contains(s.schemaId))
        .toList();

    showDialog<void>(
      context: context,
      builder: (context) => _AddSchemaDialog(
        available: available,
        onAdd: (schemaId) {
          model.addSchema(schemaId);
          // Close dialog after adding.
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

// =============================================================================
// Reorderable list of selected schemas
// =============================================================================

class _ReorderableSchemaList extends StatelessWidget with WatchItMixin {
  const _ReorderableSchemaList({required this.selectedIds});

  final List<String> selectedIds;

  @override
  Widget build(BuildContext context) {
    final model = di<DefaultConfigModel>();

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: selectedIds.length,
      onReorderItem: (int oldIndex, int newIndex) {
        model.reorderSchema(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final schemaId = selectedIds[index];
        final info = model.schemaById(schemaId);
        return _SchemaTile(
          key: ValueKey(schemaId),
          index: index,
          schemaId: schemaId,
          info: info,
        );
      },
    );
  }
}

// =============================================================================
// Single schema tile with drag handle + remove button
// =============================================================================

class _SchemaTile extends StatelessWidget {
  const _SchemaTile({
    super.key,
    required this.index,
    required this.schemaId,
    required this.info,
  });

  final int index;
  final String schemaId;
  final RimeSchemaInfo? info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final model = di<DefaultConfigModel>();

    return ListTile(
      title: Text(info?.name ?? schemaId),
      subtitle: _buildSubtitle(context),
      leading: ReorderableDragStartListener(
        index: index,
        child: Icon(Iconz.drag, size: 20),
      ),
      trailing: IconButton(
        icon: Icon(Iconz.remove, size: 18),
        tooltip: l10n.removeSchema,
        onPressed: () => model.removeSchema(schemaId),
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context) {
    final info_ = info;
    if (info_ == null) return null;

    final parts = <String>[];
    if (info_.version != null) parts.add('v${info_.version}');
    if (info_.description != null && info_.description!.isNotEmpty) {
      parts.add(info_.description!);
    }
    if (info_.authors.isNotEmpty) parts.add(info_.authorSummary);

    if (parts.isEmpty) return null;
    return Text(
      parts.join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

// =============================================================================
// Add-schema dialog
// =============================================================================

class _AddSchemaDialog extends StatelessWidget {
  const _AddSchemaDialog({
    required this.available,
    required this.onAdd,
  });

  final List<RimeSchemaInfo> available;
  final void Function(String schemaId) onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(l10n.selectSchemas),
      content: SizedBox(
        width: 400,
        height: 400,
        child: available.isEmpty
            ? Text(l10n.noSchemasSelected)
            : ListView.builder(
                itemCount: available.length,
                itemBuilder: (context, index) {
                  final schema = available[index];
                  return ListTile(
                    title: Text(schema.name),
                    subtitle: _dialogSubtitle(context, schema),
                    onTap: () => onAdd(schema.schemaId),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }

  Widget? _dialogSubtitle(BuildContext context, RimeSchemaInfo schema) {
    final parts = <String>[];
    if (schema.version != null) parts.add('v${schema.version}');
    if (schema.description != null && schema.description!.isNotEmpty) {
      parts.add(schema.description!);
    }
    if (parts.isEmpty) return null;
    return Text(
      parts.join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
