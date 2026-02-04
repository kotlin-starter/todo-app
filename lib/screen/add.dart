import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/model/todo.dart';
import 'package:to_do_list/screen/component/time_picker.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final id = DateTime.now().microsecond;
  DateTime? date;
  bool isAlarmEnabled = false;
  String? category;
  Color? color;
  List<TodoItem> todoList = [];

  bool categoryOpen = false;
  bool reorderMode = false;

  void message(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: Duration(milliseconds: 400)),
  );

  Future<void> saveTodo() async {
    todoList.removeWhere((e) => e.title.isEmpty);
    setState(() {});

    if (date == null) {
      message('Please select a time');
      return;
    } else if (category == null) {
      message('Please select a category');
      return;
    } else if (color == null) {
      message('Please select a color');
      return;
    } else if (todoList.isEmpty) {
      message('Please add a todo');
      return;
    } else if (todoList.any((e) => e.title.length < 3)) {
      message('Please enter your todo text (minimum 3 letter)');
      return;
    }

    final data = TodoModel(
      id: id,
      date: date!,
      isAlarmEnabled: isAlarmEnabled,
      color: color!,
      category: category!,
      todos: todoList,
    );

    Controller.todoList.add(data);
    await Controller.saveTodoList();
    Navigator.of(context).pop();
    message('Added to-do list successfully');
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        todoList.removeWhere((e) => e.title.isEmpty);
        reorderMode = true;
        setState(() {});
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: appBar(),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title(),
              timeOption(),
              categoryOption(),
              listOption(),
            ],
          ),
        ),
      ),
    );
  }

  Widget timeOption() => baseOption(
    label: date == null ? 'Time' : format('a hh:mm', date!),
    flag: date != null,
    leading: Icons.access_time,
    action: isAlarmEnabled ? Icons.notifications_on : Icons.notifications_none,
    iconTap: () {
      isAlarmEnabled = !isAlarmEnabled;
      setState(() {});
    },
    labelTap: () async {
      date = await showDialog(
        context: context,
        builder: (context) => TimePicker(),
      );
      setState(() {});
    },
  );

  Widget categoryOption() => Column(
    children: [
      baseOption(
        label: category == null ? 'Category' : category!,
        flag: category != null,
        leading: category == null || color == null
            ? Icons.label_outline
            : Icons.label,
        action: categoryOpen
            ? Icons.arrow_drop_up_outlined
            : Icons.arrow_drop_down,
        iconColor: category != null && color != null ? color! : onPrimary,
        iconTap: () {
          categoryOpen = !categoryOpen;
          setState(() {});
        },
        labelTap: () {
          categoryOpen = !categoryOpen;
          setState(() {});
        },
      ),
      categories(),
      SizedBox(height: 12),
      colorPicker(),
    ],
  );

  Widget colorPicker() => Row(
    spacing: 8,
    children: colors
        .map(
          (e) => GestureDetector(
            onTap: () {
              color = e;
              setState(() {});
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: e, borderRadius: .circular(4)),
              child: Icon(
                Icons.check,
                color: color == e ? Colors.white : Colors.transparent,
              ),
            ),
          ),
        )
        .toList(),
  );

  Widget categories() => AnimatedContainer(
    duration: Duration(milliseconds: 300),
    width: sizew(context),
    height: categoryOpen ? 56 * 3 : 0,
    decoration: BoxDecoration(
      border: Border(
        left: BorderSide(color: border),
        right: BorderSide(color: border),
        bottom: BorderSide(color: border),
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
    ),
    child: Scrollbar(
      child: SingleChildScrollView(
        child: Column(
          children: Controller.categories
              .map(
                (e) => GestureDetector(
                  onTap: () {
                    category = e;
                    categoryOpen = false;
                    setState(() {});
                  },
                  child: Container(
                    width: sizew(context),
                    height: 56,
                    decoration: BoxDecoration(
                      color: category == e ? surface : Colors.transparent,
                      border: Border(top: BorderSide(color: border)),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      e,
                      style: TextStyle(
                        fontSize: 16,
                        color: e == category ? onPrimary : onSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ),
  );

  Widget listOption() => Column(
    children: [
      baseOption(
        label: 'List',
        leading: Icons.add_task,
        action: Icons.add,
        flag: true,
        iconTap: () async {
          todoList.insert(
            0,
            TodoItem(
              id: DateTime.now().microsecond,
              title: '',
              isComplete: false,
            ),
          );
          setState(() {});

          await Future.delayed(Duration(milliseconds: 50));
          todoList[0].node.requestFocus();
        },
        useLine: false,
      ),

      todoListView(),
    ],
  );

  Widget todoListView() => Theme(
    data: ThemeData(
      canvasColor: Colors.transparent,
      colorScheme: ColorScheme.of(context).copyWith(shadow: Colors.transparent),
    ),
    child: ReorderableListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      onReorder: (oldIndex, newIndex) {
        final item = todoList.removeAt(oldIndex);
        if (oldIndex < newIndex) newIndex--;
        todoList.insert(newIndex, item);
        setState(() {});
      },
      itemCount: todoList.length,
      itemBuilder: (context, index) => todoItem(index),
    ),
  );

  Widget todoItem(int index) => GestureDetector(
    key: ValueKey(todoList[index].id),
    onTap: () => setState(() => reorderMode = false),
    child: Container(
      margin: EdgeInsets.only(bottom: 8),
      width: sizew(context),
      height: 56,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              focusNode: todoList[index].node,
              ignorePointers: reorderMode,
              onChanged: (value) => todoList[index].title = value,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'New List',
                hintStyle: TextStyle(color: onSecondary),
                contentPadding: EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          IconButton(
            onPressed: () async {
              await showDialog(
                context: context,
                builder: (context) => deleteDialog(index),
              );
              setState(() {});
            },
            icon: Icon(Icons.delete),
          ),
        ],
      ),
    ),
  );

  Widget deleteDialog(int index) => CupertinoAlertDialog(
    title: Text('Confirm'),
    content: Text("Are you sure you want to delete?"),
    actions: [
      CupertinoDialogAction(
        onPressed: () {
          todoList.removeAt(index);
          Navigator.of(context, rootNavigator: true).pop();
        },
        child: Text(
          "Delete",
          style: TextStyle(color: red),
        ),
      ),
      CupertinoDialogAction(
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        child: Text(
          "Cancel",
          style: TextStyle(color: onPrimary),
        ),
      ),
    ],
  );

  Widget baseOption({
    required String label,
    required IconData leading,
    required IconData action,
    required VoidCallback iconTap,
    VoidCallback? labelTap,
    Color iconColor = onPrimary,
    bool flag = false,
    bool useLine = true,
  }) => Container(
    width: sizew(context),
    height: 56,
    decoration: BoxDecoration(
      border: useLine ? Border(bottom: BorderSide(color: border)) : null,
    ),
    child: Row(
      spacing: 16,
      children: [
        Icon(leading, color: iconColor),
        Expanded(
          child: GestureDetector(
            onTap: labelTap,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: flag ? onPrimary : onSecondary,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: iconTap,
          icon: Icon(action, color: onPrimary),
        ),
      ],
    ),
  );

  Widget title() => Text(
    format('yyyy. MM. dd', Controller.focusDay),
    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  );

  AppBar appBar() => AppBar(
    backgroundColor: background,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black12,
    elevation: 10,
    actions: [doneButton(), SizedBox(width: 16)],
  );

  Widget doneButton() => GestureDetector(
    onTap: saveTodo,
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: .circular(4),
        color: blue,
      ),
      child: Text(
        "Done",
        style: TextStyle(fontSize: 14, color: background),
      ),
    ),
  );
}
