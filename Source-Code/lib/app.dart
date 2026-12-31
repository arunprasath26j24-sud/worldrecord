import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

enum _AppStage { splash, onboarding, home }

class LexivoApp extends StatefulWidget {
  const LexivoApp({
    super.key,
    this.showSplash = true,
    this.showOnboarding,
  });

  final bool showSplash;
  final bool? showOnboarding;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late _AppStage _stage = widget.showSplash
      ? _AppStage.splash
      : ((widget.showOnboarding ?? false) ? _AppStage.onboarding : _AppStage.home);
  bool _onboardingCompleted = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.showOnboarding == null) {
      _loadOnboardingState();
    } else {
      _onboardingCompleted = !widget.showOnboarding!;
    }
  }

  Future<void> _loadOnboardingState() async {
    final completed = await StorageService.hasCompletedOnboarding();
    if (!mounted) return;
    _onboardingCompleted = completed;
  }

  void _handleSplashFinished() {
    final shouldShowOnboarding = widget.showOnboarding ?? !_onboardingCompleted;
    setState(() {
      _stage = shouldShowOnboarding ? _AppStage.onboarding : _AppStage.home;
    });
  }

  Future<void> _handleOnboardingComplete() async {
    if (widget.showOnboarding == null) {
      await StorageService.setOnboardingCompleted(true);
    }
    if (!mounted) return;
    setState(() {
      _onboardingCompleted = true;
      _stage = _AppStage.home;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(onStartPractice: () => setState(() => _selectedIndex = 2)),
      const VocabularyScreen(),
      const PracticeScreen(),
      const SettingsScreen(),
    ];

    final mainShell = Scaffold(
      key: const ValueKey('lexivo-shell'),
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Words',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );

    final Widget activeScreen = switch (_stage) {
      _AppStage.splash => SplashScreen(
          key: const ValueKey('lexivo-splash'),
          onFinished: _handleSplashFinished,
        ),
      _AppStage.onboarding => OnboardingScreen(
          key: const ValueKey('lexivo-onboarding'),
          onComplete: _handleOnboardingComplete,
        ),
      _AppStage.home => mainShell,
    };

    return MaterialApp(
      title: 'Lexivo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: activeScreen,
      ),
    );
  }
}
