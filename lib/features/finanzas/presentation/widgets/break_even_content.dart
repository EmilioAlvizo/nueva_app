import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_layout.dart';
import '../../../../core/extensions/localization_extension.dart';
import 'break_even_card.dart';
import 'meat_break_even_card.dart';

class BreakEvenContent extends StatelessWidget {
  const BreakEvenContent({
    required this.title,
    required this.subtitle,
    required this.meatCards,
    required this.cards,
    required this.onRefresh,
    this.leading,
    this.message,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<MeatBreakEvenCardViewData> meatCards;
  final List<BreakEvenCardViewData> cards;
  final Future<void> Function() onRefresh;
  final Widget? leading;
  final Widget? message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final postPaddingWidth = constraints.maxWidth - AppSpacing.md * 2;
        final width = math.min(postPaddingWidth, AppSizes.maxContentWidth);
        final columns = width >= AppSizes.expandedBreakpoint
            ? 3
            : width >= AppSizes.mediumBreakpoint
            ? 2
            : 1;
        final cardWidth = (width - (columns - 1) * AppSpacing.md) / columns;

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            child: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (leading case final inventory?) ...[
                      inventory,
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    ?message,
                    if (meatCards.isNotEmpty)
                      Text(
                        l10n.financeLegacyMeatHeading,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    for (final card in meatCards) ...[
                      MeatBreakEvenCard(data: card),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (cards.isNotEmpty)
                      Text(
                        l10n.financeLegacyEggHeading,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final card in cards)
                          SizedBox(
                            width: cardWidth,
                            child: BreakEvenCard(data: card),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
