import 'package:flutter/material.dart';
import 'package:por2/newpass.dart';

class PasswordResetSuccessPage extends StatelessWidget {
  String email;
   PasswordResetSuccessPage({super.key,required this.email});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // 👈 عربي
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                

                const SizedBox(height: 40),

                // العنوان
                const Text(
                  " إعادة تعيين كلمة المرور",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                // الوصف
                const Text(
                  "تمت اعاده تعيين بريدك الالكترونى بنجاح,انقر على 'تاكيد' لتعيين كلمه مرور جديده",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),

                const Spacer(),

                // زر Confirm
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                        Navigator.push(
                           context,
                                  MaterialPageRoute(builder: (_) =>ResetPasswordScreen(email:email,)),
                            );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF88D3D9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "تأكيد",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
