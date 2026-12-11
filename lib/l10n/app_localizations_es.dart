// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get groupMeatSaleCurrentAction => 'Vender inventario actual';

  @override
  String get groupMeatSaleKg => 'Peso real de venta (kg)';

  @override
  String get groupMeatSaleInvalid =>
      'Indica el peso real positivo y el importe de la venta.';

  @override
  String get groupMeatSaleScope =>
      'Selecciona animales de un solo grupo físico y propósito para esta venta. No se dividirá el importe entre periodos.';

  @override
  String get groupMeatSalePhysical =>
      'Venta del inventario físico actual. El historial y los ingresos de ciclos anteriores se conservan por separado.';

  @override
  String get animalMutationAccessDenied =>
      'No tienes acceso para realizar esta operación. Comprueba tu sesión y tus permisos.';

  @override
  String get animalMutationClosed =>
      'El periodo está cerrado y sus registros son de solo lectura. No se realizaron cambios.';

  @override
  String get animalMutationInvalid =>
      'La operación fue rechazada. Revisa la fecha, el importe, los datos seleccionados y si el registro cambió antes de reintentar.';

  @override
  String get animalMutationCapturedRefusal =>
      'La operación fue rechazada para proteger los datos. Esta acción no está disponible para animales capturados o sus registros asociados cuando requiere una operación económica compatible. No se usó una ruta alternativa.';

  @override
  String get groupFoodDestination => 'Destino económico del alimento';

  @override
  String get groupFoodLegacyDestination =>
      'Sin captura de Carne (postura, ornamental o registro anterior)';

  @override
  String groupFoodPeriodLabel(String purpose, String start) {
    return '$purpose · desde $start';
  }

  @override
  String get groupFoodReadOnly =>
      'El alimento pertenece a un periodo cerrado o no tienes permiso para modificarlo. Se conserva como historial de solo lectura.';

  @override
  String get groupFoodCaptured =>
      'Alimento capturado en el periodo de Carne. El grupo y el periodo no se pueden cambiar.';

  @override
  String get financeExpenseGroupTarget => 'Periodo de Carne del grupo';

  @override
  String get financeExpensePendingRetry =>
      'Hay una operación pendiente de confirmar. Reintenta el mismo envío antes de iniciar otro.';

  @override
  String get financeExpenseRetryPending => 'Reintentar envío';

  @override
  String groupMeatMetrics(String summary, String active, String saleKg) {
    return '$summary • $active activos • $saleKg kg de venta';
  }

  @override
  String get groupMeatBaselineAction => 'Activar base prospectiva de Carne';

  @override
  String get groupMeatBaselineExplanation =>
      'Esta activación incluye todos los animales activos del propósito de Carne elegido. Conserva sus costos conocidos y requiere indicar los desconocidos. El periodo empieza en el instante del servidor; no importa alimento, gastos ni ventas de ciclos anteriores.';

  @override
  String get groupMeatPurpose => 'Propósito de Carne';

  @override
  String get groupMeatChoosePurpose =>
      'Selecciona explícitamente el propósito de Carne.';

  @override
  String get groupMeatBaselineEmpty =>
      'No hay animales activos para el propósito seleccionado.';

  @override
  String get groupMeatBaselineConfirm => 'Confirmar activación prospectiva';

  @override
  String groupMeatBaselineAnimal(int number) {
    return 'Animal $number';
  }

  @override
  String get groupMeatKnownCost => 'Costo conocido (solo lectura)';

  @override
  String get groupMeatMissingCost =>
      'Costo desconocido: indica un valor explícito';

  @override
  String get groupMeatIndividualCosts =>
      'Costos individuales (opcional, uno por línea, en el orden de los animales)';

  @override
  String get groupMeatAdmissionScope =>
      'El alta y el periodo de Carne se registran juntos. El periodo comienza hoy según la fecha UTC del servidor, no en la fecha de adquisición.';

  @override
  String get groupMeatPendingRetry =>
      'Hay un envío pendiente de confirmar. Reintenta el mismo envío; sus datos e identificadores se conservan sin cambios.';

  @override
  String get groupMeatMutationError =>
      'No se pudo confirmar la operación. Comprueba tu acceso y la conexión y reintenta el mismo envío. No se usó el registro anterior como alternativa.';

  @override
  String get groupMeatCostError =>
      'Indica un costo total en centavos o todos los costos individuales. Un costo desconocido no equivale a cero; si indicas ambos, deben sumar exactamente lo mismo.';

  @override
  String get groupMeatBaselineRequired =>
      'Este grupo ya contiene animales de Carne sin periodo. Activa primero una base prospectiva explícita desde el grupo; no se importarán los hechos de ciclos anteriores.';

  @override
  String get financePhysicalGroupsHeading => 'Grupos de la granja';

  @override
  String get financePhysicalGroupsScope =>
      'Cada grupo muestra sus periodos de Carne cargados. Crear un grupo no inicia un periodo económico.';

  @override
  String get financePhysicalCoveragePending =>
      'Sin cobertura completa: puede haber periodos de Carne en páginas pendientes.';

  @override
  String get financePhysicalNoMeatPeriods =>
      'No hay periodos de Carne registrados.';

  @override
  String get financePhysicalNoActiveMeat => 'No hay periodo de Carne activo.';

  @override
  String get financePhysicalInventoryError =>
      'No pudimos cargar el inventario de grupos. Los resultados anteriores se muestran por separado.';

  @override
  String get financePhysicalInventoryRetry => 'Reintentar inventario';

  @override
  String get financePhysicalInventoryEmpty =>
      'No hay grupos en el inventario consultado.';

  @override
  String financePhysicalGroupIdentity(String id) {
    return 'Grupo: $id';
  }

  @override
  String get financePhysicalUnmatchedPeriods =>
      'Periodos de Carne sin grupo coincidente en el inventario consultado';

  @override
  String get financePhysicalEconomicsDisabled =>
      'La consulta económica de Carne no está habilitada.';

  @override
  String get financeLegacyMeatHeading =>
      'Resultados anteriores de Carne por ciclo';

  @override
  String get financeLegacyEggHeading => 'Equilibrio de postura por mezcla';

  @override
  String get financeGroupsTitle => 'Grupos — Carne';

  @override
  String get financeGroupsEmpty => 'Aún no hay periodos de grupos de carne.';

  @override
  String get financeGroupsError =>
      'No pudimos consultar los grupos. Comprueba tu acceso, la disponibilidad del servicio y la conexión.';

  @override
  String get financeGroupsAppendError =>
      'No pudimos cargar más periodos. Los resultados anteriores se conservan.';

  @override
  String get financeGroupsLoadMore => 'Cargar más periodos';

  @override
  String get financeGroupsLive => 'Datos actuales · periodo abierto';

  @override
  String get financeGroupsSnapshot => 'Instantánea guardada · periodo cerrado';

  @override
  String get financeGroupsReadOnly =>
      'Resultados reales por periodo de ocupación. Solo consulta; sin proyecciones ni agregación con ciclos.';

  @override
  String get financeGroupsRefresh => 'Actualizar periodos';

  @override
  String get financeGroupsLoading => 'Cargando periodos de grupos';

  @override
  String financeGroupsPeriod(String start, String end) {
    return 'Periodo: $start → $end';
  }

  @override
  String financeGroupsSnapshotReference(String id) {
    return 'Instantánea: $id';
  }

  @override
  String financeGroupsReadPosition(int position) {
    return 'Posición de lectura: $position';
  }

  @override
  String financeGroupsMetricsVersion(String version) {
    return 'Contrato de métricas: $version';
  }

  @override
  String financeGroupsMetric(String metric) {
    String _temp0 = intl.Intl.selectLogic(metric, {
      'animalCount': 'Animales del periodo',
      'activeAnimalCount': 'Animales activos',
      'exitedAnimalCount': 'Animales que salieron',
      'soldAnimalCount': 'Animales vendidos',
      'feedSourceCount': 'Fuentes de alimento',
      'feedKgTotal': 'Alimento consumido (kg)',
      'feedCost': 'Costo de alimentación',
      'acquisitionCost': 'Costo de adquisición',
      'directExpenseTotal': 'Gastos directos',
      'saleCount': 'Ventas',
      'saleableKg': 'Peso de venta (kg)',
      'animalSaleRevenue': 'Ingresos reales por ventas',
      'totalCost': 'Costo total real',
      'profit': 'Resultado real',
      'realizedPricePerKg': 'Precio realizado por kg',
      'breakEvenKg': 'Equilibrio (kg)',
      'balancePerAnimal': 'Resultado por animal',
      'other': 'Métrica no disponible',
    });
    return '$_temp0';
  }

  @override
  String get financeGroupsOpenUntil => 'En curso';

  @override
  String get financeGroupsUnavailable => 'No disponible';

  @override
  String get financeGroupsRetry => 'Reintentar consulta';

  @override
  String get financesTitle => 'Finanzas';

  @override
  String get financeTabBalance => 'Equilibrio';

  @override
  String get financeTabIncome => 'Ingresos';

  @override
  String get financeTabExpenses => 'Gastos';

  @override
  String get financeTabCharts => 'Gráficos';

  @override
  String get financeTabCycles => 'Ciclos';

  @override
  String get financeCyclesTitle => 'Ciclos';

  @override
  String get financeCyclesSubtitle =>
      'Seguimiento de animales, gastos y mezclas por ciclo productivo.';

  @override
  String get financeCyclesLoadingLabel => 'Cargando ciclos';

  @override
  String get financeCyclesUnavailableTitle =>
      'Los ciclos no están disponibles para este acceso';

  @override
  String get financeCyclesUnavailableMessage =>
      'Solo propietarios y editores pueden consultar Economics V2 desde esta granja.';

  @override
  String get financeCyclesErrorTitle => 'No pudimos cargar los ciclos';

  @override
  String get financeCyclesErrorMessage =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get financeCyclesDisabledTitle => 'Economics V2 está deshabilitado';

  @override
  String get financeCyclesDisabledMessage =>
      'Activa Economics V2 para esta granja antes de consultar sus ciclos.';

  @override
  String get financeCyclesEmptyTitle => 'Aún no hay ciclos';

  @override
  String get financeCyclesEmptyMessage =>
      'Crea el primer ciclo para comenzar a registrar su actividad productiva.';

  @override
  String get financeCyclesAdd => 'Crear ciclo';

  @override
  String get financeCyclesAggregateTotalLabel => 'Ciclos totales';

  @override
  String get financeCyclesAggregateOpenLabel => 'Ciclos abiertos';

  @override
  String get financeCyclesAggregateAnimalsLabel => 'Animales activos';

  @override
  String get financeCyclesAggregateExpensesLabel => 'Gastos directos';

  @override
  String financeCyclesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciclos',
      one: '1 ciclo',
    );
    return '$_temp0';
  }

  @override
  String financeCyclesOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abiertos',
      one: '1 abierto',
    );
    return '$_temp0';
  }

  @override
  String financeCyclesActiveAnimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales con asignación activa',
      one: '1 animal con asignación activa',
    );
    return '$_temp0';
  }

  @override
  String financeCyclesDirectExpenses(String amount) {
    return 'Gastos directos: $amount';
  }

  @override
  String get financeCycleStatusOpen => 'Abierto';

  @override
  String get financeCycleStatusClosed => 'Cerrado';

  @override
  String get financeCycleStatusProductionClosed => 'Producción cerrada';

  @override
  String get financeCycleStatusSettled => 'Liquidado';

  @override
  String financeCyclePeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String financeCycleAnimals(int active, int exited) {
    return '$active con asignación activa • $exited salieron';
  }

  @override
  String financeCycleMixtures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mezclas vinculadas',
      one: '1 mezcla vinculada',
      zero: 'Sin mezclas vinculadas',
    );
    return '$_temp0';
  }

  @override
  String financeCycleLatestLinkedGroup(String name) {
    return 'Grupo de la mezcla más reciente: $name';
  }

  @override
  String get financeCycleSummaryAnimalsLabel => 'Animales';

  @override
  String get financeCycleSummaryFeedsLabel => 'Alimentos';

  @override
  String get financeCycleSummaryExpensesLabel => 'Gastos';

  @override
  String financeMeatBreakEvenTitle(String group) {
    return 'Engorda · $group';
  }

  @override
  String get financeMeatBreakEvenSubtitle =>
      'Resultado económico acumulado del ciclo';

  @override
  String get financeMeatBreakEvenLabel => 'Punto de equilibrio';

  @override
  String get financeMeatBreakEvenPerAnimal => '\$/animal';

  @override
  String get financeMeatBreakEvenUnavailable => 'No disponible';

  @override
  String get financeMeatBreakEvenTotalCosts => 'Gastos totales';

  @override
  String get financeMeatBreakEvenFeed => 'Alimento';

  @override
  String get financeMeatBreakEvenExtras => 'Extras';

  @override
  String get financeMeatBreakEvenRevenue => 'Ingresos ventas';

  @override
  String financeMeatBreakEvenMetrics(int animals, int sales, String feedKg) {
    String _temp0 = intl.Intl.pluralLogic(
      animals,
      locale: localeName,
      other: '$animals animales',
      one: '1 animal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sales,
      locale: localeName,
      other: '$sales ventas',
      one: '1 venta',
    );
    return '$_temp0 • $_temp1 • $feedKg kg de alimento';
  }

  @override
  String financeMeatBreakEvenPeriod(String start, String end, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$start → $end · $_temp0';
  }

  @override
  String financeMeatBreakEvenSemantics(
    String title,
    String result,
    String costs,
    String revenue,
    String metrics,
    String period,
  ) {
    return '$title. Resultado por animal: $result. Gastos totales: $costs. Ingresos por ventas: $revenue. $metrics. $period.';
  }

  @override
  String get financeCycleViewDetail => 'Ver detalle';

  @override
  String get financeCycleCreateTitle => 'Crear ciclo';

  @override
  String get financeCycleCreateSubtitle =>
      'Define el propósito y las fechas del nuevo ciclo.';

  @override
  String get financeCycleInitialOpenInfo =>
      'El ciclo se creará abierto y listo para registrar actividad.';

  @override
  String get financeCyclePurposeLabel => 'Propósito';

  @override
  String get financeCycleStartDateLabel => 'Fecha de inicio';

  @override
  String get financeCycleEndDateLabel => 'Fecha de término (opcional)';

  @override
  String get financeCycleCancel => 'Cancelar';

  @override
  String get financeCycleCreate => 'Crear ciclo';

  @override
  String get financeCycleValidation =>
      'Selecciona un propósito y una fecha de inicio válidos.';

  @override
  String get financeCycleCreateError =>
      'No pudimos crear el ciclo. Inténtalo de nuevo.';

  @override
  String financeCycleOpenSemantics(String name) {
    return 'Abrir ciclo $name';
  }

  @override
  String get financeCycleCardOpenHint => 'Abrir el detalle del ciclo';

  @override
  String get financeCycleCardDeleteHint =>
      'Mantén presionado para eliminar el ciclo';

  @override
  String get financeCycleDeleteTitle => 'Eliminar ciclo permanentemente';

  @override
  String financeCycleDeleteMessage(String name) {
    return '¿Eliminar permanentemente el ciclo de $name? Se eliminarán sus vínculos, gastos, alimentos, proyecciones y resultado final. Los registros compartidos se conservarán. Esta acción no se puede deshacer.';
  }

  @override
  String get financeCycleDeleteAction => 'Eliminar';

  @override
  String get financeCycleDeleteError =>
      'No pudimos eliminar el ciclo. Inténtalo de nuevo.';

  @override
  String get financeCycleWorkspaceBack => 'Volver a ciclos';

  @override
  String get financeCycleWorkspaceAllCycles => 'Todos los ciclos';

  @override
  String get financeCycleWorkspaceDetail => 'Detalle del ciclo';

  @override
  String financeCycleWorkspaceTitle(String purpose, String group) {
    return '$purpose · $group';
  }

  @override
  String financeCycleWorkspacePeriod(String start, String end) {
    return '$start → $end';
  }

  @override
  String get financeCycleWorkspaceOngoing => 'actual';

  @override
  String get financeCycleWorkspaceOverview => 'Resumen';

  @override
  String get financeCycleWorkspaceAnimals => 'Animales';

  @override
  String get financeCycleWorkspaceFeeds => 'Alimentación';

  @override
  String get financeCycleWorkspaceExpenses => 'Gastos';

  @override
  String get financeCycleWorkspaceProjections => 'Proyecciones';

  @override
  String get financeCycleWorkspaceClose => 'Cierre';

  @override
  String get financeCycleActiveAnimalsMetric => 'Animales activos';

  @override
  String get financeCycleFeedCostMetric => 'Costo de alimentación';

  @override
  String get financeCycleDirectExpensesMetric => 'Gastos directos';

  @override
  String get financeCycleResultMetric => 'Resultado';

  @override
  String get financeCycleOverviewAnimalsMetric => 'Animales';

  @override
  String get financeCycleOverviewExpensesMetric => 'Gastos';

  @override
  String get financeCycleOverviewFeedMetric => 'Mezcla';

  @override
  String get financeCycleOverviewProjectionMetric => 'Proyección';

  @override
  String financeCycleOverviewLastUpdated(String date) {
    return 'Última actualización: $date';
  }

  @override
  String get financeCycleAnimalsNavigationSubtitle =>
      'Gestiona las asignaciones del ciclo.';

  @override
  String get financeCycleFeedsNavigationSubtitle =>
      'Revisa mezclas y costos de alimentación.';

  @override
  String get financeCycleExpensesNavigationSubtitle =>
      'Consulta los gastos directos registrados.';

  @override
  String get financeCycleExpensesNavigationTitle => 'Gastos del ciclo';

  @override
  String get financeCycleProjectionNavigationTitle => 'Proyección';

  @override
  String get financeCycleProjectionsNavigationSubtitle =>
      'Explora escenarios económicos del ciclo.';

  @override
  String get financeCycleResultNavigationTitle => 'Resultado final';

  @override
  String get financeCycleResultNavigationSubtitle =>
      'Revisa el cierre y el resultado definitivo.';

  @override
  String financeCycleActiveValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '1 activo',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleNavigationView => 'Ver';

  @override
  String get financeCycleCloseAction => 'Cerrar ciclo';

  @override
  String get financeCycleWorkspaceLoadError =>
      'No pudimos cargar los datos del ciclo.';

  @override
  String get financeCycleCompatibilityMessage =>
      'Este servidor solo permite consultar el resumen del ciclo. Actualiza el contrato de Economics V2 para usar animales, alimentación, gastos, proyecciones y cierre.';

  @override
  String financeCycleRevenue(String amount) {
    return 'Ingresos: $amount';
  }

  @override
  String financeCycleTotalCost(String amount) {
    return 'Costo total: $amount';
  }

  @override
  String financeCycleProfit(String amount) {
    return 'Resultado: $amount';
  }

  @override
  String financeCycleMemberSince(String date) {
    return 'Desde $date';
  }

  @override
  String get financeCycleAssignedAnimalsMetric => 'Asignados';

  @override
  String get financeCycleAvailableAnimalsMetric => 'Disponibles';

  @override
  String get financeCycleAnimalsAssignedTitle => 'Asignados al ciclo';

  @override
  String financeCycleAnimalsAssignedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales asignados',
      one: '1 animal asignado',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsAssignedEmpty =>
      'Aún no hay animales asignados a este ciclo.';

  @override
  String get financeCycleAnimalsAvailableTitle => 'Disponibles para asignar';

  @override
  String financeCycleAnimalsAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales disponibles',
      one: '1 animal disponible',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsAvailableEmpty =>
      'No hay animales disponibles para asignar.';

  @override
  String get financeCycleAnimalsTitle => 'Animales del ciclo';

  @override
  String get financeCycleAnimalsSubtitle =>
      'cycle_animals · miembros y permanencia';

  @override
  String get financeCycleAnimalsActiveMetric => 'activos en el ciclo';

  @override
  String get financeCycleAnimalsExitedMetric => 'Salieron';

  @override
  String financeCycleAnimalsExitedPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salieron',
      one: '1 salió',
    );
    return '$_temp0';
  }

  @override
  String financeCycleMemberJoinedOn(String date) {
    return 'Ingresó $date';
  }

  @override
  String get financeCycleAnimalsAdd => 'Agregar animales';

  @override
  String get financeCycleAnimalsFutureStart =>
      'Podrás agregar animales cuando comience el ciclo.';

  @override
  String get financeCycleAnimalsSelectionTitle => 'Agregar animales';

  @override
  String get financeCycleAnimalsSelectionSubtitle =>
      'Selecciona uno o más animales disponibles.';

  @override
  String get financeCycleAnimalsSearchLabel => 'Buscar por animal o grupo';

  @override
  String get financeCycleAnimalsFilterAll => 'Todos';

  @override
  String get financeCycleAnimalsFilterGrouped => 'Con grupo';

  @override
  String get financeCycleAnimalsFilterUngrouped => 'Sin grupo';

  @override
  String get financeCycleAnimalsNoResults =>
      'No hay animales que coincidan con la búsqueda y el filtro.';

  @override
  String financeCycleAnimalsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados',
      one: '1 seleccionado',
      zero: 'Ningún animal seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsClear => 'Limpiar selección';

  @override
  String financeCycleAnimalsContinue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Continuar con $count animales',
      one: 'Continuar con 1 animal',
    );
    return '$_temp0';
  }

  @override
  String financeCycleAnimalsSelectAnimal(String name) {
    return 'Seleccionar $name';
  }

  @override
  String get financeCycleAnimalsWithoutGroup => 'Sin grupo';

  @override
  String get financeCycleAnimalsConfirmationTitle => 'Confirmar ingreso';

  @override
  String get financeCycleAnimalsConfirmationSubtitle =>
      'Revisa los animales y la fecha antes de confirmar.';

  @override
  String financeCycleAnimalsProjectedActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animales activos después del ingreso',
      one: '1 animal activo después del ingreso',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsSelectedTitle => 'Animales seleccionados';

  @override
  String get financeCycleAnimalsJoinedOnLabel => 'Fecha de ingreso';

  @override
  String get financeCycleAnimalsJoinedOnConstraint =>
      'La fecha de ingreso común debe estar dentro del período del ciclo y no puede ser futura.';

  @override
  String get financeCycleAnimalsCancel => 'Volver a la selección';

  @override
  String financeCycleAnimalsConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count animales al ciclo',
      one: 'Agregar 1 animal al ciclo',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsConfirmPending => 'Asignando animales';

  @override
  String get financeCycleAnimalsSell => 'Registrar venta';

  @override
  String get financeCycleAnimalsSaleTitle => 'Vender animales';

  @override
  String get financeCycleAnimalsSaleSubtitle =>
      'Selecciona algunos o todos los animales activos del ciclo.';

  @override
  String get financeCycleAnimalsSaleSelectAll => 'Seleccionar todos';

  @override
  String financeCycleAnimalsSaleSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vender $count animales',
      one: 'Vender 1 animal',
      zero: 'Selecciona animales',
    );
    return '$_temp0';
  }

  @override
  String financeCycleAnimalsSaleAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vender los $count animales y cerrar producción',
      one: 'Vender el animal y cerrar producción',
    );
    return '$_temp0';
  }

  @override
  String financeCycleAnimalsSaleDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Venta de $count animales',
      one: 'Venta de 1 animal',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleAnimalsSaleAmountLabel => 'Importe total';

  @override
  String get financeCycleAnimalsSaleWeightLabel => 'Peso total (kg)';

  @override
  String get financeCycleAnimalsSaleConfirm => 'Registrar venta';

  @override
  String get financeCycleAssignmentActive => 'Activo';

  @override
  String get financeCycleAssignmentFinished => 'Finalizado';

  @override
  String financeCycleFeedCost(String amount) {
    return 'Costo: $amount';
  }

  @override
  String get financeCycleLinkedFeedsMetric => 'Vinculadas';

  @override
  String get financeCycleAvailableFeedsMetric => 'Disponibles';

  @override
  String get financeCycleFeedsLinkedTitle => 'Alimentación vinculada';

  @override
  String financeCycleFeedsLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periodos registrados',
      one: '1 periodo registrado',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleFeedsLinkedEmpty =>
      'Aún no hay alimentación vinculada a este ciclo.';

  @override
  String get financeCycleFeedsAvailableTitle => 'Mezclas disponibles';

  @override
  String financeCycleFeedsAvailableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mezclas disponibles',
      one: '1 mezcla disponible',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleFeedsAvailableEmpty =>
      'No hay mezclas disponibles para vincular.';

  @override
  String financeCycleFeedPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String get financeCycleFeedActive => 'Activa';

  @override
  String get financeCycleFeedFinished => 'Finalizada';

  @override
  String financeCycleExpenseItem(String category, String amount) {
    return '$category: $amount';
  }

  @override
  String get financeCycleUncategorizedExpense => 'Sin categoría';

  @override
  String get financeCycleExpensesTotalMetric => 'Total registrado';

  @override
  String get financeCycleExpensesCountMetric => 'Registros';

  @override
  String get financeCycleExpensesHistoryTitle => 'Historial de gastos';

  @override
  String financeCycleExpensesRecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gastos registrados',
      one: '1 gasto registrado',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleExpensesEmpty =>
      'Aún no hay gastos registrados en este ciclo.';

  @override
  String financeCycleExpenseDate(String date) {
    return 'Registrado el $date';
  }

  @override
  String financeCycleProjectionBalance(String amount) {
    return 'Saldo proyectado: $amount';
  }

  @override
  String get financeCycleProjectionsEmpty =>
      'Aún no hay proyecciones guardadas para este ciclo.';

  @override
  String financeCycleProjectionCreatedOn(String date) {
    return 'Proyección del $date';
  }

  @override
  String get financeCycleProjectedRevenueMetric => 'Ingresos proyectados';

  @override
  String get financeCycleProjectedCostMetric => 'Costo proyectado';

  @override
  String get financeCycleProjectedBalanceMetric => 'Saldo proyectado';

  @override
  String get financeCycleProjectionFeedRateKgLabel => 'Kg por ave por día';

  @override
  String get financeCycleProjectionExpectedEndLabel =>
      'Fin esperado del alimento';

  @override
  String get financeCycleMeatProjectionsUnavailable =>
      'Las proyecciones están disponibles únicamente para ciclos de postura.';

  @override
  String get financeCycleProjectionAssumptionsTitle => 'Supuestos';

  @override
  String financeCycleProjectionDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleReadyToClose =>
      'La producción está lista para cerrarse.';

  @override
  String get financeCycleNotReadyToClose =>
      'Aún faltan requisitos para cerrar la producción.';

  @override
  String get financeCycleReadyToSettle =>
      'El ciclo está listo para liquidarse.';

  @override
  String get financeCycleCloseRequirementsTitle => 'Requisitos de cierre';

  @override
  String get financeCycleCloseMembersCriterion => 'Animales asignados';

  @override
  String get financeCycleCloseFeedCriterion => 'Alimentación vinculada';

  @override
  String get financeCycleCloseOutputCriterion =>
      'Producción disponible para venta';

  @override
  String get financeCycleCloseSalesCriterion =>
      'Ventas dentro de la producción registrada';

  @override
  String financeCycleCloseOpenFeedsCriterion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periodos de alimentación abiertos',
      one: '1 periodo de alimentación abierto',
      zero: 'Sin periodos de alimentación abiertos',
    );
    return '$_temp0';
  }

  @override
  String get financeCycleCriterionComplete => 'Completo';

  @override
  String get financeCycleCriterionPending => 'Pendiente';

  @override
  String get financeCycleFinalResultTitle => 'Resultado final';

  @override
  String get financeCycleProvisionalResultTitle => 'Resultado provisional';

  @override
  String get financeCycleSettledResultTitle => 'Resultado final liquidado';

  @override
  String financeCycleSettledOn(String date) {
    return 'Ciclo liquidado el $date';
  }

  @override
  String get financeCycleFinalRevenueMetric => 'Ingresos';

  @override
  String get financeCycleFinalCostMetric => 'Costo total';

  @override
  String get financeCycleFinalProfitMetric => 'Resultado';

  @override
  String get financeCycleReadinessMissingMembers =>
      'Agrega al menos un animal al ciclo.';

  @override
  String get financeCycleReadinessMissingFeed =>
      'Vincula al menos una alimentación al ciclo.';

  @override
  String get financeCycleReadinessMissingSaleableOutput =>
      'Registra producción disponible para la venta.';

  @override
  String get financeCycleReadinessSalesExceedOutput =>
      'Las ventas superan la producción registrada.';

  @override
  String get financeCycleReadinessOpenFeedIntervals =>
      'Cierra los periodos de alimentación pendientes.';

  @override
  String get financeCycleReadinessProductionNotClosed =>
      'La producción aún no se ha cerrado.';

  @override
  String financeCycleReadinessReason(String reason) {
    return '• $reason';
  }

  @override
  String financeCycleAssignAnimal(String name) {
    return 'Asignar $name';
  }

  @override
  String financeCycleLinkFeed(String name) {
    return 'Vincular $name';
  }

  @override
  String get financeCycleAddExpense => 'Registrar gasto';

  @override
  String get financeCycleExpenseCategoryLabel => 'Categoría';

  @override
  String get financeCycleExpenseAmountLabel => 'Monto';

  @override
  String get financeCycleNoteLabel => 'Nota (opcional)';

  @override
  String get financeCycleSave => 'Guardar';

  @override
  String get financeCycleInvalidForm => 'Revisa los valores ingresados.';

  @override
  String get financeCycleAddProjection => 'Nueva proyección';

  @override
  String get financeCycleProjectionUnitPriceLabel => 'Precio unitario esperado';

  @override
  String get financeCycleProjectionProductionPerDayLabel =>
      'Producción por día';

  @override
  String get financeCycleProjectionFeedPerDayLabel => 'Alimento por día';

  @override
  String get financeCycleProjectionOtherCostsLabel => 'Otros costos';

  @override
  String get financeCycleProjectionHorizonLabel => 'Horizonte en días';

  @override
  String get financeCycleCloseProductionAction => 'Cerrar producción';

  @override
  String get financeCycleFinalizeAction => 'Liquidar ciclo';

  @override
  String get financeCycleMutationError =>
      'No pudimos completar la operación. Inténtalo de nuevo.';

  @override
  String get financeBalanceHeading => 'Punto de equilibrio';

  @override
  String get financeBalanceSubtitle =>
      'Consulta el equilibrio de producción y el resultado económico acumulado.';

  @override
  String get financeErrorTitle => 'No pudimos cargar los datos de equilibrio';

  @override
  String get financeErrorMessage => 'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get financeRetry => 'Reintentar';

  @override
  String get financeBalanceEmptyTitle => 'Aún no hay datos de equilibrio';

  @override
  String get financeBalanceEmptyMessage =>
      'Los resultados aparecerán cuando la granja seleccionada tenga mezclas de alimento con producción de huevos.';

  @override
  String get financeIncomeUnavailableTitle =>
      'Los ingresos aún no están disponibles';

  @override
  String get financeIncomeUnavailableMessage =>
      'Esta pestaña está lista para mostrar ingresos cuando se defina una fuente de datos verificada.';

  @override
  String get financeExpensesUnavailableTitle =>
      'Los gastos aún no están disponibles';

  @override
  String get financeExpensesUnavailableMessage =>
      'Esta pestaña está lista para mostrar gastos cuando se defina una fuente de datos verificada.';

  @override
  String get financeExpensesHeading => 'Gastos';

  @override
  String get financeExpensesSubtitle =>
      'Registra costos directos en el ciclo o mezcla que los generó.';

  @override
  String get financeExpensesTotal => 'Total activo';

  @override
  String get financeExpensesCurrentMonth => 'Mes actual';

  @override
  String get financeExpensesRecordCount => 'Registros';

  @override
  String get financeExpensesEmptyTitle => 'Aún no hay gastos registrados';

  @override
  String get financeExpensesEmptyMessage =>
      'Los gastos aparecerán aquí cuando registres el primero.';

  @override
  String get financeExpensesNoTargetsTitle => 'No hay destinos disponibles';

  @override
  String get financeExpensesNoTargetsMessage =>
      'Necesitas un ciclo de carne o una mezcla actual para registrar gastos.';

  @override
  String get financeExpenseAdd => 'Registrar gasto';

  @override
  String get financeExpenseCreateTitle => 'Nuevo gasto';

  @override
  String get financeExpenseEditTitle => 'Editar gasto';

  @override
  String get financeExpenseTargetLabel => 'Destino';

  @override
  String get financeExpenseDateLabel => 'Fecha';

  @override
  String get financeExpenseAmountLabel => 'Monto';

  @override
  String get financeExpenseCategoryLabel => 'Categoría';

  @override
  String get financeExpenseNoteLabel => 'Nota (opcional)';

  @override
  String get financeExpenseSave => 'Guardar';

  @override
  String get financeExpenseCancel => 'Cancelar';

  @override
  String get financeExpenseInvalidTarget => 'Selecciona un destino.';

  @override
  String get financeExpenseInvalidAmount => 'Ingresa un monto mayor que cero.';

  @override
  String get financeExpenseInvalidCategory => 'Ingresa una categoría.';

  @override
  String get financeExpenseDeleteTitle => 'Eliminar gasto';

  @override
  String financeExpenseDeleteMessage(String category) {
    return '¿Deseas eliminar el gasto de $category? Esta acción no se puede deshacer.';
  }

  @override
  String get financeExpenseDelete => 'Eliminar';

  @override
  String get financeExpenseMutationError =>
      'No pudimos guardar el cambio. Actualiza los datos e inténtalo de nuevo.';

  @override
  String get financeExpenseCycleTarget => 'Ciclo';

  @override
  String get financeExpenseLegacyTarget => 'Mezcla';

  @override
  String financeExpenseCardSemantics(
    String amount,
    String category,
    String target,
    String date,
  ) {
    return 'Gasto de $amount en $category, destino $target, fecha $date.';
  }

  @override
  String get financeChartsUnavailableTitle =>
      'Los gráficos financieros aún no están disponibles';

  @override
  String get financeChartsUnavailableMessage =>
      'Los gráficos se habilitarán cuando existan datos verificados de ingresos y gastos.';

  @override
  String get financeNoFabricatedData =>
      'No se muestran estimaciones ni datos financieros inventados.';

  @override
  String get breakEvenPriceLabel => 'Precio de equilibrio';

  @override
  String get breakEvenPricePerEggLabel => '\$/huevo';

  @override
  String get breakEvenCardDescription =>
      'Costo mínimo de venta para cubrir la operación';

  @override
  String financeMarginValue(String value) {
    return 'Margen $value %';
  }

  @override
  String get financeMarginUnavailable => 'Margen no disponible';

  @override
  String get totalCostLabel => 'Costo total';

  @override
  String get goodEggsLabel => 'Huevos buenos';

  @override
  String get brokenEggsLabel => 'Huevos rotos';

  @override
  String get foodCostLabel => 'Costo de alimento';

  @override
  String get totalFeedConsumptionLabel => 'Consumo total';

  @override
  String get weightedAverageBirdsLabel => 'Aves promedio ponderado';

  @override
  String get eggsPerDayLabel => 'Huevos por día';

  @override
  String get eggsPerDayPerBirdLabel => 'Huevos por día por ave';

  @override
  String get feedPerDayLabel => 'Consumo por día';

  @override
  String get feedPerDayPerBirdLabel => 'Consumo por día por ave';

  @override
  String get averageSalePriceLabel => 'Precio promedio de venta';

  @override
  String financeCompactMetrics(String birds, String eggsRate, String feedRate) {
    return '$birds aves • $eggsRate huevo/(día·ave) • $feedRate kg/(día·ave)';
  }

  @override
  String get mixtureDurationLabel => 'Duración';

  @override
  String financeDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String financeKilograms(String value) {
    return '$value kg';
  }

  @override
  String get periodLabel => 'Periodo';

  @override
  String get ongoingLabel => 'En curso';

  @override
  String get notAvailableLabel => 'No disponible';

  @override
  String get breakEvenUnavailableReason =>
      'No se registraron huevos buenos para esta mezcla.';

  @override
  String financeDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String breakEvenCardSemantics(String groupName, String price, String margin) {
    return '$groupName. Precio de equilibrio por huevo: $price. $margin.';
  }

  @override
  String get economicsV2PurposePostura => 'Postura';

  @override
  String get economicsV2PurposeCarne => 'Carne';

  @override
  String get economicsV2PurposeOrnamental => 'Ornamental';

  @override
  String get economicsV2AttributableCost => 'Costo atribuible';

  @override
  String get economicsV2CanonicalRevenue => 'Ingreso canónico';

  @override
  String get economicsV2BreakEven => 'Punto de equilibrio';

  @override
  String get economicsV2BasisEggs => 'huevos';

  @override
  String get economicsV2BasisAnimalsSold => 'animales vendidos';

  @override
  String get economicsV2BasisSpecimensSold => 'especímenes vendidos';

  @override
  String get economicsV2SelectPurposePostura =>
      'Seleccionar propósito: postura';

  @override
  String get economicsV2SelectPurposeCarne => 'Seleccionar propósito: carne';

  @override
  String get economicsV2SelectPurposeOrnamental =>
      'Seleccionar propósito: ornamental';

  @override
  String get economicsV2ProductionCycles => 'Ciclos de producción';

  @override
  String get economicsV2OpenProductionCycles => 'Abrir ciclos de producción';

  @override
  String economicsV2LifecycleStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'title': 'Crear ciclo V2',
      'purpose': 'Propósito',
      'create': 'Crear ciclo',
      'created': 'Ciclo creado',
      'animal': 'Animal',
      'assign': 'Asignar animal',
      'assigned': 'Animal asignado',
      'expense': 'Monto del gasto',
      'record': 'Registrar gasto',
      'recorded': 'Gasto registrado',
      'feed': 'Mezcla de alimento',
      'link': 'Vincular alimento',
      'linked': 'Alimento vinculado',
      'failure': 'No se pudo completar el paso.',
      'invalid': 'Ingresa un monto válido.',
      'other': '',
    });
    return '$_temp0';
  }
}
