import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:html/parser.dart' as html_parser;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'db_favorites.dart';
import 'filters.dart';
import 'main.dart';
import 'mixpanel_service.dart';
import 'popups.dart';

class PackageImageFP extends StatelessWidget {
  final String url;

  const PackageImageFP({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: fetchImages(url),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Image.asset('assets/images/avatar.png');
        }
        return Image.memory(snapshot.data!, fit: BoxFit.cover, width: 100, height: 100);
      },
    );
  }
}

class ImagenPerfil extends StatefulWidget {
  final double radius;
  const ImagenPerfil({super.key, required this.radius});
  @override
  State<ImagenPerfil> createState() => _ImagenPerfil();
}

class _ImagenPerfil extends State<ImagenPerfil> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    //String url = 'https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}';
    String url = 'https://service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}';
    return CircleAvatar(
      radius: 30,
      backgroundColor: Colors.transparent,
      child: ClipOval(
        child: SizedBox(
          width: (22) * 2,
          height: (22) * 2,
          child: auth.isLoggedIn
              ? (auth.fotoPerfilRS != '')
                    ? Image.network(auth.fotoPerfilRS)
                    : (auth.userID != '')
                    ? PackageImageFP(url: url)
                    : Image.asset('assets/images/avatar.png', fit: BoxFit.cover)
              : Image.asset('assets/images/avatar.png', fit: BoxFit.cover),
        ),
      ),
      /*
      backgroundImage: auth.isLoggedIn
          ? ((auth.fotoPerfilRS != '')
              ? NetworkImage(auth.fotoPerfilRS)
              : (auth.userID != '')
                  ? NetworkImage(url)
                  : AssetImage('assets/images/avatar.png'))
          : AssetImage('assets/images/avatar.png'),
      */
    );
  }
}

class EndDrawer extends StatefulWidget {
  final String tC;
  const EndDrawer({super.key, required this.tC});

  @override
  State<EndDrawer> createState() => _EndDrawer();
}

