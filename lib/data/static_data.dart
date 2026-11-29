import 'package:flutter/material.dart';

import 'models.dart';

/// داتا ثابتة للعرض فقط (مفيش API).
class StaticData {
  StaticData._();

  static const String userName = 'أيمن عثمان';
  static const String deliveryAddress = 'مدينة نصر، القاهرة';

  static const Color _blueBg = Color(0xFFE3F2FD);
  static const Color _blueFg = Color(0xFF0B7BC0);
  static const Color _orangeBg = Color(0xFFFFF3E0);
  static const Color _orangeFg = Color(0xFFE07B1F);
  static const Color _greenBg = Color(0xFFE6F6EC);
  static const Color _greenFg = Color(0xFF2E9254);
  static const Color _purpleBg = Color(0xFFEEEAFB);
  static const Color _purpleFg = Color(0xFF6A4FC8);
  static const Color _pinkBg = Color(0xFFFDE8F0);
  static const Color _pinkFg = Color(0xFFD0457A);

  static const List<Category> categories = [
    Category(id: 'all', name: 'الكل', kind: ArtKind.all, bg: Color(0xFFDFF1FC), fg: _blueFg),
    Category(id: 'meds', name: 'الأدوية', kind: ArtKind.box, bg: _blueBg, fg: _blueFg),
    Category(id: 'vit', name: 'فيتامينات ومكملات', kind: ArtKind.bottle, bg: _orangeBg, fg: _orangeFg),
    Category(id: 'skin', name: 'العناية بالبشرة', kind: ArtKind.tube, bg: _greenBg, fg: _greenFg),
    Category(id: 'baby', name: 'الأم والطفل', kind: ArtKind.baby, bg: _pinkBg, fg: _pinkFg),
    Category(id: 'devices', name: 'أجهزة طبية', kind: ArtKind.device, bg: _purpleBg, fg: _purpleFg),
  ];

  static const List<Product> products = [
    Product(id: 1, name: 'باراسيتامول 500 مجم', sub: 'شريط 20 قرص', price: 35, catId: 'meds', kind: ArtKind.box, bg: _blueBg, fg: _blueFg),
    Product(id: 2, name: 'فيتامين سي 1000 مجم', sub: '30 قرص فوار', price: 120, catId: 'vit', kind: ArtKind.bottle, bg: _orangeBg, fg: _orangeFg),
    Product(id: 3, name: 'كريم مرطب للبشرة الجافة', sub: 'أنبوب 100 مل', price: 185, catId: 'skin', kind: ArtKind.tube, bg: _greenBg, fg: _greenFg),
    Product(id: 4, name: 'جهاز قياس الضغط الرقمي', sub: 'للذراع', price: 950, catId: 'devices', kind: ArtKind.device, bg: _purpleBg, fg: _purpleFg),
    Product(id: 5, name: 'شراب كحة للأطفال', sub: 'زجاجة 120 مل', price: 48, catId: 'baby', kind: ArtKind.bottle, bg: _pinkBg, fg: _pinkFg),
    Product(id: 6, name: 'زنك + فيتامين د3', sub: '30 كبسولة', price: 140, catId: 'vit', kind: ArtKind.box, bg: _orangeBg, fg: _orangeFg),
    Product(id: 7, name: 'واقي شمس SPF 50', sub: 'أنبوب 50 مل', price: 230, catId: 'skin', kind: ArtKind.tube, bg: _greenBg, fg: _greenFg),
    Product(id: 8, name: 'ميزان حرارة رقمي', sub: 'قياس سريع', price: 160, catId: 'devices', kind: ArtKind.device, bg: _purpleBg, fg: _purpleFg),
    Product(id: 9, name: 'أقراص برد وزكام', sub: 'شريط 10 أقراص', price: 42, catId: 'meds', kind: ArtKind.box, bg: _blueBg, fg: _blueFg),
    Product(id: 10, name: 'كريم حفاضات للأطفال', sub: 'أنبوب 75 مل', price: 95, catId: 'baby', kind: ArtKind.tube, bg: _pinkBg, fg: _pinkFg),
  ];

  static Category categoryById(String id) =>
      categories.firstWhere((c) => c.id == id, orElse: () => categories.first);

  static int countIn(String catId) => catId == 'all'
      ? products.length
      : products.where((p) => p.catId == catId).length;

  static String money(int n) => '$n ج.م';
}
