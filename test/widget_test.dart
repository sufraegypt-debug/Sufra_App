import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sufra_app/main.dart';

void main() {
  testWidgets('App boots to a blank RTL screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SufraApp());
    expect(find.byType(Directionality), findsWidgets);
    expect(Directionality.of(tester.element(find.byType(Scaffold))),
        TextDirection.rtl);
  });
}