class _EndDrawer extends State<EndDrawer> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    return Drawer(
      backgroundColor: Color(0xFFEFEAE4),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_outlined, color: Color(0xFF014C82), size: 30),
                  ),
                  Image.asset('assets/images/menubar.png', width: kIsWeb ? screenWidth * 0.1 : screenWidth * 0.4),
                ],
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Text('T.C. \$${widget.tC}', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
                  SizedBox(width: 30),
                  Row(
                    children: <Widget>[
                      Text("USD"),
                      SizedBox(width: 5),
                      FlutterSwitch(
                        value: auth.isUSD,
                        onToggle: (value) {
                          auth.setUSD(value);
                          if (!value) {
                            showDialog(context: context, builder: (context) => const CambioDePesosADolares());
                          }
                        },
                        activeColor: Color(0xFFFF8027),
                        inactiveColor: Colors.white,
                        activeToggleColor: Colors.white,
                        inactiveToggleColor: Color(0xFFFF8027),
                        borderRadius: 40.0,
                        padding: 2.5,
                        toggleSize: 20.0,
                        width: 60,
                        height: 22,
                        switchBorder: Border.all(color: Colors.orange, width: 2),
                      ),
                      SizedBox(width: 5),
                      Text("MXN"),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      auth.usuario,
                      style: TextStyle(color: Color(0XFFFF8027), fontSize: 17, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              if (auth.isLoggedIn)
                TextButton(
                  onPressed: auth.isLoggedIn
                      ? () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            final response2 = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                            if (kDebugMode) {
                              print(response2);
                              print(response2[6]);
                              print(auth.token);
                            }
                            Navigator.pushNamed((context.mounted) ? context : context, '/profile', arguments: {'info': response2});
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        }
                      : null,
                  child: Text(
                    'Editar Perfil',
                    style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              if (auth.isLoggedIn) SizedBox(height: 20),
              if (!auth.isLoggedIn) SizedBox(height: 30),
              TextButton(
                onPressed: () async {
                  List<List<String>> datosPantalla = [];
                  List<List<String>> viajesFinalizadoss = [];
                  List<List<String>> datosTarjetas = [];
                  List<List<String>> viajesList = [];
                  List<String> viajeData = [];
                  final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
                  datosPantalla = await ObtenerViajesImpago().obtenerviajesimpago(auth.token);
                  viajesFinalizadoss = await ObtenerViajesFinalizados().obtenerviajesfinalizados(auth.token);
                  final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                  final res = await InfoCompleta().info(auth.token);
                  if (tarjetasGuardadas['status'] == 200) {
                    final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                    datosTarjetas = obtenerTarjetas;
                  } else if (tarjetasGuardadas['status'] == 400) {
                    datosTarjetas = [];
                  }
                  final datosConvertidos = datos.map((fila) {
                    return fila.values.map((valor) => valor.toString()).toList();
                  }).toList();
                  for (var viaje in res['Viajes'] ?? []) {
                    viajeData = [];
                    viajeData.add(viaje['paquete']['Nombre']); //index 0
                    viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
                    viajeData.add(viaje['Movimiento']['Referencia']); //index 2
                    viajesList.add(viajeData);
                  }
                  auth.setViajesActivos(viajesList);
                  auth.setViajesVencidos(datosPantalla.length);
                  auth.setViajesFinzalizados(viajesFinalizadoss.length);
                  auth.setBilletera(datosTarjetas.length);
                  auth.setFavoritos(datosConvertidos.length);
                  Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                },
                child: Text(
                  "Inicio",
                  style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                TextButton(
                  onPressed: () {
                    if (_isNavigating) return;
                    setState(() => _isNavigating = true);
                    try {} finally {
                      if (mounted) {
                        setState(() => _isNavigating = false);
                      }
                    }
                  },
                  child: Text(
                    "Solicitudes de cambio ${auth.isLoggedIn ? '(0)' : ''}",
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                TextButton(
                  onPressed: () {},
                  child: Text(
                    "Notificaciones ${auth.isLoggedIn ? '(0)' : ''}",
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 5, bottom: 5, left: 40),
                  child: Divider(color: Color(0xFFFF8027), thickness: 3),
                ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          String pantalla = 'Mis Viajes / Mis invitaciones';
                          List<List<String>> viajesList = [];
                          List<String> viajeData = [];
                          final res = await InfoCompleta().info(auth.token);
                          final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
                          final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                          String cliente = numCliente[7];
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
                            viajeData.add(viaje['paquete']['ClavePaquete']); //8
                            viajeData.add('1'); //9
                            viajeData.add(cliente);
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
                            viajeData.add(cliente);

                            viajesList.add(viajeData);
                          }
                          for (var invitacion in invitaciones) {
                            if (invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1') {
                              viajeData = [];
                              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
                              viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); //index 1
                              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); //index 2
                              viajeData.add(invitacion['Meta']['Id_Meta'].toString()); //index 3
                              viajeData.add(invitacion['Meta']['Referencia'].toString()); //index 4
                              viajeData.add(invitacion['Meta']['Monto_Pagado'].toString()); //index 5
                              viajeData.add(invitacion['Meta']['Monto_A_Pagar'].toString()); //index 6
                              viajeData.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); //index 7
                              viajeData.add(invitacion['Meta']['montoExtra'].toString());
                              viajeData.add('2'); //9
                              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
                              viajeData.add(nombre.toString()); //11
                              viajesList.add(viajeData);
                            }
                          }
                          auth.setViajesActivos(viajesList);
                          //print(auth.viajesActivos);
                          Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'inicio', 'tipoCambio': widget.tC});
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Mi viaje / Mis invitaciones ${auth.isLoggedIn ? '(${auth.viajesActivos.length})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
                        final datosConvertidos = datos.map((fila) {
                          return fila.values.map((valor) => valor.toString()).toList();
                        }).toList();
                        //print(datosConvertidos);
                        auth.setFavoritos(datosConvertidos.length);
                        Navigator.push(context, MaterialPageRoute(builder: (context) => FavoritosN(favoritos: datosConvertidos)));
                      }
                    : null,
                child: Text(
                  "Mis favoritos ${auth.isLoggedIn ? '(${auth.favoritos})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          List<List<String>> datosPantalla = [];
                          datosPantalla = await ObtenerViajesImpago().obtenerviajesimpago(auth.token);
                          //Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': datosPantalla, 'opcion': 'perdidos', 'tipoCambio': widget.tC});
                          auth.setViajesVencidos(datosPantalla.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViajesImpago(datosViajes: datosPantalla, tC: widget.tC),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Viajes vencidos ${auth.isLoggedIn ? '(${auth.viajesVencidos})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          final viajesFinalizados = await ObtenerViajesFinalizados().obtenerviajesfinalizados(auth.token);
                          //print(viajesFinalizados);
                          auth.setViajesFinzalizados(viajesFinalizados.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViajesFinalizados(datos: viajesFinalizados, movimientos: [], tC: widget.tC,),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Viajes finalizados ${auth.isLoggedIn ? '(${auth.viajesFinalizados})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          List<List<String>> datosTarjetas = [];
                          final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                          if (tarjetasGuardadas['status'] == 200) {
                            final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                            //print(obtenerTarjetas);
                            datosTarjetas = obtenerTarjetas;
                          } else if (tarjetasGuardadas['status'] == 400) {
                            datosTarjetas = [];
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tarjetasGuardadas['message'] ?? 'Ocurrió un error inesperado')));
                          }
                          auth.setBilletera(datosTarjetas.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Billetera(datosTarjetas: datosTarjetas, tC: widget.tC),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Billetera ${auth.isLoggedIn ? '(${auth.billetera})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              Spacer(),
              !auth.isLoggedIn
                  ? TextButton(
                      onPressed: () {
                        showDialog(context: context, builder: (context) => const PDialog());
                      },
                      child: Text(
                        "Crear cuenta / Iniciar sesión",
                        style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                      ),
                    )
                  : SizedBox(height: 1),
              Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: Column(
                    children: <Widget>[
                      auth.isLoggedIn
                          ? TextButton(
                              onPressed: () {
                                showDialog(context: context, builder: (context) => CerrarSesionDialog());
                              },
                              child: Text(
                                "Cerrar sesión",
                                style: TextStyle(color: Color(0XFF014C82), fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                            )
                          : SizedBox(height: 1),
                      TextButton(
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            /*
                            final preguntas = await PreguntasFrecuentesA().preguntasfrecuentesa(auth.token);
                            if (kDebugMode) {
                              print(preguntas);
                            }
                            */
                            final preguntas = [
                              [
                                '¿Por qué contratar Grantour?',
                                'Porque te ofrecemos viajes 100 % seguros, con circuitos planeados, planes de pago flexibles y la libertad de gestionar todo desde tu app. Confía en nosotros para vivir tupróxima experiencia sin preocupaciones',
                              ],
                              ['¿Grantour es real?,¿Dónde están ubicados?', 'Nos encontramos ubicados en: Rio Lerma 94 – Interior 3 Oficina D, Colonia Cuauhtémoc Delegación Cuauhtémoc, Ciudad de México, CP: 06500.'],
                              ['¿Qué incluyen nuestros paquetes?', 'Vuelo redondo, alojamiento, guías de habla hispana, traslados, equipaje.'],
                              ['¿Cuáles son los planes de pago?', 'Contamos con 3 planes de pago: \n1.- Cuotas \n2.- Meses diferidos \n3.- Plan MIX'],
                              ['¿Dónde puedo encontrar la AppGrantour?', 'La encuentras en AppStore (iOS) y Play Store (Android).'],
                              ['¿Qué se necesita para usar la App Grantour?', 'Nada, puedes visualizar todo nuestro contenido en la app sin necesidad de crear una cuenta.'],
                              [
                                '¿Grantour emite facturas?',
                                'Sí, tanto a personas físicas como morales una vez que se adquieren sus servicios contratados. De igual forma puedes descargar tu estado de cuenta mensual en nuestra plataforma, donde podrás visualizar tus abonos y compras.',
                              ],
                            ];
                            Navigator.pushNamed((context.mounted) ? context : context, '/helpcenter', arguments: {'preguntas': preguntas});
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Text(
                          "Preguntas frecuentes",
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const VersionText(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EndDrawerAV extends StatefulWidget {
  final String tC;
  const EndDrawerAV({super.key, required this.tC});

  @override
  State<EndDrawerAV> createState() => _EndDrawerAV();
}

class _EndDrawerAV extends State<EndDrawerAV> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    return Drawer(
      backgroundColor: Color(0xFFEFEAE4),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close_outlined, color: Color(0xFF014C82), size: 30),
                  ),
                  Image.asset('assets/images/menubar.png', width: kIsWeb ? screenWidth * 0.1 : screenWidth * 0.4),
                ],
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      auth.usuario,
                      style: TextStyle(color: Color(0XFFFF8027), fontSize: 17, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              if (auth.isLoggedIn)
                TextButton(
                  onPressed: auth.isLoggedIn
                      ? () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            final response2 = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                            if (kDebugMode) {
                              print(response2);
                              print(response2[6]);
                              print(auth.token);
                            }
                            Navigator.pushNamed((context.mounted) ? context : context, '/profile', arguments: {'info': response2});
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        }
                      : null,
                  child: Text(
                    'Editar Perfil',
                    style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              if (auth.isLoggedIn) SizedBox(height: 20),
              if (!auth.isLoggedIn) SizedBox(height: 30),
              TextButton(
                onPressed: () async {
                  List<List<String>> datosPantalla = [];
                  List<List<String>> viajesFinalizadoss = [];
                  List<List<String>> datosTarjetas = [];
                  List<List<String>> viajesList = [];
                  List<String> viajeData = [];
                  final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
                  datosPantalla = await ObtenerViajesImpago().obtenerviajesimpago(auth.token);
                  viajesFinalizadoss = await ObtenerViajesFinalizados().obtenerviajesfinalizados(auth.token);
                  final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                  final res = await InfoCompleta().info(auth.token);
                  if (tarjetasGuardadas['status'] == 200) {
                    final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                    datosTarjetas = obtenerTarjetas;
                  } else if (tarjetasGuardadas['status'] == 400) {
                    datosTarjetas = [];
                  }
                  final datosConvertidos = datos.map((fila) {
                    return fila.values.map((valor) => valor.toString()).toList();
                  }).toList();
                  for (var viaje in res['Viajes'] ?? []) {
                    viajeData = [];
                    viajeData.add(viaje['paquete']['Nombre']); //index 0
                    viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
                    viajeData.add(viaje['Movimiento']['Referencia']); //index 2
                    viajesList.add(viajeData);
                  }
                  auth.setViajesActivos(viajesList);
                  auth.setViajesVencidos(datosPantalla.length);
                  auth.setViajesFinzalizados(viajesFinalizadoss.length);
                  auth.setBilletera(datosTarjetas.length);
                  auth.setFavoritos(datosConvertidos.length);
                  Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                },
                child: Text(
                  "Inicio",
                  style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                TextButton(
                  onPressed: () {
                    if (_isNavigating) return;
                    setState(() => _isNavigating = true);
                    try {} finally {
                      if (mounted) {
                        setState(() => _isNavigating = false);
                      }
                    }
                  },
                  child: Text(
                    "Solicitudes de cambio ${auth.isLoggedIn ? '(0)' : ''}",
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                TextButton(
                  onPressed: () {},
                  child: Text(
                    "Notificaciones ${auth.isLoggedIn ? '(0)' : ''}",
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              if (auth.isLoggedIn && auth.viajesActivos.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 5, bottom: 5, left: 40),
                  child: Divider(color: Color(0xFFFF8027), thickness: 3),
                ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          String pantalla = 'Mis Viajes / Mis invitaciones';
                          List<List<String>> viajesList = [];
                          List<String> viajeData = [];
                          final res = await InfoCompleta().info(auth.token);
                          final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
                          final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                          String cliente = numCliente[7];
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
                            viajeData.add(viaje['paquete']['ClavePaquete']); //8
                            viajeData.add('1'); //9
                            viajeData.add(cliente);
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
                            viajeData.add(cliente);
                            viajesList.add(viajeData);
                          }
                          for (var invitacion in invitaciones) {
                            if (invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1') {
                              viajeData = [];
                              String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
                              viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                              viajeData.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); //index 1
                              viajeData.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); //index 2
                              viajeData.add(invitacion['Meta']['Id_Meta'].toString()); //index 3
                              viajeData.add(invitacion['Meta']['Referencia'].toString()); //index 4
                              viajeData.add(invitacion['Meta']['Monto_Pagado'].toString()); //index 5
                              viajeData.add(invitacion['Meta']['Monto_A_Pagar'].toString()); //index 6
                              viajeData.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); //index 7
                              viajeData.add(invitacion['Meta']['montoExtra'].toString());
                              viajeData.add('2'); //9
                              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
                              viajeData.add(nombre.toString()); //11
                              viajesList.add(viajeData);
                            }
                          }
                          auth.setViajesActivos(viajesList);
                          //print(auth.viajesActivos);
                          Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'inicio', 'tipoCambio': widget.tC});
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Mi viaje / Mis invitaciones ${auth.isLoggedIn ? '(${auth.viajesActivos.length})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
                        final datosConvertidos = datos.map((fila) {
                          return fila.values.map((valor) => valor.toString()).toList();
                        }).toList();
                        //print(datosConvertidos);
                        auth.setFavoritos(datosConvertidos.length);
                        Navigator.push(context, MaterialPageRoute(builder: (context) => FavoritosN(favoritos: datosConvertidos)));
                      }
                    : null,
                child: Text(
                  "Mis favoritos ${auth.isLoggedIn ? '(${auth.favoritos})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          List<List<String>> datosPantalla = [];
                          datosPantalla = await ObtenerViajesImpago().obtenerviajesimpago(auth.token);
                          //Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': datosPantalla, 'opcion': 'perdidos', 'tipoCambio': widget.tC});
                          auth.setViajesVencidos(datosPantalla.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViajesImpago(datosViajes: datosPantalla, tC: widget.tC),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Viajes vencidos ${auth.isLoggedIn ? '(${auth.viajesVencidos})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          final viajesFinalizados = await ObtenerViajesFinalizados().obtenerviajesfinalizados(auth.token);
                          //print(viajesFinalizados);
                          auth.setViajesFinzalizados(viajesFinalizados.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViajesFinalizados(datos: viajesFinalizados, movimientos: [], tC: widget.tC,),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Viajes finalizados ${auth.isLoggedIn ? '(${auth.viajesFinalizados})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: auth.isLoggedIn
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          List<List<String>> datosTarjetas = [];
                          final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                          if (tarjetasGuardadas['status'] == 200) {
                            final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                            //print(obtenerTarjetas);
                            datosTarjetas = obtenerTarjetas;
                          } else if (tarjetasGuardadas['status'] == 400) {
                            datosTarjetas = [];
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tarjetasGuardadas['message'] ?? 'Ocurrió un error inesperado')));
                          }
                          auth.setBilletera(datosTarjetas.length);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Billetera(datosTarjetas: datosTarjetas, tC: widget.tC),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: Text(
                  "Billetera ${auth.isLoggedIn ? '(${auth.billetera})' : ''}",
                  style: auth.isLoggedIn ? TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500) : TextStyle(color: Color(0XFF7A7474), fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ),
              Spacer(),
              !auth.isLoggedIn
                  ? TextButton(
                      onPressed: () {
                        showDialog(context: context, builder: (context) => const PDialog());
                      },
                      child: Text(
                        "Crear cuenta / Iniciar sesión",
                        style: TextStyle(color: Color(0XFF014C82), fontSize: 17, fontWeight: FontWeight.w500),
                      ),
                    )
                  : SizedBox(height: 1),
              Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(1),
                  child: Column(
                    children: <Widget>[
                      auth.isLoggedIn
                          ? TextButton(
                              onPressed: () {
                                showDialog(context: context, builder: (context) => CerrarSesionDialog());
                              },
                              child: Text(
                                "Cerrar sesión",
                                style: TextStyle(color: Color(0XFF014C82), fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                            )
                          : SizedBox(height: 1),
                      TextButton(
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            /*
                            final preguntas = await PreguntasFrecuentesA().preguntasfrecuentesa(auth.token);
                            if (kDebugMode) {
                              print(preguntas);
                            }
                            */
                            final preguntas = [
                              [
                                '¿Por qué contratar Grantour?',
                                'Porque te ofrecemos viajes 100 % seguros, con circuitos planeados, planes de pago flexibles y la libertad de gestionar todo desde tu app. Confía en nosotros para vivir tupróxima experiencia sin preocupaciones',
                              ],
                              ['¿Grantour es real?,¿Dónde están ubicados?', 'Nos encontramos ubicados en: Rio Lerma 94 – Interior 3 Oficina D, Colonia Cuauhtémoc Delegación Cuauhtémoc, Ciudad de México, CP: 06500.'],
                              ['¿Qué incluyen nuestros paquetes?', 'Vuelo redondo, alojamiento, guías de habla hispana, traslados, equipaje.'],
                              ['¿Cuáles son los planes de pago?', 'Contamos con 3 planes de pago: \n1.- Cuotas \n2.- Meses diferidos \n3.- Plan MIX'],
                              ['¿Dónde puedo encontrar la AppGrantour?', 'La encuentras en AppStore (iOS) y Play Store (Android).'],
                              ['¿Qué se necesita para usar la App Grantour?', 'Nada, puedes visualizar todo nuestro contenido en la app sin necesidad de crear una cuenta.'],
                              [
                                '¿Grantour emite facturas?',
                                'Sí, tanto a personas físicas como morales una vez que se adquieren sus servicios contratados. De igual forma puedes descargar tu estado de cuenta mensual en nuestra plataforma, donde podrás visualizar tus abonos y compras.',
                              ],
                            ];
                            Navigator.pushNamed((context.mounted) ? context : context, '/helpcenter', arguments: {'preguntas': preguntas});
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Text(
                          "Preguntas frecuentes",
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const VersionText(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<Map<String, String>> cargarCiudadesIATA() async {
  final String contenido = await rootBundle.loadString('assets/ciudades_iata_ampliado.json');
  final List<dynamic> datos = jsonDecode(contenido);
  return {for (var item in datos) item['ciudad'].toString().toLowerCase(): item['codigo_iata'].toString().toUpperCase()};
}

class WebFechasDrawer extends StatefulWidget {
  final bool isOpen;
  final double width;
  final VoidCallback onClose;
  final List<String> detalles;
  //final

  const WebFechasDrawer({super.key, required this.isOpen, required this.onClose, required this.width, required this.detalles});
  @override
  State<WebFechasDrawer> createState() => _WebFechasDrawer();
}

class _WebFechasDrawer extends State<WebFechasDrawer> {
  bool isFavorito = false;
  bool _isDisposed = false;
  bool mostrarTodos = false;
  int? expandedIndex;
  final ScrollController _scrollController = ScrollController();
  List<List<String>> calendario = [];
  int pasoActual = 1;
  int pasoAyB = 1;
  double montoAntesPlan = 0.0;
  String fechaSeleccionada = '';
  List<List<String>> cambiarA = [
    ['Cuotas'],
    ['Meses Diferidos'],
    ['Plan Mix'],
  ];
  List<List<String>> listado = [];
  List<List<String>> creditos = [];
  List<List<String>> michaMicha = [];
  List<List<String>> creditCard = [];
  List<String> diferido = [];
  double total = 0.0;
  int? _selectedMes = 3;
  int? _selectedMesH = 3;
  Map<dynamic, dynamic> mensualidadesMap = {};
  Map<dynamic, dynamic> mensualidadesMMap = {};

  double precioFHD = 0.0;
  String totalFormateadoD = '';
  String totalFormateadoPM = '';
  String precioFCCM = '';
  String precioFCCD = '';
  String totalFormateadoPMD = '';
  int mesesSmart = 0;
  String smartMonto = '';
  double tasaGeneral = 0.0;
  bool isUSD = true;
  String totalSmart = '';
  List<String> formatoPago = [];
  List<String> formatoPago2 = [];
  String totalCredito = '';
  int mesesCredito = 0;
  double montoTotaldelTotal = 0.0;
  String fecha = '';

  @override
  void didUpdateWidget(covariant WebFechasDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detalles != widget.detalles && widget.detalles.length > 6) {
      _cargarDetalles();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _cargarDetalles() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final calendarioV = await Calendario().calendario(auth.token, widget.detalles[7]);
      if (_isDisposed) return;
      setState(() {
        calendario = calendarioV;
      });
    } catch (e) {
      if (_isDisposed) return;
      if (!mounted) {
        /*
        setState(() {
          isLoadingDetalles = false;
        });
        */
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.detalles.isEmpty) {
      return const SizedBox.shrink();
    }
    final auth = Provider.of<AuthProvider>(context);
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      top: 0,
      bottom: 0,
      right: widget.isOpen ? 0 : -widget.width,
      child: Material(
        elevation: 20,
        child: Container(
          width: widget.width,
          color: Colors.white24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _contenidoPrincipal()),
              ),
              /*
              Align(
                alignment: Alignment.topRight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      auth.usuario,
                      style: TextStyle(color: Color(0XFF014C82), fontSize: 40, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.end,
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Color(0XFFFF8027)),
                      onPressed: widget.onClose,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    widget.detalles[0],
                    style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: Icon(isFavorito ? Icons.favorite : Icons.favorite_border, color: Color(0XFF014C82), size: 35),
                    onPressed: () async {
                      if (!auth.isLoggedIn) {
                        showDialog(context: context, builder: (context) => const DialogPrueba());
                        return;
                      }
                      if (isFavorito) {
                      } else {}
                      setState(() {
                        isFavorito = !isFavorito;
                      });
                    },
                  ),
                ],
              ),
              Text.rich(
                TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: 'VISITAS: ',
                      style: TextStyle(fontWeight: FontWeight.w900, color: Color(0XFF7A7474)),
                    ),
                    TextSpan(
                      text: widget.detalles[5],
                      style: TextStyle(fontWeight: FontWeight.normal, color: Color(0XFF7A7474)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Icon(Icons.sunny, color: Color(0XFF7A7474)),
                  SizedBox(width: 10),
                  Text(
                    '${widget.detalles[1]} días',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                  ),
                ],
              ),
              if (pasoActual == 1) SizedBox(height: 15),
              if (pasoActual == 1)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFFF8027),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    /*
                                  setState(() {
                                    widget.onClose = false;
                                    _showFechasDrawer = true;

                                  });
                                  */
                  },
                  child: Text('Ver Itinerario', style: TextStyle(color: Colors.white, fontSize: 15)),
                ),
              SizedBox(height: 25),
              Container(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 25),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Paso 1',
                          style: TextStyle(color: pasoActual == 1 ? Color(0XFF014C82) : Colors.black, fontWeight: pasoActual == 1 ? FontWeight.w900 : FontWeight.normal),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Fecha de salida',
                          style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 15),
                        fecha == ''
                            ? Text(' - ')
                            : Text(
                                fecha,
                                style: TextStyle(color: pasoActual == 1 ? Color(0XFF014C82) : Color(0XFFFF8027), fontWeight: FontWeight.bold),
                              ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Paso 2',
                          style: TextStyle(
                            color: pasoActual == 1
                                ? Color(0XFF7A7474)
                                : pasoActual == 2
                                ? Color(0XFF014C82)
                                : Colors.black,
                            fontWeight: pasoActual == 2 ? FontWeight.w900 : FontWeight.normal,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Pasajeros',
                          style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 15),
                        Text('variable de pasajeros'),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Paso 3'),
                        SizedBox(height: 5),
                        Text(
                          'Forma de Pago',
                          style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 15),
                        Text('variable de forma de pago'),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: () {}, child: Text('')),
              //SizedBox(height: 20),
              Expanded(
                child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _contenidoPorPaso()),
              ),
              */
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenidoPrincipal() {
    switch (pasoAyB) {
      case 1:
        return _contenidoCotizador();
      case 2:
        return _contenidoCarritoCompra();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _contenidoCotizador() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.topRight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                auth.usuario,
                style: TextStyle(color: Color(0XFF014C82), fontSize: 40, fontWeight: FontWeight.w700),
                textAlign: TextAlign.end,
              ),
              IconButton(
                icon: Icon(Icons.close, color: Color(0XFFFF8027)),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              widget.detalles[0],
              style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700),
            ),
            IconButton(
              icon: Icon(isFavorito ? Icons.favorite : Icons.favorite_border, color: Color(0XFF014C82), size: 35),
              onPressed: () async {
                if (!auth.isLoggedIn) {
                  showDialog(context: context, builder: (context) => const DialogPrueba());
                  return;
                }
                if (isFavorito) {
                } else {}
                setState(() {
                  isFavorito = !isFavorito;
                });
              },
            ),
          ],
        ),
        Text.rich(
          TextSpan(
            children: <TextSpan>[
              TextSpan(
                text: 'VISITAS: ',
                style: TextStyle(fontWeight: FontWeight.w900, color: Color(0XFF7A7474)),
              ),
              TextSpan(
                text: widget.detalles[5],
                style: TextStyle(fontWeight: FontWeight.normal, color: Color(0XFF7A7474)),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Row(
          children: <Widget>[
            Icon(Icons.sunny, color: Color(0XFF7A7474)),
            SizedBox(width: 10),
            Text(
              '${widget.detalles[1]} días',
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
            ),
          ],
        ),
        if (pasoActual == 1) SizedBox(height: 15),
        if (pasoActual == 1)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0XFFFF8027),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              /*
                                  setState(() {
                                    widget.onClose = false;
                                    _showFechasDrawer = true;

                                  });
                                  */
            },
            child: Text('Ver Itinerario', style: TextStyle(color: Colors.white, fontSize: 15)),
          ),
        SizedBox(height: 25),
        Container(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 25),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Paso 1',
                    style: TextStyle(color: pasoActual == 1 ? Color(0XFF014C82) : Colors.black, fontWeight: pasoActual == 1 ? FontWeight.w900 : FontWeight.normal),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Fecha de salida',
                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 15),
                  fecha == ''
                      ? Text(' - ')
                      : Text(
                          fecha,
                          style: TextStyle(color: pasoActual == 1 ? Color(0XFF014C82) : Color(0XFFFF8027), fontWeight: FontWeight.bold),
                        ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Paso 2',
                    style: TextStyle(
                      color: pasoActual == 1
                          ? Color(0XFF7A7474)
                          : pasoActual == 2
                          ? Color(0XFF014C82)
                          : Colors.black,
                      fontWeight: pasoActual == 2 ? FontWeight.w900 : FontWeight.normal,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Pasajeros',
                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 15),
                  Text('variable de pasajeros'),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Paso 3'),
                  SizedBox(height: 5),
                  Text(
                    'Forma de Pago',
                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 15),
                  Text('variable de forma de pago'),
                ],
              ),
            ],
          ),
        ),
        TextButton(onPressed: () {}, child: Text('')),
        //SizedBox(height: 20),
        Expanded(
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _contenidoPorPaso()),
        ),
      ],
    );
  }

  Widget _contenidoPorPaso() {
    switch (pasoActual) {
      case 1:
        return _listaFechas();
      case 2:
        return _seleccionPasajeros();
      case 3:
        return _formaPago();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _listaFechas() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thumbVisibility: MaterialStateProperty.all(true),
        trackVisibility: MaterialStateProperty.all(true),
        thickness: MaterialStateProperty.all(8),
        radius: const Radius.circular(10),
        thumbColor: MaterialStateProperty.all(const Color(0XFF014C82)), // AZUL
        trackColor: MaterialStateProperty.all(Colors.white), // BLANCO
      ),
      child: Scrollbar(
        controller: _scrollController,
        child: ListView(
          controller: _scrollController,
          padding: EdgeInsets.zero,
          children: [
            if (mostrarTodos)
              Text(
                '${calendario.length} fechas encontradas',
                style: TextStyle(color: Color(0XFF014C82), fontSize: 18, fontWeight: FontWeight.bold),
              ),
            SizedBox(height: 12),
            ...List.generate(mostrarTodos ? calendario.length : (calendario.length > 3 ? 3 : calendario.length), (index) {
              List<String> iconos = ['1comida', '3wifi', '4enchufe', '2maleta'];
              DateTime fechaNormal = DateTime.parse(calendario[index][0]);
              DateTime nuevaFecha = fechaNormal.add(Duration(days: int.parse(widget.detalles[1])));
              String fechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaNormal);
              String nFechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(nuevaFecha);
              int estado = int.parse(calendario[index][2]);
              String texto;
              switch (estado) {
                case 1:
                  texto = 'Agotados';
                  break;
                case 2:
                  texto = 'Pocos';
                  break;
                case 3:
                  texto = 'Limitados';
                  break;
                case 4:
                  texto = 'Disponible';
                  break;
                default:
                  texto = 'Estado desconocido';
              }
              int.parse(calendario[index][4]);
              int valor = int.parse(calendario[index][6]) - int.parse(calendario[index][4]);
              return Container(
                margin: EdgeInsets.only(bottom: 20),
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                color: Colors.white,
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('Del $fechaEspanol al $nFechaEspanol', style: TextStyle(fontWeight: FontWeight.bold)),
                        Container(
                          decoration: BoxDecoration(
                            color: (estado == 4 ? Color(0X3357AD5A) : (estado == 3 ? Color(0X33F5A832) : (estado == 2 ? Colors.red[100] : Colors.black12))),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: estado == 4
                                  ? Color(0XFF57AD5A)
                                  : estado == 3
                                  ? Color(0XFFF5A832)
                                  : estado == 2
                                  ? Colors.red
                                  : Colors.black,
                              width: 2,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          child: Text(
                            texto,
                            style: TextStyle(
                              color: estado == 4
                                  ? Color(0XFF57AD5A)
                                  : estado == 3
                                  ? Color(0XFFF5A832)
                                  : estado == 2
                                  ? Colors.red
                                  : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          children: <Widget>[
                            Text(
                              'Desde ',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                            ),
                            Text('\$${widget.detalles[3]}', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('por persona', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          children: <Widget>[
                            Text(
                              'Impuesto',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                            ),
                            Text('\$', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('por persona', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          children: <Widget>[
                            Text(
                              'Suplemento',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                            ),
                            Text('\$${calendario[index][5]}', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('por persona', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Color(0XFFFF8027)),
                          onPressed: () async {
                            int numAero = 0;
                            final aerolinea = await ProvedorVuelo().provedorvuelo(auth.token, widget.detalles[7]);
                            final boletos = await IncluyePaquete().incluyepaquete(token, int.parse(widget.detalles[6]));
                            final incluyeHtml = boletos['Incluye'] as String;
                            final exp = RegExp(r'<li>(.*?)</li>', caseSensitive: false);
                            final match = exp.firstMatch(incluyeHtml);
                            String? primerLi = '';

                            if (match != null) {
                              primerLi = match.group(1);
                              if (kDebugMode) {
                                print(primerLi);
                              }
                            } else {
                              if (kDebugMode) {
                                print('No se encontró ningún <li>');
                              }
                            }
                            List<List<String>> obtenerOrigenDestino(String texto) {
                              texto = texto.replaceAll('//', ' –').replaceAll('-', ' –').replaceAll('/', ' –').replaceAll(' /', ' –').replaceAll(RegExp(r'\s*\(.*?\)'), '');

                              final exp = RegExp(r'((México|Monterrey|Guadalajara|Cancún|Mex|Tgz|Cun).*?(México|Monterrey|Guadalajara|Cancún|Mex|Tgz|Cun))', caseSensitive: false);
                              final match = exp.firstMatch(texto);

                              if (match == null) return [];

                              final ciudadesTexto = match.group(1)!;

                              List<String> ciudades = ciudadesTexto.split(RegExp(r'\s*–\s*')).map((e) => e.trim()).toList();

                              List<List<String>> resultado = [];

                              for (int i = 0; i < ciudades.length - 1; i++) {
                                resultado.add([ciudades[i], ciudades[i + 1]]);
                              }

                              return resultado;
                            }

                            final ciu = obtenerOrigenDestino(primerLi!);
                            Future<Map<String, String>> obtenerCodigosIATA(List<List<String>> ciu) async {
                              String origenes = '';
                              String destinos = '';

                              if (ciu.length <= 2) {
                                for (var par in ciu) {
                                  String orgg = par[0];
                                  String ddess = par[1];

                                  if (kDebugMode) {
                                    print("Ciudad origen: $orgg");
                                    print("Ciudad destino: $ddess");
                                  }
                                  Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                                  String? iataOrigen = mapaCiudades[orgg.toLowerCase()];
                                  String? iataDestino = mapaCiudades[ddess.toLowerCase()];

                                  if (iataOrigen != null && iataDestino != null) {
                                    origenes = '$iataOrigen - $iataDestino';
                                    destinos = '$iataDestino - $iataOrigen';
                                    if (kDebugMode) {
                                      print("✅ Código IATA Origen: $iataOrigen");
                                      print("✅ Código IATA Destino: $iataDestino");
                                    }
                                  } else {
                                    if (kDebugMode) {
                                      print("❌ No se encontró alguna ciudad en el archivo.");
                                    }
                                  }
                                }
                              } else {
                                String primerOrigen = ciu.first[0]; // México
                                String primerDestino = ciu.first[1]; // Bogotá

                                String ultimoOrigen = ciu.last[0]; // Bogotá
                                String ultimoDestino = ciu.last[1]; // México

                                if (kDebugMode) {
                                  print("🛫 IDA: $primerOrigen - $primerDestino");
                                  print("🛬 VUELTA: $ultimoOrigen - $ultimoDestino");
                                }
                                Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                                String? iataOrigen = mapaCiudades[primerOrigen.toLowerCase()];
                                String? iataDestino = mapaCiudades[primerDestino.toLowerCase()];
                                String? iataVueltaOrigen = mapaCiudades[ultimoOrigen.toLowerCase()];
                                String? iataVueltaDestino = mapaCiudades[ultimoDestino.toLowerCase()];

                                if (iataOrigen != null && iataDestino != null && iataVueltaOrigen != null && iataVueltaDestino != null) {
                                  origenes = '$iataOrigen - $iataDestino';
                                  destinos = '$iataVueltaOrigen - $iataVueltaDestino';

                                  if (kDebugMode) {
                                    print("✅ Origen IATA ida: $origenes");
                                    print("✅ Origen IATA regreso: $destinos");
                                  }
                                } else {
                                  if (kDebugMode) {
                                    print("❌ No se encontraron todas las ciudades en el mapa.");
                                  }
                                }
                              }
                              return {'origenes': origenes, 'destinos': destinos};
                            }

                            final codigos = await obtenerCodigosIATA(ciu);
                            String destinos = codigos['origenes']!;
                            String origenes = codigos['destinos']!;

                            if (kDebugMode) {
                              print('Estos son los origenes $origenes');
                              print('Estos son los destinos $destinos');
                            }
                            aerolinea.isNotEmpty ? numAero = int.parse(aerolinea[2]) : numAero = 0;
                            showDialog(
                              context: context,
                              builder: (context) {
                                final size = MediaQuery.of(context).size;
                                return Align(
                                  alignment: Alignment.centerRight, // ✅ lado derecho
                                  child: Dialog(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Color(0XFFFF8027), width: 2),
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      width: size.width * 0.4,
                                      height: size.height * 0.8,
                                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: <Widget>[GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/cancelar.png', height: 35, width: 35))],
                                          ),
                                          SizedBox(height: 10),
                                          Text(
                                            'Información del vuelo',
                                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 20),
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Column(
                                                children: <Widget>[
                                                  Text('Aerolínea', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                                  PackageImage(url: 'https://service.dooddo.com/api/Supplier/$numAero/Logo'),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  Text('Salida'),
                                                  SizedBox(height: 10),
                                                  Text(origenes, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                  SizedBox(height: 10),
                                                  Text(DateFormat('EEE dd MMM', 'es_MX').format(fechaNormal), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                  Text('Horario por definir', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  Text('Regreso'),
                                                  SizedBox(height: 10),
                                                  Text(destinos, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                                  SizedBox(height: 10),
                                                  Text(
                                                    DateFormat('EEE dd MMM', 'es_MX').format(fechaNormal.add(Duration(days: int.parse(widget.detalles[1])))),
                                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                                  ),
                                                  Text('Horario por definir', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 20),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Text('Detalles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: <Widget>[
                                                  ...List.generate(iconos.length, (index) {
                                                    return Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Image.asset('assets/images/${iconos[index]}.png', width: 18, height: 18));
                                                  }),
                                                ],
                                              ),
                                              Column(
                                                children: <Widget>[
                                                  Text(
                                                    'Maleta documentada 23 kg',
                                                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 11),
                                                  ),
                                                  Text(
                                                    'Maleta de mano 10 kg',
                                                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 11),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 20),
                                          Divider(color: Color(0XFFFF8027), thickness: 1.5),
                                          SizedBox(height: 20),
                                          Text(
                                            'Información del grupo',
                                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 20),
                                          ),
                                          SizedBox(height: 15),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Row(
                                                children: <Widget>[
                                                  Text('Disponibles:'),
                                                  SizedBox(width: 20),
                                                  Column(
                                                    children: <Widget>[
                                                      Text('$valor', style: TextStyle(fontWeight: FontWeight.bold)),
                                                      Container(
                                                        height: 5, // Grosor
                                                        width: 20, // Largo de la línea
                                                        color: (calendario[index][2] == '4')
                                                            ? Colors.green
                                                            : (calendario[index][2] == '3')
                                                            ? Colors.orange
                                                            : (calendario[index][2] == '2')
                                                            ? Colors.red
                                                            : Colors.transparent, // Color
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: <Widget>[
                                                  Text('Vendidos:'),
                                                  SizedBox(width: 20),
                                                  Text(calendario[index][4], style: TextStyle(fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 20),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: <Widget>[
                                              Container(
                                                height: 5, // Grosor
                                                width: 35, // Largo de la línea
                                                color: (calendario[index][2] == '4')
                                                    ? Colors.green
                                                    : (calendario[index][2] == '3')
                                                    ? Colors.orange
                                                    : (calendario[index][2] == '2')
                                                    ? Colors.red
                                                    : Colors.transparent, // Color
                                              ),
                                              SizedBox(width: 10),
                                              Text('Plazas $texto'),
                                            ],
                                          ),
                                          SizedBox(height: 45),
                                          Center(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: Color(0XFFFF8027)),
                                              onPressed: () {
                                                DateTime fechaFor = DateTime.parse(calendario[index][0]);
                                                String fechaVar = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaFor);
                                                fechaSeleccionada = calendario[index][0];
                                                montoAntesPlan = double.parse(calendario[index][5]) + double.parse(widget.detalles[3]);
                                                setState(() {
                                                  fecha = fechaVar;
                                                });
                                                Navigator.of(context).pop();
                                                setState(() {
                                                  pasoActual = 2;
                                                });
                                              },
                                              child: Text('Confirmar fecha', style: TextStyle(color: Colors.white)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text('Detalles del vuelo', style: TextStyle(color: Colors.white)),
                              Icon(Icons.arrow_forward_ios, color: Colors.white),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            Visibility(
              visible: calendario.length > 3,
              maintainState: true,
              maintainSize: true,
              maintainAnimation: true,
              child: Center(
                child: TextButton(
                  onPressed: () {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      setState(() {
                        mostrarTodos = !mostrarTodos;
                      });
                    });
                  },
                  child: Text(mostrarTodos ? 'Ver menos' : 'Ver más fechas', style: const TextStyle(color: Color(0XFFFF8027))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seleccionPasajeros() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selecciona el número de pasajeros',
          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: [
                Column(
                  children: <Widget>[
                    Text('Adultos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                    Text('16 años o más', style: TextStyle(fontSize: 12, color: Color(0XFF7A7474))),
                  ],
                ),
                SizedBox(width: 55),
                Container(
                  decoration: BoxDecoration(color: Color(0XFFB1DEF8), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.remove, size: 15, color: Color(0XFF014C82)),
                      ),
                      Text(
                        '1',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.add, size: 15, color: Color(0XFF014C82)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Column(
                  children: <Widget>[
                    Text('Niños', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                    Text('1 a 11 años', style: TextStyle(fontSize: 12, color: Color(0XFF7A7474))),
                  ],
                ),
                SizedBox(width: 40),
                Container(
                  decoration: BoxDecoration(color: Color(0XFFB1DEF8), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.remove, size: 15, color: Color(0XFF014C82)),
                      ),
                      Text(
                        '1',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.add, size: 15, color: Color(0XFF014C82)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 40),
        Row(
          children: [
            Column(
              children: <Widget>[
                Text('Infantes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                Text('11 meses a 1 año', style: TextStyle(fontSize: 12, color: Color(0XFF7A7474))),
              ],
            ),
            SizedBox(width: 40),
            Container(
              decoration: BoxDecoration(color: Color(0XFFB1DEF8), borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.remove, size: 15, color: Color(0XFF014C82)),
                  ),
                  Text(
                    '1',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.add, size: 15, color: Color(0XFF014C82)),
                  ),
                ],
              ),
            ),
          ],
        ),
        Divider(color: Color(0XFFFF8027), thickness: 1.5),

        Container(
          child: Row(
            children: <Widget>[
              Column(children: <Widget>[Text('Total'), Text('Suma de Montos'), Text('Por persona')]),

              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0XFFFF8027)),
                onPressed: () async {
                  DateTime fecha = DateTime.parse(fechaSeleccionada);
                  String fechaSalidass = DateFormat('MMddyyyy', 'es_ES').format(fecha);
                  final cie = await ObtenerCIE().obtenercie(auth.token, fechaSalidass);
                  final cuotas = await FormaAhorro().formaahorro(auth.token, widget.detalles[7], montoAntesPlan, fechaSeleccionada);
                  final credito = await FormaCredito().formacredito(auth.token, widget.detalles[7], montoAntesPlan, 1, fechaSeleccionada);
                  final hibrido = await FormaHibrida().formahibrida(auth.token, widget.detalles[7], montoAntesPlan, fechaSeleccionada, 1, cie);
                  if (_isDisposed) return;
                  setState(() {
                    listado = cuotas;
                    creditos = credito;
                    michaMicha = hibrido;
                    creditCard = credito;
                    pasoActual = 3;
                  });
                },
                child: Row(
                  children: <Widget>[
                    Text('Confirmar', style: TextStyle(color: Colors.white)),
                    Icon(Icons.arrow_forward_ios, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _formaPago() {
    final listaFiltrada = creditos.where((item) => item[0].toString() == _selectedMes.toString()).toList();
    final filteredList = michaMicha.where((item) => item[0].toString() == _selectedMesH.toString()).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              'Elige un plan',
              style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w500, fontSize: 20),
            ),
            Spacer(),
            Row(
              children: <Widget>[
                Text("USD", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                SizedBox(width: 5),
                FlutterSwitch(
                  value: isUSD,
                  onToggle: (value) {
                    setState(() {
                      isUSD = value;
                    });
                  },
                  activeColor: Color(0xFFFF8027),
                  inactiveColor: Colors.white,
                  activeToggleColor: Colors.white,
                  inactiveToggleColor: Color(0xFFFF8027),
                  borderRadius: 40.0,
                  padding: 2.5,
                  toggleSize: 20.0,
                  width: 60,
                  height: 22,
                  switchBorder: Border.all(color: Colors.orange, width: 2),
                ),
                SizedBox(width: 5),
                Text("MXN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ],
        ),
        Expanded(
          child: ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
            itemCount: cambiarA.length,
            itemBuilder: (context, index) {
              final isExpanded = expandedIndex == index;
              return Container(
                margin: EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: isExpanded ? null : Border.all(color: Color(0xFFB1DEF8), width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          expandedIndex = isExpanded ? null : index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isExpanded ? Color(0xFFFF8027) : Colors.white,
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(isExpanded ? 10 : 10), bottomRight: Radius.circular(isExpanded ? 10 : 10)),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                cambiarA[index][0],
                                style: TextStyle(color: isExpanded ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 15),
                              ),
                            ),
                            Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: isExpanded ? Colors.white : Color(0xFF014C82), size: 30),
                          ],
                        ),
                      ),
                    ),
                    if (isExpanded)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (cambiarA[index][0] == 'Cuotas')
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  ...List.generate(listado.length, (index) {
                                    total = listado.fold(0.0, (suma, item) {
                                      return suma + (double.tryParse(item[2].toString()) ?? 0.0);
                                    });
                                    //ahorroLength = listado.length;
                                    DateTime fechaNormal = DateTime.parse(listado[index][0]);
                                    String fechaEspanol = DateFormat('dd MMM yyyy', 'es_ES').format(fechaNormal);
                                    formatoPago.clear();
                                    formatoPago = ['1', '100', '${listado.length}', '0', '0.0', '0.0', '1'];
                                    double cantidadD = double.parse(listado[index][2]) * 17.88;
                                    double cantidadP = double.parse(listado[index][2]) / 17.88;
                                    final resultadoLista = NumberFormat("#,###", "en_US").format(cantidadD);
                                    final resultadoDD = NumberFormat("#,###", "en_US").format(cantidadP);
                                    tasaGeneral = 0.0;
                                    return Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('${listado[index][1]}.° pago:', style: TextStyle(fontWeight: FontWeight.w600)),
                                            Text(
                                              fechaEspanol,
                                              style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 11),
                                            ),
                                            Text(
                                              isUSD
                                                  ? (widget.detalles[4] == 'MXN')
                                                        ? '\$${NumberFormat("#,###", "en_US").format(double.parse(listado[index][2]))} MXN' //
                                                        : '\$$resultadoLista MXN'
                                                  : (widget.detalles[4] == 'MXN')
                                                  ? '\$$resultadoDD MXN'
                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(listado[index][2]))} USD',
                                              style: TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                      ],
                                    );
                                  }),
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Total: \$', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                              Text(
                                                isUSD
                                                    ? (widget.detalles[4] == 'MXN')
                                                          ? '${NumberFormat("#,###", "en_US").format(total)} MXN'
                                                          : '${NumberFormat("#,###", "en_US").format(total * double.parse(widget.detalles[17]))} MXN'
                                                    : (widget.detalles[4] == 'MXN')
                                                    ? '${NumberFormat("#,###", "en_US").format(total / double.parse(widget.detalles[17]))} MXN'
                                                    : '${NumberFormat("#,###", "en_US").format(total)} USD',
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 2),
                                          Row(
                                            children: <Widget>[
                                              Text('Aceptamos', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                                              SizedBox(width: 10),
                                              Image.asset('assets/images/tarjetas.png', height: 13, fit: BoxFit.cover),
                                            ],
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            pasoAyB = 2;
                                          });
                                          /*
                                              if (_isNavigating) return;
                                              setState(() => _isNavigating = true);
                                              try {
                                                metodoPago = 'Plan Mensual';
                                                montoTotaldelTotal = double.parse(total.toStringAsFixed(2));
                                                //print(montoTotaldelTotal);
                                                ahorroMonto = isUSD
                                                    ? (datosNecesarios[5] == 'MXN')
                                                    ? NumberFormat("#,###", "en_US").format(total / widget.listado.length)
                                                    : NumberFormat("#,###", "en_US").format((total / widget.listado.length) * double.parse(tC))
                                                    : (datosNecesarios[5] == 'MXN')
                                                    ? NumberFormat("#,###", "en_US").format((total / widget.listado.length) / double.parse(tC))
                                                    : NumberFormat("#,###", "en_US").format(total / widget.listado.length);
                                                MixpanelService.instance.track("Forma de Pago", properties: {"metodo de Pago": metodoPago});
                                                // print('Este es el Formato de pago 1: $formatoPago');
                                                //print('Este es el Formato de pago 2: $formatoPago2');
                                                Navigator.pop(context);
                                              } finally {
                                                if (mounted) {
                                                  setState(() => _isNavigating = false);
                                                }
                                              }
                                              */
                                        },
                                        child: Text(
                                          'Continuar',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            if (cambiarA[index][0] == 'Meses Diferidos')
                              Column(
                                children: <Widget>[
                                  SizedBox(height: 5),
                                  ...List.generate(listaFiltrada.length, (index) {
                                    diferido = creditos.firstWhere((elemento) => elemento[0] == _selectedMes.toString(), orElse: () => []);
                                    List<String> tres = creditos.firstWhere((elemento) => elemento[0] == 3.toString(), orElse: () => []);
                                    List<String> seis = creditos.firstWhere((elemento) => elemento[0] == 6.toString(), orElse: () => []);
                                    List<String> doce = creditos.firstWhere((elemento) => elemento[0] == 12.toString(), orElse: () => []);

                                    double tresss = (double.parse(tres[1]) / double.parse(tres[0]));
                                    double tress = (double.parse(tres[1]) / double.parse(tres[0])) * double.parse(widget.detalles[17]);
                                    double tressss = (double.parse(tres[1]) / double.parse(tres[0])) / double.parse(widget.detalles[17]);

                                    double seiss = (double.parse(seis[1]) / double.parse(seis[0]));
                                    double seisss = (double.parse(seis[1]) / double.parse(seis[0])) * double.parse(widget.detalles[17]);
                                    double seissss = (double.parse(seis[1]) / double.parse(seis[0])) / double.parse(widget.detalles[17]);

                                    double doces = (double.parse(doce[1]) / double.parse(doce[0]));
                                    double docess = (double.parse(doce[1]) / double.parse(doce[0])) * double.parse(widget.detalles[17]);
                                    double docesss = (double.parse(doce[1]) / double.parse(doce[0])) / double.parse(widget.detalles[17]);
                                    mensualidadesMap = {
                                      3: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(tresss)
                                                : NumberFormat("#,###", "en_US").format(tress)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(tressss)
                                          : NumberFormat("#,###", "en_US").format(tresss),
                                      6: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(seiss)
                                                : NumberFormat("#,###", "en_US").format(seisss)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(seissss)
                                          : NumberFormat("#,###", "en_US").format(seiss),
                                      12: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(doces)
                                                : NumberFormat("#,###", "en_US").format(docess)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(docesss)
                                          : NumberFormat("#,###", "en_US").format(doces),
                                    };
                                    formatoPago.clear();
                                    formatoPago = ['2', '100', '$_selectedMes', '1', (diferido[4]), (diferido[5]), '2'];
                                    DateTime fecha = DateTime.parse(diferido[6]);
                                    String fechaSalida = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
                                    final cantidadTC = double.parse(diferido[1]);
                                    totalCredito = isUSD
                                        ? (widget.detalles[4] == 'MXN')
                                              ? NumberFormat("#,###", "en_US").format(cantidadTC)
                                              : NumberFormat("#,###", "en_US").format(cantidadTC * double.parse(widget.detalles[17]))
                                        : (widget.detalles[4] == 'MXN')
                                        ? NumberFormat("#,###", "en_US").format(cantidadTC / double.parse(widget.detalles[17]))
                                        : NumberFormat("#,###", "en_US").format(cantidadTC);

                                    mesesCredito = _selectedMes!;
                                    montoTotaldelTotal = double.parse(diferido[1]);
                                    tasaGeneral = double.tryParse(diferido[4]) ?? 0.0;
                                    return Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('1.er pago\ncon tu TDC:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                            Text(
                                              fechaSalida,
                                              style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 11),
                                            ),

                                            Text(
                                              isUSD
                                                  ? (widget.detalles[4] == 'MXN')
                                                        ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} MXN'
                                                        : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) * double.parse(widget.detalles[17]))} MXN'
                                                  : (widget.detalles[4] == 'MXN')
                                                  ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) / double.parse(widget.detalles[17]))} USD'
                                                  : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} USD',
                                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  }),
                                  SizedBox(height: 20),
                                  Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Meses',
                                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600, fontSize: 16),
                                          ),
                                          Text(
                                            'Pago mensual',
                                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600, fontSize: 16),
                                          ),
                                        ],
                                      ),
                                      ...[3, 6, 12].map((mes) {
                                        final bool isSelected = _selectedMes == mes;
                                        return Row(
                                          children: [
                                            Radio<int>(
                                              visualDensity: VisualDensity(horizontal: -4),
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              activeColor: Color(0xFFFF8027),
                                              value: mes,
                                              groupValue: _selectedMes,
                                              onChanged: (int? value) async {
                                                setState(() {
                                                  _selectedMes = value;
                                                });
                                              },
                                            ),
                                            SizedBox(width: 5),
                                            TextButton(
                                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                              onPressed: () {
                                                setState(() {
                                                  _selectedMes = mes;
                                                });
                                              },
                                              child: Text('$mes meses', style: TextStyle(color: Colors.black)),
                                            ),
                                            Spacer(),
                                            Text(
                                              isUSD ? '\$${mensualidadesMap[mes]} MXN' : '\$${mensualidadesMap[mes]} USD',
                                              style: TextStyle(color: isSelected ? Colors.black : Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Total: \$', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                              Text(
                                                isUSD
                                                    ? (widget.detalles[4] == 'MXN')
                                                          ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} MXN'
                                                          : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) * double.parse(widget.detalles[17]))} MXN'
                                                    : (widget.detalles[4] == 'MXN')
                                                    ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) / double.parse(widget.detalles[17]))} USD'
                                                    : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} USD',
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 2),
                                          Row(
                                            children: <Widget>[
                                              Text('Aceptamos', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                                              SizedBox(width: 10),
                                              Image.asset('assets/images/tarjetas.png', height: 13, fit: BoxFit.cover),
                                            ],
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            pasoAyB = 2;
                                          });
                                          List<String> tres = creditos.firstWhere((elemento) => elemento[0] == 3.toString(), orElse: () => []);
                                          print(tres);
                                          /*
                                              if (_isNavigating) return;
                                              setState(() => _isNavigating = true);
                                              try {
                                                metodoPago = 'Meses Diferidos';
                                                montoTotaldelTotal = double.parse(diferido[1]);
                                                //print(montoTotaldelTotal);
                                                MixpanelService.instance.track("Forma de Pago", properties: {"metodo de Pago": metodoPago});
                                                //print('Este es el Formato de pago 1: $formatoPago');
                                                //print('Este es el Formato de pago 2: $formatoPago2');
                                                Navigator.pop(context);
                                              } finally {
                                                if (mounted) {
                                                  setState(() => _isNavigating = false);
                                                }
                                              }
                                              */
                                        },
                                        child: Text(
                                          'Check out',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            if (cambiarA[index][0] == 'Plan Mix')
                              Column(
                                children: <Widget>[
                                  ...List.generate(filteredList.length, (index) {
                                    //smartLength = filteredList.length - 1;
                                    diferido = creditCard.firstWhere((elemento) => elemento[0] == _selectedMesH.toString(), orElse: () => []);
                                    List<List<String>> tres = michaMicha.where((item) => item[0].toString() == 3.toString()).toList();
                                    List<List<String>> seis = michaMicha.where((item) => item[0].toString() == 6.toString()).toList();
                                    List<List<String>> doce = michaMicha.where((item) => item[0].toString() == 12.toString()).toList();
                                    double tress = (double.parse(tres[index][2]) / double.parse(tres[index][0]));
                                    double tresss = (double.parse(tres[index][2]) / double.parse(tres[index][0])) * double.parse(widget.detalles[17]);
                                    double tressss = (double.parse(tres[index][2]) / double.parse(tres[index][0])) / double.parse(widget.detalles[17]);
                                    double seiss = (double.parse(seis[index][2]) / double.parse(seis[index][0]));
                                    double seisss = (double.parse(seis[index][2]) / double.parse(seis[index][0])) * double.parse(widget.detalles[17]);
                                    double seissss = (double.parse(seis[index][2]) / double.parse(seis[index][0])) / double.parse(widget.detalles[17]);
                                    double doces = (double.parse(doce[index][2]) / double.parse(doce[index][0]));
                                    double docess = (double.parse(doce[index][2]) / double.parse(doce[index][0])) * double.parse(widget.detalles[17]);
                                    double docesss = (double.parse(doce[index][2]) / double.parse(doce[index][0])) / double.parse(widget.detalles[17]);
                                    mensualidadesMMap = {
                                      3: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(tress)
                                                : NumberFormat("#,###", "en_US").format(tresss)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(tressss)
                                          : NumberFormat("#,###", "en_US").format(tress),
                                      6: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(seiss)
                                                : NumberFormat("#,###", "en_US").format(seisss)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(seissss)
                                          : NumberFormat("#,###", "en_US").format(tress),
                                      12: isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(doces)
                                                : NumberFormat("#,###", "en_US").format(docess)
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(docesss)
                                          : NumberFormat("#,###", "en_US").format(doces),
                                    };

                                    formatoPago.clear();
                                    formatoPago2.clear();
                                    formatoPago = ['1', '50', '${filteredList.length - 1}', '0', '0.0', '0.0', '3'];
                                    formatoPago2 = ['2', '50', '$_selectedMesH', '1', (diferido.isNotEmpty ? diferido[4] : '0'), (diferido.isNotEmpty ? diferido[5] : '0'), '3'];
                                    bool isLastIndex = filteredList[index][1].toString() == '2';
                                    final formatter = NumberFormat("#,###", "es_US");
                                    final cantidadTC = double.parse(filteredList[index][2].toString());
                                    final cantidadTCE = double.parse(filteredList[index][2].toString()) / double.parse(widget.detalles[17]);
                                    final cantidadL = double.parse(filteredList[index][2].toString()) * double.parse(widget.detalles[17]);
                                    final cantidadLD = double.parse(filteredList[index][2].toString()) / double.parse(widget.detalles[17]);
                                    final resultadoTC = formatter.format(cantidadTC * double.parse(widget.detalles[17]));
                                    final resultadoTCE = formatter.format(cantidadTCE);
                                    final resultadoL = formatter.format(cantidadL);
                                    final resultadoLD = formatter.format(cantidadLD);

                                    if (filteredList[index][1].toString() == '1') {
                                      final cantidadCoti = double.parse(filteredList[0][2].toString());
                                      smartMonto = isUSD
                                          ? (widget.detalles[4] == 'MXN')
                                                ? NumberFormat("#,###", "en_US").format(cantidadCoti)
                                                : NumberFormat("#,###", "en_US").format(cantidadCoti * double.parse(widget.detalles[17]))
                                          : (widget.detalles[4] == 'MXN')
                                          ? NumberFormat("#,###", "en_US").format(cantidadCoti / double.parse(widget.detalles[17]))
                                          : NumberFormat("#,###", "en_US").format(cantidadCoti);
                                    }
                                    tasaGeneral = double.tryParse(diferido[4]) ?? 0.0;
                                    totalSmart = isUSD
                                        ? (widget.detalles[4] == 'MXN')
                                              ? NumberFormat("#,###", "en_US").format(cantidadTC)
                                              : NumberFormat("#,###", "en_US").format(cantidadTC * double.parse(widget.detalles[17]))
                                        : (widget.detalles[4] == 'MXN')
                                        ? NumberFormat("#,###", "en_US").format(cantidadTC / double.parse(widget.detalles[17]))
                                        : NumberFormat("#,###", "en_US").format(cantidadTC);

                                    mesesSmart = _selectedMesH!;
                                    precioFHD = filteredList.fold(0.0, (sum, item) {
                                      final value = double.tryParse(item[2].toString()) ?? 0.0;
                                      return sum + value;
                                    });
                                    final precioFHM = filteredList.fold(0.0, (sum, item) {
                                      final value = double.tryParse(item[2].toString()) ?? 0.0;
                                      return sum + value;
                                    });
                                    double sumaTPMXN = precioFHM * double.parse(widget.detalles[17]);
                                    double divisionTPMXN = precioFHM / double.parse(widget.detalles[17]);
                                    totalFormateadoD = formatter.format(precioFHD);
                                    totalFormateadoPM = formatter.format(sumaTPMXN);
                                    totalFormateadoPMD = formatter.format(divisionTPMXN);
                                    return isLastIndex
                                        ? Column(
                                            children: [
                                              Container(
                                                padding: EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
                                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Color(0XFFF7E4D7).withValues(alpha: 0.9)),
                                                child: Column(
                                                  children: <Widget>[
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: <Widget>[
                                                        Text(
                                                          '${index + 1}.° pago',
                                                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0XFF014C82)),
                                                        ),
                                                        Text(
                                                          filteredList[index][3],
                                                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w700, fontSize: 11.5),
                                                        ),
                                                        Text(
                                                          isUSD
                                                              ? (widget.detalles[4] == 'MXN')
                                                                    ? '\$${formatter.format(double.parse(filteredList[index][2]))} MXN'
                                                                    : '\$$resultadoTC MXN'
                                                              : (widget.detalles[4] == 'MXN')
                                                              ? '\$$resultadoTCE USD'
                                                              : '\$${formatter.format(double.parse(filteredList[index][2]))} USD',
                                                          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0XFF014C82)),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      children: [
                                                        Text(
                                                          'Este pago se puede diferir con tu TDC en:',
                                                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w800, fontSize: 12.5),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(height: 15),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Meses',
                                                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600, fontSize: 16),
                                                  ),
                                                  Text(
                                                    'Pago mensual',
                                                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600, fontSize: 16),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                children: [
                                                  ...[3, 6, 12].map((mes) {
                                                    final bool isSelected = _selectedMesH == mes;
                                                    return Row(
                                                      children: [
                                                        Radio<int>(
                                                          visualDensity: VisualDensity(horizontal: -4),
                                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                          activeColor: Color(0xFFFF8027),
                                                          value: mes,
                                                          groupValue: _selectedMesH,
                                                          onChanged: (int? value) async {
                                                            setState(() {
                                                              _selectedMesH = value;
                                                            });
                                                            //print(_selectedMesH);
                                                          },
                                                        ),
                                                        SizedBox(width: 5),
                                                        TextButton(
                                                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                                          onPressed: () {
                                                            setState(() {
                                                              _selectedMesH = mes;
                                                            });
                                                          },
                                                          child: Text('$mes meses', style: TextStyle(color: Colors.black)),
                                                        ),
                                                        Spacer(),
                                                        Text(
                                                          isUSD ? '\$${mensualidadesMMap[mes]} MXN' : '\$${mensualidadesMMap[mes]} USD',
                                                          style: TextStyle(color: isSelected ? Colors.black : Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                        ),
                                                      ],
                                                    );
                                                  }),
                                                ],
                                              ),
                                            ],
                                          )
                                        : Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('${index + 1}.° pago:', style: TextStyle(fontWeight: FontWeight.bold)),
                                                  Text(
                                                    filteredList[index][3].toString(),
                                                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 11.5),
                                                  ),
                                                  Text(
                                                    isUSD
                                                        ? (widget.detalles[4] == 'MXN')
                                                              ? '\$${formatter.format(double.parse(filteredList[index][2]))} MXN'
                                                              : '\$$resultadoL MXN'
                                                        : (widget.detalles[4] == 'MXN')
                                                        ? '\$$resultadoLD USD'
                                                        : '\$${formatter.format(double.parse(filteredList[index][2]))} USD',
                                                    style: TextStyle(fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 15),
                                            ],
                                          );
                                  }),
                                  SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Total: \$', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                              Text(
                                                isUSD
                                                    ? (widget.detalles[4] == 'MXN')
                                                          ? '$totalFormateadoD MXN'
                                                          : '$totalFormateadoPM MXN'
                                                    : (widget.detalles[4] == 'MXN')
                                                    ? '$totalFormateadoPMD USD'
                                                    : '$totalFormateadoD USD',
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 2),
                                          Row(
                                            children: <Widget>[
                                              Text('Aceptamos', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                                              SizedBox(width: 10),
                                              Image.asset('assets/images/tarjetas.png', height: 13, fit: BoxFit.cover),
                                            ],
                                          ),
                                        ],
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            pasoAyB = 2;
                                          });
                                          /*
                                              if (_isNavigating) return;
                                              setState(() => _isNavigating = true);
                                              try {
                                                metodoPago = 'Plan MIX';
                                                montoTotaldelTotal = precioFHD;
                                                //print(montoTotaldelTotal);
                                                MixpanelService.instance.track("Forma de Pago", properties: {"metodo de Pago": metodoPago});
                                                //print('Este es el Formato de pago 1: $formatoPago');
                                                //print('Este es el Formato de pago 2: $formatoPago2');
                                                Navigator.pop(context);
                                              } finally {
                                                if (mounted) {
                                                  setState(() => _isNavigating = false);
                                                }
                                              }
                                              */
                                        },
                                        child: Text(
                                          'Check out',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _contenidoCarritoCompra() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.topRight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                auth.usuario,
                style: TextStyle(color: Color(0XFF014C82), fontSize: 40, fontWeight: FontWeight.w700),
                textAlign: TextAlign.end,
              ),
              IconButton(
                icon: Icon(Icons.close, color: Color(0XFFFF8027)),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        SizedBox(height: 5),
      ],
    );
  }
}

class WebItinerarioDrawer extends StatefulWidget {
  final bool isOpen;
  final double width;
  final VoidCallback onClose;
  final List<String> detalles;

  const WebItinerarioDrawer({super.key, required this.isOpen, required this.onClose, required this.width, required this.detalles});
  @override
  State<WebItinerarioDrawer> createState() => _WebItinerarioDrawer();
}

class _WebItinerarioDrawer extends State<WebItinerarioDrawer> {
  bool _isDisposed = false;
  bool isFavorito = false;
  String incluyes = '';
  final List<Uint8List> imagenes = [];
  List<List<String>> nomHotel = [];
  List<List<String>> descripcionHot = [];
  List<List<String>> diass = [];
  List<List<String>> ciudades = [];
  List<List<String>> descripciones = [];
  List<List<String>> anios = [];
  List<List<String>> mesesDias = [];
  List<List<String>> comentarios = [];
  late PageController _pageControllerHot;
  late PageController _pageControllerIt;
  late PageController _pageControllerCom;
  int currentPageHot = 0;
  int currentPageIt = 0;
  int currentPageCom = 0;
  int get totalPagesHot => (nomHotel.length / 2).ceil();
  int get totalPagesIt => diass.length;
  int get totalPagesCom => (comentarios.length / 2).ceil();
  final ScrollController _scrollControllerHot = ScrollController();
  final ScrollController _scrollControllerIt = ScrollController();
  final ScrollController _scrollControllerCom = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.detalles.length > 6) {
        _cargarDetalles();
      }
    });
    _pageControllerHot = PageController();
    _pageControllerIt = PageController();
    _pageControllerCom = PageController();
  }

  @override
  void dispose() {
    _pageControllerHot.dispose();
    _scrollControllerHot.dispose();
    _scrollControllerIt.dispose();
    _scrollControllerCom.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant WebItinerarioDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detalles != widget.detalles && widget.detalles.length > 6) {
      _cargarDetalles();
    }
  }

  Future<void> _cargarDetalles() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final incluye = await IncluyePaquete().incluyepaquete(auth.token, int.parse(widget.detalles[6]));
      if (_isDisposed) return;
      setState(() {
        incluyes = incluye['Incluye'];
      });
      final datosHotel = await DatosHotel().datoshotel(auth.token, int.parse(widget.detalles[6]));
      if (_isDisposed) return;
      List<int> datos = [];
      List<int> idImagenes = [];
      List<int> todosIds = [];
      List<Uint8List> todosImagenes = [];

      for (var element in datosHotel) {
        final hotel = element["Hotel"];
        datos.add(hotel["IdHotel"]);
      }
      if (kDebugMode) {
        print('estos son los datos $datos');
      }

      for (var index in datos) {
        idImagenes = await IdImagenesHotel().idimageneshotel(auth.token, index);
        if (_isDisposed) return;
        int count = 0;
        for (var index2 in idImagenes) {
          if (count >= 1) break;
          todosIds.add(index2);
          count++;
        }
      }

      for (var index in todosIds) {
        Uint8List imagenBytes = await ImagenesHotel().imageneshotel(auth.token, index);
        if (_isDisposed) return;
        if (kDebugMode) {
          print('Imagen cargada: ${imagenBytes.length} bytes');
        }
        todosImagenes.add(imagenBytes);
      }

      List<List<String>> nuevosHoteles = [];
      for (var element in datosHotel) {
        final hotel = element["Hotel"];
        //nomHotel.add(['Hotel en ${hotel["Origen"]["Nombre"].trim()}']);
        nuevosHoteles.add(['Hotel en ${hotel["Origen"]["Nombre"].trim()}']);

        List<String> datos = [];
        datos.add(hotel["Estrellas"].toString());
        datos.add(hotel["Nombre"]);
        datos.add(hotel["IdHotel"].toString());
        datos.add(hotel["GoogleMapsUri"]);
        datos.add(hotel["Coordenadas"].toString());
        datos.add(hotel["Direccion"].toString());
        datos.add(hotel["IdPlace"]);
        descripcionHot.add(datos);
      }

      imagenes.addAll(todosImagenes);
      if (kDebugMode) {
        print('Esto es imagenes ${imagenes.length}');
      }
      setState(() {
        nomHotel = nuevosHoteles;
      });
      final itinerario = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(widget.detalles[6]));
      if (_isDisposed) return;
      Map<String, dynamic> itinerarios = itinerario;
      String itinerarioHtml = itinerarios['Itinerario'] ?? '';
      String limpiarNotaEnCiudad(String texto) {
        final regexNota = RegExp(r'NOTA:.*$', caseSensitive: false, dotAll: true);
        return texto.replaceAll(regexNota, '').trim();
      }

      //print('Esto es: $limpiarNotaEnCiudad');

      void procesarTitulosYCiudades(String htmlString) {
        final document = html_parser.parse(htmlString);
        final parrafos = document.getElementsByTagName('p');

        diass.clear();
        ciudades.clear();
        descripciones.clear();

        for (var p in parrafos) {
          final strongs = p.getElementsByTagName('strong');

          if (strongs.isNotEmpty) {
            final textoStrong = strongs.map((e) => e.text.trim()).join(' ');
            final htmlCompleto = p.innerHtml;
            final descripcionHtml = htmlCompleto.replaceFirst(RegExp(r'<strong>.*?</strong><br>?', dotAll: true), '').trim();
            final descripcionTexto = html_parser.parseFragment(descripcionHtml).text?.trim();

            final match = RegExp(r'^(D[IÍ]A\s+\d+[.]?)\s+(.*)', caseSensitive: false).firstMatch(textoStrong);

            if (match != null) {
              String diaLimpio = match.group(1)!.replaceAll('.', '').trim();
              String ciudadCompleta = match.group(2)!.trim();
              ciudadCompleta = limpiarNotaEnCiudad(ciudadCompleta);

              if (ciudadCompleta.isNotEmpty) {
                diass.add([diaLimpio]);
                ciudades.add([ciudadCompleta]);
                descripciones.add([descripcionTexto ?? '']);
              }
            }
          }
        }
      }

      procesarTitulosYCiudades(itinerarioHtml);

      final calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, widget.detalles[7]);
      if (_isDisposed) return;
      Set<String> aniosUnicos = calendario.map((fecha) {
        return DateTime.parse(fecha[0]).year.toString();
      }).toSet();

      List<List<String>> fechass = [];
      int? anioActual;
      Map<String, List<String>> meses = {};

      for (var fechaLista in calendario) {
        final fecha = DateTime.parse(fechaLista[0]);
        final anio = fecha.year;
        final mesCorto = DateFormat('MMM', 'es').format(fecha).toUpperCase();
        final dia = fecha.day.toString();
        if (anioActual != null && anio != anioActual) {
          fechass.add(meses.entries.map((e) => '${e.key}: ${e.value.join(", ")}').toList());
          meses.clear();
        }
        anioActual = anio;

        if (!meses.containsKey(mesCorto)) {
          meses[mesCorto] = [];
        }
        meses[mesCorto]!.add(dia);
      }
      if (meses.isNotEmpty) {
        fechass.add(meses.entries.map((e) => '${e.key}: ${e.value.join(", ")}').toList());
      }
      setState(() {
        anios = aniosUnicos.map((anio) => [anio]).toList();
        mesesDias = fechass;
      });
      final comentarioss = await DatosComentarios().datoscomentarios(auth.token, int.parse(widget.detalles[7]));
      if (_isDisposed) return;
      List<String> datosComentarios = [];
      List<List<String>> datosComentarios2 = [];
      for (var element in comentarioss) {
        datosComentarios = [];
        datosComentarios.add(element['NombreCliente'].toString());
        datosComentarios.add(element['Comentario'].toString());
        datosComentarios.add(element['Calificacion'].toString());
        datosComentarios2.add(List.from(datosComentarios));
      }
      setState(() {
        comentarios = datosComentarios2;
      });
    } catch (e) {
      if (_isDisposed) return;
      if (!mounted) {
        /*
        setState(() {
          isLoadingDetalles = false;
        });
        */
      }
    }
  }

  List<TextSpan> agregarVinetas(String texto) {
    texto = texto.replaceAll('<ul>', '').replaceAll('</ul>', '').replaceAll('</li>', '').replaceAll('<ul >', '').replaceAll('</ul >', '').replaceAll('</li >', '');
    List<String> lineas = texto.split('<li>');
    return lineas
        .where((linea) => linea.trim().isNotEmpty)
        .map(
          (linea) => TextSpan(
            children: [
              TextSpan(
                text: '• ',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 17),
              ),
              TextSpan(
                text: '${linea.trim()}\n',
                style: TextStyle(color: Colors.black, fontSize: 14, height: 1.6),
              ),
            ],
          ),
        )
        .toList();
  }

  bool _textoEsCorto(String text, TextStyle style, double maxWidth) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 15,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    return !textPainter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.detalles.isEmpty) {
      return const SizedBox.shrink();
    }
    final auth = Provider.of<AuthProvider>(context);
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      top: 0,
      bottom: 0,
      right: widget.isOpen ? 0 : -widget.width,
      child: Material(
        elevation: 20,
        child: Container(
          width: widget.width,
          color: Colors.white,
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Color(0XFFFF8027)),
                  onPressed: widget.onClose,
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: Scrollbar(
                  controller: _scrollControllerHot,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scrollControllerHot,
                    padding: EdgeInsets.only(left: 30, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              widget.detalles[0],
                              style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              icon: Icon(isFavorito ? Icons.favorite : Icons.favorite_border, color: Color(0XFF014C82), size: 35),
                              onPressed: () async {
                                if (!auth.isLoggedIn) {
                                  showDialog(context: context, builder: (context) => const DialogPrueba());
                                  return;
                                }
                                if (isFavorito) {
                                } else {}
                                setState(() {
                                  isFavorito = !isFavorito;
                                });
                              },
                            ),
                          ],
                        ),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: 'VISITAS: ',
                                style: TextStyle(fontWeight: FontWeight.w900, color: Color(0XFF7A7474)),
                              ),
                              TextSpan(
                                text: widget.detalles[5],
                                style: TextStyle(fontWeight: FontWeight.normal, color: Color(0XFF7A7474)),
                              ),
                            ],
                          ),
                        ),
                        //Text(widget.detalles[5]),
                        SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Icon(Icons.sunny, color: Color(0XFF7A7474)),
                            SizedBox(width: 10),
                            Text(
                              '${widget.detalles[1]} días',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                            ),
                          ],
                        ),
                        //Text(widget.detalles[1]),
                        SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0XFFFF8027),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                /*
                                  setState(() {
                                    widget.onClose = false;
                                    _showFechasDrawer = true;

                                  });
                                  */
                              },
                              child: Text('Ver fechas', style: TextStyle(color: Colors.white, fontSize: 15)),
                            ),
                            //Text('Desde \$${widget.detalles[16]}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                            Text(
                              auth.isUSD
                                  ? (widget.detalles[7] == 'MXN')
                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(widget.detalles[16]))} ${widget.detalles[4]}'
                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(widget.detalles[16]) * double.parse(widget.detalles[17]))} MXN'
                                  : (widget.detalles[7] == 'MXN')
                                  ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(widget.detalles[16]) / double.parse(widget.detalles[17]))} USD'
                                  : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(widget.detalles[16]))} ${widget.detalles[4]}',
                              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black, fontSize: 20),
                            ),
                          ],
                        ),

                        SizedBox(height: 20),
                        // Incluye
                        Text(
                          'Incluye',
                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w900, fontSize: 35),
                        ),
                        RichText(
                          textAlign: TextAlign.justify,
                          text: TextSpan(
                            children: agregarVinetas(incluyes),
                            style: TextStyle(color: Colors.black, fontSize: 10),
                          ),
                        ),
                        /*
                        Row(children: <Widget>[
                          Column(
                            children: <Widget>[
                              RichText(
                                textAlign: TextAlign.justify,
                                text: TextSpan(children: agregarVinetas(incluyes), style: TextStyle(color: Colors.black, fontSize: 10)),
                              ),
                            ],
                          )
                        ]),
                        */
                        //Hoteles
                        Text(
                          'Hoteles',
                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w900, fontSize: 35),
                        ),
                        Column(
                          children: [
                            Row(
                              //crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.arrow_back_ios, color: Color(0XFF014C82)),
                                  onPressed: currentPageHot > 0
                                      ? () {
                                          _pageControllerHot.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                        }
                                      : null,
                                ),
                                Expanded(
                                  child: SizedBox(
                                    height: 300,
                                    child: PageView.builder(
                                      controller: _pageControllerHot,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: totalPagesHot,
                                      onPageChanged: (index) {
                                        setState(() => currentPageHot = index);
                                      },
                                      itemBuilder: (context, pageIndex) {
                                        final first = pageIndex * 2;
                                        final second = first + 1;

                                        return Row(
                                          children: [
                                            Expanded(child: _hotelCard(nomHotel[first], first)),
                                            const SizedBox(width: 16),
                                            if (second < nomHotel.length) Expanded(child: _hotelCard(nomHotel[second], second)) else Spacer(),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward_ios),
                                  onPressed: currentPageHot < totalPagesHot - 1
                                      ? () {
                                          _pageControllerHot.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                        }
                                      : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildDotsHot(),
                          ],
                        ),
                        // Itinerario
                        Text(
                          'Itinerario',
                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w900, fontSize: 35),
                        ),
                        Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.arrow_back_ios, color: Color(0XFF014C82)),
                                  onPressed: currentPageIt > 0
                                      ? () {
                                          _pageControllerIt.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                        }
                                      : null,
                                ),
                                Expanded(
                                  child: SizedBox(
                                    height: 400,
                                    child: PageView.builder(
                                      controller: _pageControllerIt,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: totalPagesIt,
                                      onPageChanged: (index) {
                                        setState(() => currentPageIt = index);
                                      },
                                      itemBuilder: (context, pageIndex) {
                                        final descripcion = descripciones[pageIndex][0];
                                        final textStyle = const TextStyle(fontWeight: FontWeight.w500, color: Colors.black);
                                        return LayoutBuilder(
                                          builder: (context, constraints) {
                                            final esCorto = _textoEsCorto(descripcion, textStyle, constraints.maxWidth);

                                            return Column(
                                              mainAxisAlignment: esCorto ? MainAxisAlignment.center : MainAxisAlignment.start,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: '${diass[pageIndex][0]} ',
                                                        style: const TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.w800),
                                                      ),
                                                      TextSpan(
                                                        text: ciudades[pageIndex][0],
                                                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 10),

                                                esCorto
                                                    ? Text(descripcion, style: textStyle)
                                                    : Expanded(
                                                        child: SingleChildScrollView(child: Text(descripcion, style: textStyle)),
                                                      ),
                                              ],
                                            );
                                          },
                                        );
                                      },

                                      /*
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: '${diass[pageIndex][0]} ',
                                                    style: TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.w800),
                                                  ),
                                                  TextSpan(
                                                    text: ' ',
                                                    style: TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.bold),
                                                  ),
                                                  TextSpan(
                                                    text: ciudades[pageIndex][0],
                                                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              descripciones[pageIndex][0],
                                              style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
                                            ),
                                            /*
                                            Row(children: <Widget>[
                                              Expanded(child: Text(diass[pageIndex][0])),
                                              Expanded(child: Text(ciudades[pageIndex][0])),
                                            ]),
                                            */
                                          ],
                                        );
                                      },
                                      */
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.arrow_forward_ios),
                                  onPressed: currentPageIt < totalPagesIt - 1
                                      ? () {
                                          _pageControllerIt.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                        }
                                      : null,
                                ),
                              ],
                            ),
                            SizedBox(height: 14),
                            _buildDotsIt(),
                            SizedBox(height: 15),
                          ],
                        ),
                        SizedBox(height: 25),
                        //  Salidads
                        Row(
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Salidas',
                                  style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w900, fontSize: 32),
                                ),
                                SizedBox(height: 5),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0XFFFF8027),
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  onPressed: () {},
                                  child: Text('Cotizar fechas', style: TextStyle(color: Colors.white, fontSize: 15)),
                                ),
                              ],
                            ),
                            SizedBox(width: 50),
                            ...List.generate(mesesDias.length, (index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AÑO   ${anios[index][0]}',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                                    ),

                                    SizedBox(height: 8),

                                    ...mesesDias[index].map((mesDia) {
                                      final partes = mesDia.split(':');
                                      final mes = partes[0];
                                      final dias = partes[1];

                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 2),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              width: 40,
                                              child: Text(
                                                mes,
                                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color(0XFF014C82)),
                                              ),
                                            ),

                                            const SizedBox(width: 10),
                                            Text(
                                              dias.trim(),
                                              style: const TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.w700),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                        SizedBox(height: 15),
                        //Comentarios
                        Text(
                          'Comentarios',
                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w900, fontSize: 32),
                        ),
                        comentarios.isNotEmpty
                            ? Column(
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.arrow_back_ios, color: Color(0XFF014C82)),
                                        onPressed: currentPageCom > 0
                                            ? () {
                                                _pageControllerCom.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                              }
                                            : null,
                                      ),
                                      Expanded(
                                        child: SizedBox(
                                          height: 200,
                                          child: PageView.builder(
                                            controller: _pageControllerCom,
                                            physics: NeverScrollableScrollPhysics(),
                                            itemCount: totalPagesCom,
                                            onPageChanged: (index) {
                                              setState(() => currentPageCom = index);
                                            },
                                            itemBuilder: (context, pageIndex) {
                                              final first = pageIndex * 2;
                                              final second = first + 1;

                                              return Row(
                                                children: [
                                                  Expanded(child: _comentariosCard(comentarios[first], first)),
                                                  const SizedBox(width: 16),
                                                  if (second < comentarios.length) Expanded(child: _comentariosCard(comentarios[second], second)) else const Spacer(),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.arrow_forward_ios),
                                        onPressed: currentPageCom < totalPagesCom - 1
                                            ? () {
                                                _pageControllerCom.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                              }
                                            : null,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  _buildDotsCom(),
                                ],
                              )
                            : SizedBox.shrink(),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hotelCard(List<String> hotel, int index) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () async {
          final datosHotel = [descripcionHot[index][1], descripcionHot[index][4], descripcionHot[index][3], descripcionHot[index][5]];
          //print(descripcionHot[i][2]);
          int idHotel = int.parse(descripcionHot[index][2]);
          showDialog(
            context: (context.mounted) ? context : context,
            builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
          );
        },
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          color: Colors.white,
          child: Row(
            children: <Widget>[
              GestureDetector(
                onTap: () async {
                  final datosHotel = [descripcionHot[index][1], descripcionHot[index][4], descripcionHot[index][3], descripcionHot[index][5]];
                  int idHotel = int.parse(descripcionHot[index][2]);
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                  );
                }, // Imagen click
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 160,
                    //height: 160,
                    child: Stack(
                      children: [
                        if (imagenes.isNotEmpty)
                          Image.memory(
                            imagenes[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image)),
                          )
                        else
                          const Center(child: Icon(Icons.image_not_supported)),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(Icons.photo_library, color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text('${imagenes.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nomHotel[index][0],
                        style: TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      RatingStars(
                        value: double.parse(descripcionHot[index][0]),
                        starCount: 5,
                        starSize: 17,
                        starSpacing: 2,
                        maxValue: 5,
                        maxValueVisibility: false,
                        valueLabelVisibility: false,
                        animationDuration: Duration(milliseconds: 1000),
                        starOffColor: const Color(0xffe7e8ea),
                        starColor: Colors.yellow,
                        angle: 12,
                        // onValueChanged: null,
                      ),
                      Spacer(),
                      Text(
                        descripcionHot[index][1],
                        maxLines: null,
                        softWrap: true,
                        overflow: TextOverflow.visible,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Spacer(),
                      TextButton(
                        child: Text('Ver ubicación', style: TextStyle(color: Color(0xFF014C82))),
                        onPressed: () async {
                          final datosHotel = [descripcionHot[index][1], descripcionHot[index][4], descripcionHot[index][3], descripcionHot[index][5]];
                          int idHotel = int.parse(descripcionHot[index][2]);
                          showDialog(
                            context: (context.mounted) ? context : context,
                            builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          //Center(child: Column(children: hotel.map((h) => Text(h)).toList())),
        ),
      ),
    );
  }

  Widget _comentariosCard(List<String> comentario, int index) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        color: Color(0XFFB1DEF8),
        child: Column(
          children: <Widget>[
            Text(comentarios[index][0]),
            Row(
              children: [
                Text(
                  comentarios[index][2],
                  style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 5),
                Icon(Icons.star, color: Color(0XFFFF8027), size: 30),
              ],
            ),
          ],
        ),
        /*
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () async {
                  final datosHotel = [descripcionHot[index][1], descripcionHot[index][4], descripcionHot[index][3], descripcionHot[index][5]];
                  int idHotel = int.parse(descripcionHot[index][2]);
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                  );
                }, // Imagen click
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 160,
                    //height: 160,
                    child: Stack(
                      children: [
                        if (imagenes.isNotEmpty)
                          Image.memory(
                            imagenes[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image)),
                          )
                        else
                          const Center(child: Icon(Icons.image_not_supported)),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Icon(Icons.photo_library, color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text('${imagenes.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nomHotel[index][0],
                        style: TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      RatingStars(
                        value: double.parse(descripcionHot[index][0]),
                        starCount: 5,
                        starSize: 17,
                        starSpacing: 2,
                        maxValue: 5,
                        maxValueVisibility: false,
                        valueLabelVisibility: false,
                        animationDuration: Duration(milliseconds: 1000),
                        starOffColor: const Color(0xffe7e8ea),
                        starColor: Colors.yellow,
                        angle: 12,
                        // onValueChanged: null,
                      ),
                      Spacer(),
                      Text(
                        descripcionHot[index][1],
                        maxLines: null,
                        softWrap: true,
                        overflow: TextOverflow.visible,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Spacer(),
                      TextButton(
                        child: Text('Ver ubicación', style: TextStyle(color: Color(0xFF014C82))),
                        onPressed: () async {
                          final datosHotel = [descripcionHot[index][1], descripcionHot[index][4], descripcionHot[index][3], descripcionHot[index][5]];
                          int idHotel = int.parse(descripcionHot[index][2]);
                          showDialog(
                            context: (context.mounted) ? context : context,
                            builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        */
      ),
    );
  }

  Widget _buildDotsHot() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPagesHot, (index) {
        final isActive = index == currentPageHot;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 8 : 8,
          height: isActive ? 8 : 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? Color(0XFFFF8027) : Colors.grey),
          //shape: BoxShape.circle, color: _currentIndex == index ? Color(0XFFFF8027) : Colors.grey
        );
      }),
    );
  }

  Widget _buildDotsIt() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPagesIt, (index) {
        final isActive = index == currentPageIt;
        return AnimatedContainer(
          duration: Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 8 : 8,
          height: isActive ? 8 : 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? Color(0XFFFF8027) : Colors.grey),
        );
      }),
    );
  }

  Widget _buildDotsCom() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPagesCom, (index) {
        final isActive = index == currentPageCom;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 8 : 8,
          height: isActive ? 8 : 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? Color(0XFFFF8027) : Colors.grey),
          //shape: BoxShape.circle, color: _currentIndex == index ? Color(0XFFFF8027) : Colors.grey
        );
      }),
    );
  }
}

