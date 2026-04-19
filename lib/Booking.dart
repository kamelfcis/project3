import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  List bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCachedBookings().then((_) {
      fetchBookings();
    });
  }

  // 🔹 1. تحميل من الكاش الأول
  Future<void> loadCachedBookings() async {
    final prefs = await SharedPreferences.getInstance();
    String? cached = prefs.getString("cached_bookings");

    if (cached != null) {
      if (!mounted) return;
      setState(() {
        bookings = json.decode(cached);
        isLoading = false;
      });
    } else {
      fetchBookings(); // أول مرة بس
    }
  }

  // 🔹 2. جلب من API
  Future<void> fetchBookings() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    if (token == null) {
      setState(() {
        bookings = [];
        isLoading = false;
      });
    }

    try {
      final response = await http.get(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/bookings/my-bookings",
        ),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newbookings = data["bookings"];
        if (newbookings.length != bookings.length) {
          if (!mounted) return;
          setState(() {
            bookings = newbookings;
            isLoading = false;
          });

          // 🔹 3. حفظ في الكاش
          await prefs.setString("cached_bookings", json.encode(bookings));
        }
      } else {
        if (!mounted) return;
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  // 🔹 Refresh يدوي
  Future<void> refresh() async {
    await fetchBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: refresh,
              child: bookings.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 200),
                        Center(child: Text("لا يوجد حجوزات")),
                      ],
                    )
                  : ListView.builder(
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        final beach = booking["beach"] ?? {};

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: ListTile(
                            leading: Image.network(
                              beach["imageUrl"] ?? "",
                              width: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) =>
                                  const Icon(Icons.image),
                            ),
                            title: Text(beach["name"] ?? ""),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("📍 ${beach["location"] ?? ""}"),
                                Text("📅 ${booking["bookingDate"] ?? ""}"),
                                Text("👥 ${booking["numberOfPersons"]}"),
                                Text("💰 ${booking["totalPrice"]} جنيه"),
                              ],
                            ),
                            trailing: Text(
                              booking["status"] ?? "",
                              style: TextStyle(
                                color: booking["status"] == "confirmed"
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
