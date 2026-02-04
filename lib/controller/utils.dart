import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'controller.dart';

const background = Color(0xff_ff_ff_ff);
const surface = Color(0xff_f5_f5_f5);

const onPrimary = Color(0xff_33_33_33);
const onSecondary = Color(0xff_99_99_99);

const border = Color(0xff_d9_d9_d9);
const red = Color(0xffFF6A6A);
const blue = Color(0xff6D76F9);

final colors = [
  Color(0xffFF6A6A),
  Color(0xffF6C86A),
  Color(0xff6D76F9),
  Color(0xff7CCD73),
  Color(0xffA06DF9),
  Color(0xffF96DE7),
];

String format(String format, DateTime date) => DateFormat(format).format(date);

double sizew(context) => MediaQuery.sizeOf(context).width;

double sizeh(context) => MediaQuery.sizeOf(context).height;

Color weekColor(int weekday) => weekday == 7 || weekday == 0
    ? red
    : weekday == 6
    ? blue
    : onPrimary;

void changeFocusDay(DateTime date) {
  Controller.focusDayNotifier.value = date;
  Controller.wController.animateToPage(
    date.day - 1,
    duration: Duration(milliseconds: 300),
    curve: Curves.ease,
  );
}