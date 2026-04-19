import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:por2/model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<AppNotification> notifications = [];
  bool isLoading = true;
  String? errorMessage;
  

  final String apiUrl =
      "https://beachflow-app-final-production.up.railway.app/api/notifications/my-notifications";
Future<void> markAsReadLocally() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> saved = prefs.getStringList("read_ids") ?? [];

    for (var n in notifications) {
      if (!saved.contains(n.id)) {
        saved.add(n.id);
      }
    }

    await prefs.setStringList("read_ids", saved);
  }

  // 🔑 token
Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") ?? "";
  }

  // 📥 fetch notifications
Future<void> loadNotifications() async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        

        if (!mounted) return;

        setState(() {
          notifications = data.map((e) => AppNotification.fromJson(e)).toList();

          isLoading = false;
          errorMessage = null;
        });

        // 🔥 الإضافة هنا فقط
        final prefs = await SharedPreferences.getInstance();

        List<String> saved = prefs.getStringList("read_ids") ?? [];

        await prefs.setStringList("read_ids", saved);
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "فشل تحميل الإشعارات";
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = "حصل خطأ: $e";
      });
    }
  }

  // 🕒 format date
String formatDate(String date) {
    final dt = DateTime.parse(date).toLocal();
    return "${dt.hour}:${dt.minute} ${dt.day}/${dt.month}";
  }

@override
  void initState() {
    super.initState();
    loadNotifications().then((_) {
      markAsReadLocally();
    });
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الإشعارات")),

      body: Builder(
        builder: (context) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (errorMessage != null) {
            return Center(
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (notifications.isEmpty) {
            return const Center(child: Text("لا يوجد إشعارات"));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: n.isRead
                        ? Colors.grey.shade300
                        : Colors.blue.shade100,
                    child: Icon(
                      Icons.notifications,
                      color: n.isRead ? Colors.grey : Colors.blue,
                    ),
                  ),

                  title: Text(
                    n.title,
                    style: TextStyle(
                      fontWeight: n.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),

                  subtitle: Text(n.message),

                  trailing: Text(
                    formatDate(n.createdAt),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
