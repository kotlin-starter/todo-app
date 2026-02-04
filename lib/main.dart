import 'package:flutter/material.dart';
import 'package:to_do_list/controller/controller.dart';
import 'package:to_do_list/screen/intro.dart';
import 'package:to_do_list/screen/home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Controller.init();
  
  bool skipIntro = Controller.getIntroSkipSetting();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: skipIntro ? HomeScreen() : IntroScreen(),
    ),
  );
}