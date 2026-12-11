import 'package:flutter/material.dart';

import '../../../../core/extensions/primitive_formatting_extensions.dart';
import '../../../../core/testing/app_widget_keys.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/theme/finance_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ciclos/domain/economics_v2_models.dart';
import '../../domain/entities/group_economics.dart';

final class MeatBreakEvenCardViewData {
  const MeatBreakEvenCardViewData({
    String? cycleId,
    String? periodId,
    required this.title,
    required this.subtitle,
    required this.breakEvenLabel,
    required this.resultValue,
    required this.resultUnit,
    required this.totalCostValue,
    required this.totalCostsLabel,
    required this.feedLabel,
    required this.feedValue,
    required this.extrasLabel,
    required this.extrasValue,
    required this.revenueValue,
    required this.revenueLabel,
    required this.metricsText,
    required this.footerText,
    required this.semanticsLabel,
  }) : assert((cycleId == null) != (periodId == null)),
       _cycleId = cycleId,
       _periodId = periodId;

  final String? _cycleId;
  final String? _periodId;
  String get cardId => _periodId ?? _cycleId!;
  // Compatibility for existing Cycle presentation callers, not a domain ID.
  String get cycleId => cardId;
  final String title;
  final String subtitle;
  final String breakEvenLabel;
  final String resultValue;
  final String resultUnit;
  final String totalCostValue;
  final String totalCostsLabel;
  final String feedLabel;
  final String feedValue;
  final String extrasLabel;
  final String extrasValue;
  final String revenueValue;
  final String revenueLabel;
  final String metricsText;
  final String footerText;
  final String semanticsLabel;
}

abstract final class MeatBreakEvenCardDataMapper {
  static MeatBreakEvenCardViewData mapGroupPeriod({
    required GroupEconomicsPeriod period,
    required String groupName,
    required DateTime today,
    required AppLocalizations l10n,
  }) {
    final values = period.metrics;
    String money(num? value) => value == null
        ? l10n.financeMeatBreakEvenUnavailable
        : value.toDouble().formatCompactCurrency(l10n);
    final acquisition = values[GroupMetric.acquisitionCost];
    final direct = values[GroupMetric.directExpenseTotal];
    final total = values[GroupMetric.totalCost];
    final revenue = values[GroupMetric.animalSaleRevenue];
    final count = values[GroupMetric.animalCount];
    final sales = values[GroupMetric.saleCount];
    final feedKg = values[GroupMetric.feedKgTotal];
    final balance =
        revenue != null && total != null && count != null && count > 0
        ? (revenue - total) / count
        : null;
    final title = l10n.financeMeatBreakEvenTitle(groupName);
    final resultValue = money(balance);
    final totalValue = money(total);
    final revenueValue = money(revenue);
    final baseMetrics = count != null && sales != null && feedKg != null
        ? l10n.financeMeatBreakEvenMetrics(
            count.toInt(),
            sales.toInt(),
            feedKg.toDouble().formatDecimal(l10n),
          )
        : l10n.financeMeatBreakEvenUnavailable;
    final metricsText = l10n.groupMeatMetrics(
      baseMetrics,
      values[GroupMetric.activeAnimalCount]?.toString() ??
          l10n.financeMeatBreakEvenUnavailable,
      values[GroupMetric.saleableKg]?.toDouble().formatDecimal(l10n) ??
          l10n.financeMeatBreakEvenUnavailable,
    );
    final start = DateTime.utc(
      period.startsOn.year,
      period.startsOn.month,
      period.startsOn.day,
    );
    final clock = today.toUtc();
    final endpoint = period.closedOn ?? clock;
    final end = DateTime.utc(endpoint.year, endpoint.month, endpoint.day);
    final days = end.difference(start).inDays + 1;
    final footer = l10n.financeMeatBreakEvenPeriod(
      start.formatShortDate(l10n),
      end.formatShortDate(l10n),
      days < 1 ? 1 : days,
    );
    return MeatBreakEvenCardViewData(
      periodId: period.periodId,
      title: title,
      subtitle: period.source == GroupMetricsSource.live
          ? l10n.financeGroupsLive
          : l10n.financeGroupsSnapshot,
      breakEvenLabel: l10n.financeMeatBreakEvenLabel,
      resultValue: resultValue,
      resultUnit: l10n.financeMeatBreakEvenPerAnimal,
      totalCostValue: totalValue,
      totalCostsLabel: l10n.financeMeatBreakEvenTotalCosts,
      feedLabel: l10n.financeMeatBreakEvenFeed,
      feedValue: money(values[GroupMetric.feedCost]),
      extrasLabel: l10n.financeMeatBreakEvenExtras,
      extrasValue: money(
        acquisition == null || direct == null ? null : acquisition + direct,
      ),
      revenueValue: revenueValue,
      revenueLabel: l10n.financeMeatBreakEvenRevenue,
      metricsText: metricsText,
      footerText: footer,
      semanticsLabel: l10n.financeMeatBreakEvenSemantics(
        title,
        resultValue,
        totalValue,
        revenueValue,
        metricsText,
        footer,
      ),
    );
  }

