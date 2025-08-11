import 'dart:convert';
import 'dart:io';

import 'package:appsflyer_sdk/appsflyer_sdk.dart' show AppsFlyerOptions, AppsflyerSdk;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodCall, MethodChannel;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;
import 'package:http/http.dart' as http;

import 'main.dart' show MainClass, WebViewPage, QuantumPortalView, PortalScreen, VortexGate;

// FCM Background Handler
@pragma('vm:entry-point')
Future<void> lunarBgHandler(RemoteMessage message) async {
  print("Message ID: ${message.messageId}");
  print("Message Data: ${message.data}");
}

class Z9View extends StatefulWidget with WidgetsBindingObserver {
  String a0;
  Z9View(this.a0, {super.key});
  @override
  State<Z9View> createState() => _Z9ViewState(a0);
}

class _Z9ViewState extends State<Z9View> with WidgetsBindingObserver {
  _Z9ViewState(this.b0);

  late InAppWebViewController c0;
  String? d0;
  String? e0;
  String? f0;
  String? g0;
  String? h0;
  String? i0;
  bool j0 = true;
  bool k0 = false;
  var l0 = true;
  String b0;
  DateTime? m0;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      m0 = DateTime.now();
    }
    if (state == AppLifecycleState.resumed) {
      if (Platform.isIOS && m0 != null) {
        final now = DateTime.now();
        final durationInBackground = now.difference(m0!);
        if (durationInBackground > const Duration(minutes: 25)) {
          _q0();
        }
      }
      m0 = null;
    }
  }

  void _q0() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => VortexGate(""),
        ),
            (route) => false,
      );
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    FirebaseMessaging.onBackgroundMessage(lunarBgHandler);
    _r0();
    _s0();
    _t0();
    _u0();
    _v0();

    Future.delayed(const Duration(seconds: 2), () {
      //    _initializeTracking();
    });
    Future.delayed(const Duration(seconds: 6), () {
      _w0();
    });
  }

  void _u0() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.data['uri'] != null) {
        _x0(message.data['uri'].toString());
      } else {
        _y0();
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['uri'] != null) {
        _x0(message.data['uri'].toString());
      } else {
        _y0();
      }
    });
  }

  void _x0(String uri) async {
    if (c0 != null) {
      await c0.loadUrl(
        urlRequest: URLRequest(url: WebUri(uri)),
      );
    }
  }

  void _y0() async {
    Future.delayed(const Duration(seconds: 3), () {
      if (c0 != null) {
        c0.loadUrl(
          urlRequest: URLRequest(url: WebUri(b0)),
        );
      }
    });
  }

  Future<void> _s0() async {
    FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    NotificationSettings settings = await firebaseMessaging.requestPermission(alert: true, badge: true, sound: true);
    d0 = await firebaseMessaging.getToken();
  }

  AppsflyerSdk? n0;
  String o0 = "";
  String p0 = "";

  void _r0() {
    final AppsFlyerOptions options = AppsFlyerOptions(
      afDevKey: "qsBLmy7dAXDQhowM8V3ca4",
      appId: "6745261464",
      showDebug: true,
    );
    n0 = AppsflyerSdk(options);
    n0?.initSdk(
      registerConversionDataCallback: true,
      registerOnAppOpenAttributionCallback: true,
      registerOnDeepLinkingCallback: true,
    );
    n0?.startSDK(
      onSuccess: () => print("AppsFlyer OK"),
      onError: (int code, String message) => print("AppsFlyer Error: $code $message"),
    );
    n0?.onInstallConversionData((data) {
      setState(() {
        o0 = data.toString();
        p0 = data['payload']['af_status'].toString();
      });
    });
    n0?.getAppsFlyerUID().then((id) {
      setState(() {
        p0 = id.toString();
      });
    });
  }

  Future<void> _w0() async {
    print("Conversion Data: $o0");
    final Map<String, dynamic> requestData = {
      "content": {
        "af_data": "$o0",
        "af_id": "$p0",
        "fb_app_name": "amonjong",
        "app_name": "amonjong",
        "deep": null,
        "bundle_identifier": "com.amonjongtwostones.famojing.stonesamong.amonjongtwostones",
        "app_version": "1.0.0",
        "apple_id": "6748683192",
        "device_id": e0 ?? "default_device_id",
        "instance_id": f0 ?? "default_instance_id",
        "platform": g0 ?? "unknown_platform",
        "os_version": h0 ?? "default_os_version",
        "app_version": i0 ?? "default_app_version",
        "language": h0 ?? "en",
        "timezone": i0 ?? "UTC",
        "push_enabled": j0,
        "useruid": "$p0",
      },
    };

    final jsonData = jsonEncode(requestData);
    print("My JSON Data: $jsonData");
    await c0.evaluateJavascript(
      source: "sendRawData(${jsonEncode(jsonData)});",
    );
  }

  Future<void> _t0() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        e0 = androidInfo.id;
        g0 = "android";
        f0 = androidInfo.version.release;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        e0 = iosInfo.identifierForVendor;
        g0 = "ios";
        f0 = iosInfo.systemVersion;
      }
      final packageInfo = await PackageInfo.fromPlatform();
      h0 = Platform.localeName.split('_')[0];
      i0 = timezone.local.name;
    } catch (e) {
      debugPrint("Device Info Error: $e");
    }
  }

  void _v0() {
    MethodChannel('com.example.fcm/notification').setMethodCallHandler((call) async {
      if (call.method == "onNotificationTap") {
        final Map<String, dynamic> data = Map<String, dynamic>.from(
          call.arguments,
        );
        print("URI data"+data['uri'].toString());
        if (data["uri"] != null && !data["uri"].contains("Нет URI")) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => Z9View(data["uri"])),
                (route) => false,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _v0();
    return Scaffold(
      body: Stack(
        children: [
          InAppWebView(
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              disableDefaultErrorPage: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              allowsPictureInPictureMediaPlayback: true,
              useOnDownloadStart: true,
              //  contentBlockers: contentBlockers,
              javaScriptCanOpenWindowsAutomatically: true,
            ),
            initialUrlRequest: URLRequest(url: WebUri(b0)),
            onWebViewCreated: (controller) {
              c0 = controller;
              c0.addJavaScriptHandler(
                handlerName: 'onServerResponse',
                callback: (args) {
                  print("JS Args: $args");
                  return args.reduce((value, element) => value + element);
                },
              );
            },
            onLoadStop: (controller, url) async {
              await controller.evaluateJavascript(
                source: "console.log('Hello from JS!');",
              );
            },
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              return NavigationActionPolicy.ALLOW;
            },
          ),
          if (k0)
            Visibility(
              visible: !k0,
              child: SizedBox.expand(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: CircularProgressIndicator(
                      backgroundColor: Colors.grey.shade800,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.yellow),
                      strokeWidth: 8,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}