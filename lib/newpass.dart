import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:por2/features/auth/presentation/screens/success_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  final TextEditingController passwordController =
      TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isButtonEnabled = false;
  String? errorText;

  @override
  void initState() {
    super.initState();
    passwordController.addListener(validate);
    confirmPasswordController.addListener(validate);
  }

  void validate() {
    String pass = passwordController.text;
    String confirm = confirmPasswordController.text;

    setState(() {
      isButtonEnabled = pass.isNotEmpty && confirm.isNotEmpty;

      if (confirm.isNotEmpty && pass != confirm) {
        errorText = "كلمة المرور غير متطابقة";
      } else {
        errorText = null;
      }
    });
  }

  Future<void> resetPassword() async {
    setState(() => isLoading = true);

    const url =
        "https://beachflow-app-final-production.up.railway.app/api/auth/reset-password";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": widget.email, // 👈 جاي من الصفحة اللي قبلها
          "newPassword": passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const SuccessScreen(),
          ),
        (route)=>false
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "حدث خطأ")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("فشل الاتصال بالسيرفر")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
      
        appBar: AppBar(
          leading: const Icon(Icons.arrow_back_ios, color: Colors.black),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "تعيين كلمة مرور جديدة",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
      
              const SizedBox(height: 8),
      
              const Text(
                "قم بإنشاء كلمة مرور جديدة وتأكد أنها مختلفة عن السابقة",
                style: TextStyle(color: Colors.grey),
              ),
      
              const SizedBox(height: 30),
      
              const Text("كلمة المرور"),
              const SizedBox(height: 8),
      
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  hintText: "ادخل كلمة المرور الجديدة",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),
              ),
      
              const SizedBox(height: 20),
      
              const Text("تأكيد كلمة المرور"),
              const SizedBox(height: 8),
      
              TextField(
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword,
                decoration: InputDecoration(
                  hintText: "أعد إدخال كلمة المرور",
                  errorText: errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword =
                            !obscureConfirmPassword;
                      });
                    },
                  ),
                ),
              ),
      
              const SizedBox(height: 30),
      
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isButtonEnabled && errorText == null && !isLoading
                      ? resetPassword
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isButtonEnabled ? Colors.blue : Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("تحديث كلمة المرور"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}