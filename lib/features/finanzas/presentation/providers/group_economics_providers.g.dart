// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_economics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(groupEconomicsRepository)
final groupEconomicsRepositoryProvider = GroupEconomicsRepositoryProvider._();

final class GroupEconomicsRepositoryProvider
    extends
        $FunctionalProvider<
          GroupEconomicsRepository,
          GroupEconomicsRepository,
          GroupEconomicsRepository
        >
    with $Provider<GroupEconomicsRepository> {
  GroupEconomicsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupEconomicsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupEconomicsRepositoryHash();

  @$internal
  @override
  $ProviderElement<GroupEconomicsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GroupEconomicsRepository create(Ref ref) {
    return groupEconomicsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GroupEconomicsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GroupEconomicsRepository>(value),
    );
  }
}

String _$groupEconomicsRepositoryHash() =>
    r'0c064640fd9f6c3f3b94e41a5a53c2674cd13ead';

@ProviderFor(GroupEconomicsList)
final groupEconomicsListProvider = GroupEconomicsListFamily._();

final class GroupEconomicsListProvider
    extends
        $AsyncNotifierProvider<GroupEconomicsList, GroupEconomicsListState> {
  GroupEconomicsListProvider._({
    required GroupEconomicsListFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupEconomicsListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupEconomicsListHash();

  @override
  String toString() {
    return r'groupEconomicsListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GroupEconomicsList create() => GroupEconomicsList();

  @override
  bool operator ==(Object other) {
    return other is GroupEconomicsListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupEconomicsListHash() =>
    r'743300741099527740dfe4aeef44fca031ef7463';

final class GroupEconomicsListFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupEconomicsList,
          AsyncValue<GroupEconomicsListState>,
          GroupEconomicsListState,
          FutureOr<GroupEconomicsListState>,
          String
        > {
  GroupEconomicsListFamily._()
    : super(
        retry: _noRetry,
        name: r'groupEconomicsListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupEconomicsListProvider call(String farmId) =>
      GroupEconomicsListProvider._(argument: farmId, from: this);

  @override
  String toString() => r'groupEconomicsListProvider';
}

abstract class _$GroupEconomicsList
    extends $AsyncNotifier<GroupEconomicsListState> {
  late final _$args = ref.$arg as String;
  String get farmId => _$args;

  FutureOr<GroupEconomicsListState> build(String farmId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<GroupEconomicsListState>,
              GroupEconomicsListState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<GroupEconomicsListState>,
                GroupEconomicsListState
              >,
              AsyncValue<GroupEconomicsListState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
