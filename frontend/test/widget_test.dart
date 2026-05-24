import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Landing screen shows lets go button', (WidgetTester tester) async {
    await tester.pumpWidget(const TalkItOutApp());
    expect(find.text("Let's GO"), findsOneWidget);
  });
}