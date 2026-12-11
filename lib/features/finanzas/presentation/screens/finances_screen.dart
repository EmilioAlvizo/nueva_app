import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/feature_flags.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/primitive_formatting_extensions.dart';
import '../../../../core/testing/app_widget_keys.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/finance_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../animales/animales_provider.dart';
import '../../../ciclos/domain/economics_v2_models.dart';
import '../../../ciclos/presentation/providers/cycle_providers.dart';
import '../../../ciclos/presentation/screens/finance_cycles_section.dart';
import '../../domain/entities/break_even_point.dart';
import '../providers/finances_providers.dart';
import '../providers/group_economics_providers.dart';
import '../widgets/break_even_card.dart';
import '../widgets/break_even_content.dart';
import '../widgets/finance_states.dart';
import '../widgets/finance_tab_bar.dart';
import '../widgets/meat_break_even_card.dart';
import 'finance_expenses_screen_section.dart';
import 'finance_physical_groups_section.dart';

class FinancesScreen extends ConsumerStatefulWidget {
  const FinancesScreen({
    required this.farmId,
    this.initialTab = FinanceTab.balance,
    super.key,
  });

  final String farmId;
  final FinanceTab initialTab;

  @override
  ConsumerState<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends ConsumerState<FinancesScreen> {
  late final PageController _pageController;
  late FinanceTab _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _pageController = PageController(initialPage: widget.initialTab.index);
  }

  @override
  void didUpdateWidget(covariant FinancesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab == widget.initialTab ||
        _selectedTab == widget.initialTab) {
      return;
    }
    _selectedTab = widget.initialTab;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(widget.initialTab.index);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final finance = FinanceTheme.of(context);
    final usesCyclePalette = _selectedTab == FinanceTab.cycles;
    final items = [
      FinanceTabItem(
        tab: FinanceTab.balance,
        role: FinanceTabRole.balance,
        label: l10n.financeTabBalance,
        asset: 'assets/goal.png',
        keyValue: AppWidgetKeys.financeBalanceTab,
      ),
      FinanceTabItem(
        tab: FinanceTab.income,
        role: FinanceTabRole.income,
        label: l10n.financeTabIncome,
        asset: 'assets/income.png',
        keyValue: AppWidgetKeys.financeIncomeTab,
      ),
      FinanceTabItem(
        tab: FinanceTab.expenses,
        role: FinanceTabRole.expenses,
        label: l10n.financeTabExpenses,
        asset: 'assets/outcome.png',
        keyValue: AppWidgetKeys.financeExpensesTab,
      ),
      FinanceTabItem(
        tab: FinanceTab.charts,
        role: FinanceTabRole.charts,
        label: l10n.financeTabCharts,
        asset: 'assets/chart.png',
        keyValue: AppWidgetKeys.financeChartsTab,
      ),
      FinanceTabItem(
        tab: FinanceTab.cycles,
        role: FinanceTabRole.cycles,
        label: l10n.financeTabCycles,
        asset: 'assets/chicken.png',
        keyValue: AppWidgetKeys.financeCyclesTab,
      ),
    ];
    final pages = [
      FinanceBalanceSection(farmId: widget.farmId),
      FinanceMessageState(
        key: const ValueKey(AppWidgetKeys.financeIncomeUnavailable),
        title: l10n.financeIncomeUnavailableTitle,
        message: l10n.financeIncomeUnavailableMessage,
        note: l10n.financeNoFabricatedData,
        asset: 'assets/income.png',
      ),
      FinanceExpensesScreenSection(farmId: widget.farmId),
      FinanceMessageState(
        key: const ValueKey(AppWidgetKeys.financeChartsUnavailable),
        title: l10n.financeChartsUnavailableTitle,
        message: l10n.financeChartsUnavailableMessage,
        note: l10n.financeNoFabricatedData,
        asset: 'assets/chart_filled.png',
      ),
      FinanceCyclesSection(farmId: widget.farmId),
    ];

