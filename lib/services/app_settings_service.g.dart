// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppSettingsState)
final appSettingsStateProvider = AppSettingsStateProvider._();

final class AppSettingsStateProvider
    extends $AsyncNotifierProvider<AppSettingsState, AppSettings> {
  AppSettingsStateProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appSettingsStateProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appSettingsStateHash();

  @$internal
  @override
  AppSettingsState create() => AppSettingsState();
}

String _$appSettingsStateHash() => r'c44dcd94e098175279ad4f6c675da32cdec50ce7';

abstract class _$AppSettingsState extends $AsyncNotifier<AppSettings> {
  FutureOr<AppSettings> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AppSettings>, AppSettings>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<AsyncValue<AppSettings>, AppSettings>,
        AsyncValue<AppSettings>,
        Object?,
        Object?>;
    element.handleCreate(ref, build);
  }
}
