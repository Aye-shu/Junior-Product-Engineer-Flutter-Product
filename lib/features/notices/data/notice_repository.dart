import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice.dart';
import 'mock_notice_api.dart';

class NoticeRepository {
  NoticeRepository(this._api, this._preferences);

  final MockNoticeApi _api;
  final SharedPreferences _preferences;
  static const _readKey = 'notice_read_flags';

  void failNextRequest() => _api.failNextRequest();

  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final notices = await _api.getNotices(unreadOnly: unreadOnly);
    final savedFlags = _preferences.getStringList(_readKey) ?? [];
    final saved = <String, bool>{};
    for (final entry in savedFlags) {
      final separator = entry.lastIndexOf('|');
      if (separator > 0) {
        saved[entry.substring(0, separator)] =
            entry.substring(separator + 1) == 'true';
      }
    }
    final restored = notices
        .map(
          (notice) => saved.containsKey(notice.id)
              ? notice.copyWith(isRead: saved[notice.id]!)
              : notice,
        )
        .toList();
    return unreadOnly
        ? restored.where((notice) => !notice.isRead).toList()
        : restored;
  }

  Future<void> markRead(String id) async {
    await _api.markRead(id);
    await _saveFlag(id, true);
  }

  Future<void> markAllRead(List<Notice> notices) async {
    await _api.markAllRead();
    for (final notice in notices) {
      await _saveFlag(notice.id, true);
    }
  }

  Future<void> _saveFlag(String id, bool isRead) async {
    final flags = _preferences.getStringList(_readKey) ?? [];
    flags.removeWhere((entry) => entry.startsWith('$id|'));
    flags.add('$id|$isRead');
    await _preferences.setStringList(_readKey, flags);
  }
}
