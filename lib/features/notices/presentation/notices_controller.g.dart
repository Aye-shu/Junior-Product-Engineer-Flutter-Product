// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeRepository>,
          NoticeRepository,
          FutureOr<NoticeRepository>
        >
    with $FutureModifier<NoticeRepository>, $FutureProvider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<NoticeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeRepository> create(Ref ref) {
    return noticeRepository(ref);
  }
}

String _$noticeRepositoryHash() => r'51551252365d9b1d6b805945a7785f65ffb7219a';

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, List<Notice>> {
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'9c62babb87f226358ef0108e0a82e822b5fdbeb6';

abstract class _$NoticesController extends $AsyncNotifier<List<Notice>> {
  FutureOr<List<Notice>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Notice>>, List<Notice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Notice>>, List<Notice>>,
              AsyncValue<List<Notice>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
