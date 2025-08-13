import 'package:authentication_frontend/utils/global.colors.dart';
import 'package:authentication_frontend/view/home.view.dart';
import 'package:authentication_frontend/view/signup.view.dart';
import 'package:authentication_frontend/view/widgets/button.global.dart';
import 'package:authentication_frontend/view/widgets/social.login.dart';
import 'package:authentication_frontend/view/widgets/text.form.global.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:get/get_navigation/get_navigation.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loginUser(
  String email,
  String password,
  BuildContext context,
) async {
  final url = Uri.parse("http://192.168.0.103:8000/api/user/login");
  try {
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      //Save tokens and user details
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', data['access_token']);
      await prefs.setString('refresh_token', data['refresh_token']);
      await prefs.setString('user', jsonEncode(data['user']));

      Get.offAll(() => HomeView());
    } else {
      final error = jsonDecode(response.body);

      String errorMessage = "Something went wrong";

      if (error.containsKey("email") &&
          error["email"] is List &&
          error["email"].isNotEmpty) {
        errorMessage = error["email"][0];
      } else if (error.containsKey("error")) {
        errorMessage = error["error"];
      }

      Get.snackbar(
        "Error",
        errorMessage,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  } catch (e) {
    Get.snackbar(
      "Error",
      "$e",
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}

class LoginView extends StatelessWidget {
  LoginView({super.key});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Container(
                  alignment: Alignment.center,
                  child: Text(
                    'Basic Auth',
                    style: TextStyle(
                      color: GlobalColors.mainColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 50),
                Text(
                  'Login to your account',
                  style: TextStyle(
                    color: GlobalColors.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormGlobal(
                  controller: emailController,
                  text: 'Email',
                  textInputType: TextInputType.emailAddress,
                  obscure: false,
                ),

                const SizedBox(height: 6),

                TextFormGlobal(
                  controller: passwordController,
                  text: 'Password',
                  textInputType: TextInputType.text,
                  obscure: true,
                ),

                const SizedBox(height: 20),

                ButtonGlobal(
                  text: 'Login',
                  onTap: () {
                    // print("Login");
                    final email = emailController.text.trim();
                    final password = passwordController.text.trim();

                    if (email.isEmpty || password.isEmpty) {
                      Get.snackbar(
                        "Error",
                        "Please enter your email and password",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }

                    loginUser(email, password, context);
                  },
                ),

                const SizedBox(height: 10),

                SocialLogin(),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: Container(
        height: 50,
        color: Colors.white,
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Don\'t have an account? ',
              // style: TextStyle(
              //   color: GlobalColors.textColor,
              //   fontSize: 14,
              // )
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SignupView()),
                );
              },
              child: Text(
                'Sign up',
                style: TextStyle(color: GlobalColors.mainColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
