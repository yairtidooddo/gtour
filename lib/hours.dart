import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:grantour/popups.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'auth_provider.dart';
import 'main.dart';
import 'session.dart';
import 'apis_conecction.dart';
import 'db_favorites.dart';

class HistoriaItem {
  final InlineSpan? textoSpan;
  final String? assetImage;

  HistoriaItem({this.textoSpan, this.assetImage});
}

class HistoriasImagenTexto extends StatefulWidget {
  const HistoriasImagenTexto({super.key});

  @override
  State<HistoriasImagenTexto> createState() => _HistoriasImagenTextoState();
}

class _HistoriasImagenTextoState extends State<HistoriasImagenTexto> with SingleTickerProviderStateMixin {
  final List<HistoriaItem> historias = [
    HistoriaItem(assetImage: 'assets/images/felicidades.gif'),
    //HistoriaItem(texto: "Crea una cuenta para poder administrar tu viaje."),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Crea una cuenta ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
        children: [
          TextSpan(
            text: 'para poder administrar tu viaje.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Tus lugares estarán apartados por ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: '48 hrs.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Realiza el ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: 'pago ',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: 'de tu primer mensualidad para que sean tuyos.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
    //HistoriaItem(textoSpan: "Realiza el pago de tu primer mensualidad. para que sean tuyos"),
  ];
  final List<HistoriaItem> historias2 = [
    HistoriaItem(assetImage: 'assets/images/felicidades.gif'),
    //HistoriaItem(texto: "Crea una cuenta para poder administrar tu viaje."),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Crea una cuenta ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
        children: [
          TextSpan(
            text: 'para poder administrar tu viaje.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Tus lugares estarán apartados por ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: '24 hrs.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
    HistoriaItem(
      textoSpan: TextSpan(
        text: 'Realiza el ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: 'pago ',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: 'de tu primer mensualidad para que sean tuyos.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ),
    //HistoriaItem(textoSpan: "Realiza el pago de tu primer mensualidad. para que sean tuyos"),
  ];
  List<dynamic> envioDatos = [];
  List<Map<String, dynamic>> suplementoFinal = [];
  List<Map<String, dynamic>> lFormatoPago = [];
  List<String> datosNecesarios = [];
  int disponibilidad = 0;
  late PageController _pageController;
  int _paginaActual = 0;
  late AnimationController _animController;

  List<HistoriaItem> get historiasMostrar {
    if (disponibilidad == 4) {
      return historias;
    } else if (disponibilidad == 3 || disponibilidad == 2) {
      return historias2;
    } else {
      return [];
    }
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
    _animController = AnimationController(vsync: this, duration: Duration(seconds: 5));

    _animController.forward();

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _siguientePagina();
      }
    });
  }

  void _paginaAnterior() {
    if (_paginaActual > 0) {
      _paginaActual--;
      setState(() {});
      _pageController.animateToPage(_paginaActual, duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
      _animController.forward(from: 0);
    } else {
      _animController.forward(from: 0);
    }
  }

  void _onTapDown(TapDownDetails details, BoxConstraints constraints) {
    final double dx = details.globalPosition.dx;
    if (dx < constraints.maxWidth / 2) {
      _animController.stop();
      _paginaAnterior();
    } else {
      _animController.stop();
      _siguientePagina();
    }
  }

  Widget _buildBar(int index) {
    if (index < _paginaActual) {
      return Expanded(
        child: Container(margin: EdgeInsets.symmetric(horizontal: 2), height: 5, color: Colors.white),
      );
    } else if (index == _paginaActual) {
      return Expanded(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 2),
          height: 5,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(3)),
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return FractionallySizedBox(
                widthFactor: _animController.value,
                alignment: Alignment.centerLeft,
                child: Container(color: Colors.white),
              );
            },
          ),
        ),
      );
    } else {
      return Expanded(
        child: Container(margin: EdgeInsets.symmetric(horizontal: 2), height: 5, color: Colors.white.withOpacity(0.3)),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    envioDatos = arguments['datosCoti'];
    suplementoFinal = arguments['suplementos'];
    lFormatoPago = arguments['formatoPago'];
    datosNecesarios = arguments['datosNecesarios'];
    disponibilidad = arguments['disponibilidad'];
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _onTapDown(details, constraints),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(children: List.generate(historias.length, _buildBar)),
                  ),
                  Expanded(
                    child: PageView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      controller: _pageController,
                      itemCount: historiasMostrar.length,
                      itemBuilder: (context, index) {
                        final historia = historiasMostrar[index];
                        if (historia.assetImage != null) {
                          return SizedBox(
                            width: double.infinity,
                            height: double.infinity,
                            child: Image.asset(historia.assetImage!, fit: BoxFit.cover),
                          );
                        } else if (historia.textoSpan != null) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                Spacer(),
                                Center(
                                  child: Row(
                                    children: <Widget>[
                                      Text(
                                        '$index',
                                        style: TextStyle(color: Color(0XFFFF8027), fontSize: 50, fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: RichText(text: historia.textoSpan!, textAlign: TextAlign.justify),
                                      ),
                                    ],
                                  ),
                                ),
                                //SizedBox(height: 150),
                                Spacer(),
                              ],
                            ),
                          );
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _siguientePagina() {
    if (_paginaActual < historiasMostrar.length - 1) {
      _paginaActual++;
      setState(() {});
      _pageController.animateToPage(_paginaActual, duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
      _animController.forward(from: 0);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HorasAnimadas(datosCoti: envioDatos, suplementos: suplementoFinal, formatoPago: lFormatoPago, necesarios: datosNecesarios),
        ),
      );
    }
  }
}

//String toke = '';
String errors = '';

