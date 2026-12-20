import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/static_data.dart';

enum AppTab { home, cats, cart, profile }

/// حالة التطبيق كلها (سلة، مفضلة، تاب حالي...) بدون أي باكدجات خارجية.
class AppState extends ChangeNotifier {
  AppState({required this.catalog});

  final LocalCatalog catalog;

  final String userName = 'مرحبًا بك';
  String phone = '';

  AppTab tab = AppTab.home;
  String catId = 'all';
  String query = '';
  bool onlyAvailable = false;
  bool favoritesOnly = false;
  int visibleLimit = 30;
  String sort = 'default';

  final Map<int, int> _cart = {};
  final Set<int> _fav = {};

  int orders = 0;
  bool placed = false;
  bool remind = true;
  bool notif = true;

  // ---------- Navigation ----------
  void setTab(AppTab value) {
    if (tab == value) return;
    tab = value;
    notifyListeners();
  }

  void pickCat(String id) {
    catId = id;
    visibleLimit = 30;
    notifyListeners();
  }

  void openCat(String id) {
    catId = id;
    query = '';
    favoritesOnly = false;
    visibleLimit = 30;
    tab = AppTab.home;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    visibleLimit = 30;
    notifyListeners();
  }

  void setAvailability(bool value) {
    onlyAvailable = value;
    visibleLimit = 30;
    notifyListeners();
  }

  void setSort(String value) {
    sort = value;
    visibleLimit = 30;
    notifyListeners();
  }

  void showFavorites() {
    favoritesOnly = true;
    catId = 'all';
    query = '';
    onlyAvailable = false;
    visibleLimit = 30;
    tab = AppTab.home;
    notifyListeners();
  }

  void clearFavoritesFilter() {
    favoritesOnly = false;
    visibleLimit = 30;
    notifyListeners();
  }

  void loadMore() {
    visibleLimit += 30;
    notifyListeners();
  }

  List<Product> get filteredProducts {
    final words = normalizeSearch(query).split(' ').where((w) => w.isNotEmpty);
    final result = catalog.products
        .where(
          (p) =>
              (catId == 'all' || p.catId == catId) &&
              (!onlyAvailable || p.available) &&
              (!favoritesOnly || isFav(p.id)) &&
              words.every(p.searchText.contains),
        )
        .toList();
    if (sort == 'priceAsc') {
      result.sort((a, b) => a.priceMinor.compareTo(b.priceMinor));
    } else if (sort == 'priceDesc') {
      result.sort((a, b) => b.priceMinor.compareTo(a.priceMinor));
    }
    return result;
  }

  String get listTitle {
    if (favoritesOnly) return 'المفضلة';
    if (query.trim().isNotEmpty) return 'نتائج البحث';
    if (catId == 'all') return 'كتالوج المنتجات';
    return catalog.categoryById(catId).name;
  }

  // ---------- Favorites ----------
  bool isFav(int id) => _fav.contains(id);
  int get favCount => _fav.length;

  void toggleFav(int id) {
    if (!_fav.remove(id)) _fav.add(id);
    notifyListeners();
  }

  // ---------- Cart ----------
  int qtyOf(int id) => _cart[id] ?? 0;

  /// بترجع true لو المنتج اتضاف لأول مرة.
  bool add(int id) {
    final product = catalog.productsById[id];
    if (product == null || !product.available) return false;
    final first = !_cart.containsKey(id);
    _cart[id] = (_cart[id] ?? 0) + 1;
    placed = false;
    notifyListeners();
    return first;
  }

  void dec(int id) {
    final q = _cart[id];
    if (q == null) return;
    if (q <= 1) {
      _cart.remove(id);
    } else {
      _cart[id] = q - 1;
    }
    notifyListeners();
  }

  void remove(int id) {
    _cart.remove(id);
    notifyListeners();
  }

  List<Product> get cartProducts =>
      _cart.keys.map((id) => catalog.productsById[id]!).toList();

  int get cartCount => _cart.values.fold<int>(0, (a, b) => a + b);

  int get subtotalMinor =>
      cartProducts.fold<int>(0, (s, p) => s + p.priceMinor * qtyOf(p.id));
  double get subtotal => subtotalMinor / 100;

  void checkout() {
    if (_cart.isEmpty) return;
    _cart.clear();
    placed = true;
    orders++;
    notifyListeners();
  }

  void continueShopping() {
    placed = false;
    tab = AppTab.home;
    notifyListeners();
  }

  // ---------- Settings ----------
  void toggleRemind() {
    remind = !remind;
    notifyListeners();
  }

  void toggleNotif() {
    notif = !notif;
    notifyListeners();
  }

  // ---------- Auth (وهمي) ----------
  void login(String phoneValue) {
    phone = phoneValue.trim();
    tab = AppTab.home;
    notifyListeners();
  }

  void logout() {
    tab = AppTab.home;
    catId = 'all';
    query = '';
    favoritesOnly = false;
    onlyAvailable = false;
    visibleLimit = 30;
    phone = '';
    _cart.clear();
    _fav.clear();
    orders = 0;
    placed = false;
    notifyListeners();
  }
}

/// بيوصّل الـ AppState لكل الشاشات.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  /// بيعمل rebuild لما الحالة تتغير.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// قراءة بس من غير rebuild (للأزرار والأحداث).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
