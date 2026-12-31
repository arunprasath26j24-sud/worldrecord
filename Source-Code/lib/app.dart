import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'theme/app_theme.dart';

class LexivoApp extends StatefulWidget {
  const LexivoApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  State<LexivoApp> createState() => _LexivoAppState();
}

class _LexivoAppState extends State<LexivoApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late bool _showingSplash = widget.showSplash;
  int _selectedIndex = 0;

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
        child: _showingSplash
            ? SplashScreen(
                key: const ValueKey('lexivo-splash'),
                onFinished: () => setState(() => _showingSplash = false),
              )
            : mainShell,
      ),
    );
  }
}
