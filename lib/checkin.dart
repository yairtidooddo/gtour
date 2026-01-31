import 'dart:async';
import 'package:flutter/material.dart';
import 'popups.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'endDrawer.dart';
import 'mixpanel_service.dart';

class Checkin extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> pasajeros;
  final String idPaquete;
  final String tC;
  const Checkin({super.key, required this.datos, required this.pasajeros, required this.idPaquete, required this.tC});
  @override
  State<Checkin> createState() => _Checkin();
}

class _Checkin extends State<Checkin> {
  bool isChecked = false;

  @override
  Widget build(BuildContext context) {
    print(widget.datos);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Check-in",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),
              */
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Check-in", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.datos[0],
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(text: 'Fecha de Salida: '),
                            TextSpan(
                              text: DateFormat("d 'de' MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1])),
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(text: 'N. de pasajeros: '),
                            TextSpan(
                              text: '${widget.datos[2]} pasajeros',
                              //text: 'pasajeros', //
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: '¡IMPORTANTE!',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFFFF8027), fontSize: 25),
                  ),
                  TextSpan(
                    text: '\nRegistra los datos de las personas con las que viajas.',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            Text('Toma en cuenta lo siguiente:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: '\n• ',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: 'Recuerda que este proceso de check-in ', style: TextStyle(fontSize: 15.5)),
                  TextSpan(
                    text: 'no es ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
                  ),
                  TextSpan(text: 'el mismo check-in que realizarás con la aerolínea.', style: TextStyle(fontSize: 15.5)),
                  TextSpan(
                    text: '\n\n• ',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: 'Confirmo que los datos ingresados aquí son reales y sirven para gestionar mi viaje.', style: TextStyle(fontSize: 15.5)),
                ],
              ),
            ),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Checkbox(
                  value: isChecked,
                  onChanged: (bool? value) {
                    setState(() {
                      isChecked = value ?? false;
                    });
                  },
                ),
                Text("Confirmo que he leído..."),
              ],
            ),
            SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                ),
                onPressed: isChecked
                    ? () {
                        //Navigator.push(context, MaterialPageRoute(builder: (context) => FormularioCheckin(datos: widget.datos, pasajeros: widget.pasajeros)));
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FormularioCheckin(datos: widget.datos, pasajeros: widget.pasajeros, idPaquete: widget.idPaquete, tC: widget.tC),
                          ),
                        );
                      }
                    : null,
                child: const Text(
                  "Registrar datos",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FormularioCheckin extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> pasajeros;
  final String idPaquete;
  final String tC;
  const FormularioCheckin({super.key, required this.datos, required this.pasajeros, required this.idPaquete, required this.tC});

  @override
  State<FormularioCheckin> createState() => _FormularioCheckin();
}

class _FormularioCheckin extends State<FormularioCheckin> {
  int? expandedIndex;
  late List<List<String>> pasajerosLocales;

