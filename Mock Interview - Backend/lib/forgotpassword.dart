import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {

  TextEditingController emailController = TextEditingController();
  bool isLoading = false;

  Future<void> forgotPassword() async {

    setState(() {
      isLoading = true;
    });

    final pref = await SharedPreferences.getInstance();
    final ip = pref.getString('url') ?? "";

    final response = await http.post(
      Uri.parse("$ip/user_Forgot_app/"),
      body: {
        'email': emailController.text,
      },
    );

    setState(() {
      isLoading = false;
    });

    if (response.statusCode == 200) {

      final data = json.decode(response.body);

      if (data['status'] == 'ok') {

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Success"),
            content: Text("New password has been sent to your email."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("OK"),
              )
            ],
          ),
        );

      } else {

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Error"),
            content: Text("Email not found."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("OK"),
              )
            ],
          ),
        );

      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Forgot Password"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: "Enter Email",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),

            SizedBox(height: 20),

            isLoading
                ? CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: forgotPassword,
                child: Text("Reset Password"),
              ),
            ),

          ],
        ),
      ),
    );
  }
}