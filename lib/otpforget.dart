import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:por2/passwordreset.dart';

class OtpPageforgot extends StatefulWidget {
  final String email;

  OtpPageforgot({super.key, required this.email});

  @override
  State<OtpPageforgot> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPageforgot> {
  final int otpLength = 6;
  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;

  int secondsRemaining = 30;
  bool isButtonDisabled = true;
  Timer? timer;
  bool isResending = false;

  String otpCode = "";
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    controllers = List.generate(otpLength, (_) => TextEditingController());
    focusNodes = List.generate(otpLength, (_) => FocusNode());
    startTimer();
  }

  void startTimer() {
    secondsRemaining = 30;
    isButtonDisabled = true;

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        setState(() {
          timer.cancel();
          isButtonDisabled = false;
        });
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    for (var c in controllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void onOtpChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < otpLength - 1) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      }
    } else {
      if (index > 0) {
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
      }
    }

    otpCode = controllers.map((c) => c.text).join();
  }

  // ✅ Verify OTP
  Future<void> verifyOtp() async {
    if (otpCode.length != otpLength) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("ادخل الكود كامل")));
      return;
    }
    setState(() {
      isLoading = true;
      });

    final url = Uri.parse(
      "https://beachflow-app-final-production.up.railway.app/api/auth/verify-reset-code",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email, "otp": otpCode}),
      );

      final data = jsonDecode(response.body);
      print(data);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(data['message'] ?? "")));

      if (response.statusCode == 200) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PasswordResetSuccessPage(email: widget.email),
          ),
        );
        ;
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("خطأ في الاتصال")));
    }
    setState(() {
      isLoading = false;
    });
  }

  // ✅ Resend OTP (باستخدام register)
  Future<void> resendOtp() async {
    setState(() => isResending = true);
    final url = Uri.parse(
      "https://beachflow-app-final-production.up.railway.app/api/auth/resend-otp",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": widget.email, // ✅ غالبًا الـ API بيحتاج الإيميل بس
        }),
      );

      final data = jsonDecode(response.body);
     

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? "تم إرسال الكود")),
      );

      if (response.statusCode == 200) {
        // ✅ لو عايز تمسح الخانات بعد إعادة الإرسال
        for (var c in controllers) {
          c.clear();
        }
        otpCode = "";
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("خطأ في الاتصال")));
    }
    setState(() => isResending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تأكيد الكود"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "ادخل كود التحقق المرسل إلى بريدك",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),
            Text(
              "${widget.email}ارسلنا رابط اعاده تعيين الى ,\n ادخل الرمزالمكون من 6 ارقام المذكور فى البريد الالكترونى",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(otpLength, (index) {
                return SizedBox(
                  width: 45,
                  child: TextField(
                    controller: controllers[index],
                    focusNode: focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    decoration: InputDecoration(
                      counterText: "",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => onOtpChanged(value, index),
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: verifyOtp,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "التحقق من الرمز",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: (isButtonDisabled || isResending)
                  ? null
                  : () async {
                      await resendOtp();
                      startTimer();
                    },
              child: isResending
                  ? const CircularProgressIndicator()
                  : Text(
                      isButtonDisabled
                          ? "إعادة الإرسال بعد $secondsRemaining ثانية"
                          : "لم يصلك الكود؟ إعادة إرسال",
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
