import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'loloader.dart';

class MyWebScreen extends StatefulWidget {

  const MyWebScreen({Key? key, }) : super(key: key);

  @override
  State<MyWebScreen> createState() => _MyWebScreenState();
}

class _MyWebScreenState extends State<MyWebScreen> {
  late InAppWebViewController _webController;
  bool _loading = true;
  bool _blockNavigation = false;
  @override
  void initState() {
    Future.delayed(const Duration(seconds: 3), () async {

      setState(() {
        _loading=false;
      });
    });
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(

          children: [
            InAppWebView(
              initialFile: 'assets/index.html',
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                supportZoom: false, // Отключает pinch-to-zoom и double-tap zoom
                disableHorizontalScroll: false,
                disableVerticalScroll: false,
              ),
            //  initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              onWebViewCreated: (controller) {
                _webController = controller;
        
        
        
                // После создания WebView — если токен есть, отправляем данные
        
              },
              onLoadStart: (controller, url) {
                setState(() {
                  _loading = true;
                });
              },
              onLoadStop: (controller, url) async {
                await controller.evaluateJavascript(source: "console.log('Portal loaded!');");
        
                setState(() {
                  _loading = false;
                });
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                return NavigationActionPolicy.ALLOW;
              },
            ),
            if (_loading) const RollDreamXLoader(),
          ],
        ),
      ),
    );
  }


}