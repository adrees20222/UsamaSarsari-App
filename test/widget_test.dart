import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usama_sarsari_app/core/settings/app_settings.dart';
import 'package:usama_sarsari_app/core/update/app_update_service.dart';
import 'package:usama_sarsari_app/main.dart';

void main() {
  test('AppUpdateService semantic version comparison', () {
    expect(AppUpdateService.isNewerVersion('v1.0.1', '1.0.0'), isTrue);
    expect(AppUpdateService.isNewerVersion('1.1.0', '1.0.9'), isTrue);
    expect(AppUpdateService.isNewerVersion('v2.0.0', '1.9.9'), isTrue);
    expect(AppUpdateService.isNewerVersion('v1.0.0', '1.0.0'), isFalse);
    expect(AppUpdateService.isNewerVersion('v0.9.9', '1.0.0'), isFalse);
  });

  testWidgets('UsamaSarsariApp renders Tools Hub and navigation tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const UsamaSarsariApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ٹولز'), findsWidgets);
    expect(find.text('ہوم'), findsWidgets);
    expect(find.text('کتب و دیوان'), findsWidgets);
    expect(find.text('مزید'), findsWidgets);
    expect(find.text('علم الصرف ٹول'), findsOneWidget);
    expect(find.text('اردو برقی قاعدہ'), findsOneWidget);
    expect(find.text('ایک ہزار عربی مادے'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('زنبیل ٹول'), 200);
    expect(find.text('حساب کتاب ٹول'), findsOneWidget);
    expect(find.text('زنبیل ٹول'), findsOneWidget);
  });
}
