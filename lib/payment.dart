import 'package:flutter/material.dart';
import 'package:por2/QR.dart';
import 'package:webview_flutter/webview_flutter.dart';


class PaymentWebView extends StatefulWidget {
  final String url;
  int bookingid;

   PaymentWebView({super.key, required this.url,required this.bookingid});

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            // لو Paymob رجع success أو fail تقدر تمسكه هنا
            if (request.url.contains("success")) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => TicketScreen(bookingid:widget.bookingid)),
                );
              });
            }

            if (request.url.contains("failure")) {
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("فشل الدفع ❌")));
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("الدفع")),
      body: WebViewWidget(controller: controller),
    );
  }
}
