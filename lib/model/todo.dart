import 'dart:convert';

import 'package:flutter/material.dart';

class TodoModel {
  final int id;
  final DateTime date;
  final bool isAlarmEnabled;
  final Color color;
  final String category;
  final List<TodoItem> todos;

  TodoModel({
    required this.id,
    required this.date,
    required this.isAlarmEnabled,
    required this.color,
    required this.category,
    required this.todos,
  });

  factory TodoModel.fromJson(json) => TodoModel(
    id: json['id'],
    date: DateTime.fromMillisecondsSinceEpoch(json['date']),
    isAlarmEnabled: json['isAlarmEnabled'],
    color: Color(0xffFF_FF_FF & json['color']),
    category: json['category'],
    todos: json['todos']
        .map<TodoItem>((e) => TodoItem.fromJson(jsonDecode(e)))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.millisecondsSinceEpoch,
    'isAlarmEnabled': isAlarmEnabled,
    'color': color.toARGB32(),
    'category': category,
    'todos': todos.map((e) => jsonEncode(e.toJson())).toList(),
  };
}

class TodoItem {
  final int id;
  String title;
  bool isComplete;

  final node = FocusNode();

  TodoItem({required this.id, required this.title, required this.isComplete});

  factory TodoItem.fromJson(json) => TodoItem(
    id: json['id'],
    title: json['title'],
    isComplete: json['isComplete'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isComplete': isComplete,
  };
}