  @override
  void initState() {
    super.initState();
    pasajerosLocales = List.from(widget.pasajeros);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(context: context, builder: (context) => CheckInPop());
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            bool hayPendiente = pasajerosLocales.any((p) => p[2] == 'false');
            if (hayPendiente) {
              showDialog(context: context, builder: (context) => PopCheckInPendientes());
            } else {
              Navigator.pop(context);
              Navigator.pop(context);
            }
          },
        ),
        title: Row(
          children: [
            Text(
              "Check-in",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),
              */
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Check-in", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.datos[0],
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(text: 'Fecha de Salida: '),
                            TextSpan(
                              text: DateFormat("d 'de' MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1])),
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(text: 'N. de pasajeros: '),
                            TextSpan(
                              text: '${widget.datos[2]} pasajeros',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 30),
            Text('Pasajeros', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                itemCount: pasajerosLocales.length,
                itemBuilder: (context, index) {
                  final isExpanded = expandedIndex == index;
                  final bloqueado = (pasajerosLocales[index][2] == 'true') || (index != 0 && !(pasajerosLocales[index - 1][2] == 'true' || pasajerosLocales[index - 1].length > 3));
                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      //border: isExpanded ? null : Border.all(color: Color(0xFFFF8027), width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: <Widget>[
                        GestureDetector(
                          onTap: () {
                            bool puedeExpandir = false;
                            if (index == 0) {
                              if (pasajerosLocales[0][2] == 'false' && pasajerosLocales[0].length > 3) {
                                puedeExpandir = true;
                              }
                              if (pasajerosLocales[0][2] == 'false') {
                                puedeExpandir = true;
                              }
                            } else {
                              final anterior = pasajerosLocales[index - 1];

                              if (anterior[2] == 'true' || (anterior[2] == 'false' && anterior.length > 3)) {
                                puedeExpandir = true;
                              }
                            }
                            if (puedeExpandir) {
                              setState(() {
                                expandedIndex = (expandedIndex == index) ? null : index;
                              });
                            }
                            /*
                            else {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Completa el pasajero anterior antes de continuar'), backgroundColor: Colors.orange));
                            }
                            */
                            /*
                            setState(() {
                              expandedIndex = isExpanded ? null : index;
                            });
                            */
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isExpanded ? Color(0xFFFF8027) : Colors.white,
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(isExpanded ? 10 : 10), bottomRight: Radius.circular(isExpanded ? 10 : 10)),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    pasajerosLocales[index][1],
                                    style: TextStyle(
                                      color: isExpanded
                                          ? Colors.white
                                          : bloqueado
                                              ? Colors.grey
                                              : Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                (pasajerosLocales[index][2] == 'false')
                                    ? Icon(
                                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        color: isExpanded
                                            ? Colors.white
                                            : bloqueado
                                                ? Colors.grey
                                                : Colors.black,
                                        size: 30,
                                      )
                                    : Image.asset('assets/images/checkgreen.png', width: 30, height: 30),
                                if (pasajerosLocales[index][2] == 'false' && pasajerosLocales[index].length > 3) SizedBox(width: 5),
                                if (pasajerosLocales[index][2] == 'false' && pasajerosLocales[index].length > 3) Image.asset('assets/images/checknaranja.png', width: 30, height: 30),
                              ],
                            ),
                          ),
                        ),
                        if (isExpanded)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (pasajerosLocales[index][2] == 'false' && pasajerosLocales[index].length > 3) SizedBox(height: 20),
                              if (pasajerosLocales[index][2] == 'false' && pasajerosLocales[index].length > 3)
                                Column(
                                  //mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(pasajerosLocales[index][4], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                                    SizedBox(height: 10),
                                    Text('Fecha de nacimiento', style: TextStyle(fontSize: 16)),
                                    Text(pasajerosLocales[index][5], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    SizedBox(height: 10),
                                    Row(
                                      children: <Widget>[
                                        Text('N° de pasaporte', style: TextStyle(fontSize: 16)),
                                        SizedBox(width: 20),
                                        Text('Vigencia', style: TextStyle(fontSize: 16)),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Text(
                                              'Pendiente',
                                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0XFFFF8027)),
                                            ),
                                            SizedBox(width: 60),
                                            Text(
                                              'Pendiente',
                                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0XFFFF8027)),
                                            ),
                                          ],
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            showDialog(context: context, builder: (context) => PopCheckInVigenciaPasaporte());
                                          },
                                          icon: Icon(Icons.help_outline_sharp, color: Color(0XFFFF8027), size: 30),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              Padding(
                                padding: EdgeInsets.only(left: 10, right: 10, top: 20),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0XFFEFEAE4),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                  ),
                                  onPressed: () async {
                                    print(pasajerosLocales[index]);
                                    List<String> pasajerosDatos = pasajerosLocales[index];
                                    print(pasajerosDatos);
                                    final opciones = await OpcionesEscaneo().opcionesescaneo(auth.token);
                                    print(opciones);
                                    final pasaporte = await EscanearPasaporte().escanearpasaporte(auth.token, int.parse(widget.datos[7]));
                                    String url = pasaporte['url'];
                                    String uuid = pasaporte['uuid'];
                                    print(url);
                                    print(uuid);
                                    final resultado = await Navigator.push(context, MaterialPageRoute(builder: (context) => WebViewPage(url: url, pasajerosDatos: pasajerosDatos, datos: widget.datos)));
                                    if (resultado != null) {
                                      setState(() {
                                        pasajerosLocales.clear();
                                        pasajerosLocales = List.from(resultado);
                                        expandedIndex = null;
                                      });
                                      bool datosPendiente = pasajerosLocales.any((p) => p.length > 3 && p[2] == 'false');
                                      bool datosCompletos = pasajerosLocales.every((p) => p[2] == 'true');
                                      if (widget.datos[8] == 'true') {
                                        if (datosPendiente) {
                                          showDialog(context: context, builder: (context) => PopCheckInDatosPendientes());
                                        } else if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      } else {
                                        if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      }
                                      print("✅ El flujo web terminó y volvió a la app");
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Image.asset('assets/images/passport.png', height: 32),
                                          SizedBox(width: 10),
                                          Text(
                                            'Escanea tu pasaporte',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF4D5C67)),
                                          ),
                                        ],
                                      ),
                                      Icon(Icons.add_circle_outlined, color: Color(0XFFFF8027), size: 30),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 10, right: 10, top: 20),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0XFFEFEAE4),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                  ),
                                  onPressed: () async {
                                    print(widget.datos[7]);
                                    print(pasajerosLocales[index]);
                                    List<String> pasajerosDatos = pasajerosLocales[index];
                                    print(pasajerosDatos);
                                    final opciones = await OpcionesEscaneo().opcionesescaneo(auth.token);
                                    print(opciones);
                                    final ine = await EscanearINE().escanearine(auth.token, int.parse(widget.datos[7]));
                                    String url = ine['url'];
                                    String uuid = ine['uuid'];
                                    print(url);
                                    print(uuid);

                                    final resultado = await Navigator.push(context, MaterialPageRoute(builder: (context) => WebViewPage(url: url, pasajerosDatos: pasajerosDatos, datos: widget.datos)));
                                    if (resultado != null) {
                                      setState(() {
                                        pasajerosLocales.clear();
                                        pasajerosLocales = List.from(resultado);
                                        expandedIndex = null;
                                      });
                                      bool datosPendiente = pasajerosLocales.any((p) => p.length > 3 && p[2] == 'false');
                                      bool datosCompletos = pasajerosLocales.every((p) => p[2] == 'true');
                                      if (widget.datos[8] == 'true') {
                                        if (datosPendiente) {
                                          showDialog(context: context, builder: (context) => PopCheckInDatosPendientes());
                                        } else if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      } else {
                                        if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      }
                                      print("✅ El flujo web terminó y volvió a la app");
                                    }
                                    //Navigator.push(context, MaterialPageRoute(builder: (context) => WebViewPage(url: url)));
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Image.asset('assets/images/ID.png', height: 22),
                                          SizedBox(width: 10),
                                          Text(
                                            'Escanea tu INE',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF4D5C67)),
                                          ),
                                        ],
                                      ),
                                      Icon(Icons.add_circle_outlined, color: Color(0XFFFF8027), size: 30),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 10, right: 10, top: 20),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0XFFEFEAE4),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                                  ),
                                  onPressed: () async {
                                    print(pasajerosLocales[index]);
                                    List<String> pasajerosDatos = pasajerosLocales[index];
                                    print(pasajerosDatos);
                                    final resultado = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => Eleccion(datos: widget.datos, pasajerosDatos: pasajerosDatos),
                                      ),
                                    );
                                    if (resultado != null) {
                                      setState(() {
                                        pasajerosLocales.clear();
                                        pasajerosLocales = List.from(resultado);
                                        expandedIndex = null;
                                      });
                                      bool datosPendiente = pasajerosLocales.any((p) => p.length > 3 && p[2] == 'false');
                                      bool datosCompletos = pasajerosLocales.every((p) => p[2] == 'true');
                                      if (widget.datos[8] == 'true') {
                                        if (datosPendiente) {
                                          showDialog(context: context, builder: (context) => PopCheckInDatosPendientes());
                                        } else if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      } else {
                                        if (datosCompletos) {
                                          showDialog(context: context, builder: (context) => PopCheckInCompleto());
                                        }
                                      }
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Image.asset('assets/images/datos.png', height: 22),
                                          SizedBox(width: 10),
                                          Text(
                                            'Escribe tus datos',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF4D5C67)),
                                          ),
                                        ],
                                      ),
                                      Icon(Icons.add_circle_outlined, color: Color(0XFFFF8027), size: 30),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WebViewPage extends StatefulWidget {
  final String url;
  final List<String> pasajerosDatos;
  final List<String> datos;
  const WebViewPage({super.key, required this.url, required this.pasajerosDatos, required this.datos});
  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    requestPermissions();
    initWebView();
  }

  Future<void> requestPermissions() async {
    await [Permission.camera, Permission.microphone].request();
  }

  void initWebView() {
    late final PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(allowsInlineMediaPlayback: true, mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{});
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            print('Página cargada: $url');
          },
          onNavigationRequest: (NavigationRequest request) {
            print('Navegando a: ${request.url}');
            if (request.url.startsWith("grantour://checkin/ok/")) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EscaneoDocumentos(
                    url: request.url,
                    pasajerosDatos: widget.pasajerosDatos,
                    datos: widget.datos,
                  ),
                ),
              );
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (controller.platform as AndroidWebViewController)
        ..setMediaPlaybackRequiresUserGesture(false)
        ..setOnPlatformPermissionRequest((request) {
          //debugPrint('requesting permissions for ${request.types.map((WebViewPermissionResourceType type) => type.name)}',);
          request.grant();
        });
    }

    _controller = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escaneo')),
      body: WebViewWidget(controller: _controller),
    );
  }
}

