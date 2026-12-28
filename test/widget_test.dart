import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_4/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_4/main.dart';

void main() {
  testWidgets('Проверка запуска приложения', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    await tester.pumpWidget(const CalendarApp());
    await tester.pumpAndSettle();
    expect(find.text('Календарь'), findsOneWidget);
  });
}
