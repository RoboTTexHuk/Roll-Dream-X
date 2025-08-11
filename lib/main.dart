import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:rolldreamx/pafiiki.dart' show Z9View;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:appsflyer_sdk/appsflyer_sdk.dart'
    show AppsFlyerOptions, AppsflyerSdk;

import 'game.dart' show MyWebScreen;
import 'loloader.dart' show RollDreamXLoader;


// --- GpZ9 ---
class GpZ9 {
  static const MethodChannel _h0 = MethodChannel('com.example.fcm/token');

  static void p1(Function(String token) a0) {
    _h0.setMethodCallHandler((call) async {
      if (call.method == 'setToken') {
        final String z1 = call.arguments as String;
        a0(z1);
      }
    });
  }
}

// --- QxNeb ---
class QxNeb {
  final String? a1;
  final String? a2;
  final String? a3;
  final String? a4;
  final String? a5;
  final String? a6;
  final String? a7;
  final bool a8;

  QxNeb({
    this.a1,
    this.a2,
    this.a3,
    this.a4,
    this.a5,
    this.a6,
    this.a7,
    this.a8 = true,
  });

  // ВАЖНО: параметр переименован на token, чтобы соответствовать вызову ниже.
  Map<String, dynamic> b1({String? token}) => {
    "fcm_token": token ?? 'missing_token',
    "device_id": a1 ?? 'missing_id',
    "app_name": "rolldreamx",
    "instance_id": a2 ?? 'missing_session',
    "platform": a3 ?? 'missing_system',
    "os_version": a4 ?? 'missing_build',
    "app_version": a5 ?? 'missing_app',
    "language": a6 ?? 'en',
    "timezone": a7 ?? 'UTC',
    "push_enabled": a8,
  };
}



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  await Firebase.initializeApp();
  runApp(MaterialApp(home: VortexGate(null)));
}

class VortexGate extends StatefulWidget {
  final String? d1;

  const VortexGate(this.d1, {super.key});

  @override
  State<VortexGate> createState() => _VortexGateState();
}

class _VortexGateState extends State<VortexGate> with WidgetsBindingObserver {
  late InAppWebViewController _p0;

  // --- Реальные данные QxNeb ---
  QxNeb? _q0;

  bool _r0 = false;
  bool _s0 = true;
  bool _t0 = false;
  AppsflyerSdk? _u0;
  String _v0 = "";
 Map<String, dynamic> _w0 = {
    "content": {
      "af_data": {
        "status": "success",
        "payload": {
          "is_first_launch": false,
          "install_time": "2025-08-11 16:39:40.888",
          "af_message": "organic install",
          "af_status": "Organic"
        }
      }
    }
  };
  DateTime? _x0;
  String _y0 = "https://mahjong-master.click";
  String? _z0; // FCM токен
  bool _ab0 = false; // флаг, что обработали savedata
  bool _webReady = false; // флаг готовности WebView
  bool _loading=true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Плановая отправка (на случай, если токен и WebView придут позже)
    Future.delayed(const Duration(seconds: 8), () async {
      await _b2();
      await _c2();

      setState(() {
        _loading=false;
      });
    });

    tzdata.initializeTimeZones();

    _m2();

    // --- слушаем токен всегда через GpZ9 ---
    GpZ9.p1((token) {
      _handleFcmToken(token);
    });

    FirebaseMessaging.onBackgroundMessage(_n2);
    //_o2();
    _p2();
    _q2();

    FirebaseMessaging.onMessage.listen((RemoteMessage a9) {
      if (a9.data['uri'] != null) {
        _r2(a9.data['uri'].toString());
      } else {
        _s2();
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage b9) {
      if (b9.data['uri'] != null) {
        _r2(b9.data['uri'].toString());
      } else {
        _s2();
      }
    });

    // Таймер на 12 секунд: если savedata не пришёл -- можно выполнить нужные действия
    Future.delayed(const Duration(seconds: 12), () {
      if (_ab0 == false) {
        print("load save");
      }
    });
  }

