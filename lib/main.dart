import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models/favourites_model.dart';
import 'models/favourites_scope.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // start by following the phone setting.
  // Theme mode is a UI value, so it stays here and NOT in the model.
  ThemeMode _themeMode = ThemeMode.system;

  // VERSION 2: one shared model for the favourites.
  // Screens get it from FavouritesScope, so MyApp does not pass the list
  // or any callback down any more.
  final FavouritesModel _favourites = FavouritesModel();

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  void dispose() {
    _favourites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FavouritesScope(
      model: _favourites,
      child: MaterialApp(
        title: 'Assignment 3',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: HomeScreen(onThemeChanged: _toggleTheme),
      ),
    );
  }
}
