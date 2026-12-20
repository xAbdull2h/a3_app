import 'package:assignment3_app/models/catalog_item.dart';
import 'package:assignment3_app/models/favourites_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final laptop = catalogItems[0]; // 3500
  final mouse = catalogItems[4]; // 90

  test('toggle adds, toggles again removes, and notifies every time', () {
    final model = FavouritesModel();
    var calls = 0;
    model.addListener(() => calls++);

    model.toggle(laptop);
    expect(model.contains(laptop), isTrue);
    expect(model.count, 1);
    expect(calls, 1);

    model.toggle(mouse);
    expect(model.count, 2);
    expect(model.totalPrice, 3590);
    expect(calls, 2);

    model.toggle(laptop);
    expect(model.contains(laptop), isFalse);
    expect(model.items, [mouse]);
    expect(calls, 3);
  });

  test('remove only notifies when something was removed', () {
    final model = FavouritesModel();
    var calls = 0;
    model.addListener(() => calls++);

    model.remove(laptop); // not in the list
    expect(calls, 0);

    model.toggle(laptop);
    model.remove(laptop);
    expect(model.count, 0);
    expect(calls, 2);
  });

  test('items can not be changed from outside', () {
    final model = FavouritesModel()..toggle(laptop);
    expect(() => model.items.add(mouse), throwsUnsupportedError);
  });
}
