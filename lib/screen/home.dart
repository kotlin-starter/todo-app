import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/model/todo.dart';
import 'package:to_do_list/screen/add.dart';
import 'package:to_do_list/screen/component/download_dialog.dart';
import 'package:to_do_list/screen/component/month_calendar.dart';

import 'component/week_calendar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final captureKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Controller.focusDayNotifier,
      builder: (context, value, child) => Scaffold(
        backgroundColor: background,
        appBar: appBar(),
        body: Stack(
          children: [
            captureWidget(),
            Container(color: background),
            Column(
              children: [
                WeekCalendar(),
                header(),
                Expanded(child: todoListView()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget captureWidget() {
    final filterList = Controller.getThisDayTodo(Controller.focusDay);

    return SingleChildScrollView(
      child: RepaintBoundary(
        key: captureKey,
        child: Container(
          padding: EdgeInsets.all(16),
          color: background,
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    '${format('yyyy. MM. dd', Controller.focusDay)}\nToDoList',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(30),
                          offset: Offset(0, 4),
                          blurRadius: 12,
                        ),
                      ],
                      image: DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: filterList.length,
                separatorBuilder: (context, index) => SizedBox(height: 16),
                itemBuilder: (context, index) =>
                    todoListItem(filterList, index),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar appBar() => AppBar(
    backgroundColor: background,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black12,
    elevation: 10,
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [title(), todayButton()],
    ),
  );

  Widget title() => GestureDetector(
    onTap: () {
      showDialog(
        context: context,
        useSafeArea: false,
        barrierDismissible: false,
        builder: (context) => MonthCalendar(),
      );
    },
    child: Row(
      spacing: 8,
      children: [
        Text(format('yyyy. M', Controller.focusDay)),
        Icon(Icons.arrow_drop_down),
      ],
    ),
  );

  Widget todayButton() =>
      DateUtils.isSameDay(DateTime.now(), Controller.focusDay)
      ? SizedBox()
      : GestureDetector(
          onTap: () => changeFocusDay(DateTime.now()),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: .circular(4),
              color: blue,
            ),
            child: Text(
              "Today",
              style: TextStyle(fontSize: 14, color: background),
            ),
          ),
        );

  Widget header() => AppBar(
    backgroundColor: background,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black12,
    elevation: 10,
    title: Row(
      children: [
        Text(
          "List",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Spacer(),
        IconButton(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => AddScreen()),
            );
            await Controller.loadTodoList();
            setState(() {});
          },
          icon: Icon(Icons.add),
        ),
        IconButton(
          onPressed: () async {
            await showDialog(
              context: context,
              builder: (context) => DownloadDialog(captureKey: captureKey),
            );
          },
          icon: Icon(Icons.file_download_outlined),
        ),
      ],
    ),
  );

  Widget todoListView() {
    final filterList = Controller.getThisDayTodo(Controller.focusDay);

    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: filterList.length,
      separatorBuilder: (context, index) => SizedBox(height: 16),
      itemBuilder: (context, index) => todoListItem(filterList, index),
    );
  }

  Widget todoListItem(List<TodoModel> filter, int index) => Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(30),
          offset: Offset(0, 4),
          blurRadius: 12,
        ),
      ],
    ),

    child: Column(
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: filter[index].color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                filter[index].category,
                style: TextStyle(color: background),
              ),
            ),
            SizedBox(width: 16),
            Text(format('a hh:mm', filter[index].date)),
            Spacer(),
            Icon(
              filter[index].isAlarmEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_none,
              color: onPrimary,
            ),
          ],
        ),
        SizedBox(height: 16),
        Column(
          spacing: 6,
          children: filter[index].todos
              .map((e) => todoItem(filter[index].color, e))
              .toList(),
        ),
      ],
    ),
  );

  Widget todoItem(Color categoryColor, TodoItem item) => Container(
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Checkbox(
          activeColor: categoryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10000),
          ),
          value: item.isComplete,
          onChanged: (value) async {
            item.isComplete = !item.isComplete;
            await Controller.saveTodoList();
            setState(() {});
          },
        ),

        Text(
          item.title,
          style: TextStyle(
            decoration: item.isComplete
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: item.isComplete ? onSecondary : onPrimary,
            decorationColor: onSecondary,
          ),
        ),
      ],
    ),
  );
}
