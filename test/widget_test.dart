import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_101/app/notice_101_app.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_states.dart';

// A test controller that returns an empty notice list.
// It prevents the widget test from starting the delayed mock API request.
class FakeNoticesController extends NoticesController {
  @override
  Future<List<Notice>> build() async {
    return [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Notice 101 app renders', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.runAsync(() async {
      await EasyLocalization.ensureInitialized();
    });

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: ProviderScope(
          overrides: [
            noticesControllerProvider.overrideWith(FakeNoticesController.new),
          ],
          child: const Notice101App(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(Notice101App), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(NoticeEmptyState), findsOneWidget);
  });
}
