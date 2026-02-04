import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/model/todo.dart';

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({super.key});

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  final controller = PageController(
    initialPage: DateUtils.monthDelta(DateTime(2000, 0), Controller.focusDay),
  );

  final weekTitles = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRY', 'SAT'];

  DateTime currentMonth = Controller.focusDay;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: EdgeInsets.zero,
      backgroundColor: background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          header(),
          weekBar(),
          monthCalendar(),
        ],
      ),
    );
  }

  Widget monthCalendar() {
    final firstOffset = DateUtils.firstDayOffset(
      currentMonth.year,
      currentMonth.month,
      DefaultMaterialLocalizations(),
    );

    final daysInMonth = DateUtils.getDaysInMonth(
      currentMonth.year,
      currentMonth.month,
    );

    final totalWeeks = ((firstOffset + daysInMonth) / 7).ceil();

    return SizedBox(
      height: 100.0 * totalWeeks,
      child: PageView.builder(
        onPageChanged: (value) {
          currentMonth = DateTime(2000, value);
          setState(() {});
        },
        controller: controller,
        itemCount: DateUtils.monthDelta(DateTime(2000, 0), DateTime(2050)),
        itemBuilder: (context, index) => month(DateTime(2000, index)),
      ),
    );
  }

  Widget month(DateTime date) {
    final firstOffset = DateUtils.firstDayOffset(
      date.year,
      date.month,
      DefaultMaterialLocalizations(),
    );

    final endOffset =
        7 -
        DateUtils.firstDayOffset(
          date.year,
          date.month + 1,
          DefaultMaterialLocalizations(),
        );

    final daysInMonth = DateUtils.getDaysInMonth(
      date.year,
      date.month,
    );

    return Wrap(
      children: [
        ...List.generate(
          firstOffset,
          (index) =>
              cell(date.subtract(Duration(days: firstOffset - index)), false),
        ),
        ...List.generate(
          daysInMonth,
          (index) => cell(DateUtils.addDaysToDate(date, index), true),
        ),
        ...List.generate(
          endOffset,
          (index) => cell(
            DateUtils.addDaysToDate(
              DateTime(date.year, date.month + 1, 1),
              index,
            ),
            false,
          ),
        ),
      ],
    );
  }

  Widget cell(DateTime date, bool thisMonth) {
    final filterList = Controller.getThisDayTodo(date);

    return GestureDetector(
      onTap: () {
        changeFocusDay(date);
        Navigator.of(context).pop();
      },
      child: Opacity(
        opacity: thisMonth ? 1 : .3,
        child: Container(
          width: sizew(context) / 7,
          height: 100,
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            border: DateUtils.isSameDay(Controller.focusDay, date)
                ? .all(color: blue)
                : null,
            borderRadius: .circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                date.day.toString(),
                style: TextStyle(color: weekColor(date.weekday)),
              ),
              ...todoPreviews(filterList),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> todoPreviews(List<TodoModel> todoList) => [
    ...List.generate(
      todoList.length.clamp(0, 3),
      (index) => Row(
        spacing: 4,
        children: [
          CircleAvatar(radius: 4, backgroundColor: todoList[index].color),
          Expanded(
            child: Text(
              todoList[index].category,
              style: TextStyle(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),

    todoList.length > 3
        ? Text('...', style: TextStyle(fontSize: 10))
        : SizedBox(),
  ];

  Widget header() => AppBar(
    automaticallyImplyLeading: false,
    backgroundColor: background,
    title: Row(
      spacing: 16,
      children: [
        IconButton(
          onPressed: () {
            controller.previousPage(
              duration: Duration(milliseconds: 300),
              curve: Curves.ease,
            );
          },
          icon: Icon(Icons.arrow_back_ios_new),
        ),

        Text(
          format('yyyy. M', currentMonth),
          style: TextStyle(fontSize: 20),
        ),

        IconButton(
          onPressed: () {
            controller.nextPage(
              duration: Duration(milliseconds: 300),
              curve: Curves.ease,
            );
          },
          icon: Icon(Icons.arrow_forward_ios),
        ),

        Spacer(),

        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text("Close", style: TextStyle(color: onPrimary)),
        ),
      ],
    ),
  );

  Widget weekBar() => Container(
    width: sizew(context),
    height: 40,
    color: surface,
    child: Row(
      children: List.generate(
        7,
        (index) => Expanded(
          child: Center(
            child: Text(
              weekTitles[index],
              style: TextStyle(color: weekColor(index)),
            ),
          ),
        ),
      ),
    ),
  );
}
