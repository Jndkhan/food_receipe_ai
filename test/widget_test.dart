import 'package:flutter_test/flutter_test.dart';

import 'package:food_receipe/main.dart';

void main() {
  testWidgets('App shows Smart Recipe Finder title', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartRecipeApp());
    expect(find.text('Smart Recipe Finder'), findsWidgets);
  });
}