    return Scaffold(
      backgroundColor: usesCyclePalette ? finance.cycleCanvas : null,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xs),
            FinanceTabBar(
              items: items,
              selected: _selectedTab,
              onSelected: _selectTab,
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: PageView(
                key: const ValueKey(AppWidgetKeys.financePages),
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: pages,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectTab(FinanceTab tab) {
    if (_pageController.hasClients) {
      unawaited(
        _pageController.animateToPage(
          tab.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        ),
      );
      return;
    }

    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients || _selectedTab != tab) {
        return;
      }
      _pageController.jumpToPage(tab.index);
    });
  }

  void _onPageChanged(int index) {
    final tab = FinanceTab.values[index];
    if (tab == FinanceTab.expenses) {
      ref.invalidate(financeExpensesProvider(widget.farmId));
    }
    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);
  }
}

class FinanceBalanceSection extends ConsumerWidget {
  const FinanceBalanceSection({required this.farmId, super.key});

  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final inventory = ref.watch(gruposProvider(farmId));
    final groupEconomics = economicsV2Enabled
        ? ref.watch(groupEconomicsListProvider(farmId))
        : null;
    final noLoadedPeriods = switch (groupEconomics) {
      AsyncData(:final value) =>
        value.page.items.isEmpty && value.page.nextCursor == null,
      _ => false,
    };
    final points = ref.watch(breakEvenPointsProvider(farmId));
    final access = economicsV2Enabled
        ? ref.watch(economicsV2AccessProvider(farmId))
        : null;
    final canLoadMeatSummaries = switch (access) {
      AsyncData(:final value) =>
        value.enabled &&
            value.canEdit &&
            (value.role == 'owner' || value.role == 'editor'),
      _ => false,
    };
    final meatSummaries = canLoadMeatSummaries
        ? ref.watch(economicsV2CycleSummariesProvider(farmId))
        : null;
    final today = DateTimeFormatting.nowLocal();
    final meatCards = switch (meatSummaries) {
      AsyncData(:final value) => [
        for (final summary in value.summaries)
          if (summary case EconomicsV2CycleSummary(
            purpose: EconomicsV2Purpose.carne,
            meatMetrics: final metrics?,
          ))
            MeatBreakEvenCardDataMapper.map(
              summary: summary,
              metrics: metrics,
              today: today,
              l10n: l10n,
            ),
      ],
      _ => const <MeatBreakEvenCardViewData>[],
    };
    final meatIsPending = switch ((access, meatSummaries)) {
      (AsyncLoading(), _) => true,
      (_, AsyncLoading()) => true,
      _ => false,
    };

    Widget? legacyMessage;
    if (points case AsyncLoading()) {
      legacyMessage = const Center(
        key: ValueKey(AppWidgetKeys.financeLoading),
        child: CircularProgressIndicator(),
      );
    } else if (points case AsyncError()) {
      legacyMessage = Column(
        key: const ValueKey(AppWidgetKeys.financeError),
        children: [
          Text(l10n.financeErrorTitle),
          Text(l10n.financeErrorMessage),
          TextButton(
            key: const ValueKey(AppWidgetKeys.financeRetry),
            onPressed: () => ref.invalidate(breakEvenPointsProvider(farmId)),
            child: Text(l10n.financeRetry),
          ),
        ],
      );
    }
    final eggPoints = switch (points) {
      AsyncData(:final value) => value,
      _ => const <BreakEvenPoint>[],
    };
    if (legacyMessage == null &&
        eggPoints.isEmpty &&
        meatCards.isEmpty &&
        meatIsPending) {
      legacyMessage = const Center(
        key: ValueKey(AppWidgetKeys.financeLoading),
        child: CircularProgressIndicator(),
      );
    }
    // A global empty state requires confirmed empty inventory and meat coverage.
    if (inventory case AsyncData(value: final groups)
        when legacyMessage == null &&
            eggPoints.isEmpty &&
            meatCards.isEmpty &&
            groups.isEmpty &&
            noLoadedPeriods) {
      legacyMessage = Column(
        key: const ValueKey(AppWidgetKeys.financeEmpty),
        children: [
          Text(l10n.financeBalanceEmptyTitle),
          Text(l10n.financeBalanceEmptyMessage),
        ],
      );
    }

