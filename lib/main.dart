import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'core/update/app_update_service.dart';
import 'features/home/home_screen.dart';
import 'features/library/library_screen.dart';
import 'features/more/more_screen.dart';
import 'features/search/global_search_screen.dart';
import 'features/tools/tools_hub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const UsamaSarsariApp(),
    ),
  );
}

class UsamaSarsariApp extends ConsumerWidget {
  const UsamaSarsariApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final theme = AppTheme.buildTheme(
      mode: settings.themeMode,
      fontFamily: settings.fontFamily,
      fontScale: settings.fontScale,
    );

    return MaterialApp(
      title: 'محمد اسامہ سَرسَری',
      debugShowCheckedModeBanner: false,
      theme: theme,
      locale: const Locale('ur'),
      supportedLocales: const [Locale('ur'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppUpdateService().checkAndPrompt(context, silentIfUpToDate: true);
      }
    });
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const GlobalSearchScreen()),
    );
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ToolsHubScreen(onOpenSearch: _openSearch),
      HomeScreen(onOpenSearch: _openSearch, onSwitchTab: _switchTab),
      LibraryScreen(onOpenSearch: _openSearch),
      const MoreScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.handyman_outlined),
            selectedIcon: Icon(Icons.handyman),
            label: 'ٹولز',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'ہوم',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'کتب و دیوان',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'مزید',
          ),
        ],
      ),
    );
  }
}
