import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ar_furniture/core/providers/budget_provider.dart';
import 'package:ar_furniture/core/providers/cart_provider.dart';
import 'package:ar_furniture/core/providers/compare_provider.dart';
import 'package:ar_furniture/core/providers/favorite_provider.dart';
import 'package:ar_furniture/core/providers/furniture_provider.dart';
import 'package:ar_furniture/core/providers/user_provider.dart';
import 'package:ar_furniture/core/theme/theme_provider.dart';
import 'package:ar_furniture/screens/admin/admin_dashboard_screen.dart';
import 'package:ar_furniture/screens/catalog/catalog_screen.dart';
import 'package:ar_furniture/screens/checkout/checkout_screen.dart';
import 'package:ar_furniture/screens/profile/profile_screen.dart';
import 'package:ar_furniture/screens/settings/settings_screen.dart';
import 'package:ar_furniture/widgets/app_search_bar.dart';
import 'package:ar_furniture/widgets/budget_tracker.dart';
import 'package:ar_furniture/widgets/furniture_card.dart';

Future<void> show(WidgetTester tester, Widget screen, Size size) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => FurnitureProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => CompareProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pump();
}

// The tablet the app was built on, in logical pixels.
const landscape = Size(1317, 823);
const portrait = Size(823, 1317);

void main() {
  testWidgets('catalog in landscape shows a full row of at least 5 products', (
    tester,
  ) async {
    await show(tester, const CatalogScreen(), landscape);
    final navTop = tester.getTopLeft(find.byType(BottomNavigationBar)).dy;
    final full = find.byType(FurnitureCard).evaluate().where((e) {
      final box = e.renderObject! as RenderBox;
      return box.localToGlobal(Offset(0, box.size.height)).dy <= navTop;
    });
    expect(full.length, greaterThanOrEqualTo(5));
    expect(
      tester.getCenter(find.byType(AppSearchBar)).dx,
      lessThan(tester.getCenter(find.byType(BudgetTrackerWidget)).dx),
    );
  });

  testWidgets('catalog in portrait keeps three columns', (tester) async {
    await show(tester, const CatalogScreen(), portrait);
    final cards = find.byType(FurnitureCard);
    final firstRow = tester.getTopLeft(cards.first).dy;
    final inFirstRow = List.generate(
      cards.evaluate().length,
      (i) => tester.getTopLeft(cards.at(i)).dy,
    ).where((dy) => dy == firstRow);
    expect(inFirstRow.length, 3);
  });

  // A ListTile on a coloured box without its own Material hides its tap effect,
  // and Flutter reports that as an error, which fails these tests.
  for (final entry in <String, Widget>{
    'profile': const ProfileScreen(),
    'settings': const SettingsScreen(),
    'checkout': const CheckoutScreen(),
    'admin dashboard': const AdminDashboardScreen(),
  }.entries) {
    testWidgets('${entry.key} can show its tap effects', (tester) async {
      await show(tester, entry.value, portrait);
      expect(tester.takeException(), isNull);
    });
  }
}
