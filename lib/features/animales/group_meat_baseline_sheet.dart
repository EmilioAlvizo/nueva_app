import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/localization_extension.dart';
import '../../core/testing/app_widget_keys.dart';
import '../model/grupo/grupo.dart';
import 'animales_provider.dart';
import 'group_meat_admission.dart';
import 'group_meat_baseline.dart';
import 'group_meat_providers.dart';

/// Explicit activation only; opening this sheet never writes or imports history.
class GroupMeatBaselineSheet extends ConsumerStatefulWidget {
  const GroupMeatBaselineSheet({required this.group, super.key});
  final Grupo group;

  @override
  ConsumerState<GroupMeatBaselineSheet> createState() =>
      _GroupMeatBaselineSheetState();
}

class _GroupMeatBaselineSheetState
    extends ConsumerState<GroupMeatBaselineSheet> {
  String? _purposeId;
  GroupMeatBaseline? _pending;
  final _form = GlobalKey<FormState>();
  final _missingCosts = <String, TextEditingController>{};
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    for (final controller in _missingCosts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final purposes = ref.watch(propositosProvider(widget.group.granjaId));
    ref.watch(groupMeatMutationProvider(widget.group.granjaId));
    final purpose = _purposeId;
    final animals = purpose == null
        ? null
        : ref.watch(
            groupMeatBaselineAnimalsProvider(
              widget.group.granjaId,
              widget.group.id,
              purpose,
            ),
          );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.group.nombre,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(l10n.groupMeatBaselineExplanation),
              if (_failed) Text(l10n.groupMeatMutationError),
              if (_pending != null) Text(l10n.groupMeatPendingRetry),
              switch (purposes) {
                AsyncLoading() => const LinearProgressIndicator(),
                AsyncError() => Text(l10n.financeGroupsError),
                AsyncData(:final value) => DropdownButtonFormField<String>(
                  key: const ValueKey(AppWidgetKeys.groupMeatBaselinePurpose),
                  initialValue: purpose,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.groupMeatPurpose),
                  items: [
                    for (final item in value.where(
                      (item) => item.calculationCode == 'carne',
                    ))
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.nombre),
                      ),
                  ],
                  onChanged: _pending != null || _busy
                      ? null
                      : (value) => setState(() => _purposeId = value),
                  validator: (value) =>
                      value == null ? l10n.groupMeatChoosePurpose : null,
                ),
              },
              if (animals != null)
                switch (animals) {
                  AsyncLoading() => const LinearProgressIndicator(),
                  AsyncError() => Text(l10n.financeGroupsError),
                  AsyncData(:final value) => Column(
                    children: [
                      if (value.isEmpty) Text(l10n.groupMeatBaselineEmpty),
                      for (var index = 0; index < value.length; index++)
                        TextFormField(
                          key: ValueKey(
                            AppWidgetKeys.groupMeatBaselineCost(
                              value[index].id,
                            ),
                          ),
                          controller: value[index].knownCost == null
                              ? _missingCosts.putIfAbsent(
                                  value[index].id,
                                  TextEditingController.new,
                                )
                              : null,
                          initialValue: value[index].knownCost,
                          readOnly:
                              value[index].knownCost != null ||
                              _pending != null ||
                              _busy,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: switch (value[index].bracelet) {
                              final bracelet? => '#$bracelet',
                              null => l10n.groupMeatBaselineAnimal(index + 1),
                            },
                            helperText: value[index].knownCost == null
                                ? l10n.groupMeatMissingCost
                                : l10n.groupMeatKnownCost,
                          ),
                          validator: (text) {
                            try {
                              AcquisitionCost(
                                (text ?? '').trim().replaceAll(',', '.'),
                              );
                              return null;
                            } on ArgumentError {
                              return l10n.groupMeatCostError;
                            }
                          },
                        ),
                    ],
                  ),
                },
              FilledButton(
                key: const ValueKey(AppWidgetKeys.groupMeatBaselineSubmit),
                onPressed: _busy || (animals?.value?.isEmpty ?? true)
                    ? null
                    : () => _submit(animals!.value!),
                child: Text(l10n.groupMeatBaselineConfirm),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit(List<GroupMeatBaselineAnimal> animals) async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    final modalContext = context;
    final purpose = _purposeId;
    if (purpose == null) return;
    final request = _pending ??= GroupMeatBaseline.create(
      farmId: widget.group.granjaId,
      groupId: widget.group.id,
      purposeId: purpose,
      animals: animals,
      missingCosts: {
        for (final animal in animals)
          if (animal.knownCost == null)
            animal.id: _missingCosts[animal.id]!.text.trim().replaceAll(
              ',',
              '.',
            ),
      },
    );
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(groupMeatMutationProvider(widget.group.granjaId).notifier)
          .activateBaseline(request);
      if (!modalContext.mounted) return;
      Navigator.of(modalContext).pop();
    } catch (_) {
      if (!modalContext.mounted) return;
      setState(() => _failed = true);
    } finally {
      if (modalContext.mounted) setState(() => _busy = false);
    }
  }
}
