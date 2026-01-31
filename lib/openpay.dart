import 'package:flutter/material.dart';
import 'popups.dart';
import 'dart:async';
import 'package:openpay_bbva/openpay_bbva.dart';
import 'package:provider/provider.dart';
import 'apis_conecction.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'auth_provider.dart';

class LlenadoOpenPay extends StatefulWidget {
  const LlenadoOpenPay({super.key});

  @override
  State<LlenadoOpenPay> createState() => _LLenadoOpenPay();
}

class _LLenadoOpenPay extends State<LlenadoOpenPay> {
  String _deviceID = '';
  String _token = '';
  List<String> datosText = [];
  List<String> infoPayments = [];
  List<String> datos = [];
  String? redirectUrl;
  bool _hasRedirected = false;
  bool _isLoading = false;
  String idCliente = '';
  int idPaquete = 0;
  String tipoCambio = '';
  String tokenTarjetaGuardada = '';

  final openpay = OpenpayBBVA(merchantId: "muaqlej12jfekscdterk", publicApiKey: "pk_99fb81e531f448dfb7cfee31196df8ac", productionMode: true, country: Country.MX); // PRODUCCION
  //final openpay = OpenpayBBVA(merchantId: "mhb0x8rl6kujusoacjz", publicApiKey: "pk_1abbee5fc340425e8d51fd2c57f61561", productionMode: false, country: Country.MX); // Pruebas
  //final openpay = OpenpayBBVA(merchantId: "mhb0x8rl6kujusoacjzg", publicApiKey: "pk_1abbee5fc340425e8d51fd2c57f61561", productionMode: false, country: Country.MX);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    datosText = arguments['datosText'];
    idCliente = arguments['idCliente'];
    idPaquete = arguments['idPaquete'];
    infoPayments = arguments['infoPayments'];
    tipoCambio = arguments['tipoCambio'];
    datos = arguments['datos'];
    tokenTarjetaGuardada = arguments['tokenTarjetaGuardada'];
    initDeviceSession();
    if(tokenTarjetaGuardada.isEmpty){
      initCardToken();
    }

  }

  Future<void> initDeviceSession() async {
    setState(() {
      _isLoading = true;
    });
    String deviceID;
    try {
      deviceID = await openpay.getDeviceID() ?? 'Error getting the device session id';
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      rethrow;
    }

    setState(() {
      // THIS IS WHERE THE ID IS STORED
      _deviceID = deviceID;
      print('Device ID : $_deviceID');
      print('Token : $tokenTarjetaGuardada');
      if(tokenTarjetaGuardada.isNotEmpty){
        tarjetasGuardadas();
      }
    });
  }

  Future<void> initCardToken() async {
    setState(() {
      _isLoading = true;
    });
    String token;
    try {
      token = await openpay.getCardToken(CardInformation(holderName: datosText[0], cardNumber: datosText[1], expirationYear: datosText[2], expirationMonth: datosText[3], cvv2: datosText[4]));
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      rethrow;
    }

    setState(() {
      // THIS IS WHERE THE TOKEN IS STORED
      _token = token;
      print('Card Token: $_token\n');
      apiDooddo();
    });
  }

  Future<void> apiDooddo() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (_hasRedirected) return;

    if (infoPayments[3] != '2') {
      try {
        final response = await OpenPayAPI().openpayapi(auth.token, int.parse(infoPayments[0]), infoPayments[1], double.parse(datosText[5]), _token, _deviceID);
        //final response = await OpenPayAPI().openpayapi(auth.token, infoPayments[1], 1, _token, _deviceID);
        print(response);

        redirectUrl = response['urlRedirect'];
        _hasRedirected = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewPage(url: redirectUrl!, idCliente: idCliente, idPaquete: idPaquete, tipoCambio: tipoCambio, datos: datos),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        rethrow;
      }
    } else {
      try {
        final response = await MSI().msi(auth.token, int.parse(infoPayments[0]), infoPayments[1], double.parse(datosText[5]), _token, _deviceID, int.parse(infoPayments[4]));
        print(response);

        redirectUrl = response['urlRedirect'];
        _hasRedirected = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewPage(url: redirectUrl!, idCliente: idCliente, idPaquete: idPaquete, tipoCambio: tipoCambio, datos: datos),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        rethrow;
      }
    }
  }

  Future<void> tarjetasGuardadas() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (_hasRedirected) return;
    setState(() {
      _isLoading = true;
    });

    if (infoPayments[3] != '2') {
      try {
        final response = await OpenPayTarjetasGuardadasAPI().openpaytarjetasguardadasapi(auth.token, int.parse(infoPayments[0]), infoPayments[1], double.parse(datosText[5]), tokenTarjetaGuardada, _deviceID);
        print(response);

        redirectUrl = response['urlRedirect'];
        _hasRedirected = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewPage(url: redirectUrl!, idCliente: idCliente, idPaquete: idPaquete, tipoCambio: tipoCambio, datos: datos),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        rethrow;
      }
    } else {
      try {
        final response = await MSITarjetasGuardadas().msitarjetasguardadas(auth.token, int.parse(infoPayments[0]), infoPayments[1], double.parse(datosText[5]), tokenTarjetaGuardada, _deviceID, int.parse(infoPayments[4]));
        print(response);

        redirectUrl = response['urlRedirect'];
        _hasRedirected = true;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewPage(url: redirectUrl!, idCliente: idCliente, idPaquete: idPaquete, tipoCambio: tipoCambio, datos: datos),
          ),
        );
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        rethrow;
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(child: _isLoading ? Image.asset('assets/images/nocerrar.gif', fit: BoxFit.cover) : const Text("Proceso Erroneo")),
    );
  }
}

