import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/app.dart';

void main() {
  testWidgets('Lexivo app shell renders navigation', (tester) async {
    await tester.pumpWidget(const LexivoApp(showSplash: false));
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Splash screen transitions to main shell', (tester) async {
    await tester.pumpWidget(const LexivoApp());
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Preparing your lexicon...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
  });
}
