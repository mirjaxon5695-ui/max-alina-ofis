import 'package:flutter_test/flutter_test.dart';
import 'package:myoffice_mobile/main.dart';

void main() {
  testWidgets('Dashboard ochiladi', (tester) async {
    await tester.pumpWidget(const MyApp(userId: 'test-user'));
    expect(find.text('MYOFFICE AI'), findsOneWidget);
    expect(find.text('Suhbatni boshlash'), findsOneWidget);
  });
}
