import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/common_providers/connectivity_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

class LoadWebView extends StatefulWidget {
  final LoadWebViewArguments arguments;

  LoadWebView({this.arguments});

  @override
  _LoadWebViewState createState() => _LoadWebViewState();
}

class _LoadWebViewState extends State<LoadWebView> {
  var _stackToView = 1;
  var isLoad = false;

  ConnectivityService connectivityService;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    connectivityService = Provider.of<ConnectivityService>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.arguments.title,
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      /*body: Container(
        color: Colors.white,
        child: !isLoad
            ? connectivityService.isOnline ? _webView() : NoInternetView()
            : _webView(),
      ),*/
      /*body: Container(
        child: IndexedStack(
          index: connectivityService.isOnline ? 0 : isLoad ? 0 : 1,
          children: <Widget>[_webView(), NoInternetView()],
        ),
      ),*/
      body: _webView(),
    );
  }

  _webView() {
    return IndexedStack(
      index: _stackToView,
      children: [
        Column(
          children: <Widget>[
            Expanded(
                child: WebView(
              javascriptMode: JavascriptMode.unrestricted,
              initialUrl: widget.arguments.url,
              onPageFinished: (dsf) {
                setState(() {
                  _stackToView = 0;
                  isLoad = true;
                });
              },
            )),
          ],
        ),
        Container(
          color: Colors.white,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ],
    );
  }
}

class LoadWebViewArguments {
  String url;
  String title;

  LoadWebViewArguments({this.url, this.title});
}
