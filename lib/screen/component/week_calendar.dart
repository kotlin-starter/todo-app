import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/controller/utils.dart';

class WeekCalendar extends StatefulWidget {
  const WeekCalendar({super.key});

  @override
  State<WeekCalendar> createState() => _WeekCalendarState();
}

class _WeekCalendarState extends State<WeekCalendar> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: sizew(context),
      height: 100,
      child: PageView.builder(
        padEnds: false,
        controller: Controller.wController,
        itemBuilder: (context, index) => Row(
          children: [...List.generate(7, (index) => cell(index))],
        ),
      ),
    );
  }

  Widget cell(int index) {
    final date = DateUtils.addDaysToDate(
      DateTime(Controller.focusDay.year, Controller.focusDay.month),
      index,
    );

    return GestureDetector(
      onTap: () => changeFocusDay(date),
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border(
            bottom: BorderSide(
              color: DateUtils.isSameDay(Controller.focusDay, date)
                  ? blue
                  : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              format('E\nd', date).toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: weekColor(date.weekday),
                fontWeight: .bold,
              ),
            ),
            SizedBox(height: 6),
            todoDots(date),
          ],
        ),
      ),
    );
  }

  Widget todoDots(DateTime date) {
    final filterList = Controller.getThisDayTodo(date);

    return SizedBox(
      height: 12,
      child: Row(
        spacing: 4,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...List.generate(
            filterList.length.clamp(0, 3),
            (index) => CircleAvatar(
              radius: 4,
              backgroundColor: filterList[index].color,
            ),
          ),

          filterList.length > 3 ? Icon(Icons.more_horiz, size: 12) : SizedBox(),
        ],
      ),
    );
  }
}
