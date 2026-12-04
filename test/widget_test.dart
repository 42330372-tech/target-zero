import 'package:flutter_test/flutter_test.dart';
import 'package:target_zero/main.dart';

void main() {
  testWidgets('Target Zero shows the start screen', (tester) async {
    await tester.pumpWidget(const TargetZeroApp());
    expect(find.text('TARGET ZERO'), findsOneWidget);
    expect(find.text('START CHALLENGE'), findsOneWidget);
  });
}
