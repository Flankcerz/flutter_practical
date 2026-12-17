import 'package:flutter/material.dart';

import 'screens/history_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/users_screen.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Практична робота',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _screens = [HistoryScreen(), NotesScreen(), UsersScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.history), label: 'Пошук'),
          NavigationDestination(icon: Icon(Icons.note), label: 'Нотатки'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Користувачі'),
        ],
      ),
    );
  }
}