class PantallaCompartida extends StatefulWidget {
  const PantallaCompartida({super.key});
  @override
  State<PantallaCompartida> createState() => _PantallaCompartida();
}

class _PantallaCompartida extends State<PantallaCompartida> {
  List<List<String>> datosPantalla = [];
  String nombrePantalla = '';
  String opcion = '';
  bool _isNavigating = false;
  String tC = '';
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    nombrePantalla = arguments['pantalla'];
    datosPantalla = arguments['datosPantalla'];
    opcion = arguments['opcion'];
    tC = arguments['tipoCambio'];
    if (kDebugMode) {
      print(datosPantalla);
    }
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: kIsWeb
          ? AppBar(
              title: HeaderWeb(
                tipoCambio: tC,
                isLoading: (value) {
                  setState(() => isLoading = value);
                },
              ),
              backgroundColor: Colors.white,
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: ImagenPerfil(radius: 50 / 2),
                    onPressed: () {
                      // MixpanelService.instance.track("Menu Deslizable /*$continente*/", properties: {});
                      MixpanelService.instance.track("Menu Deslizable ", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
              automaticallyImplyLeading: false,
            )
          : AppBar(
              backgroundColor: Color(0XFFB1DEF8),
              title: Row(
                children: <Widget>[
                  Text(
                    nombrePantalla,
                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              leading: IconButton(
                icon: Image.asset('assets/images/back.png', width: 25, height: 25),
                onPressed: () {
                  if (opcion == 'inicio') {
                    Navigator.pop(context);
                  } else if (opcion == 'crear') {
                    Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                  } else if (opcion == 'perdidos') {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
      body: ListView.builder(
        itemCount: datosPantalla.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
            child: kIsWeb
                ? GestureDetector(
                    onTap: () async {
                      if (_isNavigating) return;
                      setState(() => _isNavigating = true);
                      try {
                        if (datosPantalla[index][6].contains('paquete')) {
                          List<List<String>> viajesList = [];
                          List<String> viajeDatass = [];
                          String disponibilidad = '';
                          final response = await Calendario().calendario(auth.token, datosPantalla[index][8]);
                          for (var item in response) {
                            if (item[0] == datosPantalla[index][1]) {
                              if (kDebugMode) {
                                print('Dato encontrado: $item');
                              }
                              disponibilidad = item[2];
                            }
                          }
                          List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                          String idPaquete = '';
                          int categoriass = 0;
                          for (var item in categoria) {
                            final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(datosPantalla[index][8]), auth.idRegion);
                            if (pruebas.isNotEmpty) {
                              idPaquete = pruebas[2];
                              categoriass = item;
                              print("Resultado encontrado en categoría $item: $pruebas");
                              break;
                            }
                          }
                          final res = await InfoViaje().infoviaje(auth.token, int.parse(datosPantalla[index][7]));
                          viajeDatass.add(res['paquete']['Nombre']); //index 0
                          viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                          viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                          viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                          viajeDatass.add(res['Suma'].toString()); //index 4
                          viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                          viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                          //viajeData.add(viaje['Avance'].toString()); //
                          viajeDatass.add(res['Moneda']['Clave']); //index 7
                          viajeDatass.add('Ver paquete'); //index 8
                          viajeDatass.add(datosPantalla[index][7]); //index 9
                          viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                          viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                          viajeDatass.add(res['paquete']['Internacional'].toString());
                          viajesList.add(viajeDatass);

                          auth.setValores(suma: datosPantalla[index][3].toString(), meta: datosPantalla[index][4]);

                          final pagoss = await ListaPagos().listapagos(auth.token, int.parse(res['Movimiento']['Referencia']));
                          if (kDebugMode) {
                            print('Esto es el idPaquete $idPaquete');
                            //print(pagoss);
                          }
                          Navigator.pushNamed(
                            (context.mounted) ? context : context,
                            '/infotour',
                            arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': datosPantalla[index][7], 'tC': tC},
                          );
                        } else if (datosPantalla[index][6].contains('disponibilidad')) {
                          final response2 = await Destinos().destinos(auth.token, 40445);
                          String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                          List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                          List<String> unicos = elementos.toSet().toList();
                          List<String> conjunto = [
                            'RUTA MAYA 8 DÍAS', // 0 Nombre del Paquete
                            '8', // 1 Dias
                            '7', // 2 Noches
                            '18693.77', // 3 PrecioPublico
                            'MXN', // 4 Moneda id_moneda
                            unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                            '46868', // 6 IdClave
                            '40445', // 7 IdPaquete
                          ];
                          final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                          Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                        }
                      } finally {
                        if (mounted) {
                          setState(() => _isNavigating = false);
                        }
                      }
                    },
                    child: (datosPantalla[index][9] == '1')
                        ? Card(
                            margin: EdgeInsets.only(bottom: 30),
                            color: Colors.white,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                                        child: PackageImageWeb(url: 'https://service.dooddo.com/api/Trip/Package/${datosPantalla[index][8]}/Miniatura', width: 750, height: 400),
                                      ),
                                      Positioned(
                                        bottom: 30,
                                        left: 25,
                                        child: Text(
                                          datosPantalla[index][0],
                                          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 35),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(datosPantalla[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
                                          SizedBox(height: 20),
                                          Text(
                                            'Fecha de salida: ${DateFormat('dd MMMM yyyy', 'es_MX').format(DateTime.parse(datosPantalla[index][1]))}',
                                            style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500, fontSize: 18),
                                          ),
                                          Text(
                                            'Referencia: ${datosPantalla[index][2]}',
                                            style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.normal, fontSize: 18),
                                          ),
                                          Text(
                                            'No. de cliente: ${datosPantalla[index][10]}',
                                            style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500, fontSize: 18),
                                          ),
                                          SizedBox(height: 20),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: SizedBox(
                                              height: 10,
                                              child: LinearProgressIndicator(
                                                value: min(double.parse(datosPantalla[index][3]) / double.parse(datosPantalla[index][4]), 1.0),
                                                backgroundColor: Colors.grey[300],
                                                valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027)),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Text(
                                                '\$${NumberFormat("#,###", "en_US").format((double.parse(datosPantalla[index][3])).round())} ${datosPantalla[index][5]}',
                                                style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                              ),
                                              Text(
                                                '\$${NumberFormat("#,###", "en_US").format((double.parse(datosPantalla[index][4])).round())} ${datosPantalla[index][5]}',
                                                style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                          Spacer(),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: <Widget>[
                                              TextButton(
                                                onPressed: () async {
                                                  if (_isNavigating) return;
                                                  setState(() => _isNavigating = true);
                                                  try {
                                                    if (datosPantalla[index][6].contains('paquete')) {
                                                      print('Esto es datosPantalla[index][1]: ${datosPantalla[index][1]}');
                                                      List<List<String>> viajesList = [];
                                                      List<String> viajeDatass = [];
                                                      String disponibilidad = '';

                                                      final response = await Calendario().calendario(auth.token, datosPantalla[index][8]);
                                                      for (var item in response) {
                                                        if (item[0] == datosPantalla[index][1]) {
                                                          if (kDebugMode) {
                                                            print('Dato encontrado: $item');
                                                          }
                                                          disponibilidad = item[2];
                                                        }
                                                      }

                                                      List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                                      String idPaquete = '';
                                                      int categoriass = 0;
                                                      for (var item in categoria) {
                                                        final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(datosPantalla[index][8]), auth.idRegion);
                                                        if (pruebas.isNotEmpty) {
                                                          idPaquete = pruebas[2];
                                                          categoriass = item;
                                                          print("Resultado encontrado en categoría $item: $pruebas");
                                                          break;
                                                        }
                                                      }
                                                      final res = await InfoViaje().infoviaje(auth.token, int.parse(datosPantalla[index][7]));
                                                      viajeDatass.add(res['paquete']['Nombre']); //index 0
                                                      viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                                                      viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                                                      viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                                                      viajeDatass.add(res['Suma'].toString()); //index 4
                                                      viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                                                      viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                                                      //viajeData.add(viaje['Avance'].toString()); //
                                                      viajeDatass.add(res['Moneda']['Clave']); //index 7
                                                      viajeDatass.add('Ver paquete'); //index 8
                                                      viajeDatass.add(datosPantalla[index][7]); //index 9
                                                      viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                                                      viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                                                      viajeDatass.add(res['paquete']['Internacional'].toString());
                                                      viajesList.add(viajeDatass);
                                                      final pagoss = await ListaPagos().listapagos(auth.token, int.parse(viajesList[0][6]));
                                                      if (kDebugMode) {
                                                        print('Esto es el idPaquete $idPaquete');
                                                        //print(pagoss);
                                                      }
                                                      auth.setValores(suma: datosPantalla[index][3].toString(), meta: datosPantalla[index][4]);
                                                      Navigator.pushNamed(
                                                        (context.mounted) ? context : context,
                                                        '/infotour',
                                                        arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': datosPantalla[index][7], 'tC': tC},
                                                      );
                                                    } else if (datosPantalla[index][6].contains('disponibilidad')) {
                                                      final response2 = await Destinos().destinos(auth.token, 40445);
                                                      String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                      List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                      List<String> unicos = elementos.toSet().toList();
                                                      List<String> conjunto = [
                                                        'RUTA MAYA 8 DÍAS', // 0 Nombre del Paquete
                                                        '8', // 1 Dias
                                                        '7', // 2 Noches
                                                        '18693.77', // 3 PrecioPublico
                                                        'MXN', // 4 Moneda id_moneda
                                                        unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                                        '46868', // 6 IdClave
                                                        '40445', // 7 IdPaquete
                                                      ];
                                                      final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                                                      Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                                    }
                                                  } finally {
                                                    if (mounted) {
                                                      setState(() => _isNavigating = false);
                                                    }
                                                  }
                                                },
                                                child: Row(
                                                  children: <Widget>[
                                                    Text(
                                                      datosPantalla[index][6],
                                                      style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold, fontSize: 18),
                                                    ),
                                                    SizedBox(width: 5),
                                                    Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Color(0XFFFF8027)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : (datosPantalla[index][1] == '1')
                        ? Card(
                            margin: EdgeInsets.only(bottom: 30),
                            color: Colors.white,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                                        child: PackageImageWeb(url: 'https://service.dooddo.com/api/Trip/Package/${datosPantalla[index][8]}/Miniatura', width: 750, height: 400),
                                      ),
                                      Positioned(
                                        bottom: 30,
                                        left: 25,
                                        child: Text(
                                          datosPantalla[index][0],
                                          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 35),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: '${datosPantalla[index][11]} ',
                                                  style: TextStyle(color: Color(0xFFFF8027), fontSize: 20, fontWeight: FontWeight.bold),
                                                ),
                                                TextSpan(
                                                  text: 'te ha invitado a administrar el viaje\n',
                                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w500, fontSize: 20),
                                                ),
                                                TextSpan(
                                                  text: '"${datosPantalla[index][10]}"',
                                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 20),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                onPressed: () async {
                                                  if (_isNavigating) return;
                                                  setState(() => _isNavigating = true);
                                                  try {
                                                    List<List<String>> viajesList = [];
                                                    List<String> viajeDatass = [];
                                                    String idPaqueteInvitacion = '';
                                                    String disponibilidad = '';
                                                    String clavePaquete = '';
                                                    final aceptar = await AceptarInvitacion().aceptarinvitacion(auth.token, int.parse(datosPantalla[index][0]));
                                                    print(aceptar);
                                                    //int aceptar = 1;
                                                    if (aceptar == 1) {
                                                      final viajess = await InfoCompleta().info(auth.token);
                                                      for (var viaje in viajess['ViajesInvitados'] ?? []) {
                                                        print("Comparando: ${datosPantalla[index][4]} con ${viaje['Movimiento']['Referencia']}");

                                                        if (datosPantalla[index][4].toString() == viaje['Movimiento']['Referencia'].toString()) {
                                                          idPaqueteInvitacion = viaje['paquete']['Id_Paquete'].toString();
                                                          clavePaquete = viaje['paquete']['ClavePaquete'].toString();
                                                          print("✅ Coincidencia encontrada -> id: $idPaqueteInvitacion, clave: $clavePaquete");
                                                        }
                                                      }
                                                      print("Resultado final -> id: $idPaqueteInvitacion, clave: $clavePaquete");
                                                      print(idPaqueteInvitacion);
                                                      print(clavePaquete);
                                                      final respo = await InfoViaje().infoviaje(auth.token, int.parse(idPaqueteInvitacion));
                                                      final response = await Calendario().calendario(auth.token, clavePaquete);
                                                      for (var item in response) {
                                                        if (item[0] == respo['paquete']['Fecha_Viaje']) {
                                                          if (kDebugMode) {
                                                            print('Dato encontrado: $item');
                                                          }
                                                          disponibilidad = item[2];
                                                          break;
                                                        }
                                                      }
                                                      List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                                      String idPaquete = '';
                                                      int categoriass = 0;
                                                      for (var item in categoria) {
                                                        final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(clavePaquete), auth.idRegion);
                                                        if (pruebas.isNotEmpty) {
                                                          idPaquete = pruebas[2];
                                                          categoriass = item;
                                                          print("Resultado encontrado en categoría $item: $pruebas");
                                                          break;
                                                        }
                                                      }
                                                      final res = await InfoViaje().infoviaje(auth.token, int.parse(idPaqueteInvitacion));
                                                      viajeDatass.add(res['paquete']['Nombre']); //index 0
                                                      viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                                                      viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                                                      viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                                                      viajeDatass.add(res['Suma'].toString()); //index 4
                                                      viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                                                      viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                                                      //viajeData.add(viaje['Avance'].toString()); //
                                                      viajeDatass.add(res['Moneda']['Clave']); //index 7
                                                      viajeDatass.add('Ver paquete'); //index 8
                                                      viajeDatass.add(res['paquete']['Id_Paquete'].toString()); //index 9
                                                      viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                                                      viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                                                      viajeDatass.add(res['paquete']['Internacional'].toString());
                                                      viajesList.add(viajeDatass);
                                                      auth.setValores(suma: res['Suma'].toString(), meta: res['paquete']['Monto_Paquete'].toString());
                                                      final pagoss = await ListaPagos().listapagos(auth.token, int.parse(viajesList[0][6]));

                                                      Navigator.pushNamed(
                                                        (context.mounted) ? context : context,
                                                        '/infotour',
                                                        arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': idPaqueteInvitacion, 'tC': tC},
                                                      );
                                                    } else {
                                                      print('Error: $aceptar');
                                                    }
                                                  } finally {
                                                    if (mounted) {
                                                      setState(() => _isNavigating = false);
                                                    }
                                                  }
                                                },
                                                child: Row(
                                                  children: <Widget>[
                                                    Text(
                                                      'Ver paquete',
                                                      style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                                    ),
                                                    Icon(Icons.arrow_forward_ios_rounded, size: 25, color: Color(0XFFFF8027)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Container(),
                  )
                : GestureDetector(
                    onTap: () async {
                      if (_isNavigating) return;
                      setState(() => _isNavigating = true);
                      try {
                        if (datosPantalla[index][6].contains('paquete')) {
                          List<List<String>> viajesList = [];
                          List<String> viajeDatass = [];
                          String disponibilidad = '';
                          final response = await Calendario().calendario(auth.token, datosPantalla[index][8]);
                          for (var item in response) {
                            if (item[0] == datosPantalla[index][1]) {
                              if (kDebugMode) {
                                print('Dato encontrado: $item');
                              }
                              disponibilidad = item[2];
                            }
                          }
                          List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                          String idPaquete = '';
                          int categoriass = 0;
                          for (var item in categoria) {
                            final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(datosPantalla[index][8]), auth.idRegion);
                            if (pruebas.isNotEmpty) {
                              idPaquete = pruebas[2];
                              categoriass = item;
                              print("Resultado encontrado en categoría $item: $pruebas");
                              break;
                            }
                          }
                          final res = await InfoViaje().infoviaje(auth.token, int.parse(datosPantalla[index][7]));
                          viajeDatass.add(res['paquete']['Nombre']); //index 0
                          viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                          viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                          viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                          viajeDatass.add(res['Suma'].toString()); //index 4
                          viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                          viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                          //viajeData.add(viaje['Avance'].toString()); //
                          viajeDatass.add(res['Moneda']['Clave']); //index 7
                          viajeDatass.add('Ver paquete'); //index 8
                          viajeDatass.add(datosPantalla[index][7]); //index 9
                          viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                          viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                          viajeDatass.add(res['paquete']['Internacional'].toString());
                          viajesList.add(viajeDatass);

                          auth.setValores(suma: datosPantalla[index][3].toString(), meta: datosPantalla[index][4]);

                          final pagoss = await ListaPagos().listapagos(auth.token, int.parse(res['Movimiento']['Referencia']));
                          if (kDebugMode) {
                            print('Esto es el idPaquete $idPaquete');
                            //print(pagoss);
                          }
                          Navigator.pushNamed(
                            (context.mounted) ? context : context,
                            '/infotour',
                            arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': datosPantalla[index][7], 'tC': tC},
                          );
                        } else if (datosPantalla[index][6].contains('disponibilidad')) {
                          final response2 = await Destinos().destinos(auth.token, 40445);
                          String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                          List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                          List<String> unicos = elementos.toSet().toList();
                          List<String> conjunto = [
                            'RUTA MAYA 8 DÍAS', // 0 Nombre del Paquete
                            '8', // 1 Dias
                            '7', // 2 Noches
                            '18693.77', // 3 PrecioPublico
                            'MXN', // 4 Moneda id_moneda
                            unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                            '46868', // 6 IdClave
                            '40445', // 7 IdPaquete
                          ];
                          final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                          Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                        }
                      } finally {
                        if (mounted) {
                          setState(() => _isNavigating = false);
                        }
                      }
                    },
                    child: (datosPantalla[index][9] == '1')
                        ? Container(
                            padding: EdgeInsets.only(left: 30, right: 25, top: 30, bottom: 5),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(datosPantalla[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                SizedBox(height: 20),
                                Text(
                                  'Fecha de salida: ${DateFormat('dd MMMM yyyy', 'es_MX').format(DateTime.parse(datosPantalla[index][1]))}',
                                  style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  'Referencia: ${datosPantalla[index][2]}',
                                  style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  'No. de cliente: ${datosPantalla[index][10]}',
                                  style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                ),
                                SizedBox(height: 20),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: SizedBox(
                                    height: 10,
                                    child: LinearProgressIndicator(
                                      value: min(double.parse(datosPantalla[index][3]) / double.parse(datosPantalla[index][4]), 1.0),
                                      backgroundColor: Colors.grey[300],
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027)),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      '\$${NumberFormat("#,###", "en_US").format((double.parse(datosPantalla[index][3])).round())} ${datosPantalla[index][5]}',
                                      style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      '\$${NumberFormat("#,###", "en_US").format((double.parse(datosPantalla[index][4])).round())} ${datosPantalla[index][5]}',
                                      style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[
                                    TextButton(
                                      onPressed: () async {
                                        if (_isNavigating) return;
                                        setState(() => _isNavigating = true);
                                        try {
                                          if (datosPantalla[index][6].contains('paquete')) {
                                            print('Esto es datosPantalla[index][1]: ${datosPantalla[index][1]}');
                                            List<List<String>> viajesList = [];
                                            List<String> viajeDatass = [];
                                            String disponibilidad = '';

                                            final response = await Calendario().calendario(auth.token, datosPantalla[index][8]);
                                            for (var item in response) {
                                              if (item[0] == datosPantalla[index][1]) {
                                                if (kDebugMode) {
                                                  print('Dato encontrado: $item');
                                                }
                                                disponibilidad = item[2];
                                              }
                                            }

                                            List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                            String idPaquete = '';
                                            int categoriass = 0;
                                            for (var item in categoria) {
                                              final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(datosPantalla[index][8]), auth.idRegion);
                                              if (pruebas.isNotEmpty) {
                                                idPaquete = pruebas[2];
                                                categoriass = item;
                                                print("Resultado encontrado en categoría $item: $pruebas");
                                                break;
                                              }
                                            }
                                            final res = await InfoViaje().infoviaje(auth.token, int.parse(datosPantalla[index][7]));
                                            viajeDatass.add(res['paquete']['Nombre']); //index 0
                                            viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                                            viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                                            viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                                            viajeDatass.add(res['Suma'].toString()); //index 4
                                            viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                                            viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                                            //viajeData.add(viaje['Avance'].toString()); //
                                            viajeDatass.add(res['Moneda']['Clave']); //index 7
                                            viajeDatass.add('Ver paquete'); //index 8
                                            viajeDatass.add(datosPantalla[index][7]); //index 9
                                            viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                                            viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                                            viajeDatass.add(res['paquete']['Internacional'].toString());
                                            viajesList.add(viajeDatass);
                                            final pagoss = await ListaPagos().listapagos(auth.token, int.parse(viajesList[0][6]));
                                            if (kDebugMode) {
                                              print('Esto es el idPaquete $idPaquete');
                                              //print(pagoss);
                                            }
                                            auth.setValores(suma: datosPantalla[index][3].toString(), meta: datosPantalla[index][4]);
                                            Navigator.pushNamed(
                                              (context.mounted) ? context : context,
                                              '/infotour',
                                              arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': datosPantalla[index][7], 'tC': tC},
                                            );
                                          } else if (datosPantalla[index][6].contains('disponibilidad')) {
                                            final response2 = await Destinos().destinos(auth.token, 40445);
                                            String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                            List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                            List<String> unicos = elementos.toSet().toList();
                                            List<String> conjunto = [
                                              'RUTA MAYA 8 DÍAS', // 0 Nombre del Paquete
                                              '8', // 1 Dias
                                              '7', // 2 Noches
                                              '18693.77', // 3 PrecioPublico
                                              'MXN', // 4 Moneda id_moneda
                                              unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                              '46868', // 6 IdClave
                                              '40445', // 7 IdPaquete
                                            ];
                                            final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                                            Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                          }
                                        } finally {
                                          if (mounted) {
                                            setState(() => _isNavigating = false);
                                          }
                                        }
                                      },
                                      child: Row(
                                        children: <Widget>[
                                          Text(
                                            datosPantalla[index][6],
                                            style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                          ),
                                          Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0XFFFF8027)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        : (datosPantalla[index][1] == '1')
                        ? Container(
                            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${datosPantalla[index][11]} ',
                                        style: TextStyle(color: Color(0xFFFF8027), fontSize: 20, fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: 'te ha invitado a administrar el viaje\n',
                                        style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w500, fontSize: 20),
                                      ),
                                      TextSpan(
                                        text: '"${datosPantalla[index][10]}"',
                                        style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 20),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () async {
                                        if (_isNavigating) return;
                                        setState(() => _isNavigating = true);
                                        try {
                                          List<List<String>> viajesList = [];
                                          List<String> viajeDatass = [];
                                          String idPaqueteInvitacion = '';
                                          String disponibilidad = '';
                                          String clavePaquete = '';
                                          final aceptar = await AceptarInvitacion().aceptarinvitacion(auth.token, int.parse(datosPantalla[index][0]));
                                          print(aceptar);
                                          //int aceptar = 1;
                                          if (aceptar == 1) {
                                            final viajess = await InfoCompleta().info(auth.token);
                                            for (var viaje in viajess['ViajesInvitados'] ?? []) {
                                              print("Comparando: ${datosPantalla[index][4]} con ${viaje['Movimiento']['Referencia']}");

                                              if (datosPantalla[index][4].toString() == viaje['Movimiento']['Referencia'].toString()) {
                                                idPaqueteInvitacion = viaje['paquete']['Id_Paquete'].toString();
                                                clavePaquete = viaje['paquete']['ClavePaquete'].toString();
                                                print("✅ Coincidencia encontrada -> id: $idPaqueteInvitacion, clave: $clavePaquete");
                                              }
                                            }
                                            print("Resultado final -> id: $idPaqueteInvitacion, clave: $clavePaquete");
                                            print(idPaqueteInvitacion);
                                            print(clavePaquete);
                                            final respo = await InfoViaje().infoviaje(auth.token, int.parse(idPaqueteInvitacion));
                                            final response = await Calendario().calendario(auth.token, clavePaquete);
                                            for (var item in response) {
                                              if (item[0] == respo['paquete']['Fecha_Viaje']) {
                                                if (kDebugMode) {
                                                  print('Dato encontrado: $item');
                                                }
                                                disponibilidad = item[2];
                                                break;
                                              }
                                            }
                                            List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                            String idPaquete = '';
                                            int categoriass = 0;
                                            for (var item in categoria) {
                                              final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(clavePaquete), auth.idRegion);
                                              if (pruebas.isNotEmpty) {
                                                idPaquete = pruebas[2];
                                                categoriass = item;
                                                print("Resultado encontrado en categoría $item: $pruebas");
                                                break;
                                              }
                                            }
                                            final res = await InfoViaje().infoviaje(auth.token, int.parse(idPaqueteInvitacion));
                                            viajeDatass.add(res['paquete']['Nombre']); //index 0
                                            viajeDatass.add(res['paquete']['Fecha_Viaje']); //index 1
                                            viajeDatass.add(res['paquete']['CatEstatusProceso']['IdEstatusProceso'].toString()); //index 2
                                            viajeDatass.add(res['paquete']['CatEstatusProceso']['Descripcion']); //index 3
                                            viajeDatass.add(res['Suma'].toString()); //index 4
                                            viajeDatass.add(res['paquete']['Monto_Paquete'].toString()); //index 5
                                            viajeDatass.add(res['Movimiento']['Referencia']); //index 6
                                            //viajeData.add(viaje['Avance'].toString()); //
                                            viajeDatass.add(res['Moneda']['Clave']); //index 7
                                            viajeDatass.add('Ver paquete'); //index 8
                                            viajeDatass.add(res['paquete']['Id_Paquete'].toString()); //index 9
                                            viajeDatass.add(res['paquete']['ClavePaquete'].toString()); // index 10
                                            viajeDatass.add(res['paquete']['Numero_Personas'].toString()); // index 11
                                            viajeDatass.add(res['paquete']['Internacional'].toString());
                                            viajesList.add(viajeDatass);
                                            auth.setValores(suma: res['Suma'].toString(), meta: res['paquete']['Monto_Paquete'].toString());
                                            final pagoss = await ListaPagos().listapagos(auth.token, int.parse(viajesList[0][6]));

                                            Navigator.pushNamed(
                                              (context.mounted) ? context : context,
                                              '/infotour',
                                              arguments: {'infoPaquete': viajesList, 'lugares': disponibilidad, 'pagoss': pagoss, 'idPaquete': idPaquete, 'categoriass': categoriass, 'idViaje': idPaqueteInvitacion, 'tC': tC},
                                            );
                                          } else {
                                            print('Error: $aceptar');
                                          }
                                        } finally {
                                          if (mounted) {
                                            setState(() => _isNavigating = false);
                                          }
                                        }
                                      },
                                      child: Row(
                                        children: <Widget>[
                                          Text(
                                            'Ver paquete',
                                            style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                          ),
                                          Icon(Icons.arrow_forward_ios_rounded, size: 25, color: Color(0XFFFF8027)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        : Container(),
                  ),
          );
        },
      ),
    );
  }
}

class FavoritosN extends StatefulWidget {
  final List<List<String>> favoritos;
  const FavoritosN({super.key, required this.favoritos});
  @override
  State<FavoritosN> createState() => _FavoritosN();
}

class _FavoritosN extends State<FavoritosN> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Row(
          children: <Widget>[
            Text(
              'Favoritos',
              style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
            ),
          ],
        ),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30),
        child: widget.favoritos.isEmpty
            ? Column(
                children: <Widget>[
                  SizedBox(height: 70),
                  Text(
                    'Upss... por el momento no has guardado ningún viaje.',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 20),
                  Text(
                    '¡Es momento de empezar!',
                    style: TextStyle(color: Color(0XFFFF8027), fontSize: 30, fontWeight: FontWeight.w500),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 20),
                  Text('${widget.favoritos.length} tours guardados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.favoritos.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final conjunto = await ClaveActualizarFavoritos().clavepaquetefiltro(auth.token, int.parse(widget.favoritos[index][3]), widget.favoritos[index][1], auth.idRegion);
                                  print(conjunto);
                                  final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, widget.favoritos[index][1], auth.idRegion);
                                  Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': widget.favoritos[index][4].toString(), 'precioMensual': precioMensual});
                                },
                                child: Card(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  elevation: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.white),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: Image.network('https://service.dooddo.com/api/Trip/Package/${widget.favoritos[index][1]}/Miniatura', width: 140, height: 150, fit: BoxFit.cover),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: <Widget>[
                                                  Expanded(
                                                    child: Text(widget.favoritos[index][5], style: TextStyle(fontWeight: FontWeight.bold)),
                                                  ),
                                                  IconButton(
                                                    onPressed: () async {
                                                      await DBHelper.eliminarViaje(auth.email, widget.favoritos[index][1]);
                                                      setState(() {
                                                        widget.favoritos.removeAt(index);
                                                      });
                                                    },
                                                    icon: Image.asset('assets/images/heartf.png', width: 30, height: 30),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Icon(Icons.location_on, color: Color(0XFF014C82), size: 18),
                                                  SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(widget.favoritos[index][7], style: const TextStyle(fontSize: 14, color: Color(0XFF014C82))),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  Text("Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(widget.favoritos[index][8]))}", style: TextStyle(color: Color(0XFF014C82))),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.favoritos[index][8]))} USD',
                                                    style: TextStyle(color: Colors.orange, fontSize: 10.5, decoration: TextDecoration.lineThrough),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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

class ViajesImpago extends StatefulWidget {
  final List<List<String>> datosViajes;
  final String tC;
  const ViajesImpago({super.key, required this.datosViajes, required this.tC});
  @override
  State<ViajesImpago> createState() => _ViajesImpago();
}

class _ViajesImpago extends State<ViajesImpago> {
  bool _isNavigating = false;
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: kIsWeb ? Colors.white : Color(0XFFB1DEF8),
      appBar: kIsWeb
          ? AppBar(
              title: HeaderWeb(
                tipoCambio: widget.tC,
                isLoading: (value) {
                  setState(() => isLoading = value);
                },
              ),
              backgroundColor: Colors.white,
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: ImagenPerfil(radius: 50 / 2),
                    onPressed: () {
                      // MixpanelService.instance.track("Menu Deslizable /*$continente*/", properties: {});
                      MixpanelService.instance.track("Menu Deslizable ", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
              automaticallyImplyLeading: false,
            )
          : AppBar(
              backgroundColor: Color(0XFFB1DEF8),
              title: Row(
                children: <Widget>[
                  Text(
                    'Viajes vencidos',
                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              leading: IconButton(
                icon: Image.asset('assets/images/back.png', width: 25, height: 25),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: ImagenPerfil(radius: 45 / 2),
                    /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '')
                        ? NetworkImage(auth.fotoPerfilRS)
                        : (auth.userID != '')
                            ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                            : AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),
              */
                    onPressed: () {
                      MixpanelService.instance.track("Menu Deslizable Viajes finalizados", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
            ),
      endDrawer: EndDrawer(tC: widget.tC),
      body: kIsWeb
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: widget.datosViajes.isEmpty
                  ? Column(
                      children: <Widget>[
                        SizedBox(height: 20),
                        Text(
                          'No tienes viajes \nregistrados por el \nmomento.',
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w500),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: widget.datosViajes.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: EdgeInsets.only(bottom: 30),
                          color: Colors.white,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                                      child: PackageImageWeb(url: 'https://service.dooddo.com/api/Trip/Package/${widget.datosViajes[index][8]}/Miniatura', width: 750, height: 400),
                                    ),
                                    Positioned(
                                      bottom: 30,
                                      left: 25,
                                      child: Text(
                                        widget.datosViajes[index][0],
                                        style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 35),
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 20),
                                    child: Container(
                                      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 5),
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(widget.datosViajes[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                          SizedBox(height: 15),
                                          Text(
                                            'Fecha de salida: ${DateFormat('dd MMMM yyyy', 'es_MX').format(DateTime.parse(widget.datosViajes[index][1]))}',
                                            style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            'Referencia: ${widget.datosViajes[index][2]}',
                                            style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                          ),
                                          SizedBox(height: 20),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: SizedBox(
                                              height: 10,
                                              child: LinearProgressIndicator(
                                                value: min(double.parse(widget.datosViajes[index][3]) / double.parse(widget.datosViajes[index][4]), 1.0),
                                                backgroundColor: Colors.grey[300],
                                                valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027)),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Text(
                                                '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.datosViajes[index][3])).round())} ${widget.datosViajes[index][5]}',
                                                style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                              ),
                                              Text(
                                                '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.datosViajes[index][4])).round())} ${widget.datosViajes[index][5]}',
                                                style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 5),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: <Widget>[
                                              TextButton(
                                                onPressed: () async {
                                                  if (_isNavigating) return;
                                                  setState(() => _isNavigating = true);
                                                  try {
                                                    List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                                    int categoriass = 0;
                                                    for (var item in categoria) {
                                                      final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(widget.datosViajes[index][8]), auth.idRegion);
                                                      if (pruebas.isNotEmpty) {
                                                        categoriass = item;
                                                        print("Resultado encontrado en categoría $item: $pruebas");
                                                        break;
                                                      }
                                                    }
                                                    print(widget.datosViajes[index]);
                                                    print(categoriass);
                                                    /*
                                    final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                                    Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': [], 'tC': widget.tC, 'precioMensual': precioMensual});
                                    */
                                                    final conjunto = await ClaveActualizarFavoritos().clavepaquetefiltro(auth.token, categoriass, widget.datosViajes[index][8], auth.idRegion);
                                                    print(conjunto);
                                                    final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, widget.datosViajes[index][8], auth.idRegion);
                                                    Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': widget.tC, 'precioMensual': precioMensual});
                                                  } finally {
                                                    if (mounted) {
                                                      setState(() => _isNavigating = false);
                                                    }
                                                  }
                                                },
                                                child: Row(
                                                  children: <Widget>[
                                                    Text(
                                                      widget.datosViajes[index][6],
                                                      style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                                    ),
                                                    Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0XFFFF8027)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            )
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: widget.datosViajes.isEmpty
                  ? Column(
                      children: <Widget>[
                        SizedBox(height: 20),
                        Text(
                          'No tienes viajes \nregistrados por el \nmomento.',
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w500),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: widget.datosViajes.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(top: 20),
                          child: Container(
                            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 5),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(widget.datosViajes[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                SizedBox(height: 15),
                                Text(
                                  'Fecha de salida: ${DateFormat('dd MMMM yyyy', 'es_MX').format(DateTime.parse(widget.datosViajes[index][1]))}',
                                  style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  'Referencia: ${widget.datosViajes[index][2]}',
                                  style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                ),
                                SizedBox(height: 20),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: SizedBox(
                                    height: 10,
                                    child: LinearProgressIndicator(
                                      value: min(double.parse(widget.datosViajes[index][3]) / double.parse(widget.datosViajes[index][4]), 1.0),
                                      backgroundColor: Colors.grey[300],
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027)),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.datosViajes[index][3])).round())} ${widget.datosViajes[index][5]}',
                                      style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.datosViajes[index][4])).round())} ${widget.datosViajes[index][5]}',
                                      style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[
                                    TextButton(
                                      onPressed: () async {
                                        if (_isNavigating) return;
                                        setState(() => _isNavigating = true);
                                        try {
                                          List<int> categoria = [1, 2, 3, 4, 5, 6, 7, 8, 9];
                                          int categoriass = 0;
                                          for (var item in categoria) {
                                            final pruebas = await ObtenerIdPaquete().obteneridpaquete(auth.token, item, int.parse(widget.datosViajes[index][8]), auth.idRegion);
                                            if (pruebas.isNotEmpty) {
                                              categoriass = item;
                                              print("Resultado encontrado en categoría $item: $pruebas");
                                              break;
                                            }
                                          }
                                          print(widget.datosViajes[index]);
                                          print(categoriass);
                                          /*
                                    final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, '40445', auth.idRegion);
                                    Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': [], 'tC': widget.tC, 'precioMensual': precioMensual});
                                    */
                                          final conjunto = await ClaveActualizarFavoritos().clavepaquetefiltro(auth.token, categoriass, widget.datosViajes[index][8], auth.idRegion);
                                          print(conjunto);
                                          final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, widget.datosViajes[index][8], auth.idRegion);
                                          Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': widget.tC, 'precioMensual': precioMensual});
                                        } finally {
                                          if (mounted) {
                                            setState(() => _isNavigating = false);
                                          }
                                        }
                                      },
                                      child: Row(
                                        children: <Widget>[
                                          Text(
                                            widget.datosViajes[index][6],
                                            style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                          ),
                                          Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0XFFFF8027)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class ViajesFinalizados extends StatefulWidget {
  final List<List<String>> datos;
  final List<List<String>> movimientos;
  final String tC;
  const ViajesFinalizados({super.key, required this.datos, required this.movimientos, required this.tC});
  @override
  State<ViajesFinalizados> createState() => _ViajesFinalizados();
}

class _ViajesFinalizados extends State<ViajesFinalizados> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: kIsWeb
          ? AppBar(
              title: HeaderWeb(
                tipoCambio: widget.tC,
                isLoading: (value) {
                  setState(() => isLoading = value);
                },
              ),
              backgroundColor: Colors.white,
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: ImagenPerfil(radius: 50 / 2),
                    onPressed: () {
                      // MixpanelService.instance.track("Menu Deslizable /*$continente*/", properties: {});
                      MixpanelService.instance.track("Menu Deslizable ", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
              automaticallyImplyLeading: false,
            )
          : AppBar(
              backgroundColor: Color(0XFFB1DEF8),
              title: Row(
                children: <Widget>[
                  Text(
                    'Viajes finalizados',
                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              leading: IconButton(
                icon: Image.asset('assets/images/back.png', width: 25, height: 25),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30),
        child: widget.datos.isEmpty
            ? Column(
                children: <Widget>[
                  SizedBox(height: 30),
                  Text(
                    'Todavía no has \nrealizado ningún viaje.',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w500),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.datos.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () async {},
                                child: Container(
                                  padding: EdgeInsets.only(left: 20, right: 20, top: 15, bottom: 5),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(widget.datos[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                      SizedBox(height: 15),
                                      Text(
                                        'Fecha de salida: ${DateFormat('dd MMMM yyyy', 'es_MX').format(DateTime.parse(widget.datos[index][1]))}',
                                        style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                      ),
                                      Text(
                                        'Referencia: ${widget.datos[index][2]}',
                                        style: TextStyle(color: Color(0XFF1F363D), fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: <Widget>[
                                          TextButton(
                                            onPressed: () async {
                                              showDialog(
                                                context: (context.mounted) ? context : context,
                                                builder: (context) => ResumenViajesFinalizados(datos: widget.datos[index], movimientos: []),
                                              );
                                            },
                                            child: Row(
                                              children: <Widget>[
                                                Text(
                                                  'Ver resumen',
                                                  style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                                                ),
                                                Icon(Icons.arrow_forward_ios_rounded, size: 18, color: Color(0XFFFF8027)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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

class ResumenViajesFinalizados extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> movimientos;
  const ResumenViajesFinalizados({super.key, required this.datos, required this.movimientos});
  @override
  State<ResumenViajesFinalizados> createState() => _ResumenViajesFinalizados();
}

class _ResumenViajesFinalizados extends State<ResumenViajesFinalizados> {
  bool _isNavigating = false;
  List<List<String>> titulos = [
    ['Resumen de compra'],
    ['Resumen de pagos'],
  ];
  late PageController _pageControllerResumen;
  late int initialPageResumen;
  late int currentPageResumen;
  @override
  void initState() {
    super.initState();
    initialPageResumen = 1000 * titulos.length;
    currentPageResumen = initialPageResumen;
    _pageControllerResumen = PageController(initialPage: initialPageResumen);
    _pageControllerResumen.addListener(() {
      final page = _pageControllerResumen.page?.round() ?? currentPageResumen;
      if (currentPageResumen != page) {
        setState(() {
          currentPageResumen = page;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageControllerResumen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100),
      child: Stack(
        children: <Widget>[
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5), child: Container()),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: Image.asset('assets/images/cancelar.png', width: 30, height: 30),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Resumen de compra',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                            ),
                          ],
                        ),
                        _resumenDeCompra(),
                        SizedBox(height: 20),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0XFFFF8027),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              fixedSize: Size(double.infinity, 50),
                            ),
                            child: Text('Descargar factura'),
                            onPressed: () async {
                              if (_isNavigating) return;
                              setState(() => _isNavigating = true);
                              try {} finally {
                                if (mounted) {
                                  setState(() => _isNavigating = false);
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  /*
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: Image.asset('assets/images/cancelar.png', width: 30, height: 30),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Resumen de compra',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                            ),
                            _resumenDeCompra(),
                            Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0XFFFF8027),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  fixedSize: Size(double.infinity, 50),
                                ),
                                child: Text('Descargar factura'),
                                onPressed: () async {
                                  if (_isNavigating) return;
                                  setState(() => _isNavigating = true);
                                  try {} finally {
                                    if (mounted) {
                                      setState(() => _isNavigating = false);
                                    }
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  */
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumenDeCompra() {
    DateTime fechaNormal = DateTime.parse(widget.datos[1].toString());
    String fechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaNormal);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 300,
          child: PageView.builder(
            controller: _pageControllerResumen,
            //physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (BuildContext context, int index) {
              final realIndex = index % titulos.length;
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (realIndex == 0) ...[
                          SizedBox(height: 35),
                          Text(
                            'Paquete:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(widget.datos[0], style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 20),
                          Text(
                            'Fecha de salida:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(fechaEspanol, style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 20),
                          Text(
                            'Pasajeros:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(widget.datos[3], style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 20),
                          Text(
                            'Formas de pago:',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          /*
                          Text(metodoPago.toString(), style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 10),
                          if (metodoPago == 'Plan Mensual') Text('$ahorroLength mensualidades de $ahorroMonto MXN', style: TextStyle(fontWeight: FontWeight.bold)),
                          if (metodoPago == 'Meses Diferidos') Text('1 pago con TCD de \$$totalCredito diferido a $mesesCredito meses', style: TextStyle(fontWeight: FontWeight.bold)),
                          if (metodoPago == 'Plan MIX') Text('$smartLength mensualidades de \$$smartMonto MXN + 1 pago con TCD de \$$totalSmart MXN diferido a $mesesSmart meses', style: TextStyle(fontWeight: FontWeight.bold)),
                          */
                          SizedBox(height: 10),
                        ],
                        if (realIndex == 1) ...[
                          SizedBox(height: 35),
                          Text(
                            'Pagos',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                          ),
                          SizedBox(height: 20),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SmoothPageIndicator(
              controller: _pageControllerResumen,
              count: titulos.length,
              effect: const ScrollingDotsEffect(dotColor: Colors.grey, activeDotColor: Color(0XFFFF8027), dotHeight: 12, dotWidth: 12),
              onDotClicked: (index) {
                final targetPage = (currentPageResumen - currentPageResumen % titulos.length) + index;
                _pageControllerResumen.animateToPage(targetPage, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
              },
            ),
            IconButton(
              onPressed: () {
                final nextPage = _pageControllerResumen.page!.toInt() + 1;
                _pageControllerResumen.animateToPage(nextPage, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
              },
              icon: Icon(Icons.arrow_forward_ios_outlined, color: Color(0XFF014C82), size: 20),
            ),
          ],
        ),
      ],
    );
  }
}

class Billetera extends StatefulWidget {
  final List<List<String>> datosTarjetas;
  final String tC;
  const Billetera({super.key, required this.datosTarjetas, required this.tC});
  @override
  State<Billetera> createState() => _Billetera();
}

class _Billetera extends State<Billetera> {
  String _maskCardNumber(String cardNumber) {
    cardNumber = cardNumber.replaceAll(RegExp(r'\s+'), '');

    if (cardNumber.length <= 4) return cardNumber;
    String last4 = cardNumber.substring(cardNumber.length - 4);

    String masked = '*' * (cardNumber.length - 4) + last4;

    return masked;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Row(
          children: <Widget>[
            Text(
              'Billetera',
              style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
            ),
          ],
        ),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*
              CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '')
                        ? NetworkImage(auth.fotoPerfilRS)
                        : (auth.userID != '')
                            ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                            : AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),
              */
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Billetera", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawer(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: widget.datosTarjetas.isEmpty
            ? Column(
                children: <Widget>[
                  SizedBox(height: 50),
                  Text(
                    'No tienes tarjetas guardadas.',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 40, fontWeight: FontWeight.w500),
                  ),
                ],
              )
            : ListView.builder(
                itemCount: widget.datosTarjetas.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: EdgeInsets.only(left: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: <Widget>[
                                (widget.datosTarjetas[index][5] == 'visa')
                                    ? Image.asset('assets/images/visa.png', width: 50, height: 50)
                                    : (widget.datosTarjetas[index][5] == 'mastercard')
                                    ? Image.asset('assets/images/mastercard.png', width: 50, height: 35)
                                    : (widget.datosTarjetas[index][5] == 'american_express')
                                    ? Image.asset('assets/images/american.png', width: 50, height: 35)
                                    : Container(),
                                SizedBox(width: 15),
                                Text(_maskCardNumber(widget.datosTarjetas[index][1]), style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => PopEliminarTarjeta(
                                    idTarjeta: widget.datosTarjetas[index][0],
                                    onEliminar: () {
                                      setState(() {
                                        widget.datosTarjetas.removeAt(index);
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                );
                              },
                              icon: Icon(Icons.delete, color: Color(0XFFFF8027), size: 30),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class PreguntasFrecuentes extends StatefulWidget {
  const PreguntasFrecuentes({super.key});
  @override
  State<PreguntasFrecuentes> createState() => _PreguntasFrecuentes();
}

class _PreguntasFrecuentes extends State<PreguntasFrecuentes> {
  int? expandedIndex;

  List<List<String>> faqQuestions = [];
  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    faqQuestions = arguments['preguntas'];
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              'Preguntas frecuentes',
              style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 25),
            ),
          ],
        ),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        itemCount: faqQuestions.length,
        itemBuilder: (context, index) {
          final isExpanded = expandedIndex == index;

          return Container(
            //margin: EdgeInsets.symmetric(vertical: 1),
            decoration: BoxDecoration(
              color: Color(0XFFB1DEF8),
              //border: Border.all(color: Color(0xFFFF8C2E), width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      expandedIndex = isExpanded ? null : index;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isExpanded ? Color(0xFFFF8027) : Color(0XFFB1DEF8),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(isExpanded ? 10 : 10), bottomRight: Radius.circular(isExpanded ? 10 : 10)),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            faqQuestions[index][0],
                            style: TextStyle(color: isExpanded ? Colors.white : Color(0xFF014C82), fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                        ),
                        Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: isExpanded ? Colors.white : Color(0xFF014C82)),
                      ],
                    ),
                  ),
                ),
                if (isExpanded)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    decoration: BoxDecoration(
                      color: Color(0XFFB1DEF8),
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                    ),
                    child: Text(
                      faqQuestions[index][1],
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14.5, color: Colors.black),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(top: 10),
        color: Color(0XFFFF8027),
        child: Padding(
          padding: EdgeInsets.only(left: 20, right: 20, bottom: 5, top: 0),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 15,
            children: [
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () {},
                child: Text("Permisos", style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () {},
                child: Text("Contacto", style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () {},
                child: Text("Bolsa de trabajo", style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () async {
                  final response = await AvisoDePrivacidad().avisodeprivacidad(auth.token);
                  if (kDebugMode) {
                    print(response);
                  }
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => DTerminosYAviso(tyA: response),
                  );
                },
                child: Text("Aviso de privacidad", style: TextStyle(color: Colors.white)),
              ),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                onPressed: () async {
                  final response = await TerminosYCondiciones().terminosycondiciones(auth.token);
                  //print(response);
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => DTerminosYAviso(tyA: response),
                  );
                },
                child: Text("Términos y condiciones", style: TextStyle(color: Colors.white)),
              ),
              Text("© COPYRIGHT 2025", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

//Header Web
class HeaderWeb extends StatefulWidget {
  final String tipoCambio;
  final Function(bool) isLoading;
  const HeaderWeb({super.key, required this.tipoCambio, required this.isLoading});
  @override
  State<HeaderWeb> createState() => _HeaderWeb();
}

class _HeaderWeb extends State<HeaderWeb> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Row(
      children: [
        Flexible(
          flex: 2,
          child: FittedBox(fit: BoxFit.contain, child: Image.asset('assets/images/logo_web.png', height: 40)),
        ),
        SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              //Flexible(child: FittedBox(child: TextButton(onPressed: (){}, child: Text('')))),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 2, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('2'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString()); //15
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Europa', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 4, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('4'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString());
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Medio Oriente', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 3, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('3'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString());
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Norte América', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 5, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('5'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString());
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Asia', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 6, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('6'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString());
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Sudamérica', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      widget.isLoading(true);
                      try {
                        final europa = await ClavePaquete().clavepaquete(auth.token, 7, auth.idRegion);
                        for (var element in europa) {
                          catPaquetes = [];
                          catPaquetes.add('7'); // 0 CategoriaPertenece
                          catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                          catPaquetes.add(element['Nombre']); // 2 Nombre
                          catPaquetes.add(element['Dias'].toString()); // 3 Dias
                          catPaquetes.add(element['Noches'].toString()); // 4 Noches
                          final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                          catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                          catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                          catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                          catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                          catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                          catPaquetes.add(element['Descripcion']); //10 Descripcion
                          catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                          catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                          catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                          catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                          catPaquetes.add(element['TipoCambioPrevisto'].toString());
                          final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                          catPaquetes.add(destinosResponse.toString()); //16

                          unionPaquetes.add(List.from(catPaquetes));
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: widget.tipoCambio),
                          ),
                        );
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Africa', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
              Flexible(
                child: FittedBox(
                  child: TextButton(
                    onPressed: () async {
                      widget.isLoading(true);
                      int currentYear = DateTime.now().year;
                      List<String> numeros = [];
                      List<String> nombres = [];
                      List<String> catPaquetes = [];
                      List<List<String>> unionPaquetes = [];
                      try {
                        final response = await CategoriaPaquete().categoriapaquete(auth.token);
                        numeros = response.map((e) => e[0].toString()).toList();
                        nombres = response.map((e) => e[1].toString()).toList();
                        if (kDebugMode) {
                          //print(numeros);
                          //print(nombres);
                        }
                        for (int i = 0; i < numeros.length; i++) {
                          final nombreCategoria = nombres[i];
                          final numeroCategoria = int.parse(numeros[i]);

                          final response2 = await FiltroDias().filtrodias(auth.token, numeroCategoria, currentYear, 0);
                          int count = 0;

                          for (var element in response2) {
                            if (count >= 12) break;

                            catPaquetes = [];

                            catPaquetes.add(nombreCategoria); // 0 CategoriaPertenece
                            catPaquetes.add(element['ClavePaquete'].toString()); // 1
                            catPaquetes.add(element['Nombre']); // 2
                            catPaquetes.add(element['Dias'].toString()); // 3
                            catPaquetes.add(element['Noches'].toString()); // 4
                            final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
                            catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                            //catPaquetes.add(element['PrecioPublico'].toString()); // 5
                            catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6
                            catPaquetes.add(element['Moneda']['Clave']); // 7
                            catPaquetes.add(element['IdPaquete'].toString()); // 8
                            catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); // 9
                            catPaquetes.add(numeros[i]); // 10
                            catPaquetes.add(element['Descripcion']); // 11
                            catPaquetes.add(element['Internacional'].toString()); // 12
                            catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 13
                            catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); // 14
                            catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 15
                            catPaquetes.add(element['TipoCambioPrevisto'].toString()); // 16
                            final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                            catPaquetes.add(destinosResponse.toString()); //16

                            unionPaquetes.add(List.from(catPaquetes));
                            count++;
                          }
                        }
                        MixpanelService.instance.track("Salidas por Fecha", properties: {"cantidad_paquetes": unionPaquetes.length});
                        Navigator.pushNamed((context.mounted) ? context : context, '/searchdate', arguments: {'unionPaquetes': unionPaquetes, 'nombres': nombres, 'numeros': numeros, 'tC': widget.tipoCambio});
                      } catch (e) {
                        if (kDebugMode) {
                          print("Error: $e");
                        }
                      } finally {
                        widget.isLoading(false);
                      }
                    },
                    child: Text('Salidas por mes', style: TextStyle(fontSize: 12, color: Colors.black)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FooterWeb extends StatefulWidget {
  const FooterWeb({super.key});
  @override
  State<FooterWeb> createState() => _FooterWeb();
}

class _FooterWeb extends State<FooterWeb> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: (BoxDecoration(color: Color(0XFFFF8027))),
      child: Column(
        children: <Widget>[
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              TextButton(
                onPressed: () {},
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Permisos', style: TextStyle(color: Colors.white)),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Contacto', style: TextStyle(color: Colors.white)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final response = await AvisoDePrivacidad().avisodeprivacidad(auth.token);
                  if (kDebugMode) {
                    print(response);
                  }
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => DTerminosYAviso(tyA: response),
                  );
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Aviso de privacidad', style: TextStyle(color: Colors.white)),
                ),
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Términos y condiciones', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('© Copyright 2025', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class PackageImage extends StatefulWidget {
  final String url;

  const PackageImage({super.key, required this.url});

  @override
  State<PackageImage> createState() => _PackageImageState();
}

class _PackageImageState extends State<PackageImage> with AutomaticKeepAliveClientMixin {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = fetchImagesVuelos(widget.url);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }

        if (snapshot.hasError) {
          return Image.asset('assets/images/logo_web.png', height: 70, fit: BoxFit.cover);
        }

        return Image.memory(snapshot.data!, height: 70, fit: BoxFit.cover, cacheWidth: 400);
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
