import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/model/todo.dart';

class Controller {
  static late final SharedPreferences prefs;
  static final navKey = GlobalKey<NavigatorState>();

  static ValueNotifier<DateTime> focusDayNotifier = ValueNotifier(
    DateTime.now(),
  );
  static DateTime get focusDay => focusDayNotifier.value;

  static final wController = PageController(
    viewportFraction: 1,
    initialPage: DateTime.now().day - 1,
  );

  static List<String> categories = [];
  static List<TodoModel> todoList = [];

  static Future init() async {
    prefs = await SharedPreferences.getInstance();

    await loadCategories();
    await loadTodoList();
  }

  static bool getIntroSkipSetting() {
    return prefs.getBool('intro_skip') ?? false;
  }

  static Future setIntroSkipSetting(bool value) async {
    await prefs.setBool('intro_skip', value);
  }

  static Future loadCategories() async {
    final String stringData = await rootBundle.loadString(
      'assets/category.json',
    );
    final List decodeDate = jsonDecode(stringData);

    for (var data in decodeDate) {
      categories.add(data['category']);
    }
  }

  static Future loadTodoList() async {
    todoList.clear();
    final List<String>? data = prefs.getStringList('todo_list');
    if (data == null) {
      todoList = defaultValue();
    } else {
      for (var jsonString in data) {
        final json = jsonDecode(jsonString);
        final model = TodoModel.fromJson(json);
        todoList.add(model);
      }
    }

    todoList.sort((a, b) => a.date.compareTo(b.date));

    if (data == null) await saveTodoList();
  }

  static Future saveTodoList() async {
    todoList.sort((a, b) => a.date.compareTo(b.date));

    final List<String> stringList = [];
    for (TodoModel model in todoList) {
      final Map<String, dynamic> mapData = model.toJson();
      final String stringData = jsonEncode(mapData);
      stringList.add(stringData);
    }

    await prefs.setStringList('todo_list', stringList);
  }

  static List<TodoModel> defaultValue() {
    return List.generate(
      3,
      (index) => TodoModel(
        id: index,
        date: DateTime.now().add(Duration(hours: index)),
        isAlarmEnabled: index % 2 == 0,
        color: colors[index],
        category: categories[index],
        todos: List.generate(
          5,
          (i) => TodoItem(
            id: DateTime.now().microsecond,
            title: 'Todo ${i + 1}',
            isComplete: index == 0,
          ),
        ),
      ),
    );
  }

  static List<TodoModel> getThisDayTodo(DateTime date) {
    print(todoList);

    return todoList.where((e) => DateUtils.isSameDay(e.date, date)).toList();
  }
}
