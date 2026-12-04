import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('ShadowAIProof app test', (WidgetTester tester) async {
    await tester.pumpWidget(const ShadowAIProofApp());

    expect(find.text('ShadowAIProof'), findsOneWidget);
    expect(find.text('Protect. Analyze. Verify. Prove.'), findsOneWidget);
  });
}