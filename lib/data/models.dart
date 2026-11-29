import 'package:flutter/material.dart';

/// شكل الرسمة اللي بتظهر للمنتج أو القسم.
enum ArtKind { box, bottle, tube, device, baby, all }

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sub,
    required this.price,
    required this.catId,
    required this.kind,
    required this.bg,
    required this.fg,
  });

  final int id;
  final String name;
  final String sub;
  final int price;
  final String catId;
  final ArtKind kind;
  final Color bg;
  final Color fg;
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    required this.bg,
    required this.fg,
  });

  final String id;
  final String name;
  final ArtKind kind;
  final Color bg;
  final Color fg;
}
