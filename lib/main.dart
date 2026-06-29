import 'package:flutter/material.dart';
import 'package:casio/theme/app_theme.dart';
import 'package:casio/screens/basic_calculator_screen.dart';
import 'package:casio/screens/scientific_calculator_screen.dart';
import 'package:casio/screens/matrix_screen.dart';
import 'package:casio/screens/combinatorics_screen.dart';
import 'package:casio/screens/statistics_screen.dart';

void main() {
  runApp(const CasioApp());
}

class CasioApp extends StatelessWidget {
  const CasioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Casio Calculator',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: const HomeNavigator(),
    );
  }
}

/// Bottom-navigation shell that switches between the five calculator
/// modes: Basic, Scientific, Matrix, Permutations/Combinations, Statistics.
class HomeNavigator extends StatefulWidget {
  const HomeNavigator({super.key});

  @override
  State<HomeNavigator> createState() => _HomeNavigatorState();
}

class _HomeNavigatorState extends State<HomeNavigator> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    BasicCalculatorScreen(),
    ScientificCalculatorScreen(),
    MatrixScreen(),
    CombinatoricsScreen(),
    StatisticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Basic'),
          BottomNavigationBarItem(icon: Icon(Icons.functions), label: 'Sci'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_on), label: 'Matrix'),
          BottomNavigationBarItem(icon: Icon(Icons.shuffle), label: 'nPr/nCr'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
    );
  }
}