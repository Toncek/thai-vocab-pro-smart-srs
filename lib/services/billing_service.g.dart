// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Billing)
final billingProvider = BillingProvider._();

final class BillingProvider extends $NotifierProvider<Billing, BillingState> {
  BillingProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'billingProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$billingHash();

  @$internal
  @override
  Billing create() => Billing();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BillingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BillingState>(value),
    );
  }
}

String _$billingHash() => r'4176e9123b5c885c749e33be198ace742f2f9021';

abstract class _$Billing extends $Notifier<BillingState> {
  BillingState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<BillingState, BillingState>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<BillingState, BillingState>,
        BillingState,
        Object?,
        Object?>;
    element.handleCreate(ref, build);
  }
}
