// Basic smoke test for ArogyaPath app
import 'package:flutter_test/flutter_test.dart';
import 'package:rural_health/app.dart';

void main() {
  testWidgets('App launches without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    // Simply verify the app widget tree builds without errors
    expect(find.byType(App), findsOneWidget);
  });
}
