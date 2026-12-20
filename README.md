# Assignment 3 – Navigation and State

In this assignment I turned my A1/A2 app into a multi-screen **Tech Store** app.
The Home screen links to my earlier screens (A1 catalog, A1/A2 profile, A2
registration form) and I added a product detail screen, a drawer, tabs and a
**favourites** feature that is shared between screens.

## How to run

```
flutter create .
flutter pub get
flutter run
```

(`flutter create .` is only needed the first time, to make the android / ios / web folders.)

Tests: `flutter test` (11 tests, see the end of this file).

## Git tags (the two versions)

| Tag | What it is |
|---|---|
| `a3-lifted-state` | **Version 1** – favourites with lifted state (`MyApp` owns the list, callbacks go up) |
| `a3-changenotifier` | **Version 2** – favourites in a `ChangeNotifier` read with `ListenableBuilder` (final version) |

To look at version 1: `git checkout a3-lifted-state` (and `git checkout main` to come back).

## Navigation map

```
MyApp
 └── Home  (first page, it always stays at the bottom of the stack)
      ├── Shop ............... card "Shop" / button "Start shopping"   (Navigator.push)
      │    ├── tab: List  ──┐
      │    ├── tab: Grid  ──┼── tap a product ──> Product detail      (Navigator.push,
      │    └── tab: Favourites ┘                     │                  item in constructor)
      │                                              ├── "Add to favourites"  (shared state)
      │                                              ├── Back ──> Navigator.pop(context, false)
      │                                              └── "Delete item" ──> AlertDialog "Delete this item?"
      │                                                     ├── Cancel ──> stay on the detail screen
      │                                                     └── Delete ──> Navigator.pop(context, true)
      │                                                                    the list removes the item
      ├── Favourites ......... card "Favourites" / heart badge  (opens Shop on the Favourites tab)
      ├── My Profile ......... card "My Profile"   (its "Back" button calls Navigator.pop)
      └── Registration ....... card "Registration"

Drawer (on Home, Shop, My Profile and Registration):
   Home · Shop · Favourites (with counter) · My Profile · Registration
```

## Part 1 – Navigation

**Stack navigation.** Every page is opened with `Navigator.push` + `MaterialPageRoute`
and closed with `Navigator.pop`. I did **not** use named routes anywhere in the app.

- Home opens the other screens with `Navigator.push` (`lib/screens/home_screen.dart`).
- The drawer uses `Navigator.pushAndRemoveUntil(..., (route) => route.isFirst)`
  (`lib/navigation.dart`). It puts the new page on top of Home and removes the
  page that was there before, so pages do not pile up and the back button
  always goes back to Home. "Home" in the drawer uses `Navigator.popUntil`.

**Drawer.** `AppDrawer` is its own widget in `lib/widgets/app_drawer.dart`. It has a
`DrawerHeader` and 5 `ListTile`s (Home, Shop, Favourites, My Profile, Registration).
The current page is highlighted and the Favourites tile shows the number of
favourites. All 4 top-level screens use it: `drawer: AppDrawer(current: AppPage.xxx, ...)`.
If you are on the Shop screen and tap Favourites, it only switches the tab.

**Tabs.** `ShopScreen` (`lib/screens/shop_screen.dart`) uses `DefaultTabController`,
`TabBar` and `TabBarView` with 3 tabs:
**List** (the A1 `ListView.builder`), **Grid** (the A1 `GridView`) and **Favourites**.
The Favourites tab has a badge with the number of favourites.

**Passing data forward.** The list (and the grid and the Favourites tab) opens the
detail screen and passes the selected object in the constructor:

```dart
MaterialPageRoute(builder: (_) => ProductDetailScreen(item: item))
```

**Returning a result.** On the detail screen, "Delete item" opens an `AlertDialog`
("Delete this item?"). The dialog gives back `true` or `false`, and if it is `true`
the detail screen pops with `true`. The list screen waits for it with `await` and
updates the list:

```dart
// shop_screen.dart
final bool? deleted = await Navigator.push<bool>(context, MaterialPageRoute(...));
if (!mounted) return;
if (deleted == true) {
  setState(() => _items.remove(item));
  _favourites.remove(item); // a deleted product can not stay in the favourites
  ScaffoldMessenger.of(context).showSnackBar(...); // "Smart Watch was deleted"
}

// product_detail_screen.dart
final bool? confirmed = await showDialog<bool>(...); // Cancel -> false, Delete -> true
if (confirmed == true && context.mounted) Navigator.pop(context, true);
```

The back arrow on the detail screen returns `false`, so nothing is deleted.

## Part 2 – Shared state (favourites)

You can add or remove a favourite from 4 places: the heart in the **List** tab, the
heart in the **Grid** tab, the button on the **detail screen**, and the heart in the
**Favourites** tab. The same favourites are shown in:

- the **Favourites tab** (list of items + total price),
- a **heart badge in the AppBar of every screen** (Home, Shop, detail, Profile, Registration),
- a badge on the **Favourites tab** and a counter in the **drawer**,
- the "Favourites" card on **Home** ("2 saved items").

All of them update immediately, from any screen.

### Version 1 – lifted state (tag `a3-lifted-state`)

`MyApp` is the parent of every screen, so its `State` owns the list:

```dart
final List<CatalogItem> _favourites = [];

void _toggleFavourite(CatalogItem item) {
  setState(() { /* add or remove */ });
}
```

The list goes **down** as a read-only `UnmodifiableListView` and changes go **up**
with the `onToggleFavourite` callback. Every screen had to take both:

