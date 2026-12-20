import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// مصدر الداتا الحالي هو ملفات الموقع المرفقة، وليس اتصالاً حياً بالـ API.
/// نقطة واحدة للتحميل؛ يمكن استبدالها لاحقاً بمصدر Remote.
class LocalCatalog {
  LocalCatalog._(
    this.categories,
    this.products,
    this.pharmacies,
    this.hospitals,
    this.verifiedMedicines,
    this.emergencyNumbers,
  ) : productsById = Map.unmodifiable({for (final p in products) p.id: p}),
      categoriesById = Map.unmodifiable({for (final c in categories) c.id: c});

  final List<Category> categories;
  final List<Product> products;
  final List<Pharmacy> pharmacies;
  final List<Map<String, dynamic>> hospitals,
      verifiedMedicines,
      emergencyNumbers;
  final Map<int, Product> productsById;
  final Map<String, Category> categoriesById;
  Future<Map<int, ProductDetail>>? _details;

  static const all = Category(
    id: 'all',
    name: 'الكل',
    nameEn: 'All',
    kind: ArtKind.all,
    bg: Color(0xFFDFF1FC),
    fg: Color(0xFF0B7BC0),
  );

  static Future<List<Map<String, dynamic>>> _read(String file) async {
    final raw = await rootBundle.loadString('assets/catalog/json/$file.json');
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  static Future<LocalCatalog> load() async {
    final rows = await Future.wait([
      _read('categories'),
      _read('products'),
      _read('pharmacies'),
      _read('hospitals'),
      _read('verified_medicines'),
      _read('emergency_numbers'),
    ]);
    final categories = [all, ...rows[0].map(Category.fromJson)];
    final byId = {for (final c in categories) c.id: c};
    final products = rows[1]
        .map((json) => Product.fromJson(json, byId[json['catKey']] ?? all))
        .toList();
    return LocalCatalog._(
      List.unmodifiable(categories),
      List.unmodifiable(products),
      List.unmodifiable(rows[2].map(Pharmacy.fromJson)),
      List.unmodifiable(rows[3]),
      List.unmodifiable(rows[4]),
      List.unmodifiable(rows[5]),
    );
  }

  Category categoryById(String id) => categoriesById[id] ?? all;
  int countIn(String id) => id == 'all'
      ? products.length
      : products.where((p) => p.catId == id).length;
  Future<Map<int, ProductDetail>> _loadDetails() async => {
    for (final row in await _read('product_details'))
      (row['source_id'] as num).toInt(): ProductDetail.fromJson(row),
  };
  Future<ProductDetail?> detailFor(int sourceId) async {
    try {
      return (await (_details ??= _loadDetails()))[sourceId];
    } catch (_) {
      _details = null;
      rethrow;
    }
  }
}

class StaticData {
  StaticData._();
  static String money(num n) {
    final fixed = n.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return '$fixed ج.م';
  }
}
