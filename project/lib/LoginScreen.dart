import 'package:flutter/material.dart';
import 'cgpacalculatorScreen.dart';
import 'RegisterScreen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  String errorMessage = "";

  void login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // Email Pattern
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';

    // Password Pattern
    String passwordPattern = r'^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#$&*~]).{6,}$';

    RegExp emailRegex = RegExp(emailPattern);
    RegExp passwordRegex = RegExp(passwordPattern);

    if (!emailRegex.hasMatch(email)) {
      setState(() {
        errorMessage = "Enter a valid email";
      });
      return;
    }

    if (!passwordRegex.hasMatch(password)) {
      setState(() {
        errorMessage =
            "Password must contain:\n"
            "1 Uppercase\n"
            "1 Number\n"
            "1 Special Character\n"
            "Minimum 6 characters";
      });
      return;
    }
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CGPACalculatorScreen()),
        );
      }
    } on AuthException catch (e) {
      setState(() {
        errorMessage = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login Page"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(43, 182, 162, 202),
        foregroundColor: const Color.fromARGB(222, 0, 12, 1),
      ),
      body: Center(
        child: SizedBox(
          height: 400,
          width: 350,
          child: Card(
            color: const Color.fromARGB(235, 214, 190, 252),
            child: Padding(
              padding: const EdgeInsets.only(
                left: 40.0,
                top: 20.0,
                right: 40.0,
                bottom: 20.0,
              ),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person, size: 100, color: Colors.blue),

                  const SizedBox(height: 20),

                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      labelStyle: TextStyle(color: Colors.black),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Password",
                      labelStyle: TextStyle(color: Colors.black),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(onPressed: login, child: const Text("Login")),

                  const SizedBox(height: 15),

                  Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Don't have an account? Register",
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
