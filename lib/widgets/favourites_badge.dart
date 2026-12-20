import 'package:flutter/material.dart';

import '../models/favourites_scope.dart';

// Heart icon with the number of favourites on it.
// It is in the AppBar of every screen.
//
// VERSION 2: the badge reads the model by itself and only this small
// widget rebuilds when the number changes.
class FavouritesBadge extends StatelessWidget {
  // null = only show the number (used on the detail screen)
  final VoidCallback? onPressed;

  const FavouritesBadge({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final favourites = FavouritesScope.of(context);

    return ListenableBuilder(
      listenable: favourites,
      builder: (context, _) {
        final count = favourites.count;
        final icon = Badge.count(
          count: count,
          isLabelVisible: count > 0,
          child: Icon(count > 0 ? Icons.favorite : Icons.favorite_border),
        );

        if (onPressed == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Tooltip(message: 'Favourites', child: icon),
          );
        }

        return IconButton(
          tooltip: 'Favourites',
          onPressed: onPressed,
          icon: icon,
        );
      },
    );
  }
}