class HorasAnimadas extends StatefulWidget {
  final List<dynamic> datosCoti;
  final List<Map<String, dynamic>> suplementos;
  final List<Map<String, dynamic>> formatoPago;
  final List<String> necesarios;
  const HorasAnimadas({super.key, required this.datosCoti, required this.suplementos, required this.formatoPago, required this.necesarios});
  @override
  State<HorasAnimadas> createState() => _HorasAnimadas();
}

class _HorasAnimadas extends State<HorasAnimadas> {
  int? _selectedRadio = 1;
  User? usuario;
  List<List<String>> viajesList = [];
  String tC = '';
  String? name;
  String? apellidos;
  String? email;
  String? apellidoPaterno;
  String? apellidoMaterno;
  bool _isSigningIn = false;
  String token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
  Future<void> tipoDeCambios() async {
    final response = await TipodeCambio().tipodecambio(token);
    tC = response;
  }

  Future<void> signInWithApple(BuildContext context) async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final response = await TipodeCambio().tipodecambio(auth.token);
      tC = response;
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final apellidos = credential.familyName ?? "";
      String apellidoPaterno = "";
      String apellidoMaterno = "";

      // Separar los apellidos
      if (apellidos.isNotEmpty) {
        final partes = apellidos.trim().split(" ");

        if (partes.length >= 2) {
          apellidoPaterno = partes[0];
          apellidoMaterno = partes[1];
        } else {
          // Solo tiene 1 apellido
          apellidoPaterno = partes[0];
          apellidoMaterno = "";
        }
      }
      String tokens = '';
      List<List<String>> viajesList = [];
      List<String> viajeData = [];
      final registro = await RegistroApple().registroapple(credential.givenName.toString(), apellidoPaterno, apellidoMaterno, credential.email.toString());
      if (registro.containsKey('Token')) {
        final datosPerfil = await LoginApple().loginapple(credential.email.toString(), '', auth.deviceToken);
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        int idCliente = int.parse(cliente[7]);
        final response2 = await DatosCoti().datoscoti(
            tokens,
            idCliente,
            int.parse(widget.necesarios[0]),
            widget.datosCoti[0],
            widget.necesarios[1],
            widget.datosCoti[1],
            widget.datosCoti[2],
            widget.necesarios[2],
            widget.datosCoti[3],
            bool.parse(widget.necesarios[3]),
            int.parse(widget.necesarios[4]),
            double.parse(widget.necesarios[7]),
            widget.suplementos,
            widget.datosCoti[4],
            widget.datosCoti[5],
            widget.datosCoti[6],
            widget.datosCoti[7],
            widget.necesarios[6],
            widget.datosCoti[8],
            widget.formatoPago,
            auth.idRegion);
        if (response2 is Map && response2.containsKey('Message')) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response2['Message'])));
          //setState(() {//errorApi3 = response2['Message'];});
        } else {
          final response3 = await DatosContratacion().datosContratacion(tokens, response2);
          if (response3 == 1) {
            final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
            String cliente = numCliente[7];
            final res = await InfoCompleta().info(tokens);
            for (var viaje in res['Viajes'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(viajeData);
            }
            for (var viaje in res['ViajesInvitados'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(viajeData);
            }
            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
            for (var invitacion in invitaciones) {
              viajeData = [];
              viajeData.add(invitacion['IdInvitacion']); //index 0
              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion']); // index 1
              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion']); // index 2
              viajeData.add(invitacion['Meta']['Id_Meta']); // index 3
              viajeData.add(invitacion['Meta']['Referencia']); // index 4
              viajeData.add(invitacion['Meta']['Monto_Pagado']); // index 5
              viajeData.add(invitacion['Meta']['Monto_A_Pagar']); // index 6
              viajeData.add(invitacion['Meta']['Monto_Total_Pagado']); // index 7
              viajeData.add(invitacion['Meta']['montoExtra']); // index 8
              viajeData.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(credential.givenName.toString()); //11
              viajesList.add(List.from(viajeData));
            }
            List<List<String>> invitacionesList = [];
            List<String> invitacionesDatass = [];

            for (var invitacion in invitaciones) {
              invitacionesDatass = [];
              invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
              invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
              invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
              invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
              invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
              invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
              invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
              invitacionesDatass.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(credential.givenName.toString()); //11
              invitacionesList.add(List.from(invitacionesDatass));
            }
            //print(invitaciones);
            //Navigator.popUntil(context, ModalRoute.withName('/menudes'));
            auth.setInvitacionesPendientes(invitacionesList);

            final viajess = await ObtenerViajesSesion().obtenerviajessesion(tokens);
            List<String> viajeDatas = [];
            List<List<String>> viajesActivos = [];
            for (var viaje in viajess['Viajes'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            for (var viaje in viajess['ViajesInvitados'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            //Invitaciones a Viajes
            for (var invitacion in invitaciones) {
              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                viajeDatas = [];
                viajeDatas.add(invitacion['IdInvitacion'].toString()); //index 0
                viajesActivos.add(viajeDatas);
              }
            }
            //print(viajesActivos);
            auth.login(token: tokens, usuario: '${credential.givenName} ${credential.familyName}', viajesActivos: viajesActivos, email: credential.email.toString(), invitaciones: invitacionesList);
          } else if (response3.containsKey('Message')) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response3['Message'])));
            //setState(() {errorApi4 = response3['Message'];});
          }
        }
      } else if (registro.containsKey('Message')) {
        final datosPerfil = await LoginApple().loginapple(credential.email.toString(), '', auth.deviceToken);
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        int idCliente = int.parse(cliente[7]);
        final response2 = await DatosCoti().datoscoti(
            tokens,
            idCliente,
            int.parse(widget.necesarios[0]),
            widget.datosCoti[0],
            widget.necesarios[1],
            widget.datosCoti[1],
            widget.datosCoti[2],
            widget.necesarios[2],
            widget.datosCoti[3],
            bool.parse(widget.necesarios[3]),
            int.parse(widget.necesarios[4]),
            double.parse(widget.necesarios[7]),
            widget.suplementos,
            widget.datosCoti[4],
            widget.datosCoti[5],
            widget.datosCoti[6],
            widget.datosCoti[7],
            widget.necesarios[6],
            widget.datosCoti[8],
            widget.formatoPago,
            auth.idRegion);
        if (response2 is Map && response2.containsKey('Message')) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response2['Message'])));
          //setState(() {//errorApi3 = response2['Message'];});
        } else {
          final response3 = await DatosContratacion().datosContratacion(tokens, response2);
          if (response3 == 1) {
            final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
            String cliente = numCliente[7];
            final res = await InfoCompleta().info(tokens);
            for (var viaje in res['Viajes'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(viajeData);
            }
            for (var viaje in res['ViajesInvitados'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(viajeData);
            }
            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
            for (var invitacion in invitaciones) {
              viajeData = [];
              viajeData.add(invitacion['IdInvitacion']); //index 0
              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion']); // index 1
              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion']); // index 2
              viajeData.add(invitacion['Meta']['Id_Meta']); // index 3
              viajeData.add(invitacion['Meta']['Referencia']); // index 4
              viajeData.add(invitacion['Meta']['Monto_Pagado']); // index 5
              viajeData.add(invitacion['Meta']['Monto_A_Pagar']); // index 6
              viajeData.add(invitacion['Meta']['Monto_Total_Pagado']); // index 7
              viajeData.add(invitacion['Meta']['montoExtra']); // index 8
              viajeData.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(credential.givenName.toString()); //11
              viajesList.add(List.from(viajeData));
            }
            List<List<String>> invitacionesList = [];
            List<String> invitacionesDatass = [];

            for (var invitacion in invitaciones) {
              invitacionesDatass = [];
              invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
              invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
              invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
              invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
              invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
              invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
              invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
              invitacionesDatass.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(credential.givenName.toString()); //11
              invitacionesList.add(List.from(invitacionesDatass));
            }
            //print(invitaciones);
            //Navigator.popUntil(context, ModalRoute.withName('/menudes'));
            auth.setInvitacionesPendientes(invitacionesList);

            final viajess = await ObtenerViajesSesion().obtenerviajessesion(tokens);
            List<String> viajeDatas = [];
            List<List<String>> viajesActivos = [];
            for (var viaje in viajess['Viajes'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            for (var viaje in viajess['ViajesInvitados'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            //Invitaciones a Viajes
            for (var invitacion in invitaciones) {
              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                viajeDatas = [];
                viajeDatas.add(invitacion['IdInvitacion'].toString()); //index 0
                viajesActivos.add(viajeDatas);
              }
            }
            //print(viajesActivos);
            auth.login(token: tokens, usuario: '${credential.givenName} ${credential.familyName}', viajesActivos: viajesActivos, email: credential.email.toString(), invitaciones: invitacionesList);
          } else if (response3.containsKey('Message')) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response3['Message'])));
            //setState(() {errorApi4 = response3['Message'];});
          }
        }
      }
      String pantalla = 'Mis Viajes / Mis invitaciones';
      Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': tC});
    } catch (e, st) {
      print('❌ Error al iniciar sesión con Apple: $e');
      print(st);
    }
  }

  Future<void> signInWithGoogleMobile(BuildContext context) async {
    final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
    if (_isSigningIn) return;
    _isSigningIn = true;
    try {
      final response = await TipodeCambio().tipodecambio(token);
      print(response);

      await _googleSignIn.signOut();
      await FirebaseAuth.instance.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Login cancelado por el usuario');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;
      setState(() {
        usuario = userCredential.user;
        name = userCredential.additionalUserInfo?.profile?['given_name'];
        apellidos = userCredential.additionalUserInfo?.profile?['family_name'];
        email = userCredential.user?.email;
      });

      await llamarApisPostLogin(usuario);
      AppsFlyerService.allEvent(
        'complete_registration',
        {
          'method': 'google',
        },
      );
      if (!mounted) return;
      if (!context.mounted) return;

      String pantalla = 'Mis Viajes / Mis invitaciones';
      Navigator.pushNamed(
        context,
        '/sharedscreen',
        arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': response},
      );
    } catch (e, st) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google: $e $st')));
      print('❌ Error al iniciar sesión con Google: $e');
      print(st);
    }
  }
  /*Future<void> signInWithGoogleMobile(BuildContext context) async {
    final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile'],);

    if (_isSigningIn) return;
    _isSigningIn = true;
    try {
      await _googleSignIn.signOut();
      await FirebaseAuth.instance.signOut();
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Login cancelado por el usuario');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;
      setState(() {
        usuario = userCredential.user;
        name = userCredential.additionalUserInfo?.profile?['given_name'];
        apellidos = userCredential.additionalUserInfo?.profile?['family_name'];
        email = userCredential.user?.email;
      });

      await llamarApisPostLogin(usuario);

      if (!context.mounted) return;

      Navigator.pop(context);
      Navigator.pop(context);
/*
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      final credential = await FirebaseAuth.instance.signInWithProvider(googleProvider);
      if (!mounted) return;

      setState(() {
        usuario = credential.user;
        name = credential.additionalUserInfo?.profile?['given_name'].toString();
        apellidos = credential.additionalUserInfo?.profile?['family_name'].toString();
        email = credential.user?.email.toString();
      });

      await llamarApisPostLogin(usuario);
      if (!mounted) return;
      if (!context.mounted) return;

      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      */
    } catch (e, st) {
      print('❌ Error al iniciar sesión con Google: $e');
      print(st);
    } finally {
      _isSigningIn = false;
    }
  }*/

  Future<void> signInWithGoogleWeb() async {
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');

      final credential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      if (!mounted) return;

      setState(() {
        usuario = credential.user;
      });
      print('✅ Sesión iniciada como: ${usuario?.displayName} (${usuario?.email})');

      final viajess = await llamarApisPostLogin(usuario);

      String pantalla = 'Mis Viajes / Mis invitaciones';
      if (!mounted) return; // <- muy importante
      if (!context.mounted) return;
      Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajess, 'opcion': 'crear', 'tipoCambio': tC});
      //if (mounted) Navigator.pop(context);
      //if (mounted)
    } catch (e) {
      print("❌ Error al iniciar sesión: $e");
    }
  }

  Future<List<List<String>>?> llamarApisPostLogin(User? user) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (user == null) return [];

    Map<String, String> separarApellidos(String apellidos) {
      apellidos = apellidos.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (apellidos.isEmpty) {
        return {
          'paterno': '',
          'materno': '',
        };
      }
      List<String> parts = apellidos.split(' ');
      if (parts.length == 1) {
        return {
          'paterno': parts[0],
          'materno': '',
        };
      }
      final prefijos = [
        'de',
        'del',
        'de la',
        'de las',
        'de los',
        'la',
        'las',
        'los',
      ];

      // Verificar si empieza con apellido compuesto
      String inicio = parts.take(3).join(' ').toLowerCase();

      bool esCompuesto = prefijos.any((p) => inicio.startsWith(p));

      if (esCompuesto) {
        // Buscar hasta dónde llega el apellido compuesto
        int limite = 1;
        String acumulado = parts[0].toLowerCase();

        for (int i = 1; i < parts.length; i++) {
          String potencial = (acumulado + ' ' + parts[i]).toLowerCase();
          if (prefijos.any((p) => potencial.startsWith(p))) {
            acumulado = potencial;
            limite = i;
          } else {
            break;
          }
        }

        String paterno = parts.take(limite + 1).join(' ');
        String materno = parts.skip(limite + 1).join(' ');

        return {
          'paterno': paterno,
          'materno': materno,
        };
      }
      return {
        'paterno': parts.sublist(0, parts.length - 1).join(' '),
        'materno': parts.last,
      };
    }

    final resultado = separarApellidos(apellidos!);

    apellidoPaterno = resultado['paterno']!;
    apellidoMaterno = resultado['materno']!;

    setState(() {
      errors = '';
      //toke = '';
    });
    String tokens = '';
    List<String> viajeData = [];

    final registro = await RegistroGoogle().registrogoogle(name!, apellidoPaterno!, apellidoMaterno!, email!);
    //print(registro);
    if (registro.containsKey('Token')) {
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      //print(datosPerfil);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        int idCliente = int.parse(cliente[7]);
        final response2 = await DatosCoti().datoscoti(
            tokens,
            idCliente,
            int.parse(widget.necesarios[0]),
            widget.datosCoti[0],
            widget.necesarios[1],
            widget.datosCoti[1],
            widget.datosCoti[2],
            widget.necesarios[2],
            widget.datosCoti[3],
            bool.parse(widget.necesarios[3]),
            int.parse(widget.necesarios[4]),
            double.parse(widget.necesarios[7]),
            widget.suplementos,
            widget.datosCoti[4],
            widget.datosCoti[5],
            widget.datosCoti[6],
            widget.datosCoti[7],
            widget.necesarios[6],
            widget.datosCoti[8],
            widget.formatoPago,
            auth.idRegion);
        if (response2 is Map && response2.containsKey('Message')) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response2['Message'])));
        } else {
          final response3 = await DatosContratacion().datosContratacion(tokens, response2);
          if (response3 == 1) {
            final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
            String cliente = numCliente[7];
            final res = await InfoCompleta().info(tokens);
            for (var viaje in res['Viajes'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(viajeData);
            }
            for (var viaje in res['ViajesInvitados'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(cliente); //10
              viajesList.add(List.from(viajeData));
            }
            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
            for (var invitacion in invitaciones) {
              viajeData = [];
              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
              viajeData.add(invitacion['IdInvitacion']); //index 0
              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion']); // index 1
              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion']); // index 2
              viajeData.add(invitacion['Meta']['Id_Meta']); // index 3
              viajeData.add(invitacion['Meta']['Referencia']); // index 4
              viajeData.add(invitacion['Meta']['Monto_Pagado']); // index 5
              viajeData.add(invitacion['Meta']['Monto_A_Pagar']); // index 6
              viajeData.add(invitacion['Meta']['Monto_Total_Pagado']); // index 7
              viajeData.add(invitacion['Meta']['montoExtra']); // index 8
              viajeData.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(nombre); //11
              viajesList.add(List.from(viajeData));
            }
            List<List<String>> invitacionesList = [];
            List<String> invitacionesDatass = [];

            for (var invitacion in invitaciones) {
              invitacionesDatass = [];
              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
              invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
              invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
              invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
              invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
              invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
              invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
              invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
              invitacionesDatass.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(nombre); //11
              invitacionesList.add(List.from(invitacionesDatass));
            }
            print(invitaciones);
            //Navigator.popUntil(context, ModalRoute.withName('/menudes'));
            auth.setInvitacionesPendientes(invitacionesList);

            final viajess = await ObtenerViajesSesion().obtenerviajessesion(tokens);
            List<String> viajeDatas = [];
            List<List<String>> viajesActivos = [];
            for (var viaje in viajess['Viajes'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            for (var viaje in viajess['ViajesInvitados'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            //Invitaciones a Viajes
            for (var invitacion in invitaciones) {
              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                viajeDatas = [];
                viajeDatas.add(invitacion['IdInvitacion'].toString()); //index 0
                viajesActivos.add(viajeDatas);
              }
            }
            print(viajesActivos);

            List<String> impagoData = [];
            List<List<String>> viajesImpago = [];
            List<String> finalizadosData = [];
            List<List<String>> viajesFinalizados = [];

            //Viajes Impago
            for (var viaje in viajess['Impagos'] ?? []) {
              impagoData = [];
              impagoData.add(viaje['paquete']['Nombre']); //index 0
              viajesImpago.add(viajeData);
            }
            //Viajes Finalizados
            for (var viaje in viajess['Finalizados'] ?? []) {
              finalizadosData = [];
              finalizadosData.add(viaje['paquete']['Nombre']); //index 0
              viajesFinalizados.add(viajeData);
            }

            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
            //print(obtenerFoto);
            final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

            String userFotoSocial = data['UserFotoSocial'] ?? '';
            String urlFinal = '';

            if (userFotoSocial.isNotEmpty) {
              urlFinal = userFotoSocial;
            }
            bool validado = false;
            final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
            if (phoneNumber[3] != '') {
              validado = true;
            } else {
              validado = false;
            }

            List<List<String>> billetera = [];
            final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
            if (tarjetasGuardadas['status'] == 200) {
              final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
              //print(obtenerTarjetas);
              billetera = obtenerTarjetas;
            } else if (tarjetasGuardadas['status'] == 400) {
              billetera = [];
            }

            auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
            auth.setBilletera(billetera.length);
            auth.setViajesVencidos(viajesImpago.length);
            auth.setViajesFinzalizados(viajesFinalizados.length);
            auth.setPhoneNumber(validado);
            auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
            return viajesList;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response3['Message'])));
          }
        }

        /*
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        for (var invitacion in invitaciones) {
          viajeData = [];
          viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
          viajesActivos.add(viajeData);
        }

        for (var invitacion in invitaciones) {
          invitacionesDatass = [];
          invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
          invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
          invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
          invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
          invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
          invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
          invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
          invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
          invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
          invitacionesDatass.add('2'); //9
          invitacionesList.add(List.from(invitacionesDatass));
        }
      }
      auth.setInvitacionesPendientes(invitacionesList);
      auth.login(token: tokens, usuario: user.displayName.toString(), viajesActivos: viajesActivos, email: user.email.toString(), invitaciones: invitacionesList);
      */
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(datosPerfil['Message'])));
      }
    } else if (registro.containsKey('Message')) {
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        int idCliente = int.parse(cliente[7]);
        final response2 = await DatosCoti().datoscoti(
            tokens,
            idCliente,
            int.parse(widget.necesarios[0]),
            widget.datosCoti[0],
            widget.necesarios[1],
            widget.datosCoti[1],
            widget.datosCoti[2],
            widget.necesarios[2],
            widget.datosCoti[3],
            bool.parse(widget.necesarios[3]),
            int.parse(widget.necesarios[4]),
            double.parse(widget.necesarios[7]),
            widget.suplementos,
            widget.datosCoti[4],
            widget.datosCoti[5],
            widget.datosCoti[6],
            widget.datosCoti[7],
            widget.necesarios[6],
            widget.datosCoti[8],
            widget.formatoPago,
            auth.idRegion);
        if (response2 is Map && response2.containsKey('Message')) {
        } else {
          final response3 = await DatosContratacion().datosContratacion(tokens, response2);
          if (response3 == 1) {
            final res = await InfoCompleta().info(tokens);
            for (var viaje in res['Viajes'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); //9
              viajeData.add(idCliente.toString()); //10
              viajesList.add(viajeData);
            }
            for (var viaje in res['ViajesInvitados'] ?? []) {
              viajeData = [];
              viajeData.add(viaje['paquete']['Nombre']); //index 0
              viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
              viajeData.add(viaje['Movimiento']['Referencia']); //index 2
              //viajeData.add(viaje['Avance'].toString()); //index 3
              viajeData.add(viaje['Suma'].toString()); //index 3
              viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
              viajeData.add(viaje['Moneda']['Clave']); //index 5
              viajeData.add('Ver paquete'); //index 6
              viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
              viajeData.add(viaje['paquete']['ClavePaquete']);
              viajeData.add('1'); // 9
              viajeData.add(idCliente.toString()); //10
              viajesList.add(viajeData);
            }
            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
            for (var invitacion in invitaciones) {
              viajeData = [];
              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
              viajeData.add(invitacion['IdInvitacion']); //index 0
              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion']); // index 1
              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion']); // index 2
              viajeData.add(invitacion['Meta']['Id_Meta']); // index 3
              viajeData.add(invitacion['Meta']['Referencia']); // index 4
              viajeData.add(invitacion['Meta']['Monto_Pagado']); // index 5
              viajeData.add(invitacion['Meta']['Monto_A_Pagar']); // index 6
              viajeData.add(invitacion['Meta']['Monto_Total_Pagado']); // index 7
              viajeData.add(invitacion['Meta']['montoExtra']); // index 8
              viajeData.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(nombre.toString()); //11
              viajesList.add(List.from(viajeData));
            }
            List<List<String>> invitacionesList = [];
            List<String> invitacionesDatass = [];

            for (var invitacion in invitaciones) {
              invitacionesDatass = [];
              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
              invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
              invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
              invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
              invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
              invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
              invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
              invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
              invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
              invitacionesDatass.add('2'); //9
              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
              viajeData.add(nombre); //11
              invitacionesList.add(List.from(invitacionesDatass));
            }
            print(invitaciones);
            //Navigator.popUntil(context, ModalRoute.withName('/menudes'));
            auth.setInvitacionesPendientes(invitacionesList);

            final viajess = await ObtenerViajesSesion().obtenerviajessesion(tokens);
            List<String> viajeDatas = [];
            List<List<String>> viajesActivos = [];
            for (var viaje in viajess['Viajes'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            for (var viaje in viajess['ViajesInvitados'] ?? []) {
              viajeDatas = [];
              viajeDatas.add(viaje['paquete']['Nombre']); //index 0
              viajesActivos.add(viajeDatas);
            }
            //Invitaciones a Viajes
            for (var invitacion in invitaciones) {
              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                viajeDatas = [];
                viajeDatas.add(invitacion['IdInvitacion'].toString()); //index 0
                viajesActivos.add(viajeDatas);
              }
            }
            print(viajesActivos);
            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
            //print(obtenerFoto);
            final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

            String userFotoSocial = data['UserFotoSocial'] ?? '';
            String urlFinal = '';

            if (userFotoSocial.isNotEmpty) {
              urlFinal = userFotoSocial;
            }
            auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
            auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
            return viajesList;
          }
        }

        /*
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        for (var invitacion in invitaciones) {
          viajeData = [];
          viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
          viajesActivos.add(viajeData);
        }
        List<List<String>> invitacionesList = [];
        List<String> invitacionesDatass = [];
        for (var invitacion in invitaciones) {
          invitacionesDatass = [];
          invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
          invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
          invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
          invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
          invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
          invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
          invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
          invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
          invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
          invitacionesDatass.add('2'); //9
          invitacionesList.add(List.from(invitacionesDatass));
        }
        print(invitaciones);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.login(token: tokens, usuario: user.displayName.toString(), viajesActivos: viajesActivos, email: user.email.toString(), invitaciones: invitacionesList);
        */
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(datosPerfil['Message'])));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error del Servidor')));
    }
    return viajesList;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        leading: IconButton(
          icon: Image.asset('assets/images/cancelar.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
            AppsFlyerService.allEvent(
              'remove_to_cart',
              {
                'motivo':'Click Boton Salir Antes de Crear Cuenta o Iniciar Sesion',
              },
            );
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 30, right: 30, top: 60),
          child: Column(
            children: [
              SizedBox(height: 50),
              Text(
                'Crear cuenta',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w800, fontSize: 35),
              ),
              Image.asset('assets/images/logoazul.png', width: 100, height: 100),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 65),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: _selectedRadio == 1
                      ? () {
                          kIsWeb ? signInWithGoogleWeb() : signInWithGoogleMobile(context);
                        }
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/google.png', height: 24, width: 24),
                      SizedBox(width: 10),
                      Text('Google', style: TextStyle(color: Colors.black)),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 65),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: _selectedRadio == 1
                      ? () {
                          print(widget.datosCoti);
                          print(widget.suplementos);
                          print(widget.formatoPago);
                          print(widget.necesarios);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FormularioRegistroCoti(datosCoti: widget.datosCoti, suplementos: widget.suplementos, formatoPago: widget.formatoPago, necesarios: widget.necesarios),
                            ),
                          );
                        }
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.mail_outline_sharp, color: Color(0XFFFF8027), size: 25),
                      SizedBox(width: 5),
                      Text('Correo electrónico', style: TextStyle(color: Colors.black)),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              if (Platform.isIOS)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 65),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: _selectedRadio == 1
                        ? () {
                            signInWithApple(context);
                          }
                        : null,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.apple, color: Colors.black, size: 30),
                        SizedBox(width: 10),
                        Text('Apple', style: TextStyle(color: Colors.black)),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Radio<int>(
                    activeColor: Color(0XFFFF8027),
                    value: 1,
                    groupValue: _selectedRadio,
                    onChanged: (int? value) {
                      setState(() {
                        _selectedRadio = value;
                      });
                    },
                  ),
                  TextButton(
                    onPressed: () async {
                      final response = await TerminosYCondiciones().terminosycondiciones(auth.token);
                      //print(response);
                      showDialog(
                        context: (context.mounted) ? context : context,
                        builder: (context) => DTerminosYAviso(tyA: response),
                      );
                    },
                    child: const Text('Acepto términos y condiciones', style: TextStyle(fontSize: 10, color: Colors.black)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoriaItemSesion {
  final InlineSpan? textoSpan;
  final String? assetImage;

  HistoriaItemSesion({this.textoSpan, this.assetImage});
}

class HistoriasImagenTextoSesion extends StatefulWidget {
  const HistoriasImagenTextoSesion({super.key});

  @override
  State<HistoriasImagenTextoSesion> createState() => _HistoriasImagenTextoSesion();
}

class _HistoriasImagenTextoSesion extends State<HistoriasImagenTextoSesion> with SingleTickerProviderStateMixin {
  final List<HistoriaItemSesion> historias = [
    HistoriaItemSesion(assetImage: 'assets/images/felicidades.gif'),
    HistoriaItemSesion(
      textoSpan: TextSpan(
        text: 'Tus lugares estarán apartados por ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: '48 hrs.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  ];
  final List<HistoriaItemSesion> historias2 = [
    HistoriaItemSesion(assetImage: 'assets/images/felicidades.gif'),
    HistoriaItemSesion(
      textoSpan: TextSpan(
        text: 'Tus lugares estarán apartados por ',
        style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.w500),
        children: [
          TextSpan(
            text: '24 hrs.',
            style: TextStyle(fontSize: 25, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  ];
  late PageController _pageController;
  int _paginaActual = 0;
  late AnimationController _animController;
  List<dynamic> envioDatos = [];
  List<Map<String, dynamic>> suplementoFinal = [];
  List<Map<String, dynamic>> lFormatoPago = [];
  List<String> datosNecesarios = [];
  int disponibilidad = 0;

  List<HistoriaItemSesion> get historiasMostrar {
    if (disponibilidad == 4) {
      return historias;
    } else if (disponibilidad == 3 || disponibilidad == 2) {
      return historias2;
    } else {
      return [];
    }
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
    _animController = AnimationController(vsync: this, duration: Duration(seconds: 5));

    _animController.forward();

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _siguientePagina();
      }
    });
  }

  void _paginaAnterior() {
    if (_paginaActual > 0) {
      _paginaActual--;
      setState(() {});
      _pageController.animateToPage(_paginaActual, duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
      _animController.forward(from: 0);
    } else {
      _animController.forward(from: 0);
    }
  }

  void _onTapDown(TapDownDetails details, BoxConstraints constraints) {
    final double dx = details.globalPosition.dx;
    if (dx < constraints.maxWidth / 2) {
      _animController.stop();
      _paginaAnterior();
    } else {
      _animController.stop();
      _siguientePagina();
    }
  }

  Widget _buildBar(int index) {
    if (index < _paginaActual) {
      return Expanded(
        child: Container(margin: EdgeInsets.symmetric(horizontal: 2), height: 5, color: Colors.white),
      );
    } else if (index == _paginaActual) {
      return Expanded(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 2),
          height: 5,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(3)),
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return FractionallySizedBox(
                widthFactor: _animController.value,
                alignment: Alignment.centerLeft,
                child: Container(color: Colors.white),
              );
            },
          ),
        ),
      );
    } else {
      return Expanded(
        child: Container(margin: EdgeInsets.symmetric(horizontal: 2), height: 5, color: Colors.white.withOpacity(0.3)),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    envioDatos = arguments['datosCoti'];
    suplementoFinal = arguments['suplementos'];
    lFormatoPago = arguments['formatoPago'];
    datosNecesarios = arguments['datosNecesarios'];
    disponibilidad = arguments['disponibilidad'];
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _onTapDown(details, constraints),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(children: List.generate(historiasMostrar.length, _buildBar)),
                  ),
                  Expanded(
                    child: PageView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      controller: _pageController,
                      itemCount: historiasMostrar.length,
                      itemBuilder: (context, index) {
                        final historia = historiasMostrar[index];
                        if (historia.assetImage != null) {
                          return SizedBox(
                            width: double.infinity,
                            height: double.infinity,
                            child: Image.asset(historia.assetImage!, fit: BoxFit.cover),
                          );
                        } else if (historia.textoSpan != null) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                Spacer(),
                                Center(
                                  child: Row(
                                    children: <Widget>[
                                      Text(
                                        '$index',
                                        style: TextStyle(color: Color(0XFFFF8027), fontSize: 50, fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: RichText(text: historia.textoSpan!, textAlign: TextAlign.justify),
                                      ),
                                    ],
                                  ),
                                ),
                                Spacer(),
                              ],
                            ),
                          );
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _siguientePagina() {
    if (_paginaActual < historiasMostrar.length - 1) {
      _paginaActual++;
      setState(() {});
      _pageController.animateToPage(_paginaActual, duration: Duration(milliseconds: 400), curve: Curves.easeInOut);
      _animController.forward(from: 0);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HorasAnimadasSesion(
            datosCoti: envioDatos,
            suplementos: suplementoFinal,
            formatoPago: lFormatoPago,
            necesarios: datosNecesarios,
            disponibilidad: disponibilidad,
          ),
        ),
      );
    }
  }
}

class HorasAnimadasSesion extends StatefulWidget {
  final List<dynamic> datosCoti;
  final List<Map<String, dynamic>> suplementos;
  final List<Map<String, dynamic>> formatoPago;
  final List<String> necesarios;
  final int disponibilidad;

  const HorasAnimadasSesion({super.key, required this.datosCoti, required this.suplementos, required this.formatoPago, required this.necesarios, required this.disponibilidad});
  @override
  State<HorasAnimadasSesion> createState() => _HorasAnimadasSesion();
}

class _HorasAnimadasSesion extends State<HorasAnimadasSesion> {
  int? _selectedRadio = 1;
  bool _isNavigating = false;
  String tC = '';
  String token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
  Future<void> tipoDeCambios() async {
    final response = await TipodeCambio().tipodecambio(token);
    tC = response;
  }

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        leading: IconButton(
          icon: Image.asset('assets/images/cancelar.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
            AppsFlyerService.allEvent(
              'remove_to_cart',
              {
                'motivo':'Click Boton Salir Antes de Contratar Viaje',
              },
            );
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 30, right: 30, top: 60),
          child: Column(
            children: [
              Spacer(),
              Row(
                children: [
                  Text(
                    '2',
                    style: TextStyle(color: Color(0XFFFF8027), fontSize: 50, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Realiza el ',
                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, fontSize: 25),
                          ),
                          TextSpan(
                            text: 'pago ',
                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 25),
                          ),
                          TextSpan(
                            text: 'de tu primer mensualidad para que sean tuyos.',
                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, fontSize: 25),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Radio<int>(
                    activeColor: Color(0XFFFF8027),
                    value: 1,
                    groupValue: _selectedRadio,
                    onChanged: (int? value) {
                      setState(() {
                        _selectedRadio = value;
                      });
                    },
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Acepto términos y condiciones', style: TextStyle(fontSize: 10, color: Colors.black)),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 80),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: EdgeInsets.symmetric(vertical: 10),
                          backgroundColor: Color(0XFFFF8027),
                        ),
                        onPressed: _selectedRadio == 1
                            ? () async {
                                if (_isNavigating) return;
                                setState(() => _isNavigating = true);
                                try {
                                  String idCotizacion = '';
                                  print(widget.datosCoti);
                                  print(widget.necesarios);
                                  print(widget.disponibilidad);

                                  final response = await DatosCoti().datoscoti(
                                      auth.token,
                                      widget.datosCoti[0],
                                      int.parse(widget.necesarios[0].toString()),
                                      widget.datosCoti[1],
                                      widget.necesarios[1],
                                      widget.datosCoti[2],
                                      widget.datosCoti[3],
                                      widget.necesarios[2],
                                      widget.datosCoti[4],
                                      bool.parse(widget.necesarios[3]),
                                      int.parse(widget.necesarios[4]),
                                      double.parse(widget.necesarios[7]),
                                      widget.suplementos,
                                      widget.datosCoti[5],
                                      widget.datosCoti[6],
                                      widget.datosCoti[7],
                                      widget.datosCoti[8],
                                      widget.necesarios[6],
                                      widget.datosCoti[9],
                                      widget.formatoPago,
                                      auth.idRegion);
                                  print('Esto es response $response');
                                  if (response is int) {
                                    idCotizacion = response.toString();
                                    final response2 = await DatosContratacion().datosContratacion(auth.token, response);
                                    print('Esto es response2 $response2');
                                    if (response2 == 1) {
                                      List<List<String>> viajesList = [];
                                      List<String> viajeData = [];
                                      List<List<String>> invitacionesList = [];
                                      List<String> invitacionesDatass = [];
                                      final res = await InfoCompleta().info(auth.token);
                                      final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
                                      final viajess = await ObtenerViajesSesion().obtenerviajessesion(auth.token);
                                      final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                      String cliente = numCliente[7];
                                      List<String> viajeDatas = [];
                                      List<List<String>> viajesActivos = [];
                                      for (var viaje in viajess['Viajes'] ?? []) {
                                        viajeDatas = [];
                                        viajeDatas.add(viaje['paquete']['Nombre']); //index 0
                                        viajesActivos.add(viajeDatas);
                                      }
                                      for (var viaje in viajess['ViajesInvitados'] ?? []) {
                                        viajeData = [];
                                        viajeData.add(viaje['paquete']['Nombre']); //index 0
                                        viajesActivos.add(viajeData);
                                      }

                                      for (var viaje in res['Viajes'] ?? []) {
                                        viajeData = [];
                                        viajeData.add(viaje['paquete']['Nombre']); //index 0
                                        viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
                                        viajeData.add(viaje['Movimiento']['Referencia']); //index 2
                                        //viajeData.add(viaje['Avance'].toString()); //index 3
                                        viajeData.add(viaje['Suma'].toString()); //index 3
                                        viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
                                        viajeData.add(viaje['Moneda']['Clave']); //index 5
                                        viajeData.add('Ver paquete'); //index 6
                                        viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
                                        viajeData.add(viaje['paquete']['ClavePaquete']);
                                        viajeData.add('1'); //9
                                        viajeData.add(cliente); //10
                                        viajesList.add(viajeData);
                                      }
                                      for (var viaje in res['ViajesInvitados'] ?? []) {
                                        viajeData = [];
                                        viajeData.add(viaje['paquete']['Nombre']); //index 0
                                        viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
                                        viajeData.add(viaje['Movimiento']['Referencia']); //index 2
                                        //viajeData.add(viaje['Avance'].toString()); //index 3
                                        viajeData.add(viaje['Suma'].toString()); //index 3
                                        viajeData.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
                                        viajeData.add(viaje['Moneda']['Clave']); //index 5
                                        viajeData.add('Ver paquete'); //index 6
                                        viajeData.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
                                        viajeData.add(viaje['paquete']['ClavePaquete']); //8
                                        viajeData.add('1'); //9
                                        viajeData.add(cliente); //10
                                        viajesList.add(viajeData);
                                      }
                                      for (var invitacion in invitaciones) {
                                        viajeData = [];
                                        String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
                                        viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                                        viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
                                        viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
                                        viajeData.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
                                        viajeData.add(invitacion['Meta']['Referencia'].toString()); // index 4
                                        viajeData.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
                                        viajeData.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
                                        viajeData.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
                                        viajeData.add(invitacion['Meta']['montoExtra'].toString()); // index 8
                                        viajeData.add('2'); //9
                                        viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
                                        viajeData.add(nombre.toString()); //11
                                        viajesList.add(viajeData);
                                      }
                                      for (var invitacion in invitaciones) {
                                        invitacionesDatass = [];
                                        invitacionesDatass.add(invitacion['IdInvitacion'].toString()); //index 0
                                        invitacionesDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
                                        invitacionesDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
                                        invitacionesDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
                                        invitacionesDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
                                        invitacionesDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
                                        invitacionesDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
                                        invitacionesDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
                                        invitacionesDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
                                        invitacionesDatass.add('2'); //9
                                        invitacionesList.add(List.from(invitacionesDatass));
                                      }
                                      auth.setViajesActivos(viajesActivos);
                                      auth.setInvitacionesPendientes(invitacionesList);
                                      String pantalla = 'Mis Viajes / Mis invitaciones';

                                      await DBHelper.guardarTiempo({
                                        'idviaje': idCotizacion,
                                        'referencia': '',
                                        'horas': widget.disponibilidad.toString(),
                                      });

                                      //Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear','tipoCambio': });
                                      Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': tC});
                                    } else {
                                      print('Mensaje de Error: $response2');
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al generar la cotizacion: $response')));
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isNavigating = false);
                                  }
                                }
                              }
                            : null,
                        child: Text(
                          'Ir a mis viajes',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