class EscaneoDocumentos extends StatefulWidget {
  final String url;
  final List<String> pasajerosDatos;
  final List<String> datos;
  const EscaneoDocumentos({super.key, required this.url, required this.pasajerosDatos, required this.datos});
  @override
  State<EscaneoDocumentos> createState() => _EscaneoDocumentos();
}

class _EscaneoDocumentos extends State<EscaneoDocumentos> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    ingresarDatos();
  }

  Future<void> ingresarDatos() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      _isLoading = true;
    });
    try {
      print(widget.url);
      print(widget.pasajerosDatos);
      final url = widget.url;
      final regex = RegExp(r'ok/(.+)$');
      final match = regex.firstMatch(url);
      final resultado = match?.group(1);
      print(resultado);
      final obtenerDatos = await DatosEscaneados().datosescaneados(auth.token, resultado!);
      print(obtenerDatos);

      final String? mensaje = obtenerDatos['Message'] as String?;
      if (mensaje != null && mensaje.contains("La calidad  de tu foto")) {
        showDialog(
          context: context,
          builder: (_) => PopUpDatosErroneos(),
        );
      } else if (obtenerDatos.containsKey('pasajero') && obtenerDatos['pasajero'] != null) {
        int idPasajero;
        if (widget.pasajerosDatos.length <= 3) {
          idPasajero = 0;
        } else {
          idPasajero = int.parse(widget.pasajerosDatos[3]);
        }
        final idCuenta = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
        print(idCuenta[6]);
        String pasaporte = obtenerDatos['pasajero']?['documento']?['NumeroPasaporte']?.toString() ?? '';
        String vigencia  = obtenerDatos['pasajero']?['documento']?['FechaVencimiento']?.toString() ?? '';
        final pasajero = await AgregarPasajeroCheck().agregarpasajerocheck(
            auth.token,
            idPasajero,
            int.parse(widget.datos[7]),
            int.parse(idCuenta[6]),
            widget.pasajerosDatos[0],
            obtenerDatos['pasajero']['Nombre'],
            obtenerDatos['pasajero']['ApellidoPaterno'],
            obtenerDatos['pasajero']['ApellidoMaterno'],
            obtenerDatos['pasajero']['Nacionalidad'],
            bool.parse(widget.datos[8]),
            obtenerDatos['pasajero']['FechaNacimiento'],
            pasaporte, //obtenerDatos['pasajero']['documento']['NumeroPasaporte'],
            vigencia //obtenerDatos['pasajero']['documento']['FechaVencimiento'],
            );
        print(pasajero);
        if (pasajero is int) {
          if (widget.datos[8] == 'true') {
            if (pasaporte == '') {
              final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
              print(checkin);
              Navigator.pop(context, checkin);
              Navigator.pop(context, checkin);
            } else if (pasaporte != '' && obtenerDatos["mensaje"].toString() == 'Documento Expirado') {
              final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
              print(checkin);
              Navigator.pop(context, checkin);
              Navigator.pop(context, checkin);
            } else if (pasaporte != '') {
              final checkinrealizado = await ConfirmarDatosCheckin().confirmardatoscheckin(auth.token, pasajero);
              print(checkinrealizado);
              final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
              print(checkin);
              Navigator.pop(context, checkin);
              Navigator.pop(context, checkin);
            }
          } else {
            final checkinrealizado = await ConfirmarDatosCheckin().confirmardatoscheckin(auth.token, pasajero);
            print(checkinrealizado);
            final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
            print(checkin);
            Navigator.pop(context, checkin);
            Navigator.pop(context, checkin);
          }
          /*
          if (obtenerDatos["mensaje"].toString() == 'Documento Expirado') {
            final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
            print(checkin);
            Navigator.pop(context, checkin);
            Navigator.pop(context, checkin);
          } else if (widget.datos[8] == 'true' && pasaporte != '') {
            final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
            print(checkin);
            Navigator.pop(context, checkin);
            Navigator.pop(context, checkin);
          } else {}
          */
        } else {
          showDialog(
            context: context,
            builder: (_) => PopUpDatosErroneos(),
          );
        }
      } else {
        showDialog(
          context: context,
          builder: (_) => PopUpDatosErroneos(),
        );
      }
    } catch (e) {
      setState(() {
        //_isLoading = false;
      });
      rethrow;
    } finally {
      setState(() {
        //_isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _isLoading ? Image.asset('assets/images/cargando_info.gif', fit: BoxFit.cover) : Container()),
    );
  }
}

