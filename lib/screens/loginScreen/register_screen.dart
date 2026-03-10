import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/widgets/button.dart';
import 'package:chat_app/widgets/textfield.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key, required this.onTap});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();

  final void Function()? onTap;
  final authService = AuthService();

  void signup(BuildContext context) {
    debugPrint(
      'Attempting to sign up with email: ${emailController.text}, password: ${passwordController.text}, confirm password: ${confirmPassController.text}',
    );
    if (passwordController.text == confirmPassController.text) {
      authService.signUp(emailController.text, passwordController.text);
    } else {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(title: const Text('Passwords do not match'));
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: Column(
          spacing: 14,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.message,
              size: 60,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              'Register your Account',
              style: TextStyle(
                fontSize: 24,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            TextFieldPlace(
              controller: emailController,
              hintText: 'Enter your email',
              obscureText: false,
            ),
            TextFieldPlace(
              controller: passwordController,
              hintText: 'Enter your password',
              obscureText: true,
            ),
            TextFieldPlace(
              controller: confirmPassController,
              hintText: 'Confirm your password',
              obscureText: true,
            ),
            Button(text: "Register", ontap: () => signup(context)),
            Row(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account?",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                InkWell(
                  onTap: onTap,
                  child: Text(
                    "Sign In",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
