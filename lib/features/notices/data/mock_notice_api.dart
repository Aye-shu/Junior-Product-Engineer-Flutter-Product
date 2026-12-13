import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../domain/notice.dart';

class MockNoticeApi {
  MockNoticeApi() : dio = Dio(BaseOptions(baseUrl: 'https://notice101.mock')) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            if (_failNext) {
              _failNext = false;
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionError,
                  message: 'Mock request failure',
                ),
              );
              return;
            }
            await Future<void>.delayed(
              options.method == 'GET'
                  ? const Duration(seconds: 5)
                  : const Duration(milliseconds: 500),
            );
            await _ensureLoaded();
            final path = options.path;
            if (options.method == 'GET' && path == '/notices') {
              final unreadOnly = options.queryParameters['filter'] == 'unread';
              final data = unreadOnly
                  ? _notices.where((notice) => !notice.isRead).toList()
                  : _notices;
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'server_time': DateTime.now().toIso8601String(),
                    'notices': data.map((notice) => notice.toJson()).toList(),
                  },
                ),
              );
              return;
            }
            if (options.method == 'POST' &&
                RegExp(r'^/notices/[^/]+/read$').hasMatch(path)) {
              final id = path.split('/')[2];
              final index = _notices.indexWhere((notice) => notice.id == id);
              if (index >= 0) {
                _notices[index] = _notices[index].copyWith(isRead: true);
              }
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {'id': id, 'is_read': true},
                ),
              );
              return;
            }
            if (options.method == 'POST' && path == '/notices/read-all') {
              final count = _notices.where((notice) => !notice.isRead).length;
              _notices = _notices
                  .map((notice) => notice.copyWith(isRead: true))
                  .toList();
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {'updated': count},
                ),
              );
              return;
            }
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                message: 'Unknown mock endpoint',
              ),
            );
          } catch (error) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: error,
                type: DioExceptionType.unknown,
              ),
            );
          }
        },
      ),
    );
  }

  final Dio dio;
  bool _failNext = false;
  bool _loaded = false;
  List<Notice> _notices = [];

  void failNextRequest() => _failNext = true;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final raw = await rootBundle.loadString('assets/data/notices.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    _notices = (decoded['notices'] as List<dynamic>)
        .map((item) => Notice.fromJson(item as Map<String, dynamic>))
        .toList();
    _loaded = true;
  }

  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    final response = await dio.get<dynamic>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final data = response.data as Map<String, dynamic>;
    return (data['notices'] as List<dynamic>)
        .map((item) => Notice.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> markRead(String id) async {
    await dio.post<dynamic>('/notices/$id/read');
  }

  Future<void> markAllRead() async {
    await dio.post<dynamic>('/notices/read-all');
  }
}
