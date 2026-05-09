import 'package:flutter_test/flutter_test.dart';
import 'package:solar_record/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SolarApp());

    // Verify that the title appears
    expect(find.text('Solar Client Log'), findsOneWidget);
  });
}
