// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_meat_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(groupMeatRepository)
final groupMeatRepositoryProvider = GroupMeatRepositoryProvider._();

final class GroupMeatRepositoryProvider
    extends
        $FunctionalProvider<
          GroupMeatRepository,
          GroupMeatRepository,
          GroupMeatRepository
        >
    with $Provider<GroupMeatRepository> {
  GroupMeatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupMeatRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupMeatRepositoryHash();

  @$internal
  @override
  $ProviderElement<GroupMeatRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GroupMeatRepository create(Ref ref) {
    return groupMeatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GroupMeatRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GroupMeatRepository>(value),
    );
  }
}

String _$groupMeatRepositoryHash() =>
    r'8a0741ec222fa77a9b6c846ad17241262a5bd063';

@ProviderFor(groupMeatBaselineAnimals)
final groupMeatBaselineAnimalsProvider = GroupMeatBaselineAnimalsFamily._();

final class GroupMeatBaselineAnimalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupMeatBaselineAnimal>>,
          List<GroupMeatBaselineAnimal>,
          FutureOr<List<GroupMeatBaselineAnimal>>
        >
    with
        $FutureModifier<List<GroupMeatBaselineAnimal>>,
        $FutureProvider<List<GroupMeatBaselineAnimal>> {
  GroupMeatBaselineAnimalsProvider._({
    required GroupMeatBaselineAnimalsFamily super.from,
    required (String, String, String) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupMeatBaselineAnimalsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupMeatBaselineAnimalsHash();

  @override
  String toString() {
    return r'groupMeatBaselineAnimalsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<GroupMeatBaselineAnimal>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroupMeatBaselineAnimal>> create(Ref ref) {
    final argument = this.argument as (String, String, String);
    return groupMeatBaselineAnimals(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupMeatBaselineAnimalsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupMeatBaselineAnimalsHash() =>
    r'9ac225d4232fa61f379a6505c2d517d89eb65457';

final class GroupMeatBaselineAnimalsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<GroupMeatBaselineAnimal>>,
          (String, String, String)
        > {
  GroupMeatBaselineAnimalsFamily._()
    : super(
        retry: _noRetry,
        name: r'groupMeatBaselineAnimalsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupMeatBaselineAnimalsProvider call(
    String farmId,
    String groupId,
    String purposeId,
  ) => GroupMeatBaselineAnimalsProvider._(
    argument: (farmId, groupId, purposeId),
    from: this,
  );

  @override
  String toString() => r'groupMeatBaselineAnimalsProvider';
}

@ProviderFor(GroupMeatMutation)
final groupMeatMutationProvider = GroupMeatMutationFamily._();

final class GroupMeatMutationProvider
    extends $AsyncNotifierProvider<GroupMeatMutation, void> {
  GroupMeatMutationProvider._({
    required GroupMeatMutationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupMeatMutationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupMeatMutationHash();

  @override
  String toString() {
    return r'groupMeatMutationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GroupMeatMutation create() => GroupMeatMutation();

  @override
  bool operator ==(Object other) {
    return other is GroupMeatMutationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupMeatMutationHash() => r'731cb582e357ea54f8ffd0f8e19b1d533dddfe72';

final class GroupMeatMutationFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupMeatMutation,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  GroupMeatMutationFamily._()
    : super(
        retry: null,
        name: r'groupMeatMutationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GroupMeatMutationProvider call(String farmId) =>
      GroupMeatMutationProvider._(argument: farmId, from: this);

  @override
  String toString() => r'groupMeatMutationProvider';
}

abstract class _$GroupMeatMutation extends $AsyncNotifier<void> {
  late final _$args = ref.$arg as String;
  String get farmId => _$args;

  FutureOr<void> build(String farmId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
