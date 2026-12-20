import 'package:elsalab/data/static_data.dart';
import 'package:elsalab/core/app_theme.dart';
import 'package:elsalab/main.dart';
import 'package:elsalab/screens/main_shell.dart';
import 'package:elsalab/screens/product_details_screen.dart';
import 'package:elsalab/screens/directory_screen.dart';
import 'package:elsalab/state/app_state.dart';
import 'package:elsalab/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalCatalog catalog;
  setUpAll(() async {
    catalog = await LocalCatalog.load();
  });

  test(
    'catalog counts, IDs, asset references and details match export',
    () async {
      expect(catalog.products.length, 945);
      expect(catalog.categories.length - 1, 23);
      expect(catalog.pharmacies.length, 113);
      expect(catalog.hospitals.length, 5);
      expect(catalog.verifiedMedicines.length, 4);
      expect(catalog.productsById.length, 945);
      expect(catalog.products.where((p) => p.available).length, 800);
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final paths = manifest.listAssets().toSet();
      expect(catalog.products.where((p) => p.image.isNotEmpty).length, 878);
      expect(
        catalog.products.every(
          (p) => p.image.isEmpty || paths.contains(p.image),
        ),
        isTrue,
      );
      expect(
        catalog.products.every(
          (p) => catalog.categoriesById.containsKey(p.catId),
        ),
        isTrue,
      );
      expect(
        await catalog.detailFor(catalog.products.first.sourceId),
        isNotNull,
      );
    },
  );

  test('search, category counts, sorting, pagination and favorites', () {
    final state = AppState(catalog: catalog);
    expect(state.filteredProducts.length, 945);
    state.setQuery('acti colla');
    expect(state.filteredProducts, isNotEmpty);
    expect(
      state.filteredProducts.every(
        (p) => p.searchText.contains('acti') && p.searchText.contains('colla'),
      ),
      isTrue,
    );
    state.openCat('inflammation');
    expect(state.filteredProducts.length, 40);
    state.setAvailability(true);
    expect(state.filteredProducts.every((p) => p.available), isTrue);
    state.setSort('priceAsc');
    final prices = state.filteredProducts.map((p) => p.priceMinor).toList();
    expect(prices, [...prices]..sort());
    state.toggleFav(state.filteredProducts.first.id);
    state.showFavorites();
    expect(state.filteredProducts.length, 1);
    state.clearFavoritesFilter();
    state.loadMore();
    expect(state.visibleLimit, 60);
  });

  test(
    'list uses exact minor units and blocks unavailable or unknown products',
    () {
      final state = AppState(catalog: catalog);
      final decimal = catalog.products.firstWhere(
        (p) => p.available && p.priceMinor % 100 != 0,
      );
      final unavailable = catalog.products.firstWhere((p) => !p.available);
      expect(state.add(unavailable.id), isFalse);
      expect(state.add(-1), isFalse);
      expect(state.add(decimal.id), isTrue);
      state.add(decimal.id);
      expect(state.cartCount, 2);
      expect(state.subtotalMinor, decimal.priceMinor * 2);
      expect(StaticData.money(12.50), '12.5 ج.م');
      state.dec(decimal.id);
      expect(state.subtotalMinor, decimal.priceMinor);
      state.checkout();
      expect(state.cartCount, 0);
      expect(state.placed, isTrue);
      expect(state.orders, 1);
    },
  );

  testWidgets('splash shows original app identity', (tester) async {
    await tester.pumpWidget(ElsalabApp(state: AppState(catalog: catalog)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('صيدلية السلاب'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  Widget shell(AppState state, Widget child) => AppScope(
    notifier: state,
    child: MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      home: child,
    ),
  );

  testWidgets('home displays catalog, mobile scrolling, and directory', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState(catalog: catalog);
    await tester.pumpWidget(shell(state, const MainShell()));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('كتالوج الأدوية والمنتجات'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('دليل الصيدليات والمستشفيات'));
    await tester.pumpAndSettle();
    expect(find.byType(DirectoryScreen), findsOneWidget);
    expect(find.textContaining('113 صيدلية'), findsOneWidget);
    Navigator.of(tester.element(find.byType(DirectoryScreen))).pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -650));
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('product detail displays source and decimal price', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState(catalog: catalog);
    final p = catalog.products.first;
    await tester.pumpWidget(shell(state, ProductDetailsScreen(product: p)));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(p.name), findsOneWidget);
    expect(find.text(StaticData.money(p.price)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
