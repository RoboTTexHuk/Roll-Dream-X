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
import 'package:url_launcher/url_launcher.dart'; // ADDED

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

  // ADDED: внешние платформы (tg/wa/bnl)
  final Set<String> platformHosts = {
    't.me', 'telegram.me', 'telegram.dog',
    'wa.me', 'api.whatsapp.com', 'chat.whatsapp.com',
    'bnl.com', 'www.bnl.com',
  };
  final Set<String> platformSchemes = {'tg', 'telegram', 'whatsapp', 'bnl'};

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
      // _initializeTracking();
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
              javaScriptCanOpenWindowsAutomatically: true,
              useShouldOverrideUrlLoading: true, // ADDED
              supportMultipleWindows: true,      // ADDED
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
            // ADDED: сторож — останавливаем «голый email» и не-http(s)
            onLoadStart: (controller, url) async {
              if (url != null) {
                if (_looksLikeEmailUrl(url)) {
                  try { await controller.stopLoading(); } catch (_) {}
                  final mailto = _toMailtoFromBareEmail(url);
                  await _openMailInInAppBrowser(mailto);
                  return;
                }
                final s = url.scheme.toLowerCase();
                if (s != 'http' && s != 'https') {
                  try { await controller.stopLoading(); } catch (_) {}
                }
              }
            },
            onLoadStop: (controller, url) async {
              await controller.evaluateJavascript(
                source: "console.log('Hello from JS!');",
              );
            },
            // ADDED: перехват навигаций
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              final uri = navigationAction.request.url;
              if (uri == null) return NavigationActionPolicy.ALLOW;

              // "Голый" email: support@example.com?subject=...
              if (_looksLikeEmailUrl(uri)) {
                final mailto = _toMailtoFromBareEmail(uri);
                await _openMailInInAppBrowser(mailto);
                return NavigationActionPolicy.CANCEL;
              }

              final scheme = uri.scheme.toLowerCase();

              // mailto → Gmail Web во встроенном браузере
              if (scheme == 'mailto') {
                await _openMailInInAppBrowser(uri);
                return NavigationActionPolicy.CANCEL;
              }

              // Платформенные ссылки наружу
              if (_isPlatformLink(uri)) {
                await _openInAppBrowser(_toWebFriendlyUri(uri));
                return NavigationActionPolicy.CANCEL;
              }

              // Только http/https
              if (scheme != 'http' && scheme != 'https') {
                return NavigationActionPolicy.CANCEL;
              }

              return NavigationActionPolicy.ALLOW;
            },
            // ADDED: перехват target="_blank"
            onCreateWindow: (controller, request) async {
              final uri = request.request.url;
              if (uri == null) return false;

              if (_looksLikeEmailUrl(uri)) {
                final mailto = _toMailtoFromBareEmail(uri);
                await _openMailInInAppBrowser(mailto);
                return false;
              }

              final scheme = uri.scheme.toLowerCase();

              if (scheme == 'mailto') {
                await _openMailInInAppBrowser(uri);
                return false;
              }

              if (_isPlatformLink(uri)) {
                await _openInAppBrowser(_toWebFriendlyUri(uri));
                return false;
              }

              if (scheme == 'http' || scheme == 'https') {
                controller.loadUrl(urlRequest: URLRequest(url: uri));
              }
              return false;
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

  // --- ЛОГИКА РАСПОЗНАВАНИЯ "ГОЛОГО" EMAIL И КОНВЕРТАЦИЯ В mailto ---
  bool _looksLikeEmailUrl(Uri uri) {
    final s = uri.scheme;
    if (s.isNotEmpty) return false;
    final raw = uri.toString();
    return raw.contains('@') && !raw.contains(' ');
  }

  Uri _toMailtoFromBareEmail(Uri uri) {
    final full = uri.toString(); // например: support@example.com?subject=...&body=...
    final parts = full.split('?');
    final email = parts.first;
    final qp = parts.length > 1 ? Uri.splitQueryString(parts[1]) : <String, String>{};
    return Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: qp.isEmpty ? null : qp,
    );
  }

  // --- ПЛАТФОРМЕННЫЕ ИЗВНЕ ---
  bool _isPlatformLink(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    if (platformSchemes.contains(scheme)) return true;

    if (scheme == 'http' || scheme == 'https') {
      final host = uri.host.toLowerCase();
      if (platformHosts.contains(host)) return true;
    }
    return false;
  }

  Uri _toWebFriendlyUri(Uri uri) {
    final scheme = uri.scheme.toLowerCase();

    // Telegram
    if (scheme == 'tg' || scheme == 'telegram') {
      final qp = uri.queryParameters;
      final domain = qp['domain'];
      if (domain != null && domain.isNotEmpty) {
        return Uri.https('t.me', '/$domain', {
          if (qp['start'] != null) 'start': qp['start']!,
        });
      }
      final path = uri.path.isNotEmpty ? uri.path : '';
      return Uri.https('t.me', '/$path',
          uri.queryParameters.isEmpty ? null : uri.queryParameters);
    }

    // WhatsApp
    if (scheme == 'whatsapp') {
      final qp = uri.queryParameters;
      final phone = qp['phone'];
      final text = qp['text'];
      if (phone != null && phone.isNotEmpty) {
        return Uri.https('wa.me', '/${_digitsPlus(phone)}', {
          if (text != null && text.isNotEmpty) 'text': text,
        });
      }
      return Uri.https('wa.me', '/', {if (text != null && text.isNotEmpty) 'text': text});
    }

    // BNL (пример)
    if (scheme == 'bnl') {
      final newPath = uri.path.isNotEmpty ? uri.path : '';
      return Uri.https('bnl.com', '/$newPath',
          uri.queryParameters.isEmpty ? null : uri.queryParameters);
    }

    return uri;
  }

  // --- ОТКРЫТИЕ ПОЧТЫ ТОЛЬКО ЧЕРЕЗ ВСТРОЕННЫЙ БРАУЗЕР (Gmail Web) ---
  Future<bool> _openMailInInAppBrowser(Uri mailtoUri) async {
    final gmailUri = _gmailComposeFromMailto(mailtoUri);
    return await _openInAppBrowser(gmailUri);
  }

  Uri _gmailComposeFromMailto(Uri mailto) {
    final qp = mailto.queryParameters;
    final params = <String, String>{
      'view': 'cm',
      'fs': '1',
      if (mailto.path.isNotEmpty) 'to': mailto.path,
      if ((qp['subject'] ?? '').isNotEmpty) 'su': qp['subject']!,
      if ((qp['body'] ?? '').isNotEmpty) 'body': qp['body']!,
      if ((qp['cc'] ?? '').isNotEmpty) 'cc': qp['cc']!,
      if ((qp['bcc'] ?? '').isNotEmpty) 'bcc': qp['bcc']!,
    };
    return Uri.https('mail.google.com', '/mail/', params);
  }

  // --- ВСТРОЕННЫЙ БРАУЗЕР ДЛЯ HTTP/HTTPS ---
  Future<bool> _openInAppBrowser(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) return true;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('openInAppBrowser error: $e; url=$uri');
      try {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }
  }

  String _digitsPlus(String input) =>
      input.replaceAll(RegExp(r'[^0-9+]'), '');
}