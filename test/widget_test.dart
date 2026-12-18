import 'package:flutter_test/flutter_test.dart';
import 'package:flscenedemo/main.dart';

void main() {
  test('默认资产是运行时巷子', () {
    expect(ShowcasePage.defaultAssetPath, 'assets/alley_runtime.glb');
  });

  testWidgets('应用可启动', (WidgetTester tester) async {
    await tester.pumpWidget(const FlSceneDemoApp());
    expect(find.byType(FlSceneDemoApp), findsOneWidget);
  });
}
