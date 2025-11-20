import 'package:flutter/material.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final TimeOfDay? dueTime;
  final DateTime? reminderTime;
  bool isCompleted;
  bool isDraft;
  int priority;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.dueDate,
    this.dueTime,
    this.reminderTime,
    this.isCompleted = false,
    this.isDraft = false,
    this.priority = 2,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'dueTimeHour': dueTime?.hour,
      'dueTimeMinute': dueTime?.minute,
      'reminderTime': reminderTime?.toIso8601String(),
      'isCompleted': isCompleted,
      'isDraft': isDraft,
      'priority': priority,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    TimeOfDay? time;
    if (json['dueTimeHour'] != null && json['dueTimeMinute'] != null) {
      time = TimeOfDay(hour: json['dueTimeHour'], minute: json['dueTimeMinute']);
    }
    
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      dueTime: time,
      reminderTime: json['reminderTime'] != null ? DateTime.parse(json['reminderTime']) : null,
      isCompleted: json['isCompleted'] ?? false,
      isDraft: json['isDraft'] ?? false,
      priority: json['priority'] ?? 2,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    String? category,
    DateTime? dueDate,
    TimeOfDay? dueTime,
    DateTime? reminderTime,
    bool? isCompleted,
    bool? isDraft,
    int? priority,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      reminderTime: reminderTime ?? this.reminderTime,
      isCompleted: isCompleted ?? this.isCompleted,
      isDraft: isDraft ?? this.isDraft,
      priority: priority ?? this.priority,
    );
  }
}