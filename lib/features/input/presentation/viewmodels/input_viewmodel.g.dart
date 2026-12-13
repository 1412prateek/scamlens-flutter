// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'input_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinates all four input channels and share-sheet stream.

@ProviderFor(InputViewModel)
final inputViewModelProvider = InputViewModelProvider._();

/// Coordinates all four input channels and share-sheet stream.
final class InputViewModelProvider
    extends $NotifierProvider<InputViewModel, InputState> {
  /// Coordinates all four input channels and share-sheet stream.
  InputViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inputViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inputViewModelHash();

  @$internal
  @override
  InputViewModel create() => InputViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InputState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InputState>(value),
    );
  }
}

String _$inputViewModelHash() => r'f419fea80916dff173701f2e47f3ca17f1d48e2c';

/// Coordinates all four input channels and share-sheet stream.

abstract class _$InputViewModel extends $Notifier<InputState> {
  InputState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InputState, InputState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InputState, InputState>,
              InputState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
