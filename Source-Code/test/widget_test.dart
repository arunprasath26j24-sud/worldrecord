import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexivo/app.dart';
import 'package:lexivo/models/fill_blank_question.dart';
import 'package:lexivo/models/auth_session.dart';
import 'package:lexivo/models/learning_history_item.dart';
import 'package:lexivo/models/quiz_question.dart';
import 'package:lexivo/models/word_entry.dart';
import 'package:lexivo/models/word_match_pair.dart';
import 'package:lexivo/screens/achievements_screen.dart';
import 'package:lexivo/screens/daily_challenge_screen.dart';
import 'package:lexivo/screens/fill_blank_screen.dart';
import 'package:lexivo/screens/learning_history_screen.dart';
import 'package:lexivo/screens/practice_screen.dart';
import 'package:lexivo/screens/profile_screen.dart';
import 'package:lexivo/screens/progress_dashboard_screen.dart';
import 'package:lexivo/screens/quiz_screen.dart';
import 'package:lexivo/screens/saved_screen.dart';
import 'package:lexivo/screens/settings_screen.dart';
import 'package:lexivo/screens/streak_screen.dart';
import 'package:lexivo/screens/vocabulary_search_screen.dart';
import 'package:lexivo/screens/word_detail_screen.dart';
import 'package:lexivo/screens/word_match_screen.dart';
import 'package:lexivo/services/achievement_service.dart';
import 'package:lexivo/services/bookmark_service.dart';
import 'package:lexivo/services/daily_challenge_service.dart';
import 'package:lexivo/services/history_service.dart';
import 'package:lexivo/services/persistence_service.dart';
import 'package:lexivo/services/progress_service.dart';
import 'package:lexivo/services/settings_service.dart';
import 'package:lexivo/services/streak_service.dart';
import 'package:lexivo/widgets/async_state_views.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Lexivo app shell renders navigation', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    expect(find.text('DAILY WORD'), findsOneWidget);
    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('Learning Statistics'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Home search filters vocabulary categories', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );

    expect(find.text('Business'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('home-search-field')),
      'communication',
    );
    await tester.pump();
    expect(find.text('Communication'), findsOneWidget);
    expect(find.text('Business'), findsNothing);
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
    expect(find.text('Explore'), findsOneWidget);
  });

  testWidgets('Login validates inputs, rejects bad password, and signs in', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: true,
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pump();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Toggle password visibility icon
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('login-password-toggle')));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Wrong password displays auth error banner
    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'learner@lexivo.app',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'wrongpass',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-error-banner')), findsOneWidget);

    // Valid demo credentials open main shell
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);

    // Logout from Profile with confirmation returns to Login
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('learner@lexivo.app'), findsWidgets);

    final logoutButton = find.byKey(const ValueKey('profile-logout-button'));
    await tester.scrollUntilVisible(
      logoutButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-logout-button')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Registration creates account and persists session', (tester) async {
    await tester.pumpWidget(
      const LexivoApp(
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
        showRegister: true,
      ),
    );

    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await tester.pump();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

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

    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Vocabulary search shows suggestions and filters instantly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: VocabularySearchScreen()),
    );

    expect(find.text('Suggested searches'), findsOneWidget);
    expect(find.text('Eloquent'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('vocab-search-input')),
      'pragmatic',
    );
    await tester.pump();
    expect(find.text('1 found'), findsOneWidget);
    expect(find.text('Pragmatic'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('vocab-search-input')),
      'zzznomatch',
    );
    await tester.pump();
    expect(find.text('No matching words'), findsOneWidget);
  });

  testWidgets('WordDetailScreen displays meaning, pronunciation, part of speech, and difficulty', (tester) async {
    final word = WordEntry.sampleLibrary.first;
    await tester.pumpWidget(
      MaterialApp(home: WordDetailScreen(word: word)),
    );

    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('/ˈel.ə.kwənt/'), findsOneWidget);
    expect(find.text('Adjective'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);
    expect(find.text(word.definition), findsOneWidget);
    expect(find.text('Simple Examples & Usage'), findsOneWidget);
    expect(
      find.text('Usage: ${word.displayExamples.first.explanation}'),
      findsOneWidget,
    );

    // Play, pause, resume, and stop pronunciation controls
    expect(find.text('Tap play to hear pronunciation'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pronunciation-play-pause-button')));
    await tester.pump();
    expect(find.text('Playing pronunciation...'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pronunciation-play-pause-button')));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pronunciation-stop-button')));
    await tester.pump();
    expect(find.text('Tap play to hear pronunciation'), findsOneWidget);
  });

  testWidgets('VocabularySearchScreen filters words by difficulty level', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VocabularySearchScreen(
          initialDifficulty: WordDifficulty.beginner,
        ),
      ),
    );

    // Beginner words appear; advanced word "Eloquent" is filtered out
    expect(find.text('Itinerary'), findsOneWidget);
    expect(find.text('Eloquent'), findsOneWidget); // chip only
    expect(find.text('4 found'), findsOneWidget);
  });

  testWidgets('Bookmark feature saves and removes favorite words', (tester) async {
    final bookmarkService = BookmarkService();
    addTearDown(bookmarkService.dispose);

    await tester.pumpWidget(
      MaterialApp(home: SavedScreen(bookmarkService: bookmarkService)),
    );

    expect(find.text('No saved words yet'), findsOneWidget);

    await bookmarkService.save('w1');
    await bookmarkService.save('w5');
    await tester.pump();
    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('Itinerary'), findsOneWidget);
    expect(find.text('2 saved words'), findsOneWidget);

    // Search within saved words
    await tester.enterText(
      find.byKey(const ValueKey('saved-search-field')),
      'itinerary',
    );
    await tester.pump();
    expect(find.text('Itinerary'), findsOneWidget);
    expect(find.text('Eloquent'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('saved-search-field')),
      '',
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('remove-saved-w1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('remove-saved-w5')));
    await tester.pump();
    expect(find.text('No saved words yet'), findsOneWidget);
  });

  testWidgets('PracticeScreen flashes card front, flips to meaning, and navigates', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PracticeScreen()),
    );

    expect(find.text('Card 1 of 12'), findsOneWidget);
    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('Tap card to reveal meaning'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('flashcard-flip-button')));
    await tester.pumpAndSettle();
    expect(find.text('MEANING'), findsOneWidget);
    expect(find.text(WordEntry.sampleLibrary.first.definition), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('flashcard-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Card 2 of 12'), findsOneWidget);
    expect(find.text('Resilient'), findsOneWidget);
  });

  testWidgets('QuizScreen renders 4 options, validates answers, and shows feedback', (tester) async {
    final questions = QuizQuestion.generate(
      library: WordEntry.sampleLibrary,
      seed: 42,
    ).take(2).toList();

    await tester.pumpWidget(
      MaterialApp(home: QuizScreen(questions: questions)),
    );

    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-option-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-option-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-option-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-option-3')), findsOneWidget);

    // Select a wrong option and verify instant negative feedback
    final wrongIndex = (questions.first.correctIndex + 1) % 4;
    await tester.tap(find.byKey(ValueKey('quiz-option-$wrongIndex')));
    await tester.pump();
    expect(find.byKey(const ValueKey('quiz-feedback-banner')), findsOneWidget);
    expect(find.text('Not quite right'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);

    // Advance to question 2 and select the correct option
    await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 2'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('quiz-option-${questions[1].correctIndex}')));
    await tester.pump();
    expect(find.text('Correct answer!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);

    // Complete quiz and view detailed results screen
    await tester.tap(find.byKey(const ValueKey('quiz-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Results'), findsOneWidget);
    expect(find.text('50% Accuracy'), findsOneWidget);
    expect(find.text('Good Effort!'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Correct (1)'), findsOneWidget);
    expect(find.text('Wrong (1)'), findsOneWidget);
    expect(find.text('Answer Review'), findsOneWidget);
  });

  testWidgets('FillBlankScreen shows blanked sentence, hint, validates word, and completes', (tester) async {
    final questions = FillBlankQuestion.generate(
      library: WordEntry.sampleLibrary,
      seed: 7,
    ).take(2).toList();

    await tester.pumpWidget(
      MaterialApp(home: FillBlankScreen(questions: questions)),
    );

    expect(find.text('Sentence 1 of 2'), findsOneWidget);
    expect(find.text(questions.first.sentenceWithBlank), findsOneWidget);

    // Toggle meaning hint
    await tester.tap(find.byKey(const ValueKey('fill-blank-hint-button')));
    await tester.pump();
    expect(find.byKey(const ValueKey('fill-blank-hint-text')), findsOneWidget);

    // Pick correct word on sentence 1
    await tester.tap(
      find.byKey(ValueKey('fill-blank-option-${questions.first.correctIndex}')),
    );
    await tester.pump();
    expect(find.text('Spot on!'), findsOneWidget);
    expect(find.text(questions.first.fullSentence), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);

    // Advance and pick wrong word on sentence 2
    await tester.tap(find.byKey(const ValueKey('fill-blank-next-button')));
    await tester.pumpAndSettle();
    final wrongIndex = (questions[1].correctIndex + 1) % 4;
    await tester.tap(find.byKey(ValueKey('fill-blank-option-$wrongIndex')));
    await tester.pump();
    expect(
      find.text('Correct word: ${questions[1].correctWord}'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('fill-blank-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Activity Complete!'), findsOneWidget);
    expect(find.text('1 / 2 completed (50%)'), findsOneWidget);
  });

  testWidgets('WordMatchScreen validates mismatches and completes matching round', (tester) async {
    final round = WordMatchRound.generate(
      library: WordEntry.sampleLibrary,
      maxPairs: 2,
      seed: 3,
    );

    await tester.pumpWidget(
      MaterialApp(home: WordMatchScreen(round: round)),
    );

    final first = round.pairs[0];
    final second = round.pairs[1];

    expect(find.text('Matched 0 of 2'), findsOneWidget);

    // Mismatch shows error feedback
    await tester.tap(find.byKey(ValueKey('match-word-${first.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('match-meaning-${second.id}')));
    await tester.pump();
    expect(find.text('Not a match — try again!'), findsOneWidget);

    // Match both pairs correctly
    await tester.tap(find.byKey(ValueKey('match-word-${first.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('match-meaning-${first.id}')));
    await tester.pump();
    expect(find.text('Matched 1 of 2'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('match-word-${second.id}')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('match-meaning-${second.id}')));
    await tester.pump();
    expect(find.text('Matching Complete!'), findsOneWidget);
    expect(find.text('2 pairs matched in 3 attempts (67%)'), findsOneWidget);
  });

  testWidgets('DailyChallengeScreen tracks completion of daily words', (tester) async {
    final service = DailyChallengeService(clockDate: DateTime(2026, 12, 31));
    addTearDown(service.dispose);
    await service.load();

    await tester.pumpWidget(
      MaterialApp(home: DailyChallengeScreen(challengeService: service)),
    );

    expect(find.text('0 of 3 completed'), findsOneWidget);
    final words = service.dailyWords;

    for (var i = 0; i < words.length; i++) {
      final toggle = find.byKey(ValueKey('daily-word-toggle-${words[i].id}'));
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pump();
    }

    expect(find.text('3 of 3 completed'), findsOneWidget);
    expect(find.text('Challenge Complete!'), findsOneWidget);
  });

  testWidgets('ProgressDashboardScreen displays learned words, quizzes, accuracy, and daily chart', (tester) async {
    final service = ProgressService(clockDate: DateTime(2026, 12, 31));
    addTearDown(service.dispose);
    await service.load();
    await service.recordWordLearned('w1');
    await service.recordWordLearned('w2');
    await service.recordQuizResult(correct: 4, total: 5);

    await tester.pumpWidget(
      MaterialApp(home: ProgressDashboardScreen(progressService: service)),
    );

    expect(find.text('Learning Progress'), findsOneWidget);
    expect(find.text('Learned words'), findsOneWidget);
    expect(find.text('Quizzes done'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Daily Activity'), findsOneWidget);
    expect(find.text('3 this week'), findsOneWidget);
  });

  testWidgets('LearningHistoryScreen filters studied words and completed activities', (tester) async {
    final historyService = HistoryService();
    addTearDown(historyService.dispose);
    await historyService.load();

    await historyService.recordWordStudied(WordEntry.sampleLibrary.first);
    await historyService.recordActivity(
      type: LearningHistoryType.quiz,
      title: 'Vocabulary Quiz',
      subtitle: '4 of 5 correct answers',
      scoreLabel: '4/5',
    );

    await tester.pumpWidget(
      MaterialApp(home: LearningHistoryScreen(historyService: historyService)),
    );

    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('Vocabulary Quiz'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('history-filter-words')));
    await tester.pump();
    expect(find.text('Eloquent'), findsOneWidget);
    expect(find.text('Vocabulary Quiz'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('history-filter-activities')));
    await tester.pump();
    expect(find.text('Vocabulary Quiz'), findsOneWidget);
    expect(find.text('Eloquent'), findsNothing);
  });

  testWidgets('StreakScreen tracks consecutive days and unlocks achievements', (tester) async {
    final streakService = StreakService(clockDate: DateTime(2026, 12, 31));
    addTearDown(streakService.dispose);
    await streakService.load();

    // Log 2 consecutive prior days so checking in today unlocks 3-Day Starter
    await streakService.recordLearningDay(DateTime(2026, 12, 29));
    await streakService.recordLearningDay(DateTime(2026, 12, 30));

    await tester.pumpWidget(
      MaterialApp(home: StreakScreen(streakService: streakService)),
    );

    expect(find.text('2 Days'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('streak-checkin-button')));
    await tester.pump();

    expect(find.text('3 Days'), findsOneWidget);
    expect(find.text('Unlocked'), findsNWidgets(2));
  });

  testWidgets('AchievementsScreen unlocks badges, calculates XP, and levels up', (tester) async {
    final service = AchievementService();
    addTearDown(service.dispose);
    await service.load();

    const metrics = AchievementMetrics(
      learnedWords: 1,
      completedQuizzes: 1,
      longestStreak: 3,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AchievementsScreen(
          achievementService: service,
          metrics: metrics,
        ),
      ),
    );
    await tester.pump();

    // Unlocks first_word (30) + first_quiz (40) + streak_3 (60) = 130 XP -> Level 2
    expect(find.text('130 XP'), findsOneWidget);
    expect(find.text('LEVEL 2'), findsOneWidget);
    expect(find.text('3 of 8 Badges Unlocked'), findsOneWidget);
    expect(find.text('Unlocked'), findsNWidgets(3));
  });

  testWidgets('ProfileScreen displays personal details, learning stats, and account info', (tester) async {
    final progressService = ProgressService(clockDate: DateTime(2026, 12, 31));
    final bookmarkService = BookmarkService();
    addTearDown(progressService.dispose);
    addTearDown(bookmarkService.dispose);
    await progressService.load();
    await progressService.recordWordLearned('w1');
    await progressService.recordQuizResult(correct: 4, total: 5);
    await bookmarkService.save('w1');

    final session = AuthSession(
      name: 'Alex Morgan',
      email: 'alex@lexivo.app',
      signedInAt: DateTime(2026, 12, 31),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          session: session,
          progressService: progressService,
          bookmarkService: bookmarkService,
        ),
      ),
    );

    expect(find.text('Alex Morgan'), findsWidgets);
    expect(find.text('alex@lexivo.app'), findsWidgets);
    expect(find.text('Learning Statistics'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Account Information'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Account Information'), findsOneWidget);
    expect(find.text('Active local session'), findsOneWidget);
  });

  testWidgets('SettingsScreen updates theme mode, notifications, and sound preferences', (tester) async {
    final settings = SettingsService();
    addTearDown(settings.dispose);
    await settings.load();

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(settingsService: settings)),
    );

    expect(settings.themeMode, ThemeMode.system);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(settings.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pump();
    expect(settings.themeMode, ThemeMode.light);

    expect(settings.notificationsEnabled, isTrue);
    await tester.tap(find.byKey(const ValueKey('settings-notifications-switch')));
    await tester.pump();
    expect(settings.notificationsEnabled, isFalse);

    expect(settings.soundEnabled, isTrue);
    await tester.tap(find.byKey(const ValueKey('settings-sound-switch')));
    await tester.pump();
    expect(settings.soundEnabled, isFalse);
  });

  test('Local persistence retains preferences, bookmarks, history, and progress after restart', () async {
    // First app session: write user preferences, bookmarks, history, and progress
    final settings1 = SettingsService();
    final bookmarks1 = BookmarkService();
    final history1 = HistoryService();
    final progress1 = ProgressService(clockDate: DateTime(2026, 12, 31));

    await settings1.load();
    await settings1.setThemeMode(ThemeMode.dark);
    await settings1.setNotificationsEnabled(false);
    await settings1.setSoundEnabled(false);
    await settings1.setSoundVolume(0.35);

    await bookmarks1.loadBookmarks();
    await bookmarks1.save('w1');
    await bookmarks1.save('w3');

    await history1.load();
    await history1.recordWordStudied(WordEntry.sampleLibrary.first);
    await history1.recordActivity(
      type: LearningHistoryType.quiz,
      title: 'Vocabulary Quiz',
      subtitle: '4 of 5 correct answers',
      scoreLabel: '4/5',
    );

    await progress1.load();
    await progress1.recordWordLearned('w1');
    await progress1.recordQuizResult(correct: 4, total: 5);

    settings1.dispose();
    bookmarks1.dispose();
    history1.dispose();
    progress1.dispose();

    // Simulate app restart with fresh service instances
    final settings2 = SettingsService();
    final bookmarks2 = BookmarkService();
    final history2 = HistoryService();
    final progress2 = ProgressService(clockDate: DateTime(2026, 12, 31));

    addTearDown(settings2.dispose);
    addTearDown(bookmarks2.dispose);
    addTearDown(history2.dispose);
    addTearDown(progress2.dispose);

    await settings2.load();
    await bookmarks2.loadBookmarks();
    await history2.load();
    await progress2.load();

    expect(settings2.themeMode, ThemeMode.dark);
    expect(settings2.notificationsEnabled, isFalse);
    expect(settings2.soundEnabled, isFalse);
    expect(settings2.soundVolume, closeTo(0.35, 0.001));

    expect(bookmarks2.isBookmarked('w1'), isTrue);
    expect(bookmarks2.isBookmarked('w3'), isTrue);
    expect(bookmarks2.count, 2);

    expect(history2.items.length, 2);
    expect(history2.studiedWords.length, 1);
    expect(history2.completedActivities.length, 1);

    expect(progress2.learnedWordsCount, 1);
    expect(progress2.completedQuizzes, 1);
    expect(progress2.accuracyPercent, 80);
    expect(progress2.todayActivityCount, 2);

    // Clear helper removes all lexivo keys cleanly
    await PersistenceService.clearAll();
  });

  testWidgets('LexivoLoadingView and LexivoErrorView render and handle retry', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LexivoLoadingView(message: 'Fetching words...')),
      ),
    );
    expect(find.text('Fetching words...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LexivoErrorView(
            message: 'Unable to load data.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('Unable to load data.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lexivo-error-retry-button')));
    expect(retried, isTrue);
  });
}