  // Централизованная обработка приходящего FCM-токена из GpZ9
  void _handleFcmToken(String token) async {
    if (!mounted) return;
    setState(() {
      _z0 = token;
    });
    // Как только токен пришёл — отправим данные в WebView (если он уже готов)
    await _c2();
    await _b2();
  }

  Future<void> _m2() async {
    final d2 = DeviceInfoPlugin();
    String? e2;
    String? f2;
    String? g2;

    if (Platform.isAndroid) {
      final h2 = await d2.androidInfo;
      e2 = h2.id;
      f2 = "android";
      g2 = h2.version.release;
    } else if (Platform.isIOS) {
      final i2 = await d2.iosInfo;
      e2 = i2.identifierForVendor;
      f2 = "ios";
      g2 = i2.systemVersion;
    }

    final j2 = await PackageInfo.fromPlatform();

    final k2 = Platform.localeName.split('_')[0];
    final l2 = tz.local.name;

    setState(() {
      _q0 = QxNeb(
        a1: e2,
        a2: "session-${DateTime.now().millisecondsSinceEpoch}",
        a3: f2,
        a4: g2,
        a5: j2.version,
        a6: k2,
        a7: l2,
        a8: true,
      );
    });
  }

  static Future<void> _n2(RemoteMessage m2) async {
    print('BG MSG: ${m2.data}');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState n3) {
    if (n3 == AppLifecycleState.paused) {
      _x0 = DateTime.now();
    }
    if (n3 == AppLifecycleState.resumed) {
      if (Platform.isIOS && _x0 != null) {
        final o3 = DateTime.now();
        final p3 = o3.difference(_x0!);
        if (p3 > const Duration(minutes: 25)) {
          _t2();
        }
      }
      _x0 = null;
    }
  }

  void _t2() {
    setState(() {
      _s0 = false;
    });
    Future.delayed(const Duration(milliseconds: 50), () {
      setState(() {
        _s0 = true;
      });
    });
  }

  void _r2(String q3) {
    _p0.loadUrl(urlRequest: URLRequest(url: WebUri(q3)));
    setState(() {
      _y0 = q3;
    });
  }

  void _s2() {
    _p0.loadUrl(
      urlRequest: URLRequest(url: WebUri("https://mahjong-master.click")),
    );
    setState(() {
      _y0 = "https://mahjong-master.click";
    });
  }

  void _o2() {
    final AppsFlyerOptions r3 = AppsFlyerOptions(
      afDevKey: "qsBLmy7dAXDQhowM8V3ca4",
      appId: "6748683192",
      showDebug: true,
      timeToWaitForATTUserAuthorization: 0,
    );
    _u0 = AppsflyerSdk(r3);
    _u0?.initSdk(
      registerConversionDataCallback: true,
      registerOnAppOpenAttributionCallback: true,
      registerOnDeepLinkingCallback: true,
    );
    _u0?.startSDK();
    _u0?.onInstallConversionData((s3) {
      setState(() {
      //  _w0 = s3.toString();
      });
    });
    _u0!.getAppsFlyerUID().then((t3) {
      setState(() {
        _v0 = t3.toString();
      });
    });
  }

