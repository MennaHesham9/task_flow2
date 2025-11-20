import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CategoriesService {
  static late SharedPreferences _prefs;
  static const String _categoriesKey = 'custom_categories';
  
  static const List<String> _defaultCategories = [
    'Work',
    'Personal',
    'Shopping',
    'Health',
    'Study',
    'Other',
  ];

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static List<String> loadCategories() {
    final categoriesString = _prefs.getString(_categoriesKey);
    if (categoriesString == null) {
      return List<String>.from(_defaultCategories);
    }

    try {
      final List<dynamic> categoriesJson = jsonDecode(categoriesString);
      return categoriesJson.cast<String>();
    } catch (e) {
      return List<String>.from(_defaultCategories);
    }
  }

  static Future<void> saveCategories(List<String> categories) async {
    await _prefs.setString(_categoriesKey, jsonEncode(categories));
  }

  static Future<void> addCategory(String category) async {
    if (category.trim().isEmpty) return;
    
    final categories = loadCategories();
    if (!categories.contains(category.trim())) {
      categories.add(category.trim());
      await saveCategories(categories);
    }
  }

  static Future<void> removeCategory(String category) async {
    final categories = loadCategories();
    categories.remove(category);
    await saveCategories(categories);
  }

  static Future<void> resetToDefaults() async {
    await saveCategories(List<String>.from(_defaultCategories));
  }
}