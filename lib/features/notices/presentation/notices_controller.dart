import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_notice_api.dart';
import '../data/notice_repository.dart';
import '../domain/notice.dart';

part 'notices_controller.g.dart';

@riverpod
Future<NoticeRepository> noticeRepository(Ref ref) async {
  final preferences = await SharedPreferences.getInstance();
  return NoticeRepository(MockNoticeApi(), preferences);
}

@riverpod
class NoticesController extends _$NoticesController {
  late NoticeRepository _repository;
  final Set<String> _savingIds = {};
  bool _unreadOnly = false;
  bool _savingAll = false;

  @override
  Future<List<Notice>> build() async {
    _repository = await ref.watch(noticeRepositoryProvider.future);
    return _repository.fetchNotices();
  }

  Future<void> setUnreadFilter(bool unreadOnly) async {
    _unreadOnly = unreadOnly;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.fetchNotices(unreadOnly: unreadOnly),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.fetchNotices(unreadOnly: _unreadOnly),
    );
  }

  Future<bool> markRead(String id) async {
    // Ignore duplicate taps without showing a false failure.
    if (_savingIds.contains(id) || _savingAll) return true;

    final current = state.value;
    if (current == null) return false;

    final index = current.indexWhere((notice) => notice.id == id);
    if (index < 0 || current[index].isRead) return true;

    _savingIds.add(id);

    state = AsyncData([
      for (final notice in current)
        if (notice.id == id) notice.copyWith(isRead: true) else notice,
    ]);

    try {
      await _repository.markRead(id);
      return true;
    } catch (_) {
      // Roll back only this notice, preserving other updates.
      final latest = state.value;
      if (latest != null) {
        state = AsyncData([
          for (final notice in latest)
            if (notice.id == id) notice.copyWith(isRead: false) else notice,
        ]);
      }
      return false;
    } finally {
      _savingIds.remove(id);
    }
  }

  Future<bool> markAllRead() async {
    // Ignore duplicate taps without showing a false failure.
    if (_savingAll || _savingIds.isNotEmpty) return true;

    final current = state.value;
    if (current == null || current.every((notice) => notice.isRead)) {
      return true;
    }

    _savingAll = true;
    final previous = current;

    state = AsyncData([
      for (final notice in current) notice.copyWith(isRead: true),
    ]);

    try {
      await _repository.markAllRead(current);
      return true;
    } catch (_) {
      state = AsyncData(previous);
      return false;
    } finally {
      _savingAll = false;
    }
  }

  void failNextRequest() {
    _repository.failNextRequest();
  }
}