  void _p2() {
    MethodChannel('com.example.fcm/notification').setMethodCallHandler((
        u3,
        ) async {
      if (u3.method == "onNotificationTap") {
        final Map<String, dynamic> v3 = Map<String, dynamic>.from(
          u3.arguments,
        );

        print('Payload: $v3');
        print('Payload["uri"]: ${v3["uri"]}');

        final w3 = v3["uri"];
        if (w3 != null && !w3.contains("Нет URI")) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => Z9View(w3)),
                (route) => false,
          );
        }
      }
    });
  }

  // Инициализация FCM. Сразу сохраняем токен, если он есть.
  void _q2() async {
    FirebaseMessaging x3 = FirebaseMessaging.instance;
    await x3.requestPermission(alert: true, badge: true, sound: true);
    final token = await x3.getToken();
    if (token != null) {
      _handleFcmToken(token);
    }
    // Дополнительно: GpZ9.p1 тоже слушает и обновит при необходимости
  }

  // Отправка "большого JSON" в JS (sendRawData)
  Future<void> _b2() async {
    if (_q0 == null) return;

    final y3 = {
      "content": {
        "af_data": _w0.toString(),
        "af_id": _v0,
        "fb_app_name": "rolldreamx",
        "app_name": "rolldreamx",
        "deep": null,
        "bundle_identifier":
        "com.gjosdosd.rolldreamx.rolldreamx",
        "app_version": _q0?.a5,
        "apple_id": "6748683192",
        // Подаём FCM-токен через именованный параметр token
        ..._q0!.b1(token: _z0),
        "useruid": _v0,
      },
    };

    final z3 = jsonEncode(y3);
    print("Cosmos JSON: $z3");

    if (!_webReady) return; // ждём, пока WebView готов
    await _p0.evaluateJavascript(
      source: "sendRawData(${jsonEncode(z3)});",
    );
  }

  // Сохранение device/app данных в localStorage как app_data
  Future<void> _c2() async {
    setState(() => _t0 = true);
    try {
      if (_q0 == null) return;
      final a4 = _q0!.b1(token: _z0); // сюда всегда идёт FCM-токен
      if (!_webReady) return; // ждём, пока WebView готов
      await _p0.evaluateJavascript(
        source: '''
      localStorage.setItem('app_data', JSON.stringify(${jsonEncode(a4)}));
      ''',
      );
    } finally {
      if (mounted) {
        setState(() => _t0 = false);
      }
    }
  }

  final List<ContentBlocker> _ac0 = [
    ContentBlocker(
      trigger: ContentBlockerTrigger(urlFilter: ".*.doubleclick.net/.*"),
      action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
    ),
    // ... можно добавить остальные фильтры ...
  ];

  @override
  Widget build(BuildContext context) {
    _p2();
    return Scaffold(
      body: Stack(
        children: [
          if (_s0)
            InAppWebView(
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                disableDefaultErrorPage: true,
                // contentBlockers: _ac0,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                allowsPictureInPictureMediaPlayback: true,
                useOnDownloadStart: true,
                javaScriptCanOpenWindowsAutomatically: true,
              ),
              initialUrlRequest: URLRequest(url: WebUri(_y0)),
              onWebViewCreated: (b4) {
                _p0 = b4;
                _webReady = true;

                _p0.addJavaScriptHandler(
                  handlerName: 'onServerResponse',
                  callback: (c4) {
                    final d4 = c4.isNotEmpty ? c4[0]['savedata'] : null;
                    print('datasave ' + d4.toString());
                    // Если savedata пришёл и не пустой, и не false:

                    if (c4[0]['savedata'].toString() == "false") {
                      setState(() {
                        _ab0 = true; // Не переходить
                      });
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => MyWebScreen()),
                            (route) => false,
                      );

                    }

                    return c4.reduce((e4, f4) => e4 + f4);
                  },
                );

                // Как только WebView создан — если токен уже есть, сразу отправим данные
                if (_z0 != null) {
                  _c2();
                  _b2();
                }
              },
              onLoadStart: (g4, h4) {
                setState(() {
                  _r0 = true;
                });
              },
              onLoadStop: (i4, j4) async {
                await i4.evaluateJavascript(
                  source: "console.log('Portal loaded!');",
                );
                // Можно обновить localStorage ещё раз после полной загрузки
                await _c2();
                setState(() {
                  _r0 = false;
                });
              },
              shouldOverrideUrlLoading: (k4, l4) async {
                return NavigationActionPolicy.ALLOW;
              },
            ),
          if (_loading) const RollDreamXLoader(),
        ],
      ),
    );
  }
}