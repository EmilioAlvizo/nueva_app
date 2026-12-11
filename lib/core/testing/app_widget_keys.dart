abstract final class AppWidgetKeys {
  static const groupMeatSaleKg = 'groups.meat.sale.kg';
  static const cyclePhysicalSale = 'cycles.physical.sale';
  static String groupFoodPeriod(String? groupId) =>
      'groups.food.period.$groupId';
  static const groupMeatBaselinePurpose = 'groups.meat.baseline.purpose';
  static const groupMeatBaselineSubmit = 'groups.meat.baseline.submit';
  static String groupMeatBaselineCost(String id) =>
      'groups.meat.baseline.cost.$id';
  static String groupMeatBaselineAction(String id) =>
      'groups.meat.baseline.action.$id';
  static const eggPages = 'eggs.pages';
  static const eggFormSheet = 'eggs.form.sheet';
  static const eggFormDragHandle = 'eggs.form.drag-handle';
  static const eggFormIcon = 'eggs.form.icon';
  static const eggFormSubmit = 'eggs.form.submit';
  static const financeTabs = 'finances.tabs';
  static const financePages = 'finances.pages';
  static const financeBalanceTab = 'finances.tab.balance';
  static const financeIncomeTab = 'finances.tab.income';
  static const financeExpensesTab = 'finances.tab.expenses';
  static const financeChartsTab = 'finances.tab.charts';
  static const financeCyclesTab = 'finances.tab.cycles';
  static const financeHeader = 'finances.header';
  static const financeLoading = 'finances.balance.loading';
  static const financeError = 'finances.balance.error';
  static const financeRetry = 'finances.balance.retry';
  static const financeEmpty = 'finances.balance.empty';
  static const financeIncomeUnavailable = 'finances.income.unavailable';
  static const financeExpensesUnavailable = 'finances.expenses.unavailable';
  static const financeExpensesDashboard = 'finances.expenses.dashboard';
  static const financeExpensesLoading = 'finances.expenses.loading';
  static const financeExpensesError = 'finances.expenses.error';
  static const financeExpensesRetry = 'finances.expenses.retry';
  static const financeExpensesEmpty = 'finances.expenses.empty';
  static const financeExpensesAdd = 'finances.expenses.add';
  static const financeExpenseForm = 'finances.expenses.form';
  static const financeExpenseTarget = 'finances.expenses.form.target';
  static const financeExpenseDate = 'finances.expenses.form.date';
  static const financeExpenseAmount = 'finances.expenses.form.amount';
  static const financeExpenseCategory = 'finances.expenses.form.category';
  static const financeExpenseNote = 'finances.expenses.form.note';
  static const financeExpenseSubmit = 'finances.expenses.form.submit';
  static const financeExpenseDeleteDialog = 'finances.expenses.delete.dialog';
  static const financeExpenseDeleteCancel = 'finances.expenses.delete.cancel';
  static const financeExpenseDeleteConfirm = 'finances.expenses.delete.confirm';
  static const financeChartsUnavailable = 'finances.charts.unavailable';
  static const financeEconomicsV2Entry = 'finances.economics-v2.entry';
  static const financeCyclesLoading = 'finances.cycles.loading';
  static const financeCyclesError = 'finances.cycles.error';
  static const financeCyclesRetry = 'finances.cycles.retry';
  static const financeCyclesUnavailable = 'finances.cycles.unavailable';
  static const financeCyclesDisabled = 'finances.cycles.disabled';
  static const financeCyclesEmpty = 'finances.cycles.empty';
  static const financeCyclesAdd = 'finances.cycles.add';
  static const financeCyclesAggregate = 'finances.cycles.aggregate';
  static const financeCycleDeleteDialog = 'finances.cycles.delete.dialog';
  static const financeCycleDeleteCancel = 'finances.cycles.delete.cancel';
  static const financeCycleDeleteConfirm = 'finances.cycles.delete.confirm';
  static const financeCycleForm = 'finances.cycles.form';
  static const financeCyclePurpose = 'finances.cycles.form.purpose';
  static const financeCycleStartDate = 'finances.cycles.form.start-date';
  static const financeCycleEndDate = 'finances.cycles.form.end-date';
  static const financeCycleCreate = 'finances.cycles.form.create';
  static const financeCycleCancel = 'finances.cycles.form.cancel';
  static const financeCyclePending = 'finances.cycles.form.pending';
  static const financeCycleValidation = 'finances.cycles.form.validation';
  static const financeCycleInitialInfo = 'finances.cycles.form.initial-info';
  static const financeCycleWorkspace = 'finances.cycles.workspace';
  static const financeCycleWorkspaceBack = 'finances.cycles.workspace.back';
  static const financeCycleWorkspaceContextIndicator =
      'finances.cycles.workspace.context-indicator';
  static const financeCycleWorkspaceDetailContext =
      'finances.cycles.workspace.detail-context';
  static const financeCycleWorkspaceTitle = 'finances.cycles.workspace.title';
  static const financeCycleCompatibilityNotice =
      'finances.cycles.workspace.compatibility-notice';
  static const financeCycleOverview = 'finances.cycles.workspace.overview';
  static const financeCycleOverviewAnimalsMetric =
      'finances.cycles.workspace.overview.metric.animals';
  static const financeCycleOverviewExpensesMetric =
      'finances.cycles.workspace.overview.metric.expenses';
  static const financeCycleOverviewFeedMetric =
      'finances.cycles.workspace.overview.metric.feed';
  static const financeCycleOverviewProjectionMetric =
      'finances.cycles.workspace.overview.metric.projection';
  static const financeCycleOverviewUpdated =
      'finances.cycles.workspace.overview.updated';
  static const financeCycleStatus = 'finances.cycles.workspace.status';
  static const financeCycleCloseAction =
      'finances.cycles.workspace.close-action';
  static const financeCycleAnimals = 'finances.cycles.workspace.animals';
  static const financeCycleAnimalsUnavailable =
      'finances.cycles.workspace.animals.unavailable';
  static const financeCycleAnimalsSummary =
      'finances.cycles.workspace.animals.summary';
  static const financeCycleAnimalsExitedPill =
      'finances.cycles.workspace.animals.summary.exited';
  static const financeCycleAnimalsEmpty =
      'finances.cycles.workspace.animals.empty';
  static const financeCycleAnimalsAssigned =
      'finances.cycles.workspace.animals.assigned';
  static const financeCycleAnimalsAvailable =
      'finances.cycles.workspace.animals.available';
  static const financeCycleAnimalsAdd = 'finances.cycles.workspace.animals.add';
  static const financeCycleAnimalSearch =
      'finances.cycles.workspace.animals.search';
  static const financeCycleAnimalFilterAll =
      'finances.cycles.workspace.animals.filter.all';
  static const financeCycleAnimalFilterGrouped =
      'finances.cycles.workspace.animals.filter.grouped';
  static const financeCycleAnimalFilterUngrouped =
      'finances.cycles.workspace.animals.filter.ungrouped';
  static const financeCycleAnimalsSelectionStatus =
      'finances.cycles.workspace.animals.selection-status';
  static const financeCycleAnimalsClear =
      'finances.cycles.workspace.animals.clear';
  static const financeCycleAnimalsContinue =
      'finances.cycles.workspace.animals.continue';
  static const financeCycleAnimalsJoinedOn =
      'finances.cycles.workspace.animals.joined-on';
  static const financeCycleAnimalsCancel =
      'finances.cycles.workspace.animals.cancel';
  static const financeCycleAnimalsConfirm =
      'finances.cycles.workspace.animals.confirm';
  static const financeCycleAnimalsPending =
      'finances.cycles.workspace.animals.pending';
  static const financeCycleAnimalsSell =
      'finances.cycles.workspace.animals.sell';
  static const financeCycleAnimalsSaleSelection =
      'finances.cycles.workspace.animals.sale-selection';
  static const financeCycleAnimalsSaleSelectAll =
      'finances.cycles.workspace.animals.sale-select-all';
  static const financeCycleAnimalsSaleContinue =
      'finances.cycles.workspace.animals.sale-continue';
  static const financeCycleAnimalsSaleAmount =
      'finances.cycles.workspace.animals.sale.amount';
  static const financeCycleAnimalsSaleWeight =
      'finances.cycles.workspace.animals.sale.weight';
  static const financeCycleAnimalsSaleNote =
      'finances.cycles.workspace.animals.sale.note';
  static const financeCycleAnimalsSaleConfirm =
      'finances.cycles.workspace.animals.sale.confirm';
  static const financeCycleFeeds = 'finances.cycles.workspace.feeds';
  static const financeCycleFeedsSummary =
      'finances.cycles.workspace.feeds.summary';
  static const financeCycleFeedsLinked =
      'finances.cycles.workspace.feeds.linked';
  static const financeCycleFeedsAvailable =
      'finances.cycles.workspace.feeds.available';
  static const financeCycleExpenses = 'finances.cycles.workspace.expenses';
  static const financeCycleExpensesSummary =
      'finances.cycles.workspace.expenses.summary';
  static const financeCycleExpensesList =
      'finances.cycles.workspace.expenses.list';
  static const financeCycleProjections =
      'finances.cycles.workspace.projections';
  static const financeCycleClose = 'finances.cycles.workspace.close';
  static const financeCycleCloseReadiness =
      'finances.cycles.workspace.close.readiness';
  static const financeCycleFinalResult =
      'finances.cycles.workspace.close.final-result';
  static const financeCycleOverviewTab =
      'finances.cycles.workspace.tab.overview';
  static const financeCycleAnimalsTab = 'finances.cycles.workspace.tab.animals';
  static const financeCycleFeedsTab = 'finances.cycles.workspace.tab.feeds';
  static const financeCycleExpensesTab =
      'finances.cycles.workspace.tab.expenses';
  static const financeCycleProjectionsTab =
      'finances.cycles.workspace.tab.projections';
  static const financeCycleCloseTab = 'finances.cycles.workspace.tab.close';
  static const financeCycleExpenseAdd =
      'finances.cycles.workspace.expenses.add';
  static const financeCycleExpenseCategory =
      'finances.cycles.workspace.expenses.category';
  static const financeCycleExpenseAmount =
      'finances.cycles.workspace.expenses.amount';
  static const financeCycleExpenseNote =
      'finances.cycles.workspace.expenses.note';
  static const financeCycleExpenseConfirm =
      'finances.cycles.workspace.expenses.confirm';
  static const financeCycleProjectionAdd =
      'finances.cycles.workspace.projections.add';
  static const financeCycleProjectionUnitPrice =
      'finances.cycles.workspace.projections.unitPrice';
  static const financeCycleProjectionProductionPerDay =
      'finances.cycles.workspace.projections.productionPerDay';
  static const financeCycleProjectionFeedPerDay =
      'finances.cycles.workspace.projections.feedPerDay';
  static const financeCycleProjectionOtherCosts =
      'finances.cycles.workspace.projections.otherCosts';
  static const financeCycleProjectionHorizonDays =
      'finances.cycles.workspace.projections.horizonDays';
  static const financeCycleProjectionFeedRateKg =
      'finances.cycles.workspace.projections.feedRateKg';
  static const financeCycleProjectionNote =
      'finances.cycles.workspace.projections.note';
  static const financeCycleProjectionConfirm =
      'finances.cycles.workspace.projections.confirm';
  static const financeCycleCloseProduction =
      'finances.cycles.workspace.close.production';
  static const financeCycleFinalize =
      'finances.cycles.workspace.close.finalize';
  static const economicsV2PurposePostura =
      'cycles.economics-v2.purpose.postura';
  static const economicsV2PurposeCarne = 'cycles.economics-v2.purpose.carne';
  static const economicsV2PurposeOrnamental =
      'cycles.economics-v2.purpose.ornamental';
  static const economicsV2LifecyclePanel =
      'cycles.economics-v2.lifecycle.panel';
  static const economicsV2LifecyclePurpose =
      'cycles.economics-v2.lifecycle.purpose';
  static const economicsV2LifecycleCreate =
      'cycles.economics-v2.lifecycle.create';
  static const economicsV2LifecycleAnimal =
      'cycles.economics-v2.lifecycle.animal';
  static const economicsV2LifecycleAssignAnimal =
      'cycles.economics-v2.lifecycle.assign-animal';
  static const economicsV2LifecycleExpenseAmount =
      'cycles.economics-v2.lifecycle.expense-amount';
  static const economicsV2LifecycleRecordExpense =
      'cycles.economics-v2.lifecycle.record-expense';
  static const economicsV2LifecycleFeed = 'cycles.economics-v2.lifecycle.feed';
  static const economicsV2LifecycleLinkFeed =
      'cycles.economics-v2.lifecycle.link-feed';

  static String financeBreakEvenCard(String mixtureId) {
    return 'finances.balance.card.$mixtureId';
  }

  static String financeExpenseCard(String expenseId) =>
      'finances.expenses.card.$expenseId';

  static String financeMeatBreakEvenCard(String cycleId) {
    return 'finances.balance.meat.$cycleId';
  }

  static String financeMeatBreakEvenRing(String cycleId) {
    return 'finances.balance.meat.$cycleId.ring';
  }

  static String financeMeatBreakEvenChip(String cycleId) {
    return 'finances.balance.meat.$cycleId.chip';
  }

  static String financeMeatBreakEvenDecoration(String cycleId) {
    return 'finances.balance.meat.$cycleId.decoration';
  }

  static String financeMeatBreakEvenCosts(String cycleId) {
    return 'finances.balance.meat.$cycleId.costs';
  }

  static String financeMeatBreakEvenRevenue(String cycleId) {
    return 'finances.balance.meat.$cycleId.revenue';
  }

  static String financeMeatBreakEvenMetrics(String cycleId) {
    return 'finances.balance.meat.$cycleId.metrics';
  }

  static String financeMeatBreakEvenFooter(String cycleId) {
    return 'finances.balance.meat.$cycleId.footer';
  }

  static String financeCycleSummary(String cycleId) {
    return 'finances.cycles.summary.$cycleId';
  }

  static String financeCycleOpen(String cycleId) {
    return 'finances.cycles.open.$cycleId';
  }

  static String financeCycleStatusPill(String cycleId) {
    return 'finances.cycles.status.$cycleId';
  }

  static String financeCycleAssignAnimal(String animalId) {
    return 'finances.cycles.workspace.animals.assign.$animalId';
  }

  static String financeCycleAnimalCandidate(String animalId) {
    return 'finances.cycles.workspace.animals.candidate.$animalId';
  }

  static String financeCycleAnimalMember(String animalId) {
    return 'finances.cycles.workspace.animals.member.$animalId';
  }

  static String financeCycleAnimalMemberStatus(String animalId) {
    return 'finances.cycles.workspace.animals.member.$animalId.status';
  }

  static String financeCycleLinkFeed(String mixtureId) {
    return 'finances.cycles.workspace.feeds.link.$mixtureId';
  }

  static String financeCycleProjectionCard(String projectionId) {
    return 'finances.cycles.workspace.projections.card.$projectionId';
  }

  static String financeBreakEvenPriceIndicator(String mixtureId) {
    return 'finances.balance.price.$mixtureId';
  }

  static String financeMarginChip(String mixtureId) {
    return 'finances.balance.margin.$mixtureId';
  }

  static String financeBreakEvenDecoration(String mixtureId) {
    return 'finances.balance.decoration.$mixtureId';
  }

  static String financeBreakEvenMetric(String mixtureId, String role) {
    return 'finances.balance.metric.$mixtureId.$role';
  }

  static const bajaGroupFilter = 'animals.baja.group-filter';

  static String financeBreakEvenPeriod(String mixtureId) {
    return 'finances.balance.period.$mixtureId';
  }
}
