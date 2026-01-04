import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int target;
  final int current;
  final bool isUnlocked;
  final Color color;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    this.current = 0,
    this.isUnlocked = false,
    required this.color,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? target,
    int? current,
    bool? isUnlocked,
    Color? color,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      target: target ?? this.target,
      current: current ?? this.current,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      color: color ?? this.color,
    );
  }
}
