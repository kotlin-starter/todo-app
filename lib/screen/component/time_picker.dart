import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/controller/utils.dart';

class TimePicker extends StatefulWidget {
  const TimePicker({super.key});

  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  final aController = FixedExtentScrollController();
  final hController = FixedExtentScrollController();
  final mController = FixedExtentScrollController();

  DateTime calculateTime() {
    final isPM = aController.selectedItem == 1;
    final minute = mController.selectedItem;
    int hour = hController.selectedItem + 1 + (isPM ? 12 : 0);
    if (hour % 12 == 0) hour = isPM ? 12 : 0;

    return DateUtils.dateOnly(
      Controller.focusDay,
    ).add(Duration(hours: hour, minutes: minute));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: .circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title(),
            timePicker(),
            buttons(),
          ],
        ),
      ),
    );
  }

  Widget timePicker() => Container(
    margin: EdgeInsets.all(16),
    width: sizew(context),
    height: 150,
    child: Row(
      spacing: 16,
      children: [
        aPicker(),
        hPicker(),
        mPicker(),
      ],
    ),
  );

  Widget aPicker() => basePicker(
    aController,
    ListWheelChildListDelegate(
      children: [
        Center(child: Text('AM')),
        Center(child: Text('PM')),
      ],
    ),
  );

  Widget hPicker() => basePicker(
    hController,
    ListWheelChildLoopingListDelegate(
      children: List.generate(
        12,
        (index) => Center(child: Text((index + 1).toString())),
      ),
    ),
  );

  Widget mPicker() => basePicker(
    mController,
    ListWheelChildLoopingListDelegate(
      children: List.generate(
        60,
        (index) => Center(child: Text((index).toString().padLeft(2, '0'))),
      ),
    ),
  );

  Widget basePicker(
    FixedExtentScrollController controller,
    ListWheelChildDelegate child,
  ) => Expanded(
    child: DefaultTextStyle(
      style: TextStyle(fontSize: 16, color: onPrimary, fontWeight: .w500),
      child: Stack(
        children: [
          ListWheelScrollView.useDelegate(
            diameterRatio: 10000000,
            itemExtent: 50,
            magnification: 1.1,
            useMagnifier: true,
            physics: FixedExtentScrollPhysics(),
            controller: controller,
            childDelegate: child,
          ),
          overlay(),
        ],
      ),
    ),
  );

  Widget overlay() => IgnorePointer(
    ignoring: true,
    child: Column(
      children: [
        Container(height: 50, color: Colors.white70),
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(
                color: onSecondary,
                width: 2,
              ),
            ),
          ),
        ),
        Container(height: 50, color: Colors.white70),
      ],
    ),
  );

  Widget buttons() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          "Cancel",
          style: TextStyle(color: red),
        ),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(calculateTime()),
        child: Text(
          "Confirm",
          style: TextStyle(color: onPrimary),
        ),
      ),
    ],
  );

  Widget title() => Text(
    'Time Picker',
    style: TextStyle(fontSize: 18, fontWeight: .w500),
  );
}
