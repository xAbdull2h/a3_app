import 'package:flutter/widgets.dart';

import 'favourites_model.dart';

// Gives the same FavouritesModel to every widget under it.
// It is placed ABOVE MaterialApp, so pages opened with Navigator.push
// can find it too.
//
// Any widget can get the model with FavouritesScope.of(context),
// so the model does not have to be passed through every constructor.
// To rebuild when the model changes, the widget wraps the part that
// uses it in a ListenableBuilder.
class FavouritesScope extends InheritedWidget {
  final FavouritesModel model;

  const FavouritesScope({
    super.key,
    required this.model,
    required super.child,
  });

  static FavouritesModel of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<FavouritesScope>();
    assert(scope != null, 'No FavouritesScope above this widget');
    return scope!.model;
  }

  // the model object itself never changes, only what is inside it
  @override
  bool updateShouldNotify(FavouritesScope oldWidget) =>
      model != oldWidget.model;
}
