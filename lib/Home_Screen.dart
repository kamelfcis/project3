import 'dart:async';
import 'dart:convert';
//import 'package:first_2/allBeach.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:http/http.dart' as http;
import 'package:por2/Booking.dart';
import 'package:por2/features/profile/presentation/screens/profile_screen.dart';
import 'package:por2/fovert.dart';
import 'package:por2/login.dart';
import 'package:por2/myauto.dart';
import 'package:por2/notification.dart';
//import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import 'profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    MyAutoSlider(),
    const MyBookingsPage(),
    const FavoritesTab(),
    const ProfileScreen(),
  ];

String? isLoadin;
int? oldunreadcount = 0;
Set<String> readNotifications = {};
int unreadCount = 0;
Timer? _timer;
bool _isFetching = false;
String? lastNotificationId;
final AudioPlayer player = AudioPlayer();
String? _headerImageBase64;
String? _headerProfilePicUrl;
String _headerUserName = 'مسافر';

Future<void> _loadHeaderUserPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  if (!mounted) return;
  setState(() {
    _headerImageBase64 = prefs.getString('imageBase64');
    _headerProfilePicUrl = prefs.getString('profilePicUrl');
    _headerUserName = prefs.getString('userName') ?? 'مسافر';
  });
}
Future<void> fetchUnReadOnly() async {
    if (_isFetching) return;
    _isFetching = true;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token") ?? "";
      final response = await http.get(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/notifications/my-notifications",
        ),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        if (!mounted) return;

        setState(() {
          unreadCount = data.where((e) {
            return !readNotifications.contains(e["id"]); // 🔥 هنا
          }).length;
        });
        if (unreadCount > oldunreadcount!) {
          await player.play(AssetSource('Sound/notification.mp3'));
        }
        oldunreadcount = unreadCount;
      }
    } catch (e) {
      print("error: $e");
    } finally {
      _isFetching = false;
    }
  }

Future<void> saveReadNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList("read_ids", readNotifications.toList());
  }

Future<void> loadReadNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList("read_ids") ?? [];

    setState(() {
      readNotifications = saved.toSet();
    });
  }
 
@override
void initState() {
    super.initState();
    checklogin();
    _loadHeaderUserPrefs();
    loadReadNotifications();
    fetchUnReadOnly();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      fetchUnReadOnly();
    });
  }

@override
void dispose() {
    _timer?.cancel();
    super.dispose();
  }

Future<void> checklogin() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    setState(() {
      isLoadin = token;
    });
  }



void _onItemTapped(int index, BuildContext context) async {
    if (index == 3) {
      if (isLoadin != null) {
        setState(() {
          _selectedIndex = index;
        });
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      }
    } else {
      setState(() {
        _selectedIndex = index;
      });
      if (index == 0) {
        _loadHeaderUserPrefs();
      }
    }
  }

@override
Widget build(BuildContext context) {
    print(isLoadin);
    return MaterialApp(
      locale: const Locale('ar'),
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: _selectedIndex == 0 && isLoadin != null
                  ? AppBar(
                      centerTitle: false,
                      title: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.shade200,
                            ),
                            child: ClipOval(
                              child: _headerImageBase64 != null
                                  ? Image.memory(
                                      base64Decode(_headerImageBase64!),
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.person, size: 22, color: Colors.grey),
                                    )
                                  : (_headerProfilePicUrl != null &&
                                          _headerProfilePicUrl!.isNotEmpty)
                                      ? Image.network(
                                          _headerProfilePicUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              const Icon(Icons.person, size: 22, color: Colors.grey),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(
                                              child: SizedBox(
                                                width: 18,
                                                height: 18,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            );
                                          },
                                        )
                                      : const Icon(Icons.person, size: 22, color: Colors.grey),
                            ),
                          ),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _headerUserName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(
                                "مرحبا",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      actions: [
                        Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: Stack(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.notifications_none,
                                  size: 28,
                                ),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const NotificationsPage(),
                                    ),
                                  );
                                  await loadReadNotifications();
                                  await fetchUnReadOnly();
                                  // 🔴 reset بعد الرجوع
                                },
                              ),

                              // 🔴 Badge
                              if (unreadCount > 0)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      unreadCount > 9
                                          ? "9+"
                                          : unreadCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : null,
              body: _pages[_selectedIndex],
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: (index) => _onItemTapped(index, context),
                selectedItemColor: Colors.blue,
                unselectedItemColor: Colors.grey,
                showUnselectedLabels: true,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home),
                    label: 'الرئيسية',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.book_online),
                    label: 'حجوزاتي',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.favorite),
                    label: 'المفضلات',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    label: 'الملف الشخصي',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}