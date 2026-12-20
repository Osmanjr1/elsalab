import 'package:flutter/material.dart';

enum ArtKind { box, bottle, tube, device, baby, all }

String dataText(Object? value) => value?.toString().trim() ?? '';
String localizedText(Object? value) {
  if (value is Map) {
    final ar = dataText(value['ar']);
    return ar.isNotEmpty ? ar : dataText(value['en']);
  }
  return dataText(value);
}

String assetPath(Object? value) {
  final path = dataText(value);
  return path.isEmpty ? '' : 'assets/catalog/$path';
}

/// البحث يدعم اختلافات الحروف العربية والأسماء الإنجليزية.
String normalizeSearch(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[\u064B-\u065F\u0640]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.kind,
    required this.bg,
    required this.fg,
  });
  final String id, name, nameEn;
  final ArtKind kind;
  final Color bg, fg;

  factory Category.fromJson(Map<String, dynamic> json) {
    final id = dataText(json['category_key']);
    final skin = [
      'dermatology',
      'acne',
      'cream',
      'moisturizer',
      'hair',
    ].contains(id);
    return Category(
      id: id,
      name: dataText(json['name_ar']),
      nameEn: dataText(json['name_en']),
      kind: skin
          ? ArtKind.tube
          : (['eye', 'cough', 'respiratory'].contains(id)
                ? ArtKind.bottle
                : ArtKind.box),
      bg: skin ? const Color(0xFFE6F6EC) : const Color(0xFFE3F2FD),
      fg: skin ? const Color(0xFF2E9254) : const Color(0xFF0B7BC0),
    );
  }
}

class Product {
  Product.fromJson(Map<String, dynamic> json, this.category)
    : id = (json['id'] as num).toInt(),
      sourceId = (json['sourceId'] as num).toInt(),
      name = localizedText(json['name']),
      nameEn = dataText((json['name'] as Map)['en']),
      // حسابات الأموال بالقرش لتجنب أخطاء الكسور العشرية.
      priceMinor = ((json['val'] as num) * 100).round(),
      available = json['avail'] == true,
      status = localizedText(json['status']),
      image = assetPath(json['image_file']),
      source = dataText(json['source']),
      sourceName = dataText(json['sourceName']),
      checked = dataText(json['checked']),
      searchText = normalizeSearch(
        [
          localizedText(json['name']),
          (json['name'] as Map)['en'],
          json['terms'],
          category.name,
          category.nameEn,
        ].join(' '),
      );

  final int id, sourceId, priceMinor;
  final String name,
      nameEn,
      status,
      image,
      source,
      sourceName,
      checked,
      searchText;
  final bool available;
  final Category category;
  String get catId => category.id;
  String get sub => category.name;
  ArtKind get kind => category.kind;
  Color get bg => category.bg;
  Color get fg => category.fg;
  double get price => priceMinor / 100;
}

class Pharmacy {
  Pharmacy.fromJson(Map<String, dynamic> json)
    : id = (json['id'] as num).toInt(),
      name = dataText(json['name']),
      address = dataText(json['address']),
      phones = List<String>.unmodifiable(
        (json['phones'] as List? ?? [])
            .map(dataText)
            .where((v) => v.isNotEmpty),
      ),
      logo = assetPath(json['logo_file']),
      rating = json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : null,
      ratingCount = (json['ratingCount'] as num?)?.toInt() ?? 0,
      checked = dataText(json['checked']),
      source = dataText(json['sourceUrl']),
      sourceName = dataText(json['sourceName']),
      mapUrl = dataText(json['mapUrl']),
      note = dataText(json['sourceNote']);
  final int id, ratingCount;
  final String name, address, logo, checked, source, sourceName, mapUrl, note;
  final List<String> phones;
  final double? rating;
  String get searchText =>
      normalizeSearch('$name $address ${phones.join(' ')}');
}

class ProductDetail {
  ProductDetail.fromJson(Map<String, dynamic> json)
    : sourceId = (json['source_id'] as num).toInt(),
      summaryAr = dataText(json['summary_ar']),
      summaryEn = dataText(json['summary_en']),
      ingredientsAr = dataText(json['ingredients_ar']),
      ingredientsEn = dataText(json['ingredients_en']);
  final int sourceId;
  final String summaryAr, summaryEn, ingredientsAr, ingredientsEn;
  String get summary => summaryAr.isNotEmpty ? summaryAr : summaryEn;
  String get ingredients =>
      ingredientsAr.isNotEmpty ? ingredientsAr : ingredientsEn;
}
