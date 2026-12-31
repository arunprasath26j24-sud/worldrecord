import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexivo/app.dart';

void main() {
  testWidgets('Lexivo app shell renders navigation', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Words'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Splash screen transitions to onboarding then home', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(showOnboarding: true, showLogin: false),
    );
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

  testWidgets('Login validates inputs, toggles password, and signs in', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: true,
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);

    // Submitting empty fields shows validation errors
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pump();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Toggle password visibility icon
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('login-password-toggle')));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Valid credentials transition into main shell
    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'learner@lexivo.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Registration validates name, email, password, and confirmation', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
        showRegister: true,
      ),
    );

    expect(find.text('Create account'), findsWidgets);

    // Submitting empty fields shows validation errors
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await tester.pump();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    // Mismatched confirm password error
    await tester.enterText(
      find.byKey(const ValueKey('register-name-field')),
      'Alex Morgan',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email-field')),
      'alex@lexivo.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password-field')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'different',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Matching password completes registration and opens home shell
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });
}
