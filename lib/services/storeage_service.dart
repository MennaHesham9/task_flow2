import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class StorageService {
  static late SharedPreferences _prefs;
  static const String _tasksKey = 'tasks';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveTasks(List<Task> tasks) async {
    final tasksJson = tasks.map((task) => task.toJson()).toList();
    await _prefs.setString(_tasksKey, jsonEncode(tasksJson));
  }

  static List<Task> loadTasks() {
    final tasksString = _prefs.getString(_tasksKey);
    if (tasksString == null) return [];

    final List<dynamic> tasksJson = jsonDecode(tasksString);
    return tasksJson.map((json) => Task.fromJson(json)).toList();
  }

  static Future<void> clearAll() async {
    await _prefs.remove(_tasksKey);
  }
}