class Eleccion extends StatefulWidget {
  final List<String> datos;
  final List<String> pasajerosDatos;
  const Eleccion({super.key, required this.datos, required this.pasajerosDatos});
  @override
  State<Eleccion> createState() => _Eleccion();
}

class _Eleccion extends State<Eleccion> {
  int? selectedOption;

  @override
  Widget build(BuildContext context) {
    Widget buildOptionCard(String text, int value) {
      bool isSelected = selectedOption == value;

      return SizedBox(
        width: 150,
        height: 65,
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                selectedOption = value;
              });
            },
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? Colors.green : Colors.transparent,
                      border: Border.all(color: isSelected ? Colors.green : Colors.grey, width: 2),
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 16, fontWeight: FontWeight.bold) : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Check-in",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),
              */

              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Check-in", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      //endDrawer: EndDrawer(tC: widget.tC),
      body: Padding(
        padding: const EdgeInsets.only(left: 15, right: 15, top: 15),
        child: Column(
          children: <Widget>[
            const Text('¿Qué identificación usarás para capturar la información?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
            const SizedBox(height: 50),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [buildOptionCard('Pasaporte', 1), buildOptionCard('INE', 2)]),
            const SizedBox(height: 100),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFFF8027),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: selectedOption != null
                  ? () {
                      print(selectedOption);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => IngresarDatos(datos: widget.datos, opcion: selectedOption.toString(), pasajerosDatos: widget.pasajerosDatos),
                        ),
                      );
                    }
                  : null, // Desactivado si no hay selección
              child: const Text(
                'Siguiente',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IngresarDatos extends StatefulWidget {
  final List<String> datos;
  final List<String> pasajerosDatos;
  final String opcion;
  //final String nomPasajero;
  //const IngresarDatos({super.key, required this.nomPasajero});
  const IngresarDatos({super.key, required this.datos, required this.opcion, required this.pasajerosDatos});

  @override
  State<IngresarDatos> createState() => _IngresarDatos();
}

class _IngresarDatos extends State<IngresarDatos> {
  DateTime? _selectedDate;
  DateTime? _passportExpiryDate;
  bool isChecked = false;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _passportExpiryController = TextEditingController();
  final TextEditingController nombre = TextEditingController();
  final TextEditingController apellidoP = TextEditingController();
  final TextEditingController apellidoM = TextEditingController();
  final TextEditingController pasaporte = TextEditingController();

  Future<void> _selectDate(BuildContext context, bool isExpiryDate) async {
    DateTime initialDate = DateTime.now();
    DateTime firstDate = DateTime(1900);
    DateTime lastDate = DateTime.now();

    if (isExpiryDate) {
      firstDate = DateTime.now();
      lastDate = DateTime(2100);
    }

    final DateTime? picked = await showDatePicker(context: context, initialDate: isExpiryDate ? _passportExpiryDate ?? initialDate : _selectedDate ?? initialDate, firstDate: firstDate, lastDate: lastDate);

    if (picked != null) {
      setState(() {
        if (isExpiryDate) {
          _passportExpiryDate = picked;
          _passportExpiryController.text = DateFormat('dd/MM/yyyy', 'es').format(_passportExpiryDate!);
        } else {
          _selectedDate = picked;
          _dateController.text = DateFormat('dd/MM/yyyy', 'es').format(_selectedDate!);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Check-in",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),*/
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Check-in", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      //endDrawer: EndDrawer(tC:  ),
      body: Padding(
        padding: EdgeInsets.only(left: 15, right: 15, top: 15),
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                //Text(widget.nomPasajero, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Nombre(s)'),
                SizedBox(height: 5),
                CampoTextoValidado(controller: nombre, hintText: 'Nombre'),
                SizedBox(height: 15),
                Text('Apellido Paterno'),
                SizedBox(height: 5),
                CampoTextoValidado(controller: apellidoP, hintText: 'Nombre'),
                SizedBox(height: 15),
                Text('Apellido Materno'),
                SizedBox(height: 5),
                CampoTextoValidado(controller: apellidoM, hintText: 'Nombre'),
                SizedBox(height: 15),
                Text('Fecha de Nacimiento'),
                SizedBox(height: 5),
                CampoFecha(controller: _dateController, onTap: () => _selectDate(context, false), fechaSeleccionada: _selectedDate != null),
                SizedBox(height: 15),
                Text('Número de pasaporte'),
                SizedBox(height: 5),
                CampoTextoValidado(controller: pasaporte, hintText: 'Nombre'),
                SizedBox(height: 15),
                Text('Fecha de vencimiento'),
                SizedBox(height: 5),
                CampoFecha(controller: _passportExpiryController, onTap: () => _selectDate(context, true), fechaSeleccionada: _passportExpiryDate != null),
                SizedBox(height: 25),
                if (widget.opcion == '2' && widget.datos[8] == 'true')
                  Row(
                    children: <Widget>[
                      Checkbox(
                        value: isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            isChecked = value ?? false;
                          });
                        },
                      ),
                      Expanded(child: Text("Confirmo que no estoy dando de alta mi pasaporte y me comprometo a subirlo después ")),
                    ],
                  ),
                SizedBox(height: 25),
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0XFFFF8027),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                    ),
                    onPressed: (widget.opcion == '1')
                        ? (nombre.text.trim().isNotEmpty &&
                                apellidoP.text.trim().isNotEmpty &&
                                apellidoM.text.trim().isNotEmpty &&
                                pasaporte.text.trim().isNotEmpty &&
                                _dateController.text.trim().isNotEmpty &&
                                _passportExpiryController.text.trim().isNotEmpty)
                            ? () async {
                                print(_dateController.text.trim());
                                final formatterEntrada = DateFormat('dd/MM/yyyy');
                                final fechaNac = formatterEntrada.parse(_dateController.text.trim());
                                final fechaVenc = formatterEntrada.parse(_passportExpiryController.text.trim());
                                int idPasajero;
                                if (widget.pasajerosDatos.length <= 3) {
                                  idPasajero = 0;
                                } else {
                                  idPasajero = int.parse(widget.pasajerosDatos[3]);
                                }
                                final idCuenta = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                print(idCuenta[6]);
                                final pasajero = await AgregarPasajeroCheck().agregarpasajerocheck(
                                  auth.token,
                                  idPasajero,
                                  int.parse(widget.datos[7]),
                                  int.parse(idCuenta[6]),
                                  widget.pasajerosDatos[0],
                                  nombre.text.trim(),
                                  apellidoP.text.trim(),
                                  apellidoM.text.trim(),
                                  '',
                                  bool.parse(widget.datos[8]),
                                  fechaNac.toString(),
                                  pasaporte.text.trim(),
                                  fechaVenc.toString(),
                                );
                                print(pasajero);
                                if (pasajero is int) {
                                  final checkinrealizado = await ConfirmarDatosCheckin().confirmardatoscheckin(auth.token, pasajero);
                                  print(checkinrealizado);
                                  final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
                                  print(checkin);
                                  Navigator.pop(context);
                                  Navigator.pop(context, checkin);
                                }

                                /*
                                  final pasajero = await AgregarPasajeroCheck().agregarpasajerocheck(auth.token, int.parse(idCuenta[6]), nombre.text.trim(), apellidoP.text.trim(), apellidoM.text.trim(), '', fechaParaBD.toString());
                                  print(pasajero);
                                  if (pasajero is int) {
                                    final paquete = await AgregarPaqueteCheck().agregarpaquetecheck(auth.token, pasajero, int.parse(widget.datos[7]));
                                    print(paquete);
                                    final pasaportes = await AgregarPasaporteCheck().agregarpasaportecheck(auth.token, pasajero, pasaporte.text.trim(), fechaVencParaBD.toString());
                                    print(pasaportes);
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pasajero)));
                                  }
                                  */
                              }
                            : null
                        : (widget.datos[8] == 'true')
                            ? (nombre.text.trim().isNotEmpty && apellidoP.text.trim().isNotEmpty && apellidoM.text.trim().isNotEmpty && _dateController.text.trim().isNotEmpty && isChecked)
                                ? () async {
                                    final formatterEntrada = DateFormat('dd/MM/yyyy');
                                    final fechaNac = formatterEntrada.parse(_dateController.text.trim());
                                    int idPasajero;
                                    if (widget.pasajerosDatos.length <= 3) {
                                      idPasajero = 0;
                                    } else {
                                      idPasajero = int.parse(widget.pasajerosDatos[3]);
                                    }
                                    final idCuenta = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                    print(idCuenta[6]);
                                    /*
                                  print(nombre.text.trim());
                                  print(apellidoP.text.trim());
                                  print(apellidoM.text.trim());
                                  print(fechaNac);
                                  print(_passportExpiryController.text.trim());
                                  print(pasaporte.text.trim());
                                  print(idCuenta[6]);
                                  print(idPasajero);
                                  print(widget.datos[7]);
                                  print(widget.pasajerosDatos[0]);
                                   */

                                    final pasajero = await AgregarPasajeroCheck().agregarpasajerocheck(
                                      auth.token,
                                      idPasajero,
                                      int.parse(widget.datos[7]),
                                      int.parse(idCuenta[6]),
                                      widget.pasajerosDatos[0],
                                      nombre.text.trim(),
                                      apellidoP.text.trim(),
                                      apellidoM.text.trim(),
                                      '',
                                      bool.parse(widget.datos[8]),
                                      fechaNac.toString(),
                                      pasaporte.text.trim(),
                                      _passportExpiryController.text.trim(),
                                    );
                                    print(pasajero);
                                    if (pasajero is int) {
                                      final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
                                      print(checkin);
                                      Navigator.pop(context);
                                      Navigator.pop(context, checkin);
                                    }
                                  }
                                : null
                            : (nombre.text.trim().isNotEmpty && apellidoP.text.trim().isNotEmpty && apellidoM.text.trim().isNotEmpty && _dateController.text.trim().isNotEmpty)
                                ? () async {
                                    final formatterEntrada = DateFormat('dd/MM/yyyy');
                                    final fechaNac = formatterEntrada.parse(_dateController.text.trim());
                                    int idPasajero;
                                    if (widget.pasajerosDatos.length <= 3) {
                                      idPasajero = 0;
                                    } else {
                                      idPasajero = int.parse(widget.pasajerosDatos[3]);
                                    }
                                    final idCuenta = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                    /*
                      print(idCuenta[6]);
                      print(nombre.text.trim());
                      print(apellidoP.text.trim());
                      print(apellidoM.text.trim());
                      print(fechaNac);
                      print(_passportExpiryController.text.trim());
                      print(pasaporte.text.trim());
                      print(idCuenta[6]);
                      print(idPasajero);
                      print(widget.datos[7]);
                      print(widget.pasajerosDatos[0]);
                      */
                                    final pasajero = await AgregarPasajeroCheck().agregarpasajerocheck(
                                      auth.token,
                                      idPasajero,
                                      int.parse(widget.datos[7]),
                                      int.parse(idCuenta[6]),
                                      widget.pasajerosDatos[0],
                                      nombre.text.trim(),
                                      apellidoP.text.trim(),
                                      apellidoM.text.trim(),
                                      '',
                                      bool.parse(widget.datos[8]),
                                      fechaNac.toString(),
                                      pasaporte.text.trim(),
                                      _passportExpiryController.text.trim(),
                                    );
                                    print(pasajero);
                                    if (pasajero is int) {
                                      final checkinrealizado = await ConfirmarDatosCheckin().confirmardatoscheckin(auth.token, pasajero);
                                      print(checkinrealizado);
                                      final checkin = await CheckinPasajeros().checkinpasajeros(auth.token, int.parse(widget.datos[7]));
                                      print(checkin);
                                      Navigator.pop(context);
                                      Navigator.pop(context, checkin);
                                    }
                                  }
                                : null,
                    child: Text(
                      'Guardar Información',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CampoFecha extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onTap;
  final bool fechaSeleccionada;

  const CampoFecha({super.key, required this.controller, required this.onTap, required this.fechaSeleccionada});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fechaSeleccionada ? const Color(0XFF31C65E) : Colors.black, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(10),
          hintText: 'DD/MM/AAAA',
          border: InputBorder.none,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(onPressed: onTap, icon: const Icon(Icons.calendar_today)),
              if (fechaSeleccionada) Image.asset('assets/images/checkgreen.png', width: 25, height: 25),
              SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class CampoTextoValidado extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;

  const CampoTextoValidado({super.key, required this.controller, required this.hintText});

  @override
  State<CampoTextoValidado> createState() => _CampoTextoValidadoState();
}

class _CampoTextoValidadoState extends State<CampoTextoValidado> {
  Timer? _debounce;
  bool _mostrarBorde = false;

  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      setState(() {
        _mostrarBorde = value.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _mostrarBorde ? Color(0XFF31C65E) : Colors.black, width: 1.5),
      ),
      child: TextField(
        controller: widget.controller,
        enableSuggestions: false,
        autocorrect: false,
        onChanged: _onTextChanged,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(10),
          border: InputBorder.none,
          suffixIcon: _mostrarBorde ? SizedBox(width: 20, height: 20, child: Center(child: Image.asset('assets/images/checkgreen.png', width: 25, height: 25))) : null,
        ),
      ),
    );
  }
}