    return BreakEvenContent(
      title: l10n.financeBalanceHeading,
      subtitle: l10n.financeBalanceSubtitle,
      leading: FinancePhysicalGroupsSection(
        farmId: farmId,
        inventory: inventory,
      ),
      message: legacyMessage,
      meatCards: meatCards,
      cards: [
        for (final point in eggPoints) BreakEvenCardDataMapper.map(point, l10n),
      ],
      onRefresh: () async {
        ref.invalidate(gruposProvider(farmId));
        final groupsRefresh = economicsV2Enabled
            ? ref.read(groupEconomicsListProvider(farmId).notifier).refresh()
            : Future<void>.value();
        ref.invalidate(breakEvenPointsProvider(farmId));
        if (canLoadMeatSummaries) {
          ref.invalidate(economicsV2CycleSummariesProvider(farmId));
        }
        try {
          await Future.wait<Object?>([
            groupsRefresh,
            ref.read(gruposProvider(farmId).future),
            ref.read(breakEvenPointsProvider(farmId).future),
            if (canLoadMeatSummaries)
              ref.read(economicsV2CycleSummariesProvider(farmId).future),
          ]);
        } on Object {
          // Each provider exposes its own refreshed error state to the UI.
        }
      },
    );
  }
}

abstract final class BreakEvenCardDataMapper {
  static BreakEvenCardViewData map(
    BreakEvenPoint point,
    AppLocalizations l10n,
  ) {
    final price = switch (point.breakEvenPrice) {
      final value? => value.formatCurrency(l10n),
      null => l10n.notAvailableLabel,
    };
    final (:marginLabel, :marginRole) = switch (point.marginPercentage) {
      double value when value >= 0 => (
        marginLabel: l10n.financeMarginValue(value.formatSignedDecimal(l10n)),
        marginRole: FinanceMarginRole.positive,
      ),
      double value => (
        marginLabel: l10n.financeMarginValue(value.formatSignedDecimal(l10n)),
        marginRole: FinanceMarginRole.negative,
      ),
      null => (
        marginLabel: l10n.financeMarginUnavailable,
        marginRole: FinanceMarginRole.unavailable,
      ),
    };
    final secondaryMetricsText = l10n.financeCompactMetrics(
      point.weightedAverageBirds.formatFixedTwoDecimals(l10n),
      _formatPerBirdMetric(point.eggsPerDayPerBird, l10n),
      _formatPerBirdMetric(point.feedPerDayPerBird, l10n),
    );

    return BreakEvenCardViewData(
      mixtureId: point.mixtureId,
      groupName: point.groupName,
      description: l10n.breakEvenCardDescription,
      priceLabel: l10n.breakEvenPricePerEggLabel,
      priceValue: price,
      marginLabel: marginLabel,
      marginRole: marginRole,
      primaryMetrics: [
        FinanceMetricViewData(
          role: FinanceMetricRole.cost,
          label: l10n.totalCostLabel,
          value: point.totalCost.formatCurrency(l10n),
          icon: Icons.payments_outlined,
        ),
        FinanceMetricViewData(
          role: FinanceMetricRole.eggs,
          label: l10n.goodEggsLabel,
          value: point.goodEggs.formatInteger(l10n),
          icon: Icons.egg_alt_outlined,
        ),
        FinanceMetricViewData(
          role: FinanceMetricRole.consumption,
          label: l10n.totalFeedConsumptionLabel,
          value: l10n.financeKilograms(
            point.totalFeedConsumption.formatDecimal(l10n),
          ),
          icon: Icons.grass_outlined,
        ),
      ],
      secondaryMetricsText: secondaryMetricsText,
      durationValue: l10n.financeDurationDays(point.mixtureDays),
      periodValue: l10n.financeDateRange(
        point.startedAt.formatShortDate(l10n),
        point.calculatedEndAt.formatShortDate(l10n),
      ),
      semanticsLabel: l10n.breakEvenCardSemantics(
        point.groupName,
        price,
        marginLabel,
      ),
    );
  }

  static String _formatPerBirdMetric(double? value, AppLocalizations l10n) =>
      switch (value) {
        final value? => value.formatFixedTwoDecimals(l10n),
        null => '-',
      };
}
