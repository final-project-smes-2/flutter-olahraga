import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/app_state.dart';
import 'models/workout_model.dart';
import 'pages/account_page.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/nutrition_page.dart';
import 'pages/workout_session_page.dart';
import 'widgets/liquid_glass.dart';

void main() => runApp(const IronLogApp());

class IronLogApp extends StatefulWidget {
  const IronLogApp({super.key});

  @override
  State<IronLogApp> createState() => _IronLogAppState();
}

class _IronLogAppState extends State<IronLogApp> {
  final MaxRepState _state = MaxRepState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MaxRep',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF090507),
      colorScheme: ColorScheme.fromSeed(
        seedColor: maxRepRed,
        brightness: Brightness.dark,
        primary: maxRepRed,
        surface: const Color(0xFF1A1114),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: maxRepText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        labelStyle: const TextStyle(color: maxRepMuted),
        hintStyle: const TextStyle(color: maxRepMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: maxRepRed),
        ),
      ),
    ),
    home: AnimatedBuilder(
      animation: _state,
      builder: (context, _) => _state.isLoggedIn
          ? MainNavigationPage(state: _state)
          : LoginPage(state: _state),
    ),
  );
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key, required this.state});

  final MaxRepState state;

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedTab = 0;

  Future<void> _startWorkout(WorkoutRoutine routine) async {
    final result = await Navigator.of(context).push<WorkoutHistory>(
      MaterialPageRoute(
        builder: (_) => WorkoutSessionPage(
          routine: routine,
          defaultRestSeconds: widget.state.defaultRestSeconds,
        ),
      ),
    );
    if (result != null && mounted) {
      widget.state.addHistory(result);
      setState(() => _selectedTab = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(state: widget.state, onStartWorkout: _startWorkout),
      NutritionPage(state: widget.state),
      HistoryPage(state: widget.state),
      AccountPage(state: widget.state),
    ];
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: LiquidScaffold(
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: NavigationBar(
            height: 72,
            selectedIndex: _selectedTab,
            onDestinationSelected: (index) =>
                setState(() => _selectedTab = index),
            backgroundColor: const Color(0xCC12090D),
            indicatorColor: const Color(0x44FF2A4B),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.fitness_center_outlined),
                selectedIcon: Icon(Icons.fitness_center_rounded),
                label: 'Latihan',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_outlined),
                selectedIcon: Icon(Icons.restaurant_rounded),
                label: 'Nutrisi',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_rounded),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Akun',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
