import 'package:flutter_test/flutter_test.dart';
import 'package:calcount/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CalCountApp());
    await tester.pump();
    expect(find.byType(CalCountApp), findsOneWidget);
  });
}
