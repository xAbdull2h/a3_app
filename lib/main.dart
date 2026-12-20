import 'dart:collection';

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'models/catalog_item.dart';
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
  // start by following the phone setting
  ThemeMode _themeMode = ThemeMode.system;

  // VERSION 1 (lifted state):
  // MyApp is the parent of every screen, so it owns the favourites list.
  // The list goes DOWN to the screens and changes come back UP through
  // the _toggleFavourite callback.
  final List<CatalogItem> _favourites = [];

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _toggleFavourite(CatalogItem item) {
    setState(() {
      if (_favourites.contains(item)) {
        _favourites.remove(item);
      } else {
        _favourites.add(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Assignment 3',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: HomeScreen(
        onThemeChanged: _toggleTheme,
        // read-only view, so the screens cannot change the list by mistake
        favourites: UnmodifiableListView(_favourites),
        onToggleFavourite: _toggleFavourite,
      ),
    );
  }
}
