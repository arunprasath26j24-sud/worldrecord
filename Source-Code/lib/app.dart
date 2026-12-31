import 'package:material_ui/material_ui.dart';

import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/splash_screen.dart';
import 'services/achievement_service.dart';
import 'services/auth_service.dart';
import 'services/bookmark_service.dart';
import 'services/daily_challenge_service.dart';
import 'services/history_service.dart';
import 'services/persistence_service.dart';
import 'services/progress_service.dart';
import 'services/settings_service.dart';
import 'services/storage_service.dart';
import 'services/streak_service.dart';
import 'theme/app_theme.dart';
import 'widgets/async_state_views.dart';

enum _AppStage { splash, onboarding, login, register, home }

class LexivoApp extends StatefulWidget {
  const LexivoApp({
    super.key,
    this.showSplash = true,
    this.showOnboarding,
    this.showLogin,
    this.showRegister = false,
    this.authService,
  });

  final bool showSplash;
  final bool? showOnboarding;
  final bool? showLogin;
  final bool showRegister;
  final AuthService? authService;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  final SettingsService _settingsService = SettingsService();
  late final AuthService _authService = widget.authService ?? AuthService();
  late final bool _ownsAuthService = widget.authService == null;
  final BookmarkService _bookmarkService = BookmarkService();
  final DailyChallengeService _dailyChallengeService = DailyChallengeService();
  final ProgressService _progressService = ProgressService();
  final HistoryService _historyService = HistoryService();
  final StreakService _streakService = StreakService();
  final AchievementService _achievementService = AchievementService();
  late _AppStage _stage = _initialStage();
  bool _onboardingCompleted = false;
  String? _bootstrapError;
  int _selectedIndex = 0;

  _AppStage _initialStage() {
    if (widget.showSplash) return _AppStage.splash;
    if (widget.showOnboarding ?? false) return _AppStage.onboarding;
    if (widget.showRegister) return _AppStage.register;
    if (widget.showLogin ?? false) return _AppStage.login;
    return _AppStage.home;
  }

  @override
  void initState() {
    super.initState();
    _authService.addListener(_onAuthChanged);
    _bootstrapSession();
  }

  @override
  void dispose() {
    _authService.removeListener(_onAuthChanged);
    if (_ownsAuthService) {
      _authService.dispose();
    }
    _bookmarkService.dispose();
    _dailyChallengeService.dispose();
    _progressService.dispose();
    _historyService.dispose();
    _streakService.dispose();
    _achievementService.dispose();
    _settingsService.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _bootstrapSession() async {
    try {
      final completed = await PersistenceService.loadAll(
        settingsService: _settingsService,
        authService: _authService,
        bookmarkService: _bookmarkService,
        dailyChallengeService: _dailyChallengeService,
        progressService: _progressService,
        historyService: _historyService,
        streakService: _streakService,
        achievementService: _achievementService,
        checkOnboarding: widget.showOnboarding == null,
      );
      if (!mounted) return;
      setState(() {
        _bootstrapError = null;
        _onboardingCompleted =
            widget.showOnboarding == null ? completed : !widget.showOnboarding!;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bootstrapError =
            'Could not load your saved Lexivo data. You can retry safely.';
      });
    }
  }

  void _handleSplashFinished() {
    final shouldShowOnboarding = widget.showOnboarding ?? !_onboardingCompleted;
    if (shouldShowOnboarding) {
      setState(() => _stage = _AppStage.onboarding);
      return;
    }
    final shouldShowLogin = widget.showLogin ?? !_authService.isAuthenticated;
    setState(() => _stage = shouldShowLogin ? _AppStage.login : _AppStage.home);
  }

  Future<void> _handleOnboardingComplete() async {
    if (widget.showOnboarding == null) {
      await StorageService.setOnboardingCompleted(true);
    }
    if (!mounted) return;
    final shouldShowLogin = widget.showLogin ?? !_authService.isAuthenticated;
    setState(() {
      _onboardingCompleted = true;
      _stage = shouldShowLogin ? _AppStage.login : _AppStage.home;
    });
  }

  Future<String?> _handleLogin(String email, String password) async {
    final result = await _authService.login(email: email, password: password);
    if (!mounted) return null;
    if (!result.isSuccess) {
      return result.errorMessage;
    }
    setState(() {
      _selectedIndex = 0;
      _stage = _AppStage.home;
    });
    return null;
  }

  Future<String?> _handleRegister(
    String name,
    String email,
    String password,
  ) async {
    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    if (!mounted) return null;
    if (!result.isSuccess) {
      return result.errorMessage;
    }
    setState(() {
      _selectedIndex = 0;
      _stage = _AppStage.home;
    });
    return null;
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _selectedIndex = 0;
      _stage = _AppStage.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = _authService.currentSession;

    final destinations = <Widget>[
      HomeScreen(
        userName: session?.name,
        bookmarkService: _bookmarkService,
        challengeService: _dailyChallengeService,
        progressService: _progressService,
        streakService: _streakService,
        onStartPractice: () => setState(() => _selectedIndex = 2),
        onOpenVocabulary: () => setState(() => _selectedIndex = 1),
      ),
      ExploreScreen(bookmarkService: _bookmarkService),
      PracticeScreen(
        bookmarkService: _bookmarkService,
        progressService: _progressService,
        historyService: _historyService,
      ),
      SavedScreen(
        bookmarkService: _bookmarkService,
        onExplore: () => setState(() => _selectedIndex = 1),
      ),
      ProfileScreen(
        session: session,
        progressService: _progressService,
        historyService: _historyService,
        bookmarkService: _bookmarkService,
        streakService: _streakService,
        achievementService: _achievementService,
        settingsService: _settingsService,
        onLogout: _handleLogout,
      ),
    ];

    final mainShell = Scaffold(
      key: const ValueKey('lexivo-shell'),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey('lexivo-tab-$_selectedIndex'),
          child: destinations[_selectedIndex],
        ),
      ),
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
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );

    final Widget activeScreen = _bootstrapError != null
        ? Scaffold(
            key: const ValueKey('lexivo-bootstrap-error'),
            body: LexivoErrorView(
              message: _bootstrapError!,
              onRetry: _bootstrapSession,
            ),
          )
        : switch (_stage) {
            _AppStage.splash => SplashScreen(
                key: const ValueKey('lexivo-splash'),
                onFinished: _handleSplashFinished,
              ),
            _AppStage.onboarding => OnboardingScreen(
                key: const ValueKey('lexivo-onboarding'),
                onComplete: _handleOnboardingComplete,
              ),
            _AppStage.login => LoginScreen(
                key: const ValueKey('lexivo-login'),
                onLogin: _handleLogin,
                onGoToRegister: () =>
                    setState(() => _stage = _AppStage.register),
              ),
            _AppStage.register => RegisterScreen(
                key: const ValueKey('lexivo-register'),
                onRegister: _handleRegister,
                onGoToLogin: () => setState(() => _stage = _AppStage.login),
              ),
            _AppStage.home => mainShell,
          };

    return ListenableBuilder(
      listenable: _settingsService,
      builder: (context, _) {
        return MaterialApp(
          title: 'Lexivo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _settingsService.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: activeScreen,
          ),
        );
      },
    );
  }
}
