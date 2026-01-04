import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String icon;
  final int wordCount;
  final Color color;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.wordCount,
    required this.color,
  });
}
