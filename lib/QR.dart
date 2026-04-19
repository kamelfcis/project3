import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:por2/Home_Screen.dart';
import 'package:por2/main.dart';
import 'package:por2/model.dart';
import 'package:shared_preferences/shared_preferences.dart';


class TicketScreen extends StatefulWidget {
  int bookingid;
  TicketScreen({super.key, required this.bookingid});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  Ticket? ticket;
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    getTicket(); // 🔥 أول ما الصفحة تفتح
  }
  final GlobalKey _cardKey = GlobalKey();
Future<void> downloadTicket() async {
  try {
    RenderRepaintBoundary boundary =
        _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ImageByteFormat.png);

    final pngBytes = byteData!.buffer.asUint8List();

    await Gal.putImageBytes(pngBytes);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم حفظ التذكرة في المعرض ✅")),
      );
    }
  } catch (e) {
    print(e);
  }
}
  Future<void> getTicket() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? "";

      final response = await http.get(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/tickets/${widget.bookingid}",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['data'] != null) {
        setState(() {
          ticket = Ticket.fromJson(data['data']);
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = data['message'] ?? "فشل تحميل التذكرة";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "فشل الاتصال بالسيرفر , تاكد من الانترنت";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    /// ⏳ Loading
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    /// ❌ Error
    if (errorMessage.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(errorMessage),
              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = "";
                  });
                  getTicket(); // 🔁 إعادة تحميل من أول
                },
                child: const Text("إعادة المحاولة"),
              ),
            ],
          ),
        ),
      );
    }

    /// ✅ Success
    return Scaffold(
  backgroundColor: const Color(0xfff5f7fb),
  body: SingleChildScrollView(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🟢 الكارت فقط
            TicketCard(
              ticket: ticket!,
              cardkey: _cardKey,
            ),

            const SizedBox(height: 20),

            // 🟢 زر تحميل (برا الكارت)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: downloadTicket,
                child: const Text("تنزيل التذكرة",style:TextStyle(color:Colors.white),),
              ),
            ),

            const SizedBox(height: 10),

            // 🟢 زر إنهاء
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>HomeScreen()), (route)=>false);
                },
                child:  Text("إنهاء",style:TextStyle(color:  Colors.white),),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  
  final GlobalKey cardkey;

  TicketCard({
    super.key,
    required this.ticket,
    
    required this.cardkey,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: cardkey,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),

            /// 🏝 اسم الشاطئ
            Text(
              ticket.beachName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// ⏰ Time
            _rowItem(Icons.access_time, "Time", ticket.time),

            /// 📅 Date
            _rowItem(Icons.calendar_today, "Date", ticket.date),

            /// 📍 Location
            _rowItem(Icons.location_on, "Location", ticket.location),

            const Divider(height: 30),

            /// 🔳 QR CODE
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Image.memory(
                base64Decode(ticket.qrData.split(',').last),
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Show this code at the entrance",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 15),

            /// 🎫 ID
            _rowItem(Icons.tag, 'Booking ID', ticket.displayId),

            const SizedBox(height: 10),

            /// 👤 Name + Persons
            _rowItem(Icons.person, 'Holder', ticket.customerName),
            const SizedBox(height: 10),
            _rowItem(Icons.group, 'Guests', '${ticket.numberOfPersons}'),

            const SizedBox(height: 20),

            
          ],
        ),
      ),
    );
  }

  /// 🔹 عنصر صف (icon + title + value)
  Widget _rowItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
