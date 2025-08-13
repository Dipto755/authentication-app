import 'dart:async';

import 'package:authentication_frontend/utils/global.colors.dart';
import 'package:authentication_frontend/view/login.view.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    Timer(const Duration(seconds: 2), () {
      // Get.to(LoginView());
      Get.to(() => LoginView());
    });
    return Scaffold(
      backgroundColor: GlobalColors.mainColor,
      body: Center(
        child: Text(
          'Basic Auth',
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