  static MeatBreakEvenCardViewData map({
    required EconomicsV2CycleSummary summary,
    required EconomicsV2MeatCycleMetrics metrics,
    required DateTime today,
    required AppLocalizations l10n,
  }) {
    final groupName = summary.latestLinkedGroupName?.trim();
    final title = l10n.financeMeatBreakEvenTitle(
      groupName == null || groupName.isEmpty
          ? l10n.financeCycleAnimalsWithoutGroup
          : groupName,
    );
    final resultValue = switch (metrics.balancePerAnimal) {
      final value? => value.formatCompactCurrency(l10n),
      null => l10n.financeMeatBreakEvenUnavailable,
    };
    final totalCostValue = metrics.totalCost.formatCompactCurrency(l10n);
    final revenueValue = metrics.animalSaleRevenue.formatCompactCurrency(l10n);
    final metricsText = l10n.financeMeatBreakEvenMetrics(
      metrics.animalCount,
      metrics.saleCount,
      metrics.feedKgTotal.formatDecimal(l10n),
    );
    final end = summary.meatDisplayEndOn(today);
    final footerText = l10n.financeMeatBreakEvenPeriod(
      summary.startsOn.formatShortDate(l10n),
      end.formatShortDate(l10n),
      summary.meatDisplayDayCount(today),
    );

    return MeatBreakEvenCardViewData(
      cycleId: summary.cycleId,
      title: title,
      subtitle: l10n.financeMeatBreakEvenSubtitle,
      breakEvenLabel: l10n.financeMeatBreakEvenLabel,
      resultValue: resultValue,
      resultUnit: l10n.financeMeatBreakEvenPerAnimal,
      totalCostValue: totalCostValue,
      totalCostsLabel: l10n.financeMeatBreakEvenTotalCosts,
      feedLabel: l10n.financeMeatBreakEvenFeed,
      feedValue: metrics.feedCost.formatCompactCurrency(l10n),
      extrasLabel: l10n.financeMeatBreakEvenExtras,
      extrasValue: (summary.directExpenseTotal + metrics.acquisitionCost)
          .formatCompactCurrency(l10n),
      revenueValue: revenueValue,
      revenueLabel: l10n.financeMeatBreakEvenRevenue,
      metricsText: metricsText,
      footerText: footerText,
      semanticsLabel: l10n.financeMeatBreakEvenSemantics(
        title,
        resultValue,
        totalCostValue,
        revenueValue,
        metricsText,
        footerText,
      ),
    );
  }
}

class MeatBreakEvenCard extends StatelessWidget {
  const MeatBreakEvenCard({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return Semantics(
      key: ValueKey(AppWidgetKeys.financeMeatBreakEvenCard(data.cardId)),
      container: true,
      label: data.semanticsLabel,
      child: Card.filled(
        color: finance.cycleSurface,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.financeCardRadius),
        ),
        child: Stack(
          children: [
            MeatBreakEvenDecoration(cycleId: data.cardId),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MeatBreakEvenHero(data: data),
                      const SizedBox(height: AppSpacing.lg),
                      MeatBreakEvenEconomicPanels(data: data),
                      const SizedBox(height: AppSpacing.md),
                      MeatBreakEvenMetricBand(data: data),
                    ],
                  ),
                ),
                MeatBreakEvenFooter(data: data),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MeatBreakEvenHero extends StatelessWidget {
  const MeatBreakEvenHero({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth <
            AppSizes.financeMeatCardBreakpoint * textScale;
        final ring = MeatBreakEvenRing(data: data);
        final header = MeatBreakEvenHeader(data: data);
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ring,
              const SizedBox(height: AppSpacing.md),
              header,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ring,
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: header),
          ],
        );
      },
    );
  }
}

