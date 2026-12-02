import 'package:flutter_test/flutter_test.dart';
import 'package:flscenedemo/main.dart';

void main() {
  testWidgets('应用可启动', (WidgetTester tester) async {
    await tester.pumpWidget(const FlSceneDemoApp());
    expect(find.byType(FlSceneDemoApp), findsOneWidget);
  });
}
