import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoriesData {
  static List<Category> getAllCategories() {
    return [
      Category(
        id: 'greetings',
        name: 'Lời chào',
        icon: '👋',
        wordCount: 0,
        color: Colors.blue,
      ),
      Category(
        id: 'family',
        name: 'Gia đình',
        icon: '👨‍👩‍👧‍👦',
        wordCount: 0,
        color: Colors.pink,
      ),
      Category(
        id: 'food',
        name: 'Đồ ăn',
        icon: '🍔',
        wordCount: 0,
        color: Colors.orange,
      ),
      Category(
        id: 'animals',
        name: 'Động vật',
        icon: '🐶',
        wordCount: 0,
        color: Colors.brown,
      ),
      Category(
        id: 'colors',
        name: 'Màu sắc',
        icon: '🎨',
        wordCount: 0,
        color: Colors.purple,
      ),
      Category(
        id: 'numbers',
        name: 'Số đếm',
        icon: '🔢',
        wordCount: 0,
        color: Colors.teal,
      ),
      Category(
        id: 'body',
        name: 'Cơ thể',
        icon: '👤',
        wordCount: 0,
        color: Colors.red,
      ),
      Category(
        id: 'clothes',
        name: 'Quần áo',
        icon: '👕',
        wordCount: 0,
        color: Colors.indigo,
      ),
      Category(
        id: 'weather',
        name: 'Thời tiết',
        icon: '☀️',
        wordCount: 0,
        color: Colors.cyan,
      ),
      Category(
        id: 'travel',
        name: 'Du lịch',
        icon: '✈️',
        wordCount: 0,
        color: Colors.amber,
      ),
      Category(
        id: 'business',
        name: 'Kinh doanh',
        icon: '💼',
        wordCount: 0,
        color: Colors.blueGrey,
      ),
      Category(
        id: 'education',
        name: 'Giáo dục',
        icon: '📚',
        wordCount: 0,
        color: Colors.deepPurple,
      ),
      Category(
        id: 'technology',
        name: 'Công nghệ',
        icon: '💻',
        wordCount: 0,
        color: Colors.green,
      ),
      Category(
        id: 'health',
        name: 'Sức khỏe',
        icon: '🏥',
        wordCount: 0,
        color: Colors.redAccent,
      ),
      Category(
        id: 'sports',
        name: 'Thể thao',
        icon: '⚽',
        wordCount: 0,
        color: Colors.lightGreen,
      ),
      Category(
        id: 'emotions',
        name: 'Cảm xúc',
        icon: '😊',
        wordCount: 0,
        color: Colors.pinkAccent,
      ),
      Category(
        id: 'adjectives',
        name: 'Tính từ',
        icon: '✨',
        wordCount: 0,
        color: Colors.deepOrange,
      ),
      Category(
        id: 'verbs',
        name: 'Động từ',
        icon: '🏃',
        wordCount: 0,
        color: Colors.lightBlue,
      ),
      Category(
        id: 'time',
        name: 'Thời gian',
        icon: '⏰',
        wordCount: 0,
        color: Colors.grey,
      ),
      Category(
        id: 'nature',
        name: 'Thiên nhiên',
        icon: '🌳',
        wordCount: 0,
        color: Colors.greenAccent,
      ),
    ];
  }
}



