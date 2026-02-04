import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../controller/utils.dart';
import '../../controller/controller.dart';

class DownloadDialog extends StatefulWidget {
  final GlobalKey captureKey;

  const DownloadDialog({super.key, required this.captureKey});

  @override
  State<DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<DownloadDialog> {
  String type = 'jpg';

  Future<Uint8List> capture() async {
    final key = widget.captureKey;

    final captureWidget =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;

    final image = await captureWidget.toImage();

    final formatting = await image.toByteData(format: ImageByteFormat.png);
    final bytes = formatting!.buffer.asUint8List();

    return bytes;
  }

  String generateFileName() {
    final now = DateTime.now();
    final focusDate = Controller.focusDay;
    final focusDateStr = DateFormat('yyyyMMdd').format(focusDate);
    final creationTimeStr = DateFormat('yyyyMMddHHmm').format(now);
    return '${focusDateStr}_$creationTimeStr.txt';
  }

  String generateTodoText() {
    final focusDate = Controller.focusDay;
    final todoList = Controller.getThisDayTodo(focusDate);
    final titleDateStr = DateFormat('yyyy.MM.dd. EE').format(focusDate);

    StringBuffer buffer = StringBuffer();
    buffer.writeln(titleDateStr);
    buffer.writeln('');

    if (todoList.isEmpty) {
      buffer.writeln('할 일이 없습니다.');
    } else {
      for (int i = 0; i < todoList.length; i++) {
        final todo = todoList[i];
        final timeStr = DateFormat('a hh:mm').format(todo.date);

        if (DateTime.now().millisecondsSinceEpoch >
            todo.date.millisecondsSinceEpoch) {
          continue;
        }

        buffer.writeln('- $timeStr ${todo.category}');

        for (int j = 0; j < todo.todos.length; j++) {
          buffer.writeln(' . ${todo.todos[j].title}');
        }
        buffer.writeln('');
      }
    }

    return buffer.toString();
  }

  Future<void> downloadImage() async {
    if (type == 'txt') {
      final todoContent = generateTodoText();
      final bytes = Uint8List.fromList(utf8.encode(todoContent));
      await MethodChannel("kotlin").invokeMethod('download', {
        "type": type,
        "bytes": bytes,
        "fileName": generateFileName(),
      });
    } else {
      final bytes = await capture();
      await MethodChannel("kotlin").invokeMethod('download', {
        "type": type,
        "bytes": bytes,
      });
    }
    if (mounted) Navigator.of(context).pop();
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
            SizedBox(height: 12),
            RadioGroup(
              groupValue: type,
              onChanged: (value) {
                type = value!;
                setState(() {});
              },
              child: Column(
                children: [
                  RadioListTile(
                    value: 'jpg',
                    title: Text("JPG"),
                    activeColor: onPrimary,
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  RadioListTile(
                    value: 'png',
                    title: Text("PNG"),
                    activeColor: onPrimary,
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  RadioListTile(
                    value: 'txt',
                    title: Text("TXT"),
                    activeColor: onPrimary,
                    contentPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            buttons(),
          ],
        ),
      ),
    );
  }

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
        onPressed: downloadImage,
        child: Text(
          "Confirm",
          style: TextStyle(color: onPrimary),
        ),
      ),
    ],
  );

  Widget title() => Text(
    'Export',
    style: TextStyle(fontSize: 18, fontWeight: .w500),
  );
}