class WebViewPage extends StatefulWidget {
  final String url;
  final String idCliente;
  final int idPaquete;
  final String tipoCambio;
  final List<String> datos;
  const WebViewPage({super.key, required this.url, required this.idCliente, required this.idPaquete, required this.tipoCambio, required this.datos});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  @override
  void initState() {
    super.initState();
  }

  String obtenerDatos(String url) {
    if (url.contains('validar')) {
      String parteDespuesDeValidar = url.split('validar/').last;
      List<String> partesPrincipales = parteDespuesDeValidar.split('?');
      String rutaSinQuery = partesPrincipales[0]; // ej. "60/65/1230/661.35/506"
      String idQuery = '';
      if (partesPrincipales.length > 1) {
        var params = partesPrincipales[1].split('=');
        if (params.length > 1) {
          idQuery = params[1];
        }
      }
      List<String> partes = rutaSinQuery.split('/').where((e) => e.isNotEmpty).toList();
      if (partes.length > 2) {
        partes = partes.sublist(2);
      }
      if (idQuery.isNotEmpty) {
        partes.add(idQuery);
      }
      return partes.toString();
      /*
      var partes = url.split('validar/').last.split('/');
      var partesid = url.split('?').last.split('=');

      if (partes.length > 3) {
        List<String> union = [];
        union.add(partes[2]);
        String valor = partes[3];
        int index = valor.indexOf('?');
        if (index != -1) {
          union.add(valor.substring(0, index));
        }
        union.add(partesid[1]);
        return union.toString();
        }
       */
    }
    return 'No se encontró el tercer dato después de "validar"';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.pop(context);
          },
        ),
        title: Text("Redireccionando..."),
      ),
      body: WebViewWidget(
        controller: WebViewController()
          ..loadRequest(Uri.parse(widget.url))
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (String url) {
                print('Cargando página: $url');
                if (url.contains("dooddo//pago")) {
                  print('Redirigiendo a la URL final: $url');
                }
              },
              onPageFinished: (String url) {
                print('Página cargada: $url');

                String tercerDato = obtenerDatos(url);
                print('Tercer dato después de "validar": $tercerDato');
              },
              onWebResourceError: (WebResourceError error) {
                print('URL: ${error.url}');

                String tercerDato = obtenerDatos(error.url!);
                print('Tercer dato después de "validar": $tercerDato');

                if (tercerDato.isNotEmpty) {
                  print(tercerDato);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PantallaOk(dato: tercerDato, idCliente: widget.idCliente, idPaquete: widget.idPaquete, tipoCambio: widget.tipoCambio, datos: widget.datos),
                    ),
                  );
                }
              },
            ),
          ),
      ),
    );
  }
}

class PantallaOk extends StatefulWidget {
  final String dato;
  final String idCliente;
  final int idPaquete;
  final String tipoCambio;
  final List<String> datos;
  const PantallaOk({super.key, required this.dato, required this.idCliente, required this.idPaquete, required this.tipoCambio, required this.datos});

  @override
  State<PantallaOk> createState() => _PantallaOk();
}

class _PantallaOk extends State<PantallaOk> {
  bool _isLoading = false;
  List<String> datosSeparados = [];
  @override
  void initState() {
    super.initState();
    String datoSinCorchetes = widget.dato.replaceAll('[', '').replaceAll(']', '').trim();
    datosSeparados = datoSinCorchetes.split(',').map((e) => e.trim()).toList();
    intapi();
  }

  Future<void> intapi() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
    });
    try {
      if (datosSeparados.length == 3) {
        print(datosSeparados);
        /*
        final response = await ValidarOpenPay().validaropenpay(auth.token, datosSeparados[2]);
        String claveRastreo = "OP_${response['authorization']}";
        if (response.containsValue('completed')) {
          print('Ejecutar el otro api');

          final datoCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
          final response2 = await ValidacionApiMSI().validacionapimsi(auth.token, ,int.parse(datoCliente[6]), double.parse(datosSeparados[1]), double.parse(widget.tipoCambio), claveRastreo, datosSeparados[0]);

          print(response2);
          showDialog(
            context: context,
            builder: (context) => PopUpPagoExitoso(idPaquete: widget.idPaquete, datos: widget.datos),
          );
          setState(() {
            _isLoading = false;
          });
        } else {
          print('No se ejecuto la api de ValidarOpenPay');
          setState(() {
            _isLoading = false;
          });
          showDialog(
            context: context,
            builder: (context) => PopUpPagoErroneo(idPaquete: widget.idPaquete, datos: widget.datos),
          );
        }
        */
      } else if (datosSeparados.length == 4) {
        final response = await ValidarOpenPay().validaropenpay(auth.token, datosSeparados[3]);
        print(response);
        String claveRastreo = "OP_${response['authorization']}";
        if (response.containsValue('completed')) {
          print('Ejecutar el otro api');
          final datoCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
          final response2 = await ValidacionApiMSI().validacionapimsi(auth.token, int.parse(datosSeparados[2]), int.parse(datoCliente[6]), double.parse(datosSeparados[1]), double.parse(widget.tipoCambio), claveRastreo, datosSeparados[0]);
          print(response2);
          showDialog(
            context: context,
            builder: (context) => PopUpPagoExitoso(idPaquete: widget.idPaquete, datos: widget.datos),
          );
          setState(() {
            _isLoading = false;
          });
        } else {
          print('No se ejecuto la api de ValidarOpenPay');
          setState(() {
            _isLoading = false;
          });
          showDialog(
            context: context,
            builder: (context) => PopUpPagoErroneo(idPaquete: widget.idPaquete, datos: widget.datos),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Abonar")),
      body: Center(child: _isLoading ? Image.asset('assets/images/nocerrar.gif', fit: BoxFit.cover) : Container()),
    );
  }
}
