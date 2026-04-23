import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:obsidian_card_viewer/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ObsidianCardViewerApp()),
    );
    await tester.pump();
    // App renders without crashing
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
