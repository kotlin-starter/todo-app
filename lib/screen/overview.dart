import 'package:flutter/material.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/screen/intro.dart';

import '../controller/controller.dart';

class OverViewScreen extends StatefulWidget {
  const OverViewScreen({super.key});

  @override
  State<OverViewScreen> createState() => _OverViewScreenState();
}

class _OverViewScreenState extends State<OverViewScreen>
    with WidgetsBindingObserver {
  bool flag = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      flag = true;
      setState(() {});
    } else if (state == AppLifecycleState.resumed) {
      flag = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        /// MaterialAPP(base nav) -> OverView(IntroScreen) -> HomeScreen
        /// MaterialAPP -> OverView(IntroScreen(base nav) -> HomeScreen -> Add -> Calendar -> Details -> dddd.d.d.d.d)
        Navigator(
          key: Controller.navKey,
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) => IntroScreen(),
            settings: settings,
          ),
        ),

        IgnorePointer(
          ignoring: true,
          child: Opacity(
            opacity: flag ? 1 : 0,
            child: Container(color: background),
          ),
        ),
      ],
    );
  }
}
