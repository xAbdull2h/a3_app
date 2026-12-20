// Widget tests for Assignment 3.
// They only use MyApp from the outside, so the same tests pass for
// version 1 (lifted state) and version 2 (ChangeNotifier).
import 'package:assignment3_app/main.dart';
import 'package:assignment3_app/screens/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// phone sized screen (390 x 844)
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Future<void> startApp(WidgetTester tester) async {
  usePhoneSize(tester);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

Future<void> tapDrawerItem(WidgetTester tester, String title) async {
  await openDrawer(tester);
  await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text(title)));
  await tester.pumpAndSettle();
}

Future<void> openShopFromHome(WidgetTester tester) async {
  await tester.tap(find.text('Shop'));
  await tester.pumpAndSettle();
}

// the number on the favourites badges inside the AppBar
Finder appBarText(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  testWidgets('drawer has a header and 5 entries on every top-level screen',
      (tester) async {
    await startApp(tester);
    expect(find.text('Welcome back!'), findsOneWidget);

    await openDrawer(tester);
    expect(find.byType(DrawerHeader), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.byType(ListTile)),
      findsNWidgets(5),
    );

    // drawer -> Profile
    await tester.tap(find.descendant(
        of: find.byType(Drawer), matching: find.text('My Profile')));
    await tester.pumpAndSettle();
    expect(find.text('Student Name'), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);

    // drawer -> Registration (Profile is replaced, Home stays under it)
    await tapDrawerItem(tester, 'Registration');
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);

    // drawer -> Shop
    await tapDrawerItem(tester, 'Shop');
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);

    // Navigator.pop from a top-level page goes back to Home
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });

  testWidgets('Profile Back button pops back to Home', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('My Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Student Name'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });

  testWidgets('shop screen has 3 tabs: List, Grid, Favourites',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    expect(find.byType(DefaultTabController), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.byType(TabBarView), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);

    await tester.tap(find.text('Grid'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('No favourites yet'), findsOneWidget);
  });

  testWidgets('detail gets the item and favourites update on every screen',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    // list -> detail, the item is passed through the constructor
    await tester.tap(find.text('Headphones'));
    await tester.pumpAndSettle();
    final detail =
        tester.widget<ProductDetailScreen>(find.byType(ProductDetailScreen));
    expect(detail.item.name, 'Headphones');
    expect(find.textContaining('noise cancelling'), findsOneWidget);
    expect(find.text('350 SAR'), findsOneWidget);

    // favourite on the detail screen -> button and badge change at once
    await tester.tap(find.text('Add to favourites'));
    await tester.pump();
    expect(find.text('Remove from favourites'), findsOneWidget);
    expect(appBarText('1'), findsOneWidget);

    // back on the list: heart is filled and both badges show 1
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    expect(appBarText('1'), findsNWidgets(2)); // AppBar badge + tab badge

    // favourite from the list screen too
    await tester.tap(find.byTooltip('Add to favourites').first); // Laptop
    await tester.pump();
    expect(appBarText('2'), findsNWidgets(2));

    // the Favourites tab shows the same items
    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('Headphones'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('2 saved, total 3850 SAR'), findsOneWidget);

    // remove one from the Favourites tab
    await tester.tap(find.byTooltip('Remove from favourites').first);
    await tester.pump();
    expect(appBarText('1'), findsNWidgets(2));

    // Home and the drawer show the same number
    await tapDrawerItem(tester, 'Home');
    expect(find.text('1 saved item'), findsOneWidget);
    expect(appBarText('1'), findsOneWidget);
    await openDrawer(tester);
    expect(
      find.descendant(of: find.byType(Drawer), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('delete asks with a dialog and the list uses the result',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    await tester.tap(find.text('Mouse'));
    await tester.pumpAndSettle();

    // Cancel -> dialog closes, we stay on the detail screen
    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Delete this item?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Delete item'), findsOneWidget);

    // Delete -> true goes back to the list and the item is removed
    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsOneWidget); // back on the shop screen
    expect(find.text('Mouse'), findsNothing);
    expect(find.text('Mouse was deleted'), findsOneWidget);
  });

  testWidgets('going back from detail returns false and keeps the item',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    await tester.tap(find.text('Tablet'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tablet'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('deleting a favourite also removes it from the favourites',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    await tester.tap(find.text('Smartphone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to favourites'));
    await tester.pump();
    expect(appBarText('1'), findsOneWidget);

    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Smartphone'), findsNothing);
    expect(appBarText('1'), findsNothing);
    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('No favourites yet'), findsOneWidget);
  });

  testWidgets('drawer Favourites entry switches to the Favourites tab',
      (tester) async {
    await startApp(tester);
    await openShopFromHome(tester);

    await tapDrawerItem(tester, 'Favourites');
    expect(find.text('No favourites yet'), findsOneWidget);

    // still the same shop screen (only one page above Home)
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });
}
