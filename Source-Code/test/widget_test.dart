import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/app.dart';

void main() {
  testWidgets('Lexivo app shell renders navigation', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(showSplash: false, showOnboarding: false),
    );
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Splash screen transitions to onboarding then home', (tester) async {
    await tester.pumpWidget(const LexivoApp(showOnboarding: true));
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Preparing your lexicon...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Build your own word library'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Master words with flashcards'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Track progress everywhere'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
  });
}
