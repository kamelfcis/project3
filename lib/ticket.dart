import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:por2/Bookingconfir.dart';
import 'package:por2/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookingPage extends StatefulWidget {
  final dynamic ticket;
  const BookingPage({super.key, required this.ticket});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int guestsCount = 1;
  int umbrellasCount = 1;
  int chairsCount = 1;

  bool isLoading = false;

  DateTime selectedDate = DateTime.now();

  String get formattedDate {
    return "${selectedDate.year}-"
        "${selectedDate.month.toString().padLeft(2, '0')}-"
        "${selectedDate.day.toString().padLeft(2, '0')}";
  }

  // اختيار التاريخ
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // =========================
  // API CALL (FIXED)
  // =========================
  Future<BookingResult> createBooking() async {
    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        return BookingResult(
          unauthorized: true,
          error: "No token found",
        );
      }

      final response = await http.post(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/bookings",
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "beachId": widget.ticket.id,
          "bookingDate": formattedDate,
          "numberOfPersons": guestsCount,
        }),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      final data = jsonDecode(response.body);

      // نجاح
      if (response.statusCode == 200 || response.statusCode == 201) {
        return BookingResult(
          id: data["id"] ?? data["data"]?["bookingId"],
        );
      }

      // Unauthorized
      if (response.statusCode == 401) {
        return BookingResult(
          unauthorized: true,
          error: "Unauthorized",
        );
      }

      // أي خطأ آخر
      return BookingResult(
        error: data["message"] ?? "Something went wrong",
      );
    } catch (e) {
      return BookingResult(
        error: e.toString(),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = (widget.ticket.price ?? 0) * guestsCount;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'بناء الحجز الخاص بك',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.ticket.name ?? "",
                style: const TextStyle(fontSize: 20, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              const Text(
                'حدد التاريخ الخاص بك',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),

              const SizedBox(height: 12),

              GestureDetector(
                onTap: pickDate,child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: Colors.grey),
                      const Spacer(),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.calendar_month, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'عدد الضيوف',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),

              Row(
                children: [
                  const Icon(Icons.group_outlined, color: Colors.grey),
                  const SizedBox(width: 8),
                  const Text('الضيوف'),
                  const Spacer(),
                  _counter(
                    guestsCount,
                    (v) => setState(() => guestsCount = v),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                'الإضافات',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),

              Row(
                children: [
                  const FaIcon(FontAwesomeIcons.umbrella, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text('مظلات'),
                  const Spacer(),
                  _counter(
                    umbrellasCount,
                    (v) => setState(() => umbrellasCount = v),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Row(
                children: [
                  const Icon(Icons.chair, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text('كراسي'),
                  const Spacer(),
                  _counter(
                    guestsCount,
                    (v) => setState(() => chairsCount = v),
                  ),
                ],
              ),

              const SizedBox(height: 50),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "$price ج",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const Text(
                    "الإجمالي",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 60),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final result = await createBooking();

                          // 🔴 لو محتاج تسجيل
                          if (result.unauthorized) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LoginScreen(),
                              ),
                            );return;
                          }

                          // 🔴 خطأ عادي
                          if (result.id == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(result.error ?? "حدث خطأ"),
                              ),
                            );
                            return;
                          }

                          // 🟢 نجاح
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingConfirmation(
                                date: formattedDate,
                                numguest: guestsCount,
                                unmbrall: umbrellasCount,
                                chair: chairsCount,
                                price: price,
                                confirm: widget.ticket,
                                bookingId: result.id!,
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "احجز الآن",
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _counter(int value, Function(int) onChanged) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => onChanged(value + 1),
            icon: const Icon(Icons.add),
          ),
          Text(
            "$value",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}

// =========================
// MODEL (IMPORTANT FIX)
// =========================
class BookingResult {
  final int? id;
  final String? error;
  final bool unauthorized;

  BookingResult({
    this.id,
    this.error,
    this.unauthorized = false,
  });
}