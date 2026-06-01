import 'package:flutter_test/flutter_test.dart';

import 'package:h_quran/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const QuranApp());

    // Verify that app loads (title should be present)
    expect(find.text('H Quran'), findsOneWidget);
  });
}
