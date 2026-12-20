import 'package:flutter/material.dart';

import 'screens/profile_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/shop_screen.dart';

// The top-level pages of the app (the ones that have the drawer).
enum AppPage { home, shop, favourites, profile, registration }

// Opens a top-level page from the drawer (or from a badge).
//
// Home is always the first page in the stack. Every other top-level page
// is pushed on top of Home and the page that was there before is removed,
// so the stack never grows and the back button always goes back to Home.
void openPage(
  BuildContext context,
  AppPage page, {
  required ValueChanged<bool> onThemeChanged,
}) {
  if (page == AppPage.home) {
    Navigator.popUntil(context, (route) => route.isFirst);
    return;
  }

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => switch (page) {
        AppPage.shop || AppPage.home =>
          ShopScreen(onThemeChanged: onThemeChanged),
        AppPage.favourites => ShopScreen(
            initialTab: ShopScreen.favouritesTab,
            onThemeChanged: onThemeChanged,
          ),
        AppPage.profile => ProfileScreen(onThemeChanged: onThemeChanged),
        AppPage.registration =>
          RegistrationScreen(onThemeChanged: onThemeChanged),
      },
    ),
    (route) => route.isFirst, // keep Home at the bottom
  );
}
