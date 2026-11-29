import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/static_data.dart';

enum AppTab { home, cats, cart, profile }

/// حالة التطبيق كلها (سلة، مفضلة، تاب حالي...) بدون أي باكدجات خارجية.
class AppState extends ChangeNotifier {
  static const int freeDeliveryAt = 500;
  static const int deliveryFee = 25;

  final String userName = StaticData.userName;
  String phone = '';

  AppTab tab = AppTab.home;
  String catId = 'all';
  String query = '';

  final Map<int, int> _cart = {};
  final Set<int> _fav = {2};

  int orders = 2;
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
    notifyListeners();
  }

  void openCat(String id) {
    catId = id;
    query = '';
    tab = AppTab.home;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  // ---------- Products ----------
  List<Product> get filteredProducts {
    final q = query.trim();
    return StaticData.products
        .where((p) =>
            (catId == 'all' || p.catId == catId) &&
            (q.isEmpty || p.name.contains(q) || p.sub.contains(q)))
        .toList();
  }

  String get listTitle {
    if (query.trim().isNotEmpty) return 'نتائج البحث';
    if (catId == 'all') return 'الأكثر طلبًا';
    return StaticData.categoryById(catId).name;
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
      StaticData.products.where((p) => _cart.containsKey(p.id)).toList();

  int get cartCount => _cart.values.fold<int>(0, (a, b) => a + b);

  int get subtotal =>
      cartProducts.fold<int>(0, (s, p) => s + p.price * qtyOf(p.id));

  int get delivery =>
      (subtotal == 0 || subtotal >= freeDeliveryAt) ? 0 : deliveryFee;

  int get total => subtotal + delivery;

  void checkout() {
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
    notifyListeners();
  }
}

/// بيوصّل الـ AppState لكل الشاشات.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});

  /// بيعمل rebuild لما الحالة تتغير.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// قراءة بس من غير rebuild (للأزرار والأحداث).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
