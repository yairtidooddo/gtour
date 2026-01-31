import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import 'conexion_service.dart';

class CustomHttpClient {
  static http.Client? _client;

  static Future<http.Client> createClient() async {
    if (_client != null) return _client!;

    http.Client baseClient;

    // 👉 Web: no soporta certificados ni dart:io
    if (kIsWeb) {
      print("🌐 Web detectado → usando http.Client()");
      return baseClient = http.Client();
    } else {
      // 👉 Móvil/Desktop: intentar certificados
      try {
        final ssl = await rootBundle.load('assets/certs/fullchain.pem');
        print("📌 Certificado cargado (${ssl.lengthInBytes} bytes)");

        final io = _Io();

        final ctx = io.newContext();
        ctx.setTrustedCertificatesBytes(ssl.buffer.asUint8List());

        final httpClient = io.newHttpClient(ctx);

        httpClient.badCertificateCallback = (cert, host, port) {
          const allowed = {
            "service.grantour.app",
            "dev_service.grantour.app",
            "service.dooddo.com",
          };
          return allowed.contains(host);
        };

        baseClient = IOClient(httpClient);
      } catch (e) {
        print("⚠️ No se pudieron usar certificados → usando http.Client(): $e");
        baseClient = http.Client();
      }
    }
    _client = _WrappedClient(baseClient);

    return _client!;
  }
}

class _WrappedClient extends http.BaseClient {
  final http.Client _inner;

  _WrappedClient(this._inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final conectado = await ConexionService().hayInternet();
    if (!conectado) {
      Fluttertoast.showToast(
        msg: "Ups… la conexión se ha perdido. Revisa tu red y vuelve a intentarlo.",
        gravity: ToastGravity.CENTER,
        toastLength: Toast.LENGTH_LONG,
      );
    }

    return _inner.send(request);
  }
}

class _Io {
  SecurityContext newContext() => SecurityContext(withTrustedRoots: true);
  HttpClient newHttpClient(SecurityContext ctx) => HttpClient(context: ctx);
}

/*
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/io_client.dart';

class CustomHttpClient {
  static IOClient? _client;

  static Future<IOClient> createClient() async {
    if (_client != null) return _client!;

    try {
      final sslCert = await rootBundle.load('assets/certs/fullchain.pem');
      print("📌 Certificado cargado (${sslCert.lengthInBytes} bytes)");

      final SecurityContext context = SecurityContext(withTrustedRoots: true);
      context.setTrustedCertificatesBytes(sslCert.buffer.asUint8List());

      final HttpClient httpClient = HttpClient(context: context);

      httpClient.badCertificateCallback = (X509Certificate cert, String host, int port) {
        const allowedHosts = {
          "service.grantour.app",
          "grantour.app",
          "devservice.grantour.app",
        };

        print("🔍 Validando certificado para host: $host");
        return allowedHosts.contains(host);
      };

      _client = IOClient(httpClient);
      return _client!;
    } catch (e) {
      print("❌ Error cargando certificado: $e");
      rethrow;
    }
  }
}
*/
