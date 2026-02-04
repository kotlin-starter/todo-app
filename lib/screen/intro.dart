import 'package:flutter/material.dart';
import 'package:to_do_list/controller/utils.dart';
import 'package:to_do_list/controller/controller.dart';

import 'home.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final duration = Duration(milliseconds: 1000);

  bool logoAnimation = false;
  bool shadowAnimation = false;
  bool logoVisible = true;
  bool isReady = false;

  bool introSkip = false;

  void goToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    introSkip = Controller.getIntroSkipSetting();
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration(milliseconds: 500));

      logoAnimation = true;
      setState(() {});
      await Future.delayed(duration);

      shadowAnimation = true;
      setState(() {});
      await Future.delayed(duration);

      isReady = true;
      setState(() {});

      if (introSkip && isReady) {
        await Future.delayed(Duration(milliseconds: 1000));
        goToHome();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          Center(
            child: AnimatedOpacity(
              curve: Curves.ease,
              opacity: logoVisible ? 1 : 0,
              duration: duration,
              child: AnimatedPadding(
                duration: duration,
                curve: Curves.ease,
                padding: EdgeInsets.only(top: logoAnimation ? 0 : 200),
                child: AnimatedOpacity(
                  duration: duration,
                  curve: Curves.ease,
                  opacity: logoAnimation ? 1 : 0,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: Curves.ease,
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(
                            shadowAnimation ? 30 : 0,
                          ),
                          offset: Offset(0, shadowAnimation ? 8 : 0),
                          blurRadius: 16,
                        ),
                      ],
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 30,
            right: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: introSkip,
                      onChanged: (bool? value) async {
                        setState(() {
                          introSkip = value!;
                        });
                        // Save the setting
                        await Controller.setIntroSkipSetting(introSkip);
                        // If checked and animation is ready, go to home immediately
                        if (introSkip && isReady) {
                          goToHome();
                        }
                      },
                    ),
                    Text(
                      '인트로 자동 넘기기',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    goToHome();
                  },
                  child: Row(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "다음으로",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.arrow_right_alt,
                        size: 30,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
