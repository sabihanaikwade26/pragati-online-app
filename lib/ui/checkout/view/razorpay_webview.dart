import 'package:flutter/material.dart';
import 'package:flutter_webview_plugin/flutter_webview_plugin.dart';

class RazorpayWebviewPage extends StatefulWidget {
  final String paymentUrl;

  RazorpayWebviewPage({this.paymentUrl});

  @override
  _RazorpayWebviewPageState createState() => _RazorpayWebviewPageState();
}

class _RazorpayWebviewPageState extends State<RazorpayWebviewPage> {
  final flutterWebviewPlugin = FlutterWebviewPlugin();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // Listen for when the page finishes loading
    flutterWebviewPlugin.onStateChanged.listen((state) {
      if (state.type == WebViewState.finishLoad) {
        setState(() {
          isLoading = false; // Stop showing the loader when the page is done loading
        });
      }

      // Handle successful payment URL redirection here
      if (state.url.contains("success")) {
        // Payment successful, you can handle it here
        Navigator.pop(context, "success");
      }

      // Handle error/failure URL redirection
      if (state.url.contains("failure")) {
        // Payment failed, handle accordingly
        Navigator.pop(context, "failure");
      }
    });
  }

  @override
  void dispose() {
    flutterWebviewPlugin.dispose(); // Dispose the webview plugin when done
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Razorpay Payment'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            // Handle user pressing the back button
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: <Widget>[
          WebviewScaffold(
            url: widget.paymentUrl,
            withJavascript: true,           // Enable JavaScript for Razorpay's payment gateway
            withLocalStorage: true,         // Enable local storage
            hidden: true,                   // Initially hide the WebView until it's fully loaded
          ),
          isLoading
              ? Center(child: CircularProgressIndicator()) // Show loading spinner
              : Container(),
        ],
      ),
    );
  }
}
