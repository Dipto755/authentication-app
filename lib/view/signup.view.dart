import 'package:authentication_frontend/utils/global.colors.dart';
import 'package:authentication_frontend/view/login.view.dart';
import 'package:authentication_frontend/view/widgets/button.global.dart';
import 'package:authentication_frontend/view/widgets/social.login.dart';
import 'package:authentication_frontend/view/widgets/text.form.global.dart';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class SignupView extends StatelessWidget {
  SignupView({super.key});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController passwordConfirmController =
      TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();

  Future<void> signup(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final passwordConfirm = passwordConfirmController.text.trim();
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();

    if (email.isEmpty ||
        password.isEmpty ||
        passwordConfirm.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty) {
      Get.snackbar(
        "Error",
        "All fields are required",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (password != passwordConfirm) {
      Get.snackbar(
        "Error",
        "Passwords do not match",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final url = Uri.parse("http://192.168.0.103:8000/api/user/signup");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
          "password2": passwordConfirm,
          "first_name": firstName,
          "last_name": lastName,
        }),
      );

      if (response.statusCode == 201) {
        Get.snackbar(
          "Success",
          "Account created successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Navigate to login after successful signup
        // Get.offAllNamed('/login'); // NEW
        Get.offAll(() => LoginView());
      } else {
        final error = jsonDecode(response.body);
        // Default to showing the whole error JSON if we can't parse it nicely
        String errorMessage = "$error";

        // If it's the specific email error format
        if (error is Map &&
            error.containsKey("email") &&
            error["email"] is List &&
            error["email"].isNotEmpty) {
          errorMessage = error["email"][0];
        }

        Get.snackbar(
          "Signup Failed",
          errorMessage,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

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
                  'Create new account',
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
                  controller: firstNameController,
                  text: 'First Name',
                  textInputType: TextInputType.text,
                  obscure: false,
                ),

                const SizedBox(height: 6),

                TextFormGlobal(
                  controller: lastNameController,
                  text: 'Last Name',
                  textInputType: TextInputType.text,
                  obscure: false,
                ),

                const SizedBox(height: 6),

                TextFormGlobal(
                  controller: passwordController,
                  text: 'Password',
                  textInputType: TextInputType.text,
                  obscure: true,
                ),

                const SizedBox(height: 6),

                TextFormGlobal(
                  controller: passwordConfirmController,
                  text: 'Confirm Password',
                  textInputType: TextInputType.text,
                  obscure: true,
                ),

                const SizedBox(height: 20),

                ButtonGlobal(text: 'Sign Up', onTap: () => signup(context)),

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
              'Already have an account? ',
              // style: TextStyle(
              //   color: GlobalColors.textColor,
              //   fontSize: 14,
              // )
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginView()),
                );
              },
              child: Text(
                'Log In',
                style: TextStyle(color: GlobalColors.mainColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
