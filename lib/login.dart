import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:por2/forgetpass.dart';
import 'package:por2/register.dart';
import 'package:por2/setting.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordHidden = true;

  void loginUser() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      showError("Please enter email and password");
      return;
    }

    setState(() => isLoading = true);

    final url = Uri.parse(
      "https://beachflow-app-final-production.up.railway.app/api/auth/login",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        String token = data["token"];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        await prefs.setBool("isLoggedIn", true);
        // 🔹 انتقال لصفحة تانية
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => SettingsScreen()),
          (route)=>false,
        );
      } else {
        showError(data["message"] ?? "Login failed");
      }
    } catch (e) {
      showError("Error: $e");
    }

    setState(() => isLoading = false);
  }

  // 🔹 اظهار error
  void showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // 🔥 UI
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.blueGrey,
        appBar:AppBar(backgroundColor: Colors.blue,title: Center(child: Text("تسجيل",style: TextStyle(color: Colors.white),),),),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Email
                  const Text(
                    "بريدك الالكترونى",
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      hintText: "ادخل بريدك الالكترونى",
                      filled: true,
                      fillColor: Colors.grey[300],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Password
                  const Text(
                    "كلمه السر",
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    obscureText: isPasswordHidden,
                    controller: passwordController,
                    decoration: InputDecoration(
                      hintText: "ادخل كلمه السر",
                      filled: true,
                      fillColor: Colors.grey[300],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isPasswordHidden
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            isPasswordHidden = !isPasswordHidden;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ForgotPasswordPage(),
                          ),
                        );
                      },
                      child: const Text(
                        "هل نسيت كلمه السر؟",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 25),

                  // 🔹 زرار Login
                  Column(
                    children: [
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : SizedBox(
                            
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                
                                ),
                              
                                onPressed: loginUser,
                                child: Text("تسجيل"),
                              ),
                            ),
                      SizedBox(height: 15),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => RegisterPage()),
                          );
                        },
                        child: Text("انا ليس لدى حساب ؟انشاء حساب",style:TextStyle(color:Colors.white) ,),
                      ),
                    ],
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