class MeatBreakEvenRing extends StatelessWidget {
  const MeatBreakEvenRing({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final dimension = textScale > 1
        ? AppSizes.financeMeatRingMaxExtent
        : AppSizes.financeMeatRingMinExtent;
    return SizedBox.square(
      dimension: dimension,
      child: DecoratedBox(
        key: ValueKey(AppWidgetKeys.financeMeatBreakEvenRing(data.cardId)),
        decoration: BoxDecoration(
          color: finance.cycleSurface,
          shape: BoxShape.circle,
          border: Border.all(
            color: finance.cyclePositiveAction,
            width: AppSizes.financeMeatRingStroke,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.resultValue,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: finance.cycleOnSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  data.resultUnit,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: finance.cycleOnSurfaceMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MeatBreakEvenHeader extends StatelessWidget {
  const MeatBreakEvenHeader({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: finance.cycleOnSurface,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          data.subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: finance.cycleOnSurfaceMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        DecoratedBox(
          key: ValueKey(AppWidgetKeys.financeMeatBreakEvenChip(data.cardId)),
          decoration: BoxDecoration(
            color: finance.cyclePositiveAction,
            borderRadius: BorderRadius.circular(AppRadii.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Text(
              data.breakEvenLabel,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: finance.cycleOnPositiveAction,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MeatBreakEvenEconomicPanels extends StatelessWidget {
  const MeatBreakEvenEconomicPanels({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final textTheme = Theme.of(context).textTheme;
        final costStyle = textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: AppSizes.financeMetricValueFont,
        );
        final costValues = [
          data.totalCostValue,
          data.feedValue,
          data.extrasValue,
        ];
        final costWidth =
            costValues.fold<double>(0, (width, value) {
              final measured = MeatBreakEvenCostLine.measure(
                context,
                value,
                costStyle,
              );
              return measured > width ? measured : width;
            }) +
            AppSpacing.md * 2 +
            AppSpacing.xs * 2;
        final revenueWidth =
            MeatBreakEvenCostLine.measure(
              context,
              data.revenueValue,
              textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ) +
            AppSpacing.md * 2;
        final panelWidth = constraints.maxWidth - AppSpacing.sm;
        final stacked =
            constraints.maxWidth <
                AppSizes.financeMeatCardBreakpoint * textScale ||
            costWidth > panelWidth * 3 / 5 ||
            revenueWidth > panelWidth * 2 / 5;
        final costs = MeatBreakEvenCostsPanel(data: data);
        final revenue = MeatBreakEvenRevenuePanel(data: data);
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              costs,
              const SizedBox(height: AppSpacing.sm),
              revenue,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: costs),
            const SizedBox(width: AppSpacing.sm),
            Expanded(flex: 2, child: revenue),
          ],
        );
      },
    );
  }
}

class MeatBreakEvenCostsPanel extends StatelessWidget {
  const MeatBreakEvenCostsPanel({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    final totalStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
      color: finance.cycleOnSurface,
      fontWeight: FontWeight.w900,
      fontSize: AppSizes.financeMetricValueFont,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.financeMeatPanelMinHeight,
      ),
      child: DecoratedBox(
        key: ValueKey(AppWidgetKeys.financeMeatBreakEvenCosts(data.cardId)),
        decoration: BoxDecoration(
          color: finance.cycleSurfaceElevated,
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final totalWidth = MeatBreakEvenCostLine.measure(
                context,
                data.totalCostValue,
                totalStyle,
              );
              final feedWidth = MeatBreakEvenCostLine.requiredWidth(
                context,
                data.feedLabel,
                data.feedValue,
              );
              final extrasWidth = MeatBreakEvenCostLine.requiredWidth(
                context,
                data.extrasLabel,
                data.extrasValue,
              );
              final splitWidth = constraints.maxWidth - AppSpacing.lg;
              final stacked =
                  totalWidth > splitWidth * 2 / 5 ||
                  feedWidth > splitWidth * 3 / 5 ||
                  extrasWidth > splitWidth * 3 / 5;
              final lineWidth = stacked
                  ? constraints.maxWidth
                  : splitWidth * 3 / 5;
              final total = Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      data.totalCostValue,
                      maxLines: 1,
                      softWrap: false,
                      style: totalStyle,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    data.totalCostsLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: finance.cycleOnSurfaceMuted,
                      fontSize: AppSizes.financeMetricLabelFont,
                    ),
                  ),
                ],
              );
              final lines = Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MeatBreakEvenCostLine(
                    color: finance.cyclePositiveAction,
                    label: data.feedLabel,
                    value: data.feedValue,
                    stacked: feedWidth > lineWidth,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  MeatBreakEvenCostLine(
                    color: finance.cyclePrimaryAction,
                    label: data.extrasLabel,
                    value: data.extrasValue,
                    stacked: extrasWidth > lineWidth,
                  ),
                ],
              );
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    total,
                    Divider(
                      height: AppSpacing.lg,
                      color: finance.cycleOnSurfaceMuted,
                    ),
                    lines,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 2, child: total),
                    VerticalDivider(
                      width: AppSpacing.lg,
                      color: finance.cycleOnSurfaceMuted,
                    ),
                    Expanded(flex: 3, child: lines),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class MeatBreakEvenCostLine extends StatelessWidget {
  const MeatBreakEvenCostLine({
    required this.color,
    required this.label,
    required this.value,
    this.stacked = false,
    super.key,
  });

  final Color color;
  final String label;
  final String value;
  final bool stacked;

  static double measure(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static double requiredWidth(
    BuildContext context,
    String label,
    String value,
  ) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return AppSpacing.xs * 3 +
        measure(
          context,
          label,
          style?.copyWith(fontSize: AppSizes.financeMetricLabelFont),
        ) +
        measure(
          context,
          value,
          style?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: AppSizes.financeMetricValueFont,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    final label = Text(
      this.label,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: finance.cycleOnSurfaceMuted,
        fontSize: AppSizes.financeMetricLabelFont,
      ),
    );
    final value = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        this.value,
        maxLines: 1,
        softWrap: false,
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: finance.cycleOnSurface,
          fontWeight: FontWeight.w800,
          fontSize: AppSizes.financeMetricValueFont,
        ),
      ),
    );
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: SizedBox.square(
            dimension: AppSpacing.xs,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label,
                    const SizedBox(height: AppSpacing.xxs),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: value,
                    ),
                  ],
                )
              : Row(
                  children: [
                    label,
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: value),
                  ],
                ),
        ),
      ],
    );
  }
}

class MeatBreakEvenRevenuePanel extends StatelessWidget {
  const MeatBreakEvenRevenuePanel({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppSizes.financeMeatPanelMinHeight,
      ),
      child: DecoratedBox(
        key: ValueKey(AppWidgetKeys.financeMeatBreakEvenRevenue(data.cardId)),
        decoration: BoxDecoration(
          color: finance.cyclePositiveAction,
          borderRadius: BorderRadius.circular(AppRadii.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    data.revenueValue,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: finance.cycleOnPositiveAction,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  data.revenueLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: finance.cycleOnPositiveAction,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MeatBreakEvenMetricBand extends StatelessWidget {
  const MeatBreakEvenMetricBand({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return Text(
      data.metricsText,
      key: ValueKey(AppWidgetKeys.financeMeatBreakEvenMetrics(data.cardId)),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: finance.cycleOnSurfaceMuted,
        fontWeight: FontWeight.w700,
        fontSize: AppSizes.financeCompactLineFont,
      ),
    );
  }
}

class MeatBreakEvenFooter extends StatelessWidget {
  const MeatBreakEvenFooter({required this.data, super.key});

  final MeatBreakEvenCardViewData data;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return DecoratedBox(
      key: ValueKey(AppWidgetKeys.financeMeatBreakEvenFooter(data.cardId)),
      decoration: BoxDecoration(
        color: finance.periodSurface,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppSizes.financeCardRadius),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Text(
          data.footerText,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: finance.onPeriodSurface,
            fontWeight: FontWeight.w800,
            fontSize: AppSizes.financePeriodFont,
          ),
        ),
      ),
    );
  }
}

class MeatBreakEvenDecoration extends StatelessWidget {
  const MeatBreakEvenDecoration({required this.cycleId, super.key});

  final String cycleId;

  @override
  Widget build(BuildContext context) {
    final finance = FinanceTheme.of(context);
    return Positioned(
      top: -AppSizes.financeDecorationLarge / 2,
      right: -AppSizes.financeDecorationLarge / 2,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: SizedBox.square(
            dimension: AppSizes.financeDecorationLarge,
            child: DecoratedBox(
              key: ValueKey(
                AppWidgetKeys.financeMeatBreakEvenDecoration(cycleId),
              ),
              decoration: BoxDecoration(
                color: finance.cycleSurfaceElevated,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
