import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/widgets/button.dart';
import 'package:chat_app/widgets/textfield.dart';
import 'package:flutter/material.dart';

class SigninScreen extends StatelessWidget {
  SigninScreen({super.key, required this.onTap});
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final void Function()? onTap;

  void login(BuildContext context) {
    debugPrint(
      'Attempting to log in with email: ${emailController.text} and password: ${passwordController.text}',
    );
    final authService = AuthService();
    try {
      authService.signIn(emailController.text, passwordController.text);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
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
              'Welcome to ChatApp',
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
            Button(text: "Login", ontap: () => login(context)),

            Row(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                InkWell(
                  onTap: onTap,
                  child: Text(
                    "Sign Up",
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
