import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ConexionService {static final ConexionService _instancia = ConexionService._internal();
factory ConexionService() => _instancia;
ConexionService._internal();

final _controller = StreamController<bool>.broadcast();
Stream<bool> get stream => _controller.stream;

void inicializar() {
  Connectivity().onConnectivityChanged.listen((estado) async {
    final conectado = await _verificarInternetReal();
    _controller.sink.add(conectado);

    if (!conectado) {
      Fluttertoast.showToast(
        msg: "Ups… la conexión se ha perdido. Revisa tu red y vuelve a intentarlo.",
        gravity: ToastGravity.CENTER,
        toastLength: Toast.LENGTH_LONG,
      );
    } else {
      Fluttertoast.showToast(
        msg: "Conexión recuperada",
        gravity: ToastGravity.CENTER,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  });
}

Future<bool> _verificarInternetReal() async {
  try {
    final result = await InternetAddress.lookup('google.com')
        .timeout(const Duration(seconds: 2));
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } catch (_) {
    return false;
  }
}

Future<bool> hayInternet() async => await _verificarInternetReal();

void dispose() => _controller.close();
}
