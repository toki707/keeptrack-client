import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:keeptrack/src/common_widget/app_background.dart';
import 'package:keeptrack/src/common_widget/styled_text.dart';

import '../../constants/app_sizes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Padding(
          padding: EdgeInsets.all(Sizes.p24),
          child: Center(
            child: Column(
              mainAxisAlignment: .center,
              children: [
                StyledText("Bienvenue sur", fontSize: Sizes.p12),
                Image.asset("assets/images/splash_logo.png"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
