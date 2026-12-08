import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:common/common.dart';
import 'package:ruoqi_business_pc/tos_store/home_page.dart';

void main() {
  testWidgets('TOS店铺 PC 原型渲染', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: ruoQiTheme(), home: const TosStoreHomePage()),
    );

    expect(find.text('RuoQi TOS店铺'), findsOneWidget);
    expect(find.text('TOS店铺中心'), findsOneWidget);
    expect(find.text('tos_store_pc · v1.0.0'), findsOneWidget);
  });
}
