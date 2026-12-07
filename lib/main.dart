import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/open_library_service.dart';
import 'services/shelf_storage.dart';
import 'viewmodels/search_viewmodel.dart';
import 'viewmodels/shelf_viewmodel.dart';
import 'views/search_screen.dart';
import 'views/shelf_screen.dart';

void main() => runApp(const ShelfApp());

ThemeData _buildTheme(Brightness brightness) {
  const lavender = Color(0xFFE6D9FF);
  final isLight = brightness == Brightness.light;

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
    // Top bar, including the "Want to read / Finished" tabs
    appBarTheme: isLight
        ? const AppBarTheme(
            backgroundColor: lavender,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
          )
        : null,
    // Bottom bar with Search / My shelf
    navigationBarTheme: isLight
        ? const NavigationBarThemeData(
            backgroundColor: lavender,
            surfaceTintColor: Colors.transparent,
          )
        : null,
  );
}

class ShelfApp extends StatelessWidget {
  const ShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SearchViewModel(OpenLibraryService()),
        ),
        ChangeNotifierProvider(
          create: (_) => ShelfViewModel(ShelfStorage())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Shelf',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        home: const HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.select<ShelfViewModel, int>(
      (vm) => vm.state.wantToRead.length + vm.state.finished.length,
    );

    Widget shelfIcon(IconData icon) => Badge(
          isLabelVisible: count > 0,
          label: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text('$count', key: ValueKey(count)),
          ),
          child: Icon(icon),
        );

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [SearchScreen(), ShelfScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: shelfIcon(Icons.collections_bookmark_outlined),
            selectedIcon: shelfIcon(Icons.collections_bookmark),
            label: 'My shelf',
          ),
        ],
      ),
    );
  }
}