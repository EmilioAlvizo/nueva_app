import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/supabase/native_mutation_failure.dart';
import '../../core/testing/app_widget_keys.dart';
import '../finanzas/domain/entities/group_economics.dart';
import '../ciclos/presentation/providers/cycle_providers.dart';
import '../../shared/widgets/compact_form_controls.dart';
import '../model/animal/animal.dart';
import '../model/bajaAnimal/registrar_baja_animales_input.dart';
import '../model/catalogoItem/catalogo_item.dart';
import 'animales_provider.dart';
import 'baja_eligibility.dart';
import 'group_meat_providers.dart';
import 'group_meat_sale.dart';
import 'animal_mutation_error.dart';

class RegistrarBajaSheet extends ConsumerStatefulWidget {
  const RegistrarBajaSheet({
    super.key,
    required this.granjaId,
    required this.isDark,
    this.tipoAnimalIdInicial,
    this.initialBajaDate,
    this.nativePeriods,
    this.initialAnimalIds = const [],
    this.cycleId,
    this.saleOnly = false,
    this.requireNativePeriod = false,
  });

  final String granjaId;
  final bool isDark;
  final String? tipoAnimalIdInicial;
  final DateTime? initialBajaDate;
  final List<GroupEconomicsPeriod>? nativePeriods;
  final List<String> initialAnimalIds;
  final String? cycleId;
  final bool saleOnly;
  final bool requireNativePeriod;

  @override
  ConsumerState<RegistrarBajaSheet> createState() => _RegistrarBajaSheetState();
}

class _RegistrarBajaSheetState extends ConsumerState<RegistrarBajaSheet> {
  final _importeCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final _kgCtrl = TextEditingController();
  List<GroupEconomicsPeriod>? _periods;
  GroupMeatSale? _pendingSale;
  String? _chosenPeriod;

  late DateTime _fechaBaja;
  String? _tipoAnimalId;
  String? _groupId;
  String? _razonBajaId;
  bool _guardando = false;
  String _query = '';
  final Set<String> _selectedAnimalIds = <String>{};

  @override
  void initState() {
    super.initState();
    _fechaBaja = widget.initialBajaDate ?? DateTime.now();
    _tipoAnimalId = widget.tipoAnimalIdInicial;
    _periods = widget.nativePeriods;
    _selectedAnimalIds.addAll(widget.initialAnimalIds);
  }

