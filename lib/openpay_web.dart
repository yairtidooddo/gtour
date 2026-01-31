
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';


class LlenadoOpenPayWeb extends StatefulWidget {
  const LlenadoOpenPayWeb({super.key});
  @override
  State<LlenadoOpenPayWeb> createState() => _LlenadoOpenPayWeb();
}

class _LlenadoOpenPayWeb extends State<LlenadoOpenPayWeb> {
  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }

}
/*
import 'dart:ui_web' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:async';
import 'apis_conecction.dart';
import 'auth_provider.dart';

class LlenadoOpenPayWeb extends StatefulWidget {
  const LlenadoOpenPayWeb({super.key});
  @override
  State<LlenadoOpenPayWeb> createState() => _LlenadoOpenPayWeb();
}

class _LlenadoOpenPayWeb extends State<LlenadoOpenPayWeb> {
  String _deviceID = '';
  String _token = '';
  List<String> datosText = [];
  List<String> infoPayments = [];
  String? redirectUrl;
  bool _isLoading = false;
  String idCliente = '';
  int idPaquete = 0;
  bool _hasRedirected = false;

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    datosText = arguments['datosText'];
    infoPayments = arguments['infoPayments'];
    idCliente = arguments['idCliente'];
    idPaquete = arguments['idPaquete'];

    setState(() {
      _isLoading = true;
    });

    await initDeviceSession();
    await initCardToken();
  }

  Future<void> initDeviceSession() async {
    try {
      final JSString deviceIdJS = globalContext.callMethod('getDeviceSessionId'.toJS);
      final String deviceId = deviceIdJS.toDart;

      setState(() {
        _deviceID = deviceId;
      });
      if (kDebugMode) print("✅ Device ID: $_deviceID");
    } catch (e) {
      if (kDebugMode) print("⚠️ Error al obtener Device ID: $e");
    }
  }

  Future<void> initCardToken() async {
    try {
      final cardData = {
        "holder_name": datosText[0],
        "card_number": datosText[1],
        "expiration_year": datosText[2],
        "expiration_month": datosText[3],
        "cvv2": datosText[4]
      }.jsify();

      final successCallback = ((JSAny? result) {
        if (result != null && result.isA<JSString>()) {
          final tokenValue = (result as JSString).toDart;
          setState(() {
            _token = tokenValue;
          });
          if (kDebugMode) print("✅ Token generado: $_token");
          apiGranTour();

        } else {
          setState(() {
            _token = result.toString();
            _isLoading = false;
          });
          if (kDebugMode) print("❌ Error al generar token: $result");
        }
      }).toJS;

      globalContext.callMethod('createCardToken'.toJS, cardData, successCallback);

    } catch (e) {
      if (kDebugMode) print("⚠️ Excepción en initCardToken: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> apiGranTour() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (_hasRedirected) return;
    _hasRedirected = true;

    try {
      dynamic response;

      if (infoPayments[3] != '2') {
        response = await OpenPayAPI().openpayapi(auth.token, infoPayments[1], double.parse(datosText[5]), _token, _deviceID);
      } else {
        //response = await MSI().msi(auth.token, infoPayments[1], double.parse(datosText[5]), _token, _deviceID, int.parse(infoPayments[4]));
        response = await MSI().msi(auth.token, int.parse(infoPayments[0]) ,infoPayments[1], double.parse(datosText[5]), _token, _deviceID, int.parse(infoPayments[4])
      }

      if (kDebugMode) print("Response API: $response");

      redirectUrl = response['urlRedirect'];

      setState(() {
        _isLoading = false;
      });
      if (redirectUrl != null) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => OpenPayWebView(redirectUrl: redirectUrl!)));
      }

    } catch (e) {
      if (kDebugMode) print("⚠️ Error en apiGranTour: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _isLoading ? Image.asset('assets/images/nocerrar.gif', fit: BoxFit.cover) : const Text("Proceso Erroneo")),
    );
  }
}

bool get isIosWeb {
  final userAgent = html.window.navigator.userAgent.toLowerCase();
  return userAgent.contains('iphone') || userAgent.contains('ipad') || (userAgent.contains('macintosh') && (html.window.navigator.maxTouchPoints ?? 0) > 1);
}

class OpenPayWebView extends StatefulWidget {
  final String redirectUrl;
  const OpenPayWebView({super.key, required this.redirectUrl});

  @override
  State<OpenPayWebView> createState() => _OpenPayWebViewState();
}

class _OpenPayWebViewState extends State<OpenPayWebView> {
  late StreamSubscription<html.MessageEvent> _messageSubscription;
  final String _viewType = 'iframeElement';

  @override
  void initState() {
    super.initState();
    ui.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return html.IFrameElement()
        ..src = widget.redirectUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
    });

    _messageSubscription = html.window.onMessage.listen((event) {
      final String urlFinal = event.data.toString();
      print('✅ URL final capturada desde el iframe: $urlFinal');

      // --- 2. LÓGICA DE NAVEGACIÓN MODIFICADA ---
      if (mounted) {
        // Reemplaza la pantalla actual (el WebView) por la nueva pantalla de resultados.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ResultadoScreen(urlFinal: urlFinal),
          ),
        );
      }
    });
    /*
    if (!kIsWeb) return;

    if (isIosWeb) {
      // iOS Web: verificamos si la URL ya tiene parámetros de OpenPay
      _checkIosRedirect();
    } else {
      // Android/Desktop Web: registrar iframe
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory('iframeElement', (int viewId) {
        final iframe = html.IFrameElement()
          ..src = widget.redirectUrl
          ..style.border = 'none'
          ..width = '100%'
          ..height = '100%'
          ..allow = "payment *";
        return iframe;
      });

      // Escuchar postMessage de OpenPay
      _messageSubscription = html.window.onMessage.listen((event) {
        final data = event.data;
        print("🌐 URL actual (postMessage): ${html.window.location.href}");
        print("📩 Mensaje desde OpenPay: $data");
        Navigator.pushReplacementNamed(context, '/pantallaOk', arguments: {'dato': data['dato'], 'token': data['token'], 'idCliente': data['idCliente'], 'idPaquete': data['idPaquete']});
      });
    }
    */
  }
/*
  void _checkIosRedirect() {
    Uri uri = Uri.base;
    print("🌐 URL actual (iOS Web): $uri");
    print("🌐 URL actual (postMessage): ${html.window.location.href}");
      Navigator.pushReplacementNamed(
        context,
        '/pantallaOk',
        arguments: {
          'dato': uri.queryParameters['dato'],
          'token': uri.queryParameters['token'],
          'idCliente': uri.queryParameters['idCliente'],
          'idPaquete': uri.queryParameters['idPaquete'],
        },
      );
  }
*/
  @override
  void dispose() {
    _messageSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Completando Pago Seguro"),
      ),
      body: HtmlElementView(
        viewType: _viewType,
      ),
    );
  }
}

class ResultadoScreen extends StatelessWidget {
  final String urlFinal;

  const ResultadoScreen({super.key, required this.urlFinal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resultado del Pago"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Se capturó la siguiente URL de redirección:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SelectableText(
                urlFinal, // Muestra la URL
                style: const TextStyle(fontSize: 16, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // Aquí puedes poner la lógica para procesar la URL
                  // y luego quizás regresar a la pantalla de inicio.
                  Navigator.of(context).pop();
                },
                child: const Text("Finalizar"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
 */