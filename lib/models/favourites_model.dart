import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'catalog_item.dart';

// VERSION 2: the favourites live in one ChangeNotifier.
//
// - Screens READ it (items, count, contains).
// - Screens CHANGE it only by calling its methods (toggle, remove).
// - Every method that changes the list calls notifyListeners(), so every
//   ListenableBuilder that listens to this model rebuilds right away.
//
// Only data is stored here. UI values (selected tab, theme mode,
// dialog open or not) stay in the widgets.
class FavouritesModel extends ChangeNotifier {
  final List<CatalogItem> _items = [];

  // read-only, so nobody can change the list without notifyListeners()
  UnmodifiableListView<CatalogItem> get items => UnmodifiableListView(_items);

  int get count => _items.length;

  double get totalPrice =>
      _items.fold<double>(0, (sum, item) => sum + item.price);

  bool contains(CatalogItem item) => _items.contains(item);

  void toggle(CatalogItem item) {
    if (_items.contains(item)) {
      _items.remove(item);
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void remove(CatalogItem item) {
    if (_items.remove(item)) {
      notifyListeners();
    }
  }
}
