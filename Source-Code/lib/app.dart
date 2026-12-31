import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

enum _AppStage { splash, onboarding, login, register, home }

class LexivoApp extends StatefulWidget {
  const LexivoApp({
    super.key,
    this.showSplash = true,
    this.showOnboarding,
    this.showLogin,
    this.showRegister = false,
  });

  final bool showSplash;
  final bool? showOnboarding;
  final bool? showLogin;
  final bool showRegister;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late _AppStage _stage = _initialStage();
  bool _onboardingCompleted = false;
  String? _userName;
  String? _userEmail;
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
    if (widget.showOnboarding == null || widget.showLogin == null) {
      _loadLocalSession();
    } else {
      _onboardingCompleted = !widget.showOnboarding!;
    }
  }

  Future<void> _loadLocalSession() async {
    final completed = widget.showOnboarding == null
        ? await StorageService.hasCompletedOnboarding()
        : !widget.showOnboarding!;
    final email = widget.showLogin == null
        ? await StorageService.getUserEmail()
        : null;
    final name = widget.showLogin == null
        ? await StorageService.getUserName()
        : null;
    if (!mounted) return;
    _onboardingCompleted = completed;
    _userEmail = email;
    _userName = name;
  }

  void _handleSplashFinished() {
    final shouldShowOnboarding = widget.showOnboarding ?? !_onboardingCompleted;
    if (shouldShowOnboarding) {
      setState(() => _stage = _AppStage.onboarding);
      return;
    }
    final shouldShowLogin = widget.showLogin ?? (_userEmail == null);
    setState(() => _stage = shouldShowLogin ? _AppStage.login : _AppStage.home);
  }

  Future<void> _handleOnboardingComplete() async {
    if (widget.showOnboarding == null) {
      await StorageService.setOnboardingCompleted(true);
    }
    if (!mounted) return;
    final shouldShowLogin = widget.showLogin ?? (_userEmail == null);
    setState(() {
      _onboardingCompleted = true;
      _stage = shouldShowLogin ? _AppStage.login : _AppStage.home;
    });
  }

  Future<void> _handleLoginSuccess(String email) async {
    if (widget.showLogin == null) {
      await StorageService.saveUserEmail(email);
    }
    if (!mounted) return;
    setState(() {
      _userEmail = email;
      _stage = _AppStage.home;
    });
  }

  Future<void> _handleRegisterSuccess(String name, String email) async {
    if (widget.showLogin == null && !widget.showRegister) {
      await StorageService.saveUserProfile(name: name, email: email);
    }
    if (!mounted) return;
    setState(() {
      _userName = name;
      _userEmail = email;
      _stage = _AppStage.home;
    });
  }

  Future<void> _handleLogout() async {
    if (widget.showLogin == null) {
      await StorageService.clearUserSession();
    }
    if (!mounted) return;
    setState(() {
      _userName = null;
      _userEmail = null;
      _selectedIndex = 0;
      _stage = _AppStage.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(onStartPractice: () => setState(() => _selectedIndex = 2)),
      const VocabularyScreen(),
      const PracticeScreen(),
      SettingsScreen(
        userName: _userName,
        userEmail: _userEmail,
        onLogout: _handleLogout,
      ),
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
      _AppStage.login => LoginScreen(
          key: const ValueKey('lexivo-login'),
          onLoginSuccess: _handleLoginSuccess,
          onGoToRegister: () => setState(() => _stage = _AppStage.register),
        ),
      _AppStage.register => RegisterScreen(
          key: const ValueKey('lexivo-register'),
          onRegisterSuccess: _handleRegisterSuccess,
          onGoToLogin: () => setState(() => _stage = _AppStage.login),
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