```dart
ProfileScreen(
  onThemeChanged: onThemeChanged,
  favourites: favourites,               // only used for the badge
  onToggleFavourite: onToggleFavourite, // never used, only passed on
)
```

### Version 2 – ChangeNotifier (tag `a3-changenotifier`)

- `FavouritesModel extends ChangeNotifier` (`lib/models/favourites_model.dart`) owns the
  list. It has `items`, `count`, `totalPrice`, `contains()`, and `toggle()` / `remove()`
  which call `notifyListeners()`.
- `MyApp` creates one model (and disposes it) and puts it in a small `InheritedWidget`
  called `FavouritesScope` **above** `MaterialApp`, so every page, also pages opened with
  `Navigator.push`, can get it with `FavouritesScope.of(context)`.
- The widgets that show favourites wrap only that part in a `ListenableBuilder`:

```dart
ListenableBuilder(
  listenable: favourites,
  builder: (context, _) => Badge.count(count: favourites.count, ...),
)
```

### What changed between version 1 and version 2, and why

| | Version 1 (lifted state) | Version 2 (ChangeNotifier) |
|---|---|---|
| Who owns the favourites | `List` inside `_MyAppState` | `FavouritesModel` (created in `MyApp`) |
| How a screen gets them | `favourites` + `onToggleFavourite` in the constructor of **every** screen, the drawer and `openPage()` | `FavouritesScope.of(context)` |
| How they change | callback up to `MyApp` → `setState` | `model.toggle(item)` / `model.remove(item)` → `notifyListeners()` |
| What rebuilds | `MyApp` rebuilds `MaterialApp`, so **every page in the stack** is built again | only the `ListenableBuilder`s that show favourites |
| `ProductDetailScreen(...)` | `item`, `favourites`, `onToggleFavourite` | `item` only |

**Why:** in version 1 Home, Profile, Registration and the drawer never change a
favourite, but they still had to carry the list and the callback only to give them
to the next screen. Every new screen needs the same two extra parameters, and every
tap on a heart rebuilt the whole app. With the `ChangeNotifier` all screens read the
**same model** without passing callbacks through many layers, and only the small
parts that show the favourites rebuild. The behaviour is exactly the same: the same
widget tests pass on both tags.

### State rules

- State only changes inside `setState` or inside the model's methods followed by
  `notifyListeners()`:
  `MyApp._toggleTheme` (setState), `ShopScreen._openDetail` (setState to remove a product),
  the A2 registration form (setState), `FavouritesModel.toggle/remove` (notifyListeners).
  The model gives out the list only as an `UnmodifiableListView`, so nobody can change it
  from outside without `notifyListeners()`.
- No UI-only values in the shared model. The model only has the favourite items.
  The theme mode stays in `MyApp`, the selected tab is in `DefaultTabController`, the
  dialog answer is a local variable, and the product list of the shop is local state of
  `ShopScreen` (only that screen uses it, so a deleted product comes back when the Shop
  is opened again from Home or the drawer).

## Screenshots

| Drawer | Tabs: List | Tabs: Grid | Tabs: Favourites |
|---|---|---|---|
| <img src="screenshots/drawer.png" width="200"> | <img src="screenshots/tabs_list.png" width="200"> | <img src="screenshots/tabs_grid.png" width="200"> | <img src="screenshots/tabs_favourites.png" width="200"> |

| Detail screen | Dialog | After "Delete" (result `true`) | Home |
|---|---|---|---|
| <img src="screenshots/detail.png" width="200"> | <img src="screenshots/dialog.png" width="200"> | <img src="screenshots/deleted.png" width="200"> | <img src="screenshots/home.png" width="200"> |

## Project structure

```
lib/
  main.dart                      MyApp (theme mode + creates the FavouritesModel)
  navigation.dart                AppPage enum + openPage() used by the drawer
  app_theme.dart, theme_switch.dart          (from A2)
  models/
    catalog_item.dart            CatalogItem + the 10 products (from A1)
    favourites_model.dart        FavouritesModel (ChangeNotifier)      [version 2]
    favourites_scope.dart        FavouritesScope (InheritedWidget)     [version 2]
  screens/
    home_screen.dart             Home (links to everything)
    shop_screen.dart             3 tabs + waits for the detail result
    product_detail_screen.dart   detail + favourite button + delete dialog
    profile_screen.dart          (from A1/A2)
    registration_screen.dart     (from A2)
  widgets/
    app_drawer.dart              AppDrawer
    favourites_badge.dart        heart icon with the counter
test/
  widget_test.dart               8 widget tests (drawer, tabs, detail, dialog, favourites)
  favourites_model_test.dart     3 unit tests for the model
```

## Tests

`flutter test` runs 11 tests. The widget tests only use `MyApp` from the outside, so they
check that both versions behave the same:

- the drawer has a `DrawerHeader` and 5 entries and is on every top-level screen
- the Profile "Back" button pops back to Home
- the Shop screen has 3 tabs (List, Grid, Favourites)
- the detail screen gets the tapped item; a favourite added on the detail screen or in the
  list shows up at once in the badges, the Favourites tab, Home and the drawer
- "Delete item" → Cancel keeps the item; Delete returns `true` and the list removes it
- the back arrow returns `false` and nothing is deleted
- deleting a favourite also removes it from the favourites
- the model: `toggle`/`remove` call `notifyListeners()`, `items` is read-only

> Note: I built and tested this with Flutter 3.50.3. On Flutter 3.47 and newer,
> `flutter analyze` shows an *info* that `package:flutter/material.dart` is deprecated
> (new apps use `package:material_ui`). I kept `package:flutter/material.dart` like in
> A1 and A2 so the app also runs on older Flutter versions. There are no other
> analyzer issues.