  @override
  void dispose() {
    _importeCtrl.dispose();
    _notasCtrl.dispose();
    _searchCtrl.dispose();
    _kgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.watch(groupMeatMutationProvider(widget.granjaId));
    final tiposAsync = ref.watch(tiposAnimalProvider(widget.granjaId));
    final razonesAsync = ref.watch(razonesBajaProvider(widget.granjaId));
    final animalesAsync = ref.watch(animalesProvider(widget.granjaId));
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final tipos = tiposAsync.value ?? const [];
    if (_tipoAnimalId == null && tipos.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tipoAnimalId == null) {
          setState(() => _tipoAnimalId = tipos.single.id);
        }
      });
    }

    final animalesElegiblesPorTipo = (animalesAsync.value ?? const <Animal>[])
        .where(
          (animal) =>
              (!widget.requireNativePeriod ||
                  (_periods ?? const <GroupEconomicsPeriod>[]).any(
                    (p) =>
                        p.farmId == widget.granjaId &&
                        p.source == GroupMetricsSource.live &&
                        p.closedOn == null &&
                        animal.grupoId == p.groupId &&
                        animal.propositoId == p.purposeId,
                  )) &&
              _tipoAnimalId != null &&
              isAnimalEligibleForBaja(
                animal,
                tipoAnimalId: _tipoAnimalId!,
                fechaBaja: _fechaBaja,
              ),
        )
        .toList(growable: false);

    final groupLabels = <String, String>{};
    for (final animal in animalesElegiblesPorTipo) {
      final id = animal.grupoId;
      if (id != null) groupLabels[id] = animal.grupoNombre;
    }
    final groups = groupLabels.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final groupId = groupLabels.containsKey(_groupId) ? _groupId : null;
    final animalesElegibles = animalesElegiblesPorTipo
        .where((animal) => groupId == null || animal.grupoId == groupId)
        .where((animal) {
          final query = _query.trim().toLowerCase();
          if (query.isEmpty) {
            return true;
          }

          final bracelet = animal.brazalete?.toString() ?? '';
          return bracelet.contains(query) ||
              animal.grupoNombre.toLowerCase().contains(query) ||
              animal.tipoNombre.toLowerCase().contains(query);
        })
        .toList(growable: false);

    final selectedAnimals = (animalesAsync.value ?? const <Animal>[])
        .where((animal) => _selectedAnimalIds.contains(animal.id))
        .toList(growable: false);
    final incomeReason =
        razonesAsync.value?.any(
          (r) => r.id == _razonBajaId && r.generatesIncome == true,
        ) ??
        false;
    final matchingPeriods = (_periods ?? const <GroupEconomicsPeriod>[])
        .where(
          (p) =>
              p.source == GroupMetricsSource.live &&
              p.closedOn == null &&
              selectedAnimals.any(
                (a) => a.grupoId == p.groupId && a.propositoId == p.purposeId,
              ),
        )
        .toList();
    final purposes = _periods == null
        ? const <CatalogoItem>[]
        : ref.watch(propositosProvider(widget.granjaId)).value ??
              const <CatalogoItem>[];

    return PopScope(
      canPop: _pendingSale == null && !_guardando,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.6,
          maxChildSize: 0.96,
          expand: false,
          builder: (context, scrollController) {
            return Material(
              key: const Key('registrar-baja-sheet'),
              color: widget.isDark ? AppColors.bg : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: ListView(
                key: const Key('registrar-baja-scroll-view'),
                controller: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  if (_pendingSale != null)
                    Text(context.l10n.groupMeatPendingRetry),
                  AbsorbPointer(
                    absorbing: _pendingSale != null || _guardando,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: widget.isDark
                                  ? AppColors.border1lg
                                  : AppColors.border1,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Nueva baja',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: widget.isDark
                                ? AppColors.textPrimary
                                : AppColors.textPrimaryLg,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Selecciona los animales activos que deseas marcar como baja.',
                          style: TextStyle(
                            fontSize: 13,
                            color: widget.isDark
                                ? AppColors.textSecondary
                                : AppColors.textSecondaryLg,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (widget.saleOnly)
                          Text(context.l10n.groupMeatSalePhysical),
                        tiposAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (error, _) => Text('Error: $error'),
                          data: (tipos) => CompactDropdownFormField<String>(
                            key: const Key('baja-animal-type-field'),
                            dropdownKey: const Key('baja-animal-type-dropdown'),
                            label: 'Tipo de animal',
                            value: _tipoAnimalId,
                            items: tipos.map((tipo) => tipo.id).toList(),
                            itemLabelBuilder: (id) => tipos
                                .firstWhere((tipo) => tipo.id == id)
                                .nombre,
                            itemKeyBuilder: (id) =>
                                Key('baja-animal-type-option-$id'),
                            hintText: 'Selecciona un tipo',
                            onChanged: (value) {
                              setState(() {
                                _tipoAnimalId = value;
                                _groupId = null;
                                _chosenPeriod = null;
                                _selectedAnimalIds.clear();
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        CompactDropdownFormField<String?>(
                          dropdownKey: const ValueKey(
                            AppWidgetKeys.bajaGroupFilter,
                          ),
                          label: l10n.financePhysicalGroupsHeading,
                          value: groupId,
                          items: <String?>[
                            null,
                            ...groups.map((group) => group.key),
                          ],
                          itemLabelBuilder: (id) => id == null
                              ? l10n.financeCycleAnimalsFilterAll
                              : groupLabels[id] ?? l10n.notAvailableLabel,
                          enabled:
                              _pendingSale == null &&
                              !_guardando &&
                              _tipoAnimalId != null,
                          onChanged: (id) => setState(() => _groupId = id),
                        ),
                        const SizedBox(height: 14),
                        razonesAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (error, _) => Text('Error: $error'),
                          data: (razones) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Razón de baja',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: widget.isDark
                                      ? AppColors.textSecondary
                                      : AppColors.textSecondaryLg,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _RazonBajaSelector(
                                razones: widget.saleOnly
                                    ? razones
                                          .where(
                                            (r) => r.generatesIncome == true,
                                          )
                                          .toList()
                                    : razones,
                                seleccionadaId: _razonBajaId,
                                isDark: widget.isDark,
                                onSelected: (id) {
                                  setState(() => _razonBajaId = id);
                                  _ensurePeriods();
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        CompactDateField(
                          key: const Key('baja-date-field'),
                          label: 'Fecha',
                          value: _fechaBaja,
                          onTap: _seleccionarFecha,
                          formatter: (value) =>
                              DateFormat("d 'de' MMMM yyyy").format(value),
                        ),
                        const SizedBox(height: 16),
                        if (incomeReason && matchingPeriods.isNotEmpty) ...[
                          CompactLabeledField(
                            label: context.l10n.groupMeatSaleKg,
                            child: TextField(
                              key: const ValueKey(
                                AppWidgetKeys.groupMeatSaleKg,
                              ),
                              controller: _kgCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: compactInputDecoration(context),
                            ),
                          ),
                          CompactDropdownFormField<String>(
                            label: context.l10n.financeExpenseGroupTarget,
                            value:
                                (matchingPeriods.any(
                                      (p) => p.periodId == _chosenPeriod,
                                    )
                                    ? _chosenPeriod
                                    : null) ??
                                (matchingPeriods.length == 1
                                    ? matchingPeriods.single.periodId
                                    : null),
                            items: matchingPeriods
                                .map((p) => p.periodId)
                                .toList(),
                            itemLabelBuilder: (id) {
                              final p = matchingPeriods.firstWhere(
                                (p) => p.periodId == id,
                              );
                              final labels = purposes.where(
                                (v) => v.id == p.purposeId,
                              );
                              return '${p.groupName} · ${context.l10n.groupFoodPeriodLabel(labels.isEmpty ? context.l10n.notAvailableLabel : labels.single.nombre, DateFormat('yyyy-MM-dd').format(p.startsOn))}';
                            },
                            onChanged: (id) =>
                                setState(() => _chosenPeriod = id),
                          ),
                        ],
                        CompactLabeledField(
                          label: 'Importe (opcional)',
                          child: TextField(
                            key: const Key('baja-amount-field'),
                            controller: _importeCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: compactInputDecoration(
                              context,
                              prefixText: '\$ ',
                              hintText: '0.00',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        CompactLabeledField(
                          label: 'Notas (opcional)',
                          child: TextField(
                            key: const Key('baja-notes-field'),
                            controller: _notasCtrl,
                            maxLines: 3,
                            decoration: compactInputDecoration(
                              context,
                              hintText: 'Detalles adicionales…',
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        CompactLabeledField(
                          label: 'Buscar animal',
                          child: TextField(
                            key: const Key('baja-search-field'),
                            controller: _searchCtrl,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: compactInputDecoration(
                              context,
                              hintText: 'Brazalete, grupo o tipo',
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _SelectedAnimalsSummary(
                          animals: selectedAnimals,
                          isDark: widget.isDark,
                          onRemove: (animalId) => setState(
                            () => _selectedAnimalIds.remove(animalId),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Animales afectados',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: widget.isDark
                                ? AppColors.textPrimary
                                : AppColors.textPrimaryLg,
                          ),
                        ),
                        const SizedBox(height: 8),
                        animalesAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (error, _) => Text('Error: $error'),
                          data: (_) {
                            if (_tipoAnimalId == null) {
                              return _InfoBox(
                                isDark: widget.isDark,
                                message:
                                    'Selecciona un tipo para listar animales activos.',
                              );
                            }

                            if (animalesElegiblesPorTipo.isEmpty) {
                              return _InfoBox(
                                isDark: widget.isDark,
                                message:
                                    'No hay animales disponibles para este tipo y fecha.',
                              );
                            }

                            if (animalesElegibles.isEmpty) {
                              return _InfoBox(
                                isDark: widget.isDark,
                                message:
                                    'No hay animales que coincidan con la búsqueda.',
                              );
                            }

                            return Container(
                              constraints: const BoxConstraints(maxHeight: 280),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: widget.isDark
                                      ? AppColors.border1lg
                                      : AppColors.border1,
                                ),
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: animalesElegibles.length,
                                separatorBuilder: (_, _) => Divider(
                                  height: 1,
                                  color: widget.isDark
                                      ? AppColors.border1lg
                                      : AppColors.border1,
                                ),
                                itemBuilder: (context, index) {
                                  final animal = animalesElegibles[index];
                                  final selected = _selectedAnimalIds.contains(
                                    animal.id,
                                  );
                                  return CheckboxListTile(
                                    value: selected,
                                    onChanged: (_) => _toggleAnimal(animal.id),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    title: Text(
                                      animal.brazalete != null
                                          ? '#${animal.brazalete} · ${animal.tipoNombre}'
                                          : 'Sin brazalete · ${animal.tipoNombre}',
                                    ),
                                    subtitle: Text(
                                      [
                                        animal.grupoNombre,
                                        ...purposes
                                            .where(
                                              (p) => p.id == animal.propositoId,
                                            )
                                            .map((p) => p.nombre),
                                      ].join(' · '),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _guardando
                            ? 'Guardando…'
                            : _pendingSale != null
                            ? context.l10n.financeExpenseRetryPending
                            : 'Registrar baja',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _toggleAnimal(String animalId) {
    setState(() {
      _chosenPeriod = null;
      if (_selectedAnimalIds.contains(animalId)) {
        _selectedAnimalIds.remove(animalId);
      } else {
        _selectedAnimalIds.add(animalId);
      }
    });
    _ensurePeriods();
  }

  Future<void> _ensurePeriods() async {
    if (_periods != null) return;
    final animals =
        ref.read(animalesProvider(widget.granjaId)).value ?? const <Animal>[];
    if (!animals.any(
      (a) =>
          _selectedAnimalIds.contains(a.id) &&
          a.grupoId != null &&
          a.propositoId != null,
    )) {
      return;
    }
    try {
      final discover = await _nativeDiscoveryEnabled(
        animals.where((a) => _selectedAnimalIds.contains(a.id)).toList(),
      );
      if (!mounted || !discover) return;
      final periods = await ref
          .read(groupMeatRepositoryProvider)
          .periods(widget.granjaId);
      if (mounted) setState(() => _periods = periods);
    } catch (error) {
      if (mounted) _showMessage(animalMutationError(error, context.l10n));
    }
  }

  Future<bool> _nativeDiscoveryEnabled(List<Animal> selected) async {
    final reasons = await ref.read(razonesBajaProvider(widget.granjaId).future);
    if (!mounted ||
        !reasons.any(
          (r) => r.id == _razonBajaId && r.generatesIncome == true,
        )) {
      return false;
    }
    if (!selected.any((a) => a.grupoId != null && a.propositoId != null)) {
      return false;
    }
    final purposes = await ref.read(propositosProvider(widget.granjaId).future);
    if (!mounted) return false;
    final meatIds = purposes
        .where((p) => p.calculationCode == 'carne')
        .map((p) => p.id)
        .toSet();
    if (!selected.any(
      (a) => a.grupoId != null && meatIds.contains(a.propositoId),
    )) {
      return false;
    }
    // Only a confirmed same-farm disabled flag permits skipping native discovery.
    final access = await ref.read(
      economicsV2AccessProvider(widget.granjaId).future,
    );
    if (access.farmId != widget.granjaId) {
      throw const FormatException('Foreign economics access scope');
    }
    return access.enabled;
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaBaja,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (!mounted || fecha == null) {
      return;
    }

    final tipoAnimalId = _tipoAnimalId;
    final animales = ref
        .read(animalesProvider(widget.granjaId))
        .unwrapPrevious()
        .value;
    if (tipoAnimalId == null) {
      setState(() => _fechaBaja = fecha);
      return;
    }

    final reconciliation = reconcileBajaSelectionIfAvailable(
      selectedAnimalIds: _selectedAnimalIds,
      animals: animales,
      tipoAnimalId: tipoAnimalId,
      fechaBaja: fecha,
    );
    setState(() {
      _fechaBaja = fecha;
      if (reconciliation != null) {
        _selectedAnimalIds
          ..clear()
          ..addAll(reconciliation.eligibleIds);
      }
    });

    if (reconciliation != null && reconciliation.removedCount > 0) {
      _showMessage(_removedSelectionsMessage(reconciliation.removedCount));
    }
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    if (_pendingSale case final request?) {
      await _sendSale(request);
      return;
    }
    if (_tipoAnimalId == null) {
      _showMessage('Selecciona un tipo de animal.');
      return;
    }
    if (_razonBajaId == null) {
      _showMessage('Selecciona una razón de baja.');
      return;
    }
    if (_selectedAnimalIds.isEmpty) {
      _showMessage('Selecciona al menos un animal.');
      return;
    }

    setState(() => _guardando = true);
    try {
      final importeTexto = _importeCtrl.text.trim();
      final importe = importeTexto.isEmpty
          ? null
          : double.tryParse(importeTexto.replaceAll(',', '.'));
      if (importeTexto.isNotEmpty && importe == null) {
        _showMessage('Ingresa un importe válido.');
        return;
      }

      late final List<Animal> animales;
      try {
        animales = await ref.refresh(animalesProvider(widget.granjaId).future);
      } catch (_) {
        _showMessage(
          'No se pudo actualizar la lista de animales. Intenta nuevamente.',
        );
        return;
      }

      if (!mounted) {
        return;
      }

      final reconciliation = reconcileBajaSelection(
        selectedAnimalIds: _selectedAnimalIds,
        animals: animales,
        tipoAnimalId: _tipoAnimalId!,
        fechaBaja: _fechaBaja,
      );
      if (reconciliation.removedCount > 0) {
        setState(() {
          _selectedAnimalIds
            ..clear()
            ..addAll(reconciliation.eligibleIds);
        });
        _showMessage(
          'La selección cambió. ${_removedSelectionsMessage(reconciliation.removedCount)}',
        );
        return;
      }

      if (_selectedAnimalIds.isEmpty) {
        _showMessage('Selecciona al menos un animal.');
        return;
      }

      final selected = animales
          .where((a) => _selectedAnimalIds.contains(a.id))
          .toList();
      final reason = (await ref.read(
        razonesBajaProvider(widget.granjaId).future,
      )).where((r) => r.id == _razonBajaId);
      if (!mounted) return;
      final discover = await _nativeDiscoveryEnabled(selected);
      if (!mounted) return;
      if (discover) {
        // Always exhaust the authorized period read for a NEW intent, never a replay.
        final periods = await ref
            .read(groupMeatRepositoryProvider)
            .periods(widget.granjaId);
        if (!mounted) return;
        setState(() => _periods = periods);
        GroupEconomicsPeriod? period;
        try {
          period = nativeSalePeriod(widget.granjaId, selected, periods);
        } on ArgumentError {
          _showMessage(context.l10n.groupMeatSaleScope);
          return;
        }
        if (period != null &&
            reason.length == 1 &&
            reason.single.generatesIncome == true) {
          if (_chosenPeriod != null && _chosenPeriod != period.periodId) {
            _showMessage(context.l10n.groupMeatSaleScope);
            return;
          }
          try {
            _pendingSale = GroupMeatSale(
              period: period,
              animals: selected,
              soldOn: _fechaBaja,
              kg: _kgCtrl.text.trim().replaceAll(',', '.'),
              amount: _importeCtrl.text.trim().replaceAll(',', '.'),
              reasonId: reason.single.id,
              notes: _notasCtrl.text.isEmpty ? null : _notasCtrl.text,
            );
          } on ArgumentError {
            _showMessage(context.l10n.groupMeatSaleInvalid);
            return;
          }
          await _sendSale(_pendingSale!);
          return;
        }
      }

      if (widget.requireNativePeriod) {
        _showMessage(context.l10n.groupMeatSaleScope);
        return;
      }
      await ref
          .read(animalesRepositoryProvider)
          .registrarBajaAnimales(
            RegistrarBajaAnimalesInput(
              granjaId: widget.granjaId,
              tipoAnimalId: _tipoAnimalId!,
              razonBajaId: _razonBajaId!,
              fechaBaja: _fechaBaja,
              animalIds: _selectedAnimalIds.toList(growable: false),
              importeTotal: importe,
              notas: _notasCtrl.text.trim().isEmpty
                  ? null
                  : _notasCtrl.text.trim(),
            ),
          );

      invalidateAnimalesInventoryMutationProviders(ref, widget.granjaId);

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              _selectedAnimalIds.length == 1
                  ? 'Baja registrada correctamente'
                  : 'Bajas registradas correctamente',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage(animalMutationError(error, context.l10n));
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  Future<void> _sendSale(GroupMeatSale request) async {
    setState(() => _guardando = true);
    try {
      if (ref.read(groupMeatMutationProvider(widget.granjaId)).isLoading) {
        await ref.read(groupMeatMutationProvider(widget.granjaId).future);
      }
      if (!mounted) return;
      await ref
          .read(groupMeatMutationProvider(widget.granjaId).notifier)
          .sell(request, cycleId: widget.cycleId);
      if (!mounted) return;
      setState(() {
        _pendingSale = null;
        _guardando = false;
      });
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      if (isConfirmedNativeRejection(error)) {
        setState(() => _pendingSale = null);
      }
      _showMessage(animalMutationError(error, context.l10n));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String _removedSelectionsMessage(int count) => count == 1
      ? 'Se quitó 1 animal porque ya no es válido para la fecha seleccionada.'
      : 'Se quitaron $count animales porque ya no son válidos para la fecha seleccionada.';

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RazonBajaSelector extends StatelessWidget {
  const _RazonBajaSelector({
    required this.razones,
    required this.seleccionadaId,
    required this.isDark,
    required this.onSelected,
  });

  final List<CatalogoItem> razones;
  final String? seleccionadaId;
  final bool isDark;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: razones
          .map((razon) {
            final active = razon.id == seleccionadaId;
            return ChoiceChip(
              label: Text(razon.nombre),
              selected: active,
              onSelected: (_) => onSelected(razon.id),
              selectedColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.18),
              labelStyle: TextStyle(
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : (isDark
                          ? AppColors.textPrimary
                          : AppColors.textPrimaryLg),
              ),
              backgroundColor: isDark ? AppColors.bgCard2 : AppColors.bgLight,
              side: BorderSide(
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : (isDark ? AppColors.border1lg : AppColors.border1),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _SelectedAnimalsSummary extends StatelessWidget {
  const _SelectedAnimalsSummary({
    required this.animals,
    required this.isDark,
    required this.onRemove,
  });

  final List<Animal> animals;
  final bool isDark;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.textPrimary : AppColors.textPrimaryLg;
    final helperColor = isDark
        ? AppColors.textSecondary
        : AppColors.textSecondaryLg;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : AppColors.bgLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.border1lg : AppColors.border1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            animals.isEmpty
                ? 'No hay animales seleccionados'
                : '${animals.length} animal${animals.length == 1 ? '' : 'es'} seleccionado${animals.length == 1 ? '' : 's'}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          if (animals.isEmpty)
            Text(
              'Marca uno o más animales activos para registrar la baja.',
              style: TextStyle(fontSize: 12, color: helperColor),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final animal in animals)
                  InputChip(
                    label: Text(
                      animal.brazalete != null
                          ? '#${animal.brazalete} · ${animal.grupoNombre}'
                          : 'Sin brazalete · ${animal.grupoNombre}',
                    ),
                    onDeleted: () => onRemove(animal.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.isDark, required this.message});

  final bool isDark;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : AppColors.bgLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.border1lg : AppColors.border1,
        ),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppColors.textSecondary : AppColors.textSecondaryLg,
        ),
      ),
    );
  }
}
