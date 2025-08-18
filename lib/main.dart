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
import 'package:url_launcher/url_launcher.dart';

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
  String _w0=" " ;
  DateTime? _x0;
  String _y0 = "https://mahjong-master.click";
  String? _z0; // FCM токен
  bool _ab0 = false; // флаг, что обработали savedata
  bool _webReady = false; // флаг готовности WebView
  bool _loading = true;

  // --- Платформенные хосты/схемы для внешнего открытия ---
  final Set<String> platformHosts = {
    't.me',
    'telegram.me',
    'telegram.dog',
    'wa.me',
    'api.whatsapp.com',
    'chat.whatsapp.com',
    'bnl.com',
    'www.bnl.com',
  };
  final Set<String> platformSchemes = {'tg', 'telegram', 'whatsapp', 'bnl'};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Плановая отправка (на случай, если токен и WebView придут позже)
    Future.delayed(const Duration(seconds: 8), () async {
      await _b2();
      await _c2();

      setState(() {
        _loading = false;
      });
    });

    tzdata.initializeTimeZones();

    _m2();

    // --- слушаем токен всегда через GpZ9 ---
    GpZ9.p1((token) {
      _handleFcmToken(token);
    });

    FirebaseMessaging.onBackgroundMessage(_n2);
    _o2();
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
      appId: "6749868856",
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
        _w0 = s3.toString();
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
        "bundle_identifier": "com.gjosdosd.rolldreamx.rolldreamx",
        "app_version": _q0?.a5,
        "apple_id": "6749868856",
        ..._q0!.b1(token: _z0),
        "useruid": _v0,
      },
    };

    final z3 = jsonEncode(y3);
    print("Cosmos JSON: $z3");

    if (!_webReady) return;
    await _p0.evaluateJavascript(
      source: "sendRawData(${jsonEncode(z3)});",
    );
  }

  // Сохранение device/app данных в localStorage как app_data
  Future<void> _c2() async {
    setState(() => _t0 = true);
    try {
      if (_q0 == null) return;
      final a4 = _q0!.b1(token: _z0);
      if (!_webReady) return;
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
  ];

  @override
  Widget build(BuildContext context) {
    _p2();
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A22),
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
                useShouldOverrideUrlLoading: true, // важно для перехвата
                supportMultipleWindows: true,      // перехват target="_blank"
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

                if (_z0 != null) {
                  _c2();
                  _b2();
                }
              },
              // Сторож: блокируем не-http(s) и "голые" email
              onLoadStart: (g4, h4) async {
                setState(() {
                  _r0 = true;
                });
                final u = h4;
                if (u != null) {
                  if (_looksLikeEmailUrl(u)) {
                    try {
                      await g4.stopLoading();
                    } catch (_) {}
                    final mailto = _toMailtoFromBareEmail(u);
                    await _openMailInInAppBrowser(mailto);
                    return;
                  }
                  final s = u.scheme.toLowerCase();
                  if (s != 'http' && s != 'https') {
                    try {
                      await g4.stopLoading();
                    } catch (_) {}
                  }
                }
              },
              onLoadStop: (i4, j4) async {
                await i4.evaluateJavascript(
                  source: "console.log('Portal loaded!');",
                );
                await _c2();
                setState(() {
                  _r0 = false;
                });
              },
              // Главный перехват кликов/навигаций
              shouldOverrideUrlLoading: (k4, action) async {
                final uri = action.request.url;
                if (uri == null) return NavigationActionPolicy.ALLOW;

                // "Голый" email без схемы: support@example.com?subject=...
                if (_looksLikeEmailUrl(uri)) {
                  final mailto = _toMailtoFromBareEmail(uri);
                  await _openMailInInAppBrowser(mailto);
                  return NavigationActionPolicy.CANCEL;
                }

                final scheme = uri.scheme.toLowerCase();

                // mailto: → открыть Gmail Web во встроенном браузере
                if (scheme == 'mailto') {
                  await _openMailInInAppBrowser(uri);
                  return NavigationActionPolicy.CANCEL;
                }

                // Платформенные ссылки (TG/WA/BNL) — во встроенный браузер
                if (_isPlatformLink(uri)) {
                  await _openInAppBrowser(_toWebFriendlyUri(uri));
                  return NavigationActionPolicy.CANCEL;
                }

                // Только http/https оставляем в WebView
                if (scheme != 'http' && scheme != 'https') {
                  return NavigationActionPolicy.CANCEL;
                }

                return NavigationActionPolicy.ALLOW;
              },
              // Перехват target="_blank"
              onCreateWindow: (controller, request) async {
                final uri = request.request.url;
                if (uri == null) return false;

                if (_looksLikeEmailUrl(uri)) {
                  final mailto = _toMailtoFromBareEmail(uri);
                  await _openMailInInAppBrowser(mailto);
                  return false; // не создаём окно WebView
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
              onDownloadStartRequest: (controller, request) async {
                await _openInAppBrowser(request.url);
              },
            ),
          if (_loading) const RollDreamXLoader(),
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
    final full = uri.toString();
    final parts = full.split('?');
    final email = parts.first;
    final qp =
    parts.length > 1 ? Uri.splitQueryString(parts[1]) : <String, String>{};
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
        return Uri.https('wa.me', '/${_digitsPlus(phone)}',
            {if (text != null && text.isNotEmpty) 'text': text});
      }
      return Uri.https(
          'wa.me', '/', {if (text != null && text.isNotEmpty) 'text': text});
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