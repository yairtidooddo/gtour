import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:intl/intl.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:table_calendar/table_calendar.dart';
import 'apis_conecction.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import 'main.dart';
import 'popups.dart';
import 'mixpanel_service.dart';
import 'package:lottie/lottie.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

double? precios;
double? precioFechaSalida;
int? totalDePasajeros;
String? idObjetoSuplemento;
double? montoSuplemento;
int adultos = 1;
int menores = 0;
int infantesss = 0;
double? tasaGeneral;
String tC = '';
List<String> formatoPago = [];
List<String> formatoPago2 = [];
String? nombrePaqueteCP;
int? ahorroLength;
String? ahorroMonto;
String? totalCredito;
int? mesesCredito;
int? smartLength;
String? smartMonto;
int? mesesSmart;
String? totalSmart;
DateTime? fechaSalida;
String? pasajeros;
String? metodoPago;
double? montoTotaldelTotal;
double? montoTotaldelPaquete;
List<String> datosNecesarios = [];
String? idSupFS = '';
int? disPorFecha;
List<dynamic> lSuplementoFS = [];
List<List<String>> lSuplementoHab = [];
List<List<String>> lSuplementoHabMeI = [];

class PackageImage extends StatefulWidget {
  final String url;

  const PackageImage({
    super.key,
    required this.url,
  });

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
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }

        if (snapshot.hasError) {
          return Image.asset(
            'assets/images/logo_web.png',
            height: 70,
            fit: BoxFit.cover,
          );
        }

        return Image.memory(
          snapshot.data!,
          height: 70,
          fit: BoxFit.cover,
          cacheWidth: 400,
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class Reservaciones extends StatefulWidget {
  const Reservaciones({super.key});
  @override
  State<Reservaciones> createState() => _Reservaciones();
}

class _Reservaciones extends State<Reservaciones> {
  List<List<String>> calendario = [];
  String nombrePaquete = '';
  String idClave = '';
  int idPaquete = 0;
  late double preciosss;
  late int fechaSeleccionada;
  late int selectedYear;
  late int provedor;
  late int diasViaje;
  String origen = '';
  String destino = '';
  bool _init = false;
  late String selectedMonth;
  final Map<DateTime, String> _copia = {};
  List<String> months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
  bool _isNavigating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final Map args = ModalRoute.of(context)!.settings.arguments as Map;
      fechaSeleccionada = args['fecha'] as int;
      selectedYear = args['anio'] as int;
      precios = double.parse(args['precio']);
      preciosss = double.parse(args['precio']);
      origen = args['origen'];
      destino = args['destino'];
      nombrePaqueteCP = args['nombrePaquete'];
      datosNecesarios = args['datosNecesarios'];

      _init = true;
      //print("Inicializado prueba con valor: $fechaSeleccionada");
    }
  }

  @override
  void initState() {
    super.initState();
    TipoDeCambios();
  }

  String tokens =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
  Future<void> TipoDeCambios() async {
    final response = await TipodeCambio().tipodecambio(tokens);
    tC = response;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;

    double padone = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    double padbottomh = orientation == Orientation.portrait ? screenWidth * 0.25 : screenHeight * 0.75;
    double padbottomv = orientation == Orientation.portrait ? screenWidth * 0.45 : screenHeight * 0.10;

    if (ModalRoute.of(context)!.settings.arguments == null) {
      nombrePaquete = 'Ruta Imperial';
      idClave = '40001';
      preciosss = 4999.00;
      provedor = 6;
      diasViaje = 10;
      origen = 'MEX';
      destino = 'MEX';
    } else {
      final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
      nombrePaquete = arguments['nombrePaquete'];
      idClave = arguments['idClave'];
      provedor = arguments['provedor'];
      diasViaje = arguments['diasViaje'];
      idPaquete = arguments['idPaquete'];
    }
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    nombrePaquete,
                    style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Text(
                  'Reserva',
                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ],
            ),
          ],
        ),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            fechaSalida = null;
            pasajeros = '';
            metodoPago = null;
            precioFechaSalida = null;
            adultos = 1;
            menores = 0;
            infantesss = 0;
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: <Widget>[
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padone),
            child: Column(
              children: <Widget>[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFB1DEF8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Color(0xFFFF8027), width: 1),
                    ),
                  ),
                  onPressed: () async {
                    if (_isNavigating) return;
                    setState(() => _isNavigating = true);
                    try {
                      calendario.clear();
                      final response = await Calendario().calendario(auth.token, idClave);
                      //print(response);
                      calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, idClave);
                      List<String> solo = [];
                      List<List<String>> vuelos = [];
                      for (var element in response) {
                        DateTime fecha = DateTime.parse(element[0]);
                        String dia = DateFormat('d', 'es_ES').format(fecha);
                        String mes = DateFormat('MM', 'es_ES').format(fecha);
                        String anio = DateFormat('yyyy', 'es_ES').format(fecha);
                        _copia[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] = '\$${element[5]} USD'
                            '${element[2]}';
                        solo = [];
                        solo.add(element[0]);
                        solo.add(element[3]);
                        solo.add(element[2]);
                        solo.add(element[4]);
                        solo.add(element[6]);
                        solo.add(element[5]);
                        solo.add(element[1]);
                        vuelos.add(List.from(solo));
                      }
                      //print(vuelos);
                      selectedMonth = months[fechaSeleccionada - 1];
                      showDialog(
                        context: (context.mounted) ? context : context,
                        builder: (context) => FechaDeSalida(
                          selectedMonth: selectedMonth,
                          selectedYear: selectedYear,
                          meses: fechaSeleccionada,
                          fecha: _copia,
                          vuelos: vuelos,
                          idClave: idClave,
                          provedor: provedor,
                          diasViaje: diasViaje,
                          preciosss: preciosss,
                          origen: origen,
                          destino: destino,
                          listaCalendario: calendario,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() => _isNavigating = false);
                      }
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ImageIcon(AssetImage('assets/images/calendar.png'), size: 25, color: Color(0xFF014C82)),
                          SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (fechaSalida != null)
                                Text(
                                  'Selecciona fecha de salida',
                                  style: TextStyle(color: Color(0xFF014C82), fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              if (fechaSalida == null)
                                Text(
                                  'Selecciona fecha de salida',
                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                ),
                              if (fechaSalida != null)
                                Text(
                                  fechaSalida != null ? DateFormat("d 'de' MMMM 'de' y", 'es_ES').format(fechaSalida!) : '',
                                  style: TextStyle(color: Color(0xFF060606), fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[if (fechaSalida != null) Lottie.asset('assets/images/checko.json', repeat: false, width: 40, height: 40)]),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFB1DEF8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Color(0xFFFF8027), width: 1),
                    ),
                  ),
                  onPressed: (fechaSalida != null)
                      ? () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            List<List<String>> acomodo = [];
                            final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, idClave, adultos);
                            final response2 = await CostoHabitacion().costohabitacion(auth.token, idClave);
                            Map<String, double> preciosPorId = {};
                            Map<String, String> objetoPorId = {};
                            for (var item in response2) {
                              final precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                              final idObjeto = item[4];
                              preciosPorId[item[1].toString()] = precio;
                              objetoPorId[item[1].toString()] = idObjeto;
                            }
                            for (var item in response) {
                              final acomodos = item['lHabitacionAcomodo'];
                              if (acomodos is List) {
                                List<String> fila = [];
                                for (var acomodoItem in acomodos) {
                                  final id = acomodoItem['IdTipoHabiacion'].toString();
                                  final descripcion = acomodoItem['Descripcion'].toString();
                                  final cantidad = acomodoItem['Cantidad'].toString();
                                  final precio = preciosPorId[id]?.toString() ?? "0.0";
                                  final idObjeto = objetoPorId[id]?.toString() ?? "";

                                  fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                }
                                acomodo.add(fila);
                              }
                            }
                            //print(acomodo);
                            //print(precios);
                            showDialog(
                              context: (context.mounted) ? context : context,
                              builder: (context) => PasajerosPop(pasajeros: acomodo, idClave: idClave, precioss: preciosss),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        }
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ImageIcon(AssetImage('assets/images/user.png'), size: 30, color: Color(0xFF014C82)),
                          SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (pasajeros != null)
                                Text(
                                  'Pasajeros',
                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                ),
                              if (pasajeros == null)
                                Text(
                                  'Pasajeros',
                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                ),
                              if (pasajeros != null)
                                Text(
                                  pasajeros != null ? pasajeros.toString() : '',
                                  style: TextStyle(color: Color(0xFF060606), fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[if (pasajeros != '' && pasajeros != null) Lottie.asset('assets/images/checko.json', repeat: false, width: 40, height: 40)]),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFB1DEF8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Color(0xFFFF8027), width: 1),
                    ),
                  ),
                  onPressed: (pasajeros != null && fechaSalida != null)
                      ? () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            int porPasajero = adultos + menores + infantesss;
                            double precioPasajero = double.parse(((precios! + precioFechaSalida!) * porPasajero).toStringAsFixed(2));
                            //double prueba = double.parse(((precios! * porPasajero) + (precioFechaSalida! * porPasajero)).toStringAsFixed(2));
                            //print('Precio por prueba: $prueba');
                            //print('Precio por pasajero: $precioPasajero');
                            double precioCoti;
                            if (montoSuplemento == null) {
                              precioCoti = precioPasajero + 0.0;
                            } else {
                              precioCoti = precioPasajero + montoSuplemento!;
                            }
                            //print('esto es idClave $idClave');
                            //print('esto es idPaquete $idPaquete');
                            final cuotas = await FormaAhorro().formaahorro(auth.token, idClave, precioCoti, fechaSalida.toString());
                            final credito = await FormaCredito().formacredito(auth.token, idClave, precioCoti, 1, fechaSalida.toString());
                            DateTime fecha = DateTime.parse(fechaSalida.toString());
                            String fechaSalidass = DateFormat('MMddyyyy', 'es_ES').format(fecha);
                            final cie = await ObtenerCIE().obtenercie(auth.token, fechaSalidass);
                            final hibrido = await FormaHibrida().formahibrida(auth.token, idClave, precioCoti, fechaSalida.toString(), 1, cie);
                            showDialog(
                              context: (context.mounted) ? context : context,
                              builder: (context) => FormasPagoList(precio: precioCoti.toString(), fechaSalida: fechaSalida.toString(), listado: cuotas, credito: credito, creditCard: credito, michaMicha: hibrido),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        }
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ImageIcon(AssetImage('assets/images/bill.png'), size: 30, color: Color(0xFF014C82)),
                          SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (metodoPago != null)
                                Text(
                                  'Formas de pago',
                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                ),
                              if (metodoPago == null)
                                Text(
                                  'Formas de pago',
                                  style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                ),
                              if (metodoPago != null)
                                Text(
                                  metodoPago != null ? metodoPago.toString() : '',
                                  style: TextStyle(color: Color(0xFF060606), fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[if (metodoPago != null) Lottie.asset('assets/images/checko.json', repeat: false, width: 40, height: 40)]),
                    ],
                  ),
                ),
                /*
                SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFB1DEF8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Color(0xFFFF8027), width: 1),
                    ),
                  ),
                  onPressed: () {},
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ImageIcon(AssetImage('assets/images/discount.png'), size: 25, color: Color(0xFF014C82)),
                          SizedBox(width: 15),
                          Text(
                            'Código de Descuento',
                            style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      //Image.asset('assets/images/checkanimado.gif', width: 30, height: 30),
                    ],
                  ),
                ),
                */
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(horizontal: padbottomh, vertical: padbottomv),
        child: ElevatedButton(
          onPressed: (fechaSalida != null && pasajeros != null && pasajeros!.isNotEmpty && metodoPago != null && metodoPago!.isNotEmpty)
              ? () async {
                  if (_isNavigating) return;
                  setState(() => _isNavigating = true);
                  try {
                    DateTime fechaNormal = DateTime.parse(fechaSalida.toString());
                    String fechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaNormal);
                    AppsFlyerService.allEvent(
                      'add_to_cart',
                      {
                        'nombre_Paquete':'$nombrePaqueteCP',
                        'clave_Paquete':datosNecesarios[2],
                        'fecha_de_Salida': fechaEspanol,
                        'precio':'$montoTotaldelTotal USD',
                        'numero_Pasajeros':'$pasajeros',
                      },
                    );
                    final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                    print('Esto es la Categoria: $Cat');
                    final valor = datosNecesarios[8];
                    final categoria = Cat.firstWhere(
                          (item) => item[0].toString().trim() == valor,
                      orElse: () => <String>[],
                    );

                    String categoriaNombre = '';
                    if (categoria.isNotEmpty) {
                      categoriaNombre = categoria[1];
                      print('Categoría: $categoriaNombre');
                    }
                    OneSignal.User.addTags({
                      "add_to_Cart2": "true",
                      "categoria": categoriaNombre,
                    });
                    final response = await IncluyePaquete().incluyepaquete(auth.token, idPaquete);
                    String textoIncluye = response['Incluye'];
                    List<dynamic> pasarDatos = [fechaSeleccionada, selectedYear, idClave, provedor, diasViaje, preciosss, origen, destino];
                    MixpanelService.instance.track("Boton Agregar al Carrito", properties: {"fecha Seleccionada": fechaSeleccionada, "Año Seleccionado": selectedYear, "id Paquete": idClave});
                    showDialog(
                      context: (context.mounted) ? context : context,
                      builder: (context) => CarritoCompra(pasarDatos: pasarDatos, incluye: textoIncluye, disponibilidad: disPorFecha!),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _isNavigating = false);
                    }
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0XFFFF8027),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            fixedSize: Size(double.infinity, 50),
          ),
          child: Text(
            'Agregar al carrito',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
      ),
    );
  }
}

//INICIA LA SECCION DE CARRITO COMPRA
class CarritoCompra extends StatefulWidget {
  final List<dynamic> pasarDatos;
  final String incluye;
  final int disponibilidad;
  const CarritoCompra({super.key, required this.pasarDatos, required this.incluye, required this.disponibilidad});
  @override
  State<CarritoCompra> createState() => _CarritoCompra();
}

class _CarritoCompra extends State<CarritoCompra> {
  bool _isNavigating = false;
  List<List<String>> calendario = [];
  late String selectedMonth;
  final Map<DateTime, String> _copia = {};
  List<List<String>> titulos = [
    ['1'],
    ['2'],
  ];
  late PageController _pageControllerResumen;
  late int initialPageResumen;
  late int currentPageResumen;
  List<String> months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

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
    final auth = Provider.of<AuthProvider>(context);
    DateTime fechaNormal = DateTime.parse(fechaSalida.toString());
    String fechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaNormal);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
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
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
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
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0XFFFF8027),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          fixedSize: Size(double.infinity, 50),
                        ),
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            if (auth.isLoggedIn) {
                              try {
                                /*
                                    print("VERIFICACIÓN DE VARIABLES:");
                                    print("totalDePasajeros: $totalDePasajeros");
                                    print("montoTotaldelTotal: $montoTotaldelTotal");
                                    print("nombrePaqueteCP: $nombrePaqueteCP");
                                    print("adultos: $adultos");
                                    print("menores: $menores");
                                    print("infantesss: $infantesss");
                                    print("tasaGeneral: $tasaGeneral");
                                    print('lSuplementoHab Menores e Infantes: $lSuplementoHabMeI');
                                    print('Esto es lSuplementoFS: $lSuplementoFS');
                                    print('lSuplementoHab: $lSuplementoHab');
                                    //double montoTotal = double.parse(montoTotaldelTotal!.toStringAsFixed(2));
                                    //double montoPaquete = double.parse(montoTotaldelPaquete!.toStringAsFixed(2));
                                    print('nombrePaqueteCP: $nombrePaqueteCP');
                                    print('precios: $precios');
                                    print('totalDePasajeros: $totalDePasajeros');
                                    print('idObjetoSuplemento: $idObjetoSuplemento');
                                    print('montoSuplemento: $montoSuplemento');
                                    print('adultos: $adultos');
                                    print('menores: $menores');
                                    print('infantes: $infantesss');
                                    print('tasaGeneral: $tasaGeneral');
                                    print('datosNecesarios: $datosNecesarios');
                                    print('montoTotal: $montoTotaldelPaquete');
                                    print('fecha de Salida: $fechaSalida');
                                    print('formatoPago: $formatoPago');
                                    print('formatoPago2: $formatoPago2');
                                    */

                                List<dynamic> envioDatos = [];
                                final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                //print('Clientes $cliente');
                                List<Map<String, dynamic>> suplementoFinal = [];

                                lSuplementoFS = ['$idSupFS,${totalDePasajeros!}'];
                                for (var item in lSuplementoFS) {
                                  final parts = item.split(',');
                                  if (parts.length >= 2) {
                                    suplementoFinal.add({"IdObejeto": parts[0].toString(), "Cantidad": int.parse(parts[1])});
                                  }
                                }
                                for (var hab in lSuplementoHab) {
                                  //print('Procesando hab: $hab');

                                  if (hab.length >= 2) {
                                    final idObjeto = hab[0].toString().trim();
                                    final cantidadStr = hab[1].toString().trim();

                                    try {
                                      final cantidad = int.parse(cantidadStr);
                                      suplementoFinal.add({"IdObejeto": idObjeto, "Cantidad": cantidad});
                                      //print('Agregado desde lSuplementoHab: $idObjeto, $cantidad');
                                    } catch (e) {
                                      //print('Error al parsear cantidad en lSuplementoHab: $cantidadStr');
                                    }
                                  } else {
                                    //print('hab no tiene dos elementos: $hab');
                                  }
                                }

                                for (var hab in lSuplementoHabMeI) {
                                  //print('Procesando hab: $hab');

                                  if (hab.length >= 2) {
                                    final idObjeto = hab[0].toString().trim();
                                    final cantidadStr = hab[1].toString().trim();

                                    try {
                                      final cantidad = int.parse(cantidadStr);
                                      suplementoFinal.add({"IdObejeto": idObjeto, "Cantidad": cantidad});
                                      //print('Agregado desde lSuplementoHab: $idObjeto, $cantidad');
                                    } catch (e) {
                                      //print('Error al parsear cantidad en lSuplementoHab: $cantidadStr');
                                    }
                                  } else {
                                    //print('hab no tiene dos elementos: $hab');
                                  }
                                }

                                List<Map<String, dynamic>> lFormatoPago = [];
                                if (formatoPago.length >= 6) {
                                  try {
                                    lFormatoPago.add({
                                      "IdCatTipoPago": int.parse(formatoPago[0]),
                                      "PorcentajePago": double.parse(formatoPago[1]),
                                      "NumeroPagos": int.parse(formatoPago[2]),
                                      "BancoFormatoPago": {"IdBanco": int.parse(formatoPago[3]), "TasaGeneral": double.parse(formatoPago[4]), "SobreTasa": double.parse(formatoPago[5])},
                                    });
                                  } catch (e) {
                                    //print('Error al agregar formatoPago: $e');
                                  }
                                }

                                // Si formatoPago[6] == '3', también agregamos formatoPago2
                                if (formatoPago.length > 6 && formatoPago[6] == '3') {
                                  if (formatoPago2.length >= 6) {
                                    try {
                                      lFormatoPago.add({
                                        "IdCatTipoPago": int.parse(formatoPago2[0]),
                                        "PorcentajePago": double.parse(formatoPago2[1]),
                                        "NumeroPagos": int.parse(formatoPago2[2]),
                                        "BancoFormatoPago": {"IdBanco": int.parse(formatoPago2[3]), "TasaGeneral": double.parse(formatoPago2[4]), "SobreTasa": double.parse(formatoPago2[5])},
                                      });
                                    } catch (e) {
                                      //print('Error al agregar formatoPago2: $e');
                                    }
                                  } else {
                                    //print('formatoPago2 incompleto');
                                  }
                                }
                                /*
                                    print("VERIFICACIÓN DE VARIABLES:");
                                    print('lFormatoPago: $lFormatoPago');
                                    print('Esto es lSuplementoFS: $lSuplementoFS');
                                    print('lSuplementoHab: $lSuplementoHab');
                                    */
                                int idCliente = int.parse(cliente[7]);
                                double montoTotal = double.parse(montoTotaldelTotal!.toStringAsFixed(2));
                                double montoPaquete = double.parse(montoTotaldelPaquete!.toStringAsFixed(2));
                                /*
                                    print('idCliente: $idCliente');
                                    print('nombrePaqueteCP: $nombrePaqueteCP');
                                    print('precios: $montoPaquete');
                                    print('totalDePasajeros: $totalDePasajeros');
                                    print('idObjetoSuplemento: $idObjetoSuplemento');
                                    print('montoSuplemento: $montoSuplemento');
                                    print('adultos: $adultos');
                                    print('menores: $menores');
                                    print('infantes: $infantesss');
                                    print('tasaGeneral: $tasaGeneral');
                                    print('datosNecesarios: $datosNecesarios');
                                    print('montoTotal: $montoTotal');
                                    print('fecha de Salida: $fechaSalida');
                                    print('formatoPago: $formatoPago');
                                    print('formatoPago2: $formatoPago2');
                                    print('suplementoFinal: $suplementoFinal');
                                    */

                                envioDatos.add(idCliente);
                                envioDatos.add(nombrePaqueteCP);
                                envioDatos.add(montoPaquete);
                                envioDatos.add(totalDePasajeros);
                                envioDatos.add(fechaSalida.toString());
                                envioDatos.add(adultos);
                                envioDatos.add(menores);
                                envioDatos.add(infantesss);
                                envioDatos.add(tasaGeneral);
                                envioDatos.add(montoTotal);

                                AppsFlyerService.allEvent(
                                  'checkout_success',
                                  {
                                    'nombre_Paquete':'$nombrePaqueteCP',
                                    'clave_Paquete':datosNecesarios[2],
                                    'fecha_de_Salida':fechaEspanol,
                                    'precio':'\$$montoTotaldelTotal USD',
                                    'numero_Pasajeros':'$pasajeros',
                                  },
                                );

                                final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                print('Esto es la Categoria: $Cat');
                                final valor = datosNecesarios[8];
                                final categoria = Cat.firstWhere(
                                      (item) => item[0].toString().trim() == valor,
                                  orElse: () => <String>[],
                                );

                                String categoriaNombre = '';
                                if (categoria.isNotEmpty) {
                                  categoriaNombre = categoria[1];
                                  print('Categoría: $categoriaNombre');
                                }
                                OneSignal.User.addTags({
                                  "checkout_success": "true",
                                  "categoria": categoriaNombre,
                                });

                                Navigator.pushNamed(
                                  context,
                                  '/hourssession',
                                  arguments: {'datosCoti': envioDatos, 'suplementos': suplementoFinal, 'formatoPago': lFormatoPago, 'datosNecesarios': datosNecesarios, 'disponibilidad': widget.disponibilidad},
                                ).then((_) {
                                  setState(() {
                                    pasajeros = null;
                                    metodoPago = null;
                                    precioFechaSalida = null;
                                    fechaSalida = null;
                                    adultos = 1;
                                    menores = 0;
                                    infantesss = 0;
                                  });
                                });
                              } catch (e) {
                                print(e);
                              }
                            } else {
                              try {
                                /*
                                    print("VERIFICACIÓN DE VARIABLES:");
                                    print("totalDePasajeros: $totalDePasajeros");
                                    print("montoTotaldelTotal: $montoTotaldelTotal");
                                    print("nombrePaqueteCP: $nombrePaqueteCP");
                                    print("adultos: $adultos");
                                    print("menores: $menores");
                                    print("infantesss: $infantesss");
                                    print("tasaGeneral: $tasaGeneral");
                                    */

                                List<dynamic> envioDatos = [];
                                List<Map<String, dynamic>> suplementoFinal = [];

                                lSuplementoFS = ['$idSupFS,${totalDePasajeros!}'];
                                for (var item in lSuplementoFS) {
                                  final parts = item.split(',');
                                  if (parts.length >= 2) {
                                    suplementoFinal.add({"IdObejeto": parts[0].toString(), "Cantidad": int.parse(parts[1])});
                                  }
                                }
                                for (var hab in lSuplementoHab) {
                                  //print('Procesando hab: $hab');

                                  if (hab.length >= 2) {
                                    final idObjeto = hab[0].toString().trim();
                                    final cantidadStr = hab[1].toString().trim();

                                    try {
                                      final cantidad = int.parse(cantidadStr);
                                      suplementoFinal.add({"IdObejeto": idObjeto, "Cantidad": cantidad});
                                      //print('Agregado desde lSuplementoHab: $idObjeto, $cantidad');
                                    } catch (e) {
                                      //print('Error al parsear cantidad en lSuplementoHab: $cantidadStr');
                                    }
                                  } else {
                                    //print('hab no tiene dos elementos: $hab');
                                  }
                                }

                                List<Map<String, dynamic>> lFormatoPago = [];
                                if (formatoPago.length >= 6) {
                                  try {
                                    lFormatoPago.add({
                                      "IdCatTipoPago": int.parse(formatoPago[0]),
                                      "PorcentajePago": double.parse(formatoPago[1]),
                                      "NumeroPagos": int.parse(formatoPago[2]),
                                      "BancoFormatoPago": {"IdBanco": int.parse(formatoPago[3]), "TasaGeneral": double.parse(formatoPago[4]), "SobreTasa": double.parse(formatoPago[5])},
                                    });
                                  } catch (e) {
                                    //print('Error al agregar formatoPago: $e');
                                  }
                                }

                                // Si formatoPago[6] == '3', también agregamos formatoPago2
                                if (formatoPago.length > 6 && formatoPago[6] == '3') {
                                  if (formatoPago2.length >= 6) {
                                    try {
                                      lFormatoPago.add({
                                        "IdCatTipoPago": int.parse(formatoPago2[0]),
                                        "PorcentajePago": double.parse(formatoPago2[1]),
                                        "NumeroPagos": int.parse(formatoPago2[2]),
                                        "BancoFormatoPago": {"IdBanco": int.parse(formatoPago2[3]), "TasaGeneral": double.parse(formatoPago2[4]), "SobreTasa": double.parse(formatoPago2[5])},
                                      });
                                    } catch (e) {
                                      //print('Error al agregar formatoPago2: $e');
                                    }
                                  } else {
                                    //print('formatoPago2 incompleto');
                                  }
                                }
                                /*
                                    print('lFormatoPago: $lFormatoPago');
                                    print('Esto es lSuplementoFS: $lSuplementoFS');
                                    print('lSuplementoHab: $lSuplementoHab');
                                    */
                                //int idCliente = int.parse(cliente[7]);
                                double montoTotal = double.parse(montoTotaldelTotal!.toStringAsFixed(2));
                                double montoPaquete = double.parse(montoTotaldelPaquete!.toStringAsFixed(2));
                                //print('idCliente: $idCliente');
                                /*
                                    print('nombrePaqueteCP: $nombrePaqueteCP');
                                    print('precios: $montoPaquete');
                                    print('totalDePasajeros: $totalDePasajeros');
                                    print('idObjetoSuplemento: $idObjetoSuplemento');
                                    print('montoSuplemento: $montoSuplemento');
                                    print('adultos: $adultos');
                                    print('menores: $menores');
                                    print('infantes: $infantesss');
                                    print('tasaGeneral: $tasaGeneral');
                                    print('datosNecesarios: $datosNecesarios');
                                    print('montoTotal: $montoTotal');
                                    print('fecha de Salida: $fechaSalida');
                                    print('formatoPago: $formatoPago');
                                    print('formatoPago2: $formatoPago2');
                                    print('suplementoFinal: $suplementoFinal');
                                     */

                                //envioDatos.add(0);
                                envioDatos.add(nombrePaqueteCP); //0
                                envioDatos.add(montoPaquete); //1
                                envioDatos.add(totalDePasajeros); //2
                                envioDatos.add(fechaSalida.toString()); //3
                                envioDatos.add(adultos); // 4
                                envioDatos.add(menores); //5
                                envioDatos.add(infantesss); //6
                                envioDatos.add(tasaGeneral); // 7
                                envioDatos.add(montoTotal); //8

                                //print('envioDatos: $envioDatos');

                                MixpanelService.instance.track(
                                  "Boton Finalizar Compra",
                                  properties: {"Nombre Paquete": nombrePaqueteCP, "Monto Total": montoTotal, "Total de Pasajeros": totalDePasajeros, "Adultos": adultos, "Menores": menores, "Infantes": infantesss},
                                );

                                AppsFlyerService.allEvent(
                                  'checkout_success',
                                  {
                                    'nombre_Paquete':'$nombrePaqueteCP',
                                    'clave_Paquete':datosNecesarios[2],
                                    'fecha_de_Salida': fechaEspanol,
                                    'precio':'$montoTotaldelTotal',
                                    'numero_Pasajeros':'$pasajeros',
                                  },
                                );

                                final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                print('Esto es la Categoria: $Cat');
                                final valor = datosNecesarios[8];
                                final categoria = Cat.firstWhere(
                                      (item) => item[0].toString().trim() == valor,
                                  orElse: () => <String>[],
                                );

                                String categoriaNombre = '';
                                if (categoria.isNotEmpty) {
                                  categoriaNombre = categoria[1];
                                  print('Categoría: $categoriaNombre');
                                }
                                OneSignal.User.addTags({
                                  "checkout_success": "true",
                                  "categoria": categoriaNombre,
                                });

                                Navigator.pushNamed(
                                  context,
                                  '/hours',
                                  arguments: {'datosCoti': envioDatos, 'suplementos': suplementoFinal, 'formatoPago': lFormatoPago, 'datosNecesarios': datosNecesarios, 'disponibilidad': widget.disponibilidad},
                                ).then((_) {
                                  setState(() {
                                    pasajeros = null;
                                    metodoPago = null;
                                    precioFechaSalida = null;
                                    fechaSalida = null;
                                    adultos = 1;
                                    menores = 0;
                                    infantesss = 0;
                                  });
                                });
                              } catch (e) {
                                print(e);
                              }
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Text(
                          'Finalizar compra',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _resumenDeCompra() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    DateTime fechaNormal = DateTime.parse(fechaSalida.toString());
    String fechaEspanol = DateFormat('dd MMMM yyyy', 'es_ES').format(fechaNormal);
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
                  style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold, fontSize: 17), // viñeta naranja
                ),
                TextSpan(
                  text: '${linea.trim()}\n',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
          )
          .toList();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 470,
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
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(nombrePaqueteCP!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 20),
                          Text(
                            'Fecha de salida:',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(fechaEspanol, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 20),
                          Text(
                            'Pasajeros:',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(pasajeros.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 10),
                          Text(
                            'Total del viaje',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text('\$${NumberFormat("#,###", "en_US").format(montoTotaldelTotal)} USD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
                          Text('(\$${NumberFormat("#,###", "en_US").format(montoTotaldelTotal! * double.parse(tC))} MXN)', style: TextStyle(fontSize: 13, color: Color(0XFF7A7474), fontWeight: FontWeight.w500)),
                          SizedBox(height: 15),
                          Text(
                            'Formas de pago:',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          Text(metodoPago.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          //SizedBox(height: 10),
                          if (metodoPago == 'Plan Mensual') Text('$ahorroLength mensualidades de $ahorroMonto MXN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          if (metodoPago == 'Meses Diferidos') Text('1 pago con TCD de \$$totalCredito diferido a $mesesCredito meses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          if (metodoPago == 'Plan MIX') Text('$smartLength mensualidades de \$$smartMonto MXN + 1 pago con TCD de \$$totalSmart MXN diferido a $mesesSmart meses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 5),
                        ],
                        if (realIndex == 1) ...[
                          SizedBox(height: 35),
                          Text(
                            'Incluye',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                          ),
                          SizedBox(height: 20),
                          RichText(
                            textAlign: TextAlign.justify,
                            text: TextSpan(
                              children: agregarVinetas(widget.incluye),
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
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
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            TextButton(
              onPressed: () async {
                if (_isNavigating) return;
                setState(() => _isNavigating = true);
                try {
                  final response = await Calendario().calendario(auth.token, widget.pasarDatos[2]);
                  calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, widget.pasarDatos[2]);
                  //print(response);
                  List<String> solo = [];
                  List<List<String>> vuelos = [];
                  for (var element in response) {
                    DateTime fecha = DateTime.parse(element[0]);
                    String dia = DateFormat('d', 'es_ES').format(fecha);
                    String mes = DateFormat('MM', 'es_ES').format(fecha);
                    String anio = DateFormat('yyyy', 'es_ES').format(fecha);
                    _copia[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] = '\$${element[5]} USD'
                        '${element[2]}';
                    solo = [];
                    solo.add(element[0]);
                    solo.add(element[3]);
                    solo.add(element[2]);
                    solo.add(element[4]);
                    solo.add(element[6]);
                    solo.add(element[5]);
                    solo.add(element[1]);
                    vuelos.add(List.from(solo));
                  }
                  //print(vuelos);
                  selectedMonth = months[widget.pasarDatos[0] - 1];
                  MixpanelService.instance.track("Boton Editar Carrito", properties: {});
                  Navigator.pop(context);
                  showDialog(
                    context: (context.mounted) ? context : context,
                    builder: (context) => FechaDeSalida(
                      selectedMonth: selectedMonth,
                      selectedYear: widget.pasarDatos[1],
                      meses: widget.pasarDatos[0],
                      fecha: _copia,
                      vuelos: vuelos,
                      idClave: widget.pasarDatos[2],
                      provedor: widget.pasarDatos[3],
                      diasViaje: widget.pasarDatos[4],
                      preciosss: widget.pasarDatos[5],
                      origen: widget.pasarDatos[6],
                      destino: widget.pasarDatos[7],
                      listaCalendario: calendario,
                    ),
                  );
                } finally {
                  if (mounted) {
                    setState(() => _isNavigating = false);
                  }
                }
              },
              child: Text('Editar', style: TextStyle(color: Color(0XFFFF8027))),
            ),
          ],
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

//INICIA LA SECCION DE FECHA DE SALIDA
class FechaDeSalida extends StatefulWidget {
  final String selectedMonth;
  final int selectedYear;
  final int meses;
  final String idClave;
  final int provedor;
  final int diasViaje;
  final double preciosss;
  final Map<DateTime, String> fecha;
  final List<List<String>> vuelos;
  final String origen;
  final String destino;
  final List<List<String>> listaCalendario;
  const FechaDeSalida({
    super.key,
    required this.selectedMonth,
    required this.selectedYear,
    required this.meses,
    required this.idClave,
    required this.fecha,
    required this.vuelos,
    required this.provedor,
    required this.diasViaje,
    required this.preciosss,
    required this.origen,
    required this.destino,
    required this.listaCalendario,
  });

  @override
  State<FechaDeSalida> createState() => _FechaDeSalida();
}

class _FechaDeSalida extends State<FechaDeSalida> {
  DateTime? _selectedDay;
  Map<DateTime, String> filteredMap = {};
  Map<DateTime, String> disponibilidadPorFecha = {};
  Map<DateTime, String> disponibilidadLugares = {};
  Map<DateTime, String> totalLugares = {};
  Map<DateTime, String> totalPrecio = {};
  Map<DateTime, String> idSuplemento = {};
  late final List<DateTime> fechasOriginales;
  late final List<DateTime> mesesUnicos;
  late final PageController _pageController;
  int _paginaActual = 0;

  String vueloIncluido = '';
  Map<DateTime, bool> vueloIncluidoPorFecha = {};
  Map<DateTime, String> fecha = {};
  List<List<String>> vuelos = [];

  late int mesActual;
  late int anioActual;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    mesActual = widget.meses;
    anioActual = widget.selectedYear;
    fecha = widget.fecha;
    vuelos = widget.vuelos;
    fechasOriginales = widget.listaCalendario.map((item) => DateTime.parse(item[0])).toList();

    final seen = <String>{};
    mesesUnicos = fechasOriginales.map((date) {
      return DateTime(date.year, date.month);
    }).where((date) {
      final key = '${date.year}-${date.month}';
      if (seen.contains(key)) {
        return false;
      } else {
        seen.add(key);
        return true;
      }
    }).toList();

    _pageController = PageController(initialPage: _paginaActual);
  }

  bool _esFechaValida(DateTime day) {
    return fechasOriginales.any((f) => f.year == day.year && f.month == day.month && f.day == day.day);
  }

  void avanzarMes() {
    String mes = DateFormat('MM', 'es_ES').format(mesesUnicos[_paginaActual]);
    String anio = DateFormat('yyyy', 'es_ES').format(mesesUnicos[_paginaActual]);
    if (_paginaActual < mesesUnicos.length - 1) {
      setState(() {
        _paginaActual++;
        _pageController.animateToPage(_paginaActual, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        mesActual = int.parse(mes) + 1;
        anioActual = int.parse(anio) + 1;
      });
    }
    //print('Mes actual: $mesActual');
  }

  void retrocederMes() {
    if (_paginaActual < mesesUnicos.length) {
      String mes = DateFormat('MM', 'es_ES').format(mesesUnicos[_paginaActual]);
      String anio = DateFormat('yyyy', 'es_ES').format(mesesUnicos[_paginaActual]);
      if (_paginaActual > 0) {
        setState(() {
          _paginaActual--;
          _pageController.animateToPage(_paginaActual, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
          mesActual = int.parse(mes) - 1;
          anioActual = int.parse(anio) - 1;
        });

        //print('Mes actual en retroceso: $mesActual');
      }
    }
  }

  String? obtenerDatoDeVueloParaDia(DateTime day) {
    for (var vuelo in vuelos) {
      if (vuelo.length > 2) {
        final fechaVuelo = DateTime.tryParse(vuelo[0]);
        if (fechaVuelo != null && fechaVuelo.year == day.year && fechaVuelo.month == day.month && fechaVuelo.day == day.day) {
          return vuelo[2]; // Devuelve el dato que quieres mostrar
        }
      }
    }
    return null; // No hay dato para ese día
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    //print('Esto es widgetFecha${widget.fecha}');
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 70),
      child: Stack(
        children: <Widget>[
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
            child: Container(color: Colors.transparent),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      //padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              onPressed: () {
                                //Navigator.pop(context);
                                showDialog(context: (context.mounted) ? context : context, builder: (context) => DialogSalir());
                              },
                              icon: Image.asset('assets/images/cancelar.png', width: 28, height: 28),
                            ),
                            Text(
                              'Selecciona una fecha',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF014C82)),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            IconButton(
                              onPressed: _paginaActual > 0
                                  //(mesActual < int.parse(mes) && int.parse(anio) <= anioActual) ?
                                  ? () async {
                                      fecha.clear();
                                      String fechas = DateFormat('yyyy-MM', 'es_ES').format(DateTime(anioActual, mesActual));
                                      final response = await CalendarioCoti().calendario(auth.token, widget.idClave, fechas);

                                      for (var element in response) {
                                        DateTime fechass = DateTime.parse(element[0]);
                                        String dia = DateFormat('d', 'es_ES').format(fechass);
                                        String mes = DateFormat('MM', 'es_ES').format(fechass);
                                        String anio = DateFormat('yyyy', 'es_ES').format(fechass);
                                        fecha[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] = '\$${element[5]} USD'
                                            '${element[2]}';
                                      }
                                      //print('Se imprime la variable: $vuelos');
                                      retrocederMes();
                                      _pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                                    }
                                  : null,
                              icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                            ),
                            Container(
                              //decoration: BoxDecoration(color: Color(0xFFFF8027), borderRadius: BorderRadius.circular(15)),
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              child: Text(
                                _paginaActual < mesesUnicos.length ? 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual])}' : 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual - 1])}',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                            ),
                            IconButton(
                              onPressed: _paginaActual < mesesUnicos.length
                                  ? () async {
                                      fecha.clear();
                                      String fechas = DateFormat('yyyy-MM', 'es_ES').format(DateTime(anioActual, mesActual));
                                      final response = await CalendarioCoti().calendario(auth.token, widget.idClave, fechas);
                                      //(response);
                                      for (var element in response) {
                                        DateTime fechass = DateTime.parse(element[0]);
                                        String dia = DateFormat('d', 'es_ES').format(fechass);
                                        String mes = DateFormat('MM', 'es_ES').format(fechass);
                                        String anio = DateFormat('yyyy', 'es_ES').format(fechass);
                                        fecha[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] = '\$${element[5]} USD'
                                            '${element[2]}';
                                      }
                                      avanzarMes();
                                      //print('Se imprime la variable: $vuelos');
                                      _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                                    }
                                  : null,
                              icon: Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        SizedBox(
                          height: 329,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: mesesUnicos.length + 1,
                            onPageChanged: (index) {
                              setState(() {
                                _paginaActual = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              if (index == mesesUnicos.length) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        '¡Próximamente!',
                                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                                      ),
                                      SizedBox(height: 30),
                                      Text(
                                        'Te notificaremos en cuanto tengamos nuevas fechas disponibles.',
                                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Color(0XFF014C82)),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                );
                              }
                              final mes = mesesUnicos[index];
                              return TableCalendar(
                                focusedDay: mes,
                                startingDayOfWeek: StartingDayOfWeek.monday,
                                headerVisible: false,
                                pageJumpingEnabled: false,
                                availableGestures: AvailableGestures.none,
                                locale: 'es_ES',
                                firstDay: DateTime.utc(2000, 1, 1),
                                lastDay: DateTime.utc(2100, 12, 31),
                                calendarStyle: CalendarStyle(
                                  cellMargin: EdgeInsets.zero,
                                  cellPadding: EdgeInsets.zero,
                                  selectedDecoration: BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle),
                                  selectedTextStyle: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                                  weekendTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.normal),
                                  defaultTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.normal),
                                  outsideDaysVisible: false,
                                  todayDecoration: BoxDecoration(color: Colors.transparent, shape: BoxShape.circle),
                                  todayTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.normal),
                                ),
                                calendarBuilders: CalendarBuilders(
                                  defaultBuilder: (context, day, focusedDay) {
                                    final esValido = _esFechaValida(day);
                                    final dato = obtenerDatoDeVueloParaDia(day);
                                    Widget? statusIcon;
                                    if (dato == '1') {
                                      statusIcon = Image.asset('assets/images/soldout.png', height: 20, width: 20);
                                    }
                                    return Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              '${day.day}',
                                              style: TextStyle(fontWeight: FontWeight.bold, color: esValido ? Colors.black : Colors.grey, fontSize: 14),
                                            ),
                                            if (statusIcon != null) ...[statusIcon],
                                          ],
                                        ),
                                        if (esValido && dato != null && dato.isNotEmpty)
                                          Container(
                                            height: 5, // Grosor
                                            width: 20, // Largo de la línea
                                            color: (dato == '4')
                                                ? Colors.green
                                                : (dato == '3')
                                                    ? Colors.orange
                                                    : (dato == '2')
                                                        ? Colors.red
                                                        : Colors.transparent, // Color
                                          ),
                                      ],
                                    );
                                  },
                                ),
                                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                                onDaySelected: (selectedDay, focusedDay) {
                                  final dato = obtenerDatoDeVueloParaDia(selectedDay);
                                  if (dato != '1') {
                                    //print('Esta es la fecha seleccionada: ${selectedDay.toString()}');
                                    //print(vuelos);

                                    List<String>? buscarVueloPorFecha(List<List<String>> listaVuelos, DateTime fecha) {
                                      for (var vuelo in listaVuelos) {
                                        DateTime fechaVuelo = DateTime.parse(vuelo[0]);

                                        if (fechaVuelo.year == fecha.year && fechaVuelo.month == fecha.month && fechaVuelo.day == fecha.day) {
                                          return vuelo;
                                        }
                                      }
                                      return null;
                                    }

                                    final vueloEncontrado = buscarVueloPorFecha(vuelos, selectedDay);

                                    if (vueloEncontrado != null) {
                                      //print("Vuelo encontrado: $vueloEncontrado");
                                      //print("Precio: ${vueloEncontrado[5]}");
                                      disPorFecha = int.parse(vueloEncontrado[2]);

                                      List<dynamic> datosEnviados = [
                                        vueloEncontrado[2], //disponibilidadPorFecha[_selectedDay],
                                        vueloEncontrado[5], //totalPrecio[_selectedDay],
                                        selectedDay,
                                        vueloEncontrado[6], //idSuplemento[_selectedDay],
                                        widget.idClave,
                                        widget.preciosss,
                                        vueloEncontrado[3], //disponibilidadLugares[_selectedDay],
                                        vueloEncontrado[4], //totalLugares[_selectedDay],
                                      ];
                                      if (_isNavigating) return;
                                      setState(() => _isNavigating = true);
                                      try {
                                        showDialog(
                                          context: context,
                                          builder: (context) => DetallesVuelo(
                                            origen: widget.origen,
                                            destino: widget.destino,
                                            fecha: DateFormat('EEE dd MMM', 'es_MX').format(selectedDay),
                                            fechaRegreso: DateFormat('EEE dd MMM', 'es_MX').format(selectedDay.add(Duration(days: widget.diasViaje))),
                                            provedor: widget.provedor,
                                            datosEnviados: datosEnviados,
                                          ),
                                        );
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isNavigating = false);
                                        }
                                      }
                                    } else {
                                      //print("No se encontró vuelo para esa fecha");
                                    }
                                  } else {
                                    print('No hay disponibilidad');
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Column(
                                children: <Widget>[
                                  Container(
                                    height: 5, // Grosor
                                    width: 30, // Largo de la línea
                                    color: Colors.green, // Color
                                  ),
                                  SizedBox(height: 10),
                                  Text('Buena', textAlign: TextAlign.center),
                                ],
                              ),
                              Column(
                                children: <Widget>[
                                  Container(
                                    height: 5, // Grosor
                                    width: 30, // Largo de la línea
                                    color: Colors.orange, // Color
                                  ),
                                  SizedBox(height: 10),
                                  Text('Limitadas', textAlign: TextAlign.center),
                                ],
                              ),
                              Column(
                                children: <Widget>[
                                  Container(
                                    height: 5, // Grosor
                                    width: 30, // Largo de la línea
                                    color: Colors.red, // Color
                                  ),
                                  SizedBox(height: 10),
                                  Text('Pocas', textAlign: TextAlign.center),
                                ],
                              ),
                              Column(children: [Image.asset('assets/images/soldout.png', height: 25, width: 30), Text('Agotado')]),
                            ],
                          ),
                        ),
                        /*
                        SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(children: [Image.asset('assets/images/soldout.png', height: 30, width: 30), Text('Agotado')]),
                          ],
                        ),
                        */
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// POP UP DE DETALLES DEL VUELO
class DetallesVuelo extends StatefulWidget {
  final String origen;
  final String destino;
  final String fecha;
  final String fechaRegreso;
  final int provedor;
  final List<dynamic> datosEnviados;
  const DetallesVuelo({super.key, required this.origen, required this.destino, required this.fecha, required this.fechaRegreso, required this.provedor, required this.datosEnviados});

  @override
  State<DetallesVuelo> createState() => _DetallesVuelo();
}

class _DetallesVuelo extends State<DetallesVuelo> {
  List<List<String>> titulos = [
    ['Información del vuelo'],
    ['Información del grupo'],
  ];
  late PageController _pageControllerDetalles;
  late int initialPageDetalles;
  late int currentPageDetalles;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    //DETALLES
    initialPageDetalles = 1000 * titulos.length;
    currentPageDetalles = initialPageDetalles;
    _pageControllerDetalles = PageController(initialPage: initialPageDetalles);
    _pageControllerDetalles.addListener(() {
      final page = _pageControllerDetalles.page?.round() ?? currentPageDetalles;
      if (currentPageDetalles != page) {
        setState(() {
          currentPageDetalles = page;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageControllerDetalles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 70),
      child: Stack(
        children: <Widget>[
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2), child: Container()),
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
                      children: <Widget>[
                        _informacionVuelo(),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Color(0XFF014C82),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(color: Color(0XFFFF8027), width: 2),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text('Elegir otra fecha'),
                            ),
                            SizedBox(width: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Color(0XFF014C82),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(color: Color(0XFFFF8027), width: 2),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 40),
                              ),
                              onPressed: widget.datosEnviados[0] != '1'
                                  ? () async {
                                      if (_isNavigating) return;
                                      setState(() => _isNavigating = true);
                                      try {
                                        double suplemento = double.parse(widget.datosEnviados[1]);
                                        precioFechaSalida = suplemento;
                                        //print(precioFechaSalida);
                                        fechaSalida = widget.datosEnviados[2];
                                        idSupFS = widget.datosEnviados[3];

                                        List<List<String>> acomodo = [];
                                        final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.datosEnviados[4], adultos);
                                        final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.datosEnviados[4]);
                                        Map<String, double> preciosPorId = {};
                                        Map<String, String> objetoPorId = {};
                                        for (var item in response2) {
                                          final precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                          final idObjeto = item[4];
                                          preciosPorId[item[1].toString()] = precio;
                                          objetoPorId[item[1].toString()] = idObjeto;
                                        }
                                        for (var item in response) {
                                          final acomodos = item['lHabitacionAcomodo'];
                                          if (acomodos is List) {
                                            List<String> fila = [];
                                            for (var acomodoItem in acomodos) {
                                              final id = acomodoItem['IdTipoHabiacion'].toString();
                                              final descripcion = acomodoItem['Descripcion'].toString();
                                              final cantidad = acomodoItem['Cantidad'].toString();
                                              final precio = preciosPorId[id]?.toString() ?? "0.0";
                                              final idObjeto = objetoPorId[id]?.toString() ?? "";

                                              fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                            }
                                            acomodo.add(fila);
                                          }
                                        }
                                        //print(acomodo);
                                        //print(precios);
                                        MixpanelService.instance.track("Boton de Fecha de Salida", properties: {"Fecha Seleccionada": fechaSalida?.toIso8601String()});
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        showDialog(
                                          context: (context.mounted) ? context : context,
                                          builder: (context) => PasajerosPop(pasajeros: acomodo, idClave: widget.datosEnviados[4], precioss: widget.datosEnviados[5]),
                                        );
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isNavigating = false);
                                        }
                                      }
                                    }
                                  : null,
                              child: Text('Continuar'),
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
        ],
      ),
    );
  }

  Widget _informacionVuelo() {
    final auth = Provider.of<AuthProvider>(context);
    List<String> iconos = ['1comida', '3wifi', '4enchufe', '2maleta'];
    int lugaresVendidos = (int.parse(widget.datosEnviados[7]) - int.parse(widget.datosEnviados[6]));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 425,
          child: PageView.builder(
            controller: _pageControllerDetalles,
            itemBuilder: (BuildContext context, int index) {
              final realIndex = index % titulos.length;
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: Image.asset('assets/images/cancelar.png', width: 30, height: 30),
                            ),
                            Text(titulos[realIndex][0], style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500)),
                          ],
                        ),
                        SizedBox(height: 15),
                        if (realIndex == 0) ...[
                          Text('Aerolínea', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          PackageImage(
                            url: 'https://service.dooddo.com/api/Supplier/${widget.provedor}/Logo',
                          ),
                          //ImagenProvedor(proveedor: widget.provedor),
                          //Image.network('http://service.dooddo.com/api/Supplier/${widget.provedor}/Logo', height: 70, fit: BoxFit.cover),
                          SizedBox(height: 15),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Column(
                                  children: [
                                    Text('Salida', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                                    SizedBox(height: 15),
                                    Text(widget.origen, style: TextStyle(fontWeight: FontWeight.w500)),
                                    SizedBox(height: 7),
                                    Text(widget.fecha, style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Horario por definir', style: TextStyle(fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text('Regreso', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                                    SizedBox(height: 15),
                                    Text(widget.destino, style: TextStyle(fontWeight: FontWeight.w500)),
                                    SizedBox(height: 7),
                                    Text(widget.fechaRegreso, style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Horario por definir', style: TextStyle(fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20),
                          Container(height: 1.5, color: Colors.orange),
                          SizedBox(height: 20),
                          Text('Detalles', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              ...List.generate(iconos.length, (index) {
                                return Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Image.asset('assets/images/${iconos[index]}.png', width: 18, height: 18));
                              }),
                            ],
                          ),
                          SizedBox(height: 10),
                          Column(
                            children: <Widget>[
                              Text(
                                'Maleta documentada 23 kg',
                                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, fontSize: 8),
                              ),
                              Text(
                                'Maleta de mano 10 kg',
                                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, fontSize: 8),
                              ),
                            ],
                          ),
                        ],
                        if (realIndex == 1) ...[
                          SizedBox(height: 60),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 50),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text('Disponibles', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
                                Column(
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Text(widget.datosEnviados[6], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                        if (widget.datosEnviados[0] == '1') SizedBox(width: 10),
                                        if (widget.datosEnviados[0] == '1') Image.asset('assets/images/soldout.png', height: 20, width: 20),
                                      ],
                                    ),
                                    Container(
                                      height: 5, // Grosor
                                      width: 20, // Largo de la línea
                                      color: (widget.datosEnviados[0] == '4')
                                          ? Colors.green
                                          : (widget.datosEnviados[0] == '3')
                                              ? Colors.orange
                                              : (widget.datosEnviados[0] == '2')
                                                  ? Colors.red
                                                  : Colors.transparent, // Color
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 50),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text('Vendidos:', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
                                Text(lugaresVendidos.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              ],
                            ),
                          ),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              if (widget.datosEnviados[0] == '1')
                                Image.asset('assets/images/soldout.png', height: 20, width: 20)
                              else
                                Container(
                                  height: 5, // Grosor
                                  width: 30, // Largo de la línea
                                  color: (widget.datosEnviados[0] == '4')
                                      ? Colors.green
                                      : (widget.datosEnviados[0] == '3')
                                          ? Colors.orange
                                          : (widget.datosEnviados[0] == '2')
                                              ? Colors.red
                                              : Colors.transparent, // Color
                                ),
                              SizedBox(width: 10),
                              Text(
                                (widget.datosEnviados[0] == '4')
                                    ? 'Plazas disponibles'
                                    : (widget.datosEnviados[0] == '3')
                                        ? 'Plazas limitadas'
                                        : (widget.datosEnviados[0] == '2')
                                            ? 'Últimas plazas'
                                            : 'Agotado',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          SizedBox(height: 30),
                          Container(height: 1.5, color: Colors.orange),
                          SizedBox(height: 50),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [Text('Impuestos aéreos (TUA)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))],
                            ),
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('TUA', style: TextStyle(fontWeight: FontWeight.w500)),
                                Text(
                                  auth.isUSD
                                      ? (datosNecesarios[5] == 'MXN')
                                          ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]))} MXN'
                                          : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]) * double.parse(tC))} MXN'
                                      : (datosNecesarios[5] == 'MXN')
                                          ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]) / double.parse(tC))} USD'
                                          : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]))} USD',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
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
              controller: _pageControllerDetalles,
              count: titulos.length,
              effect: const ScrollingDotsEffect(dotColor: Colors.grey, activeDotColor: Color(0XFFFF8027), dotHeight: 12, dotWidth: 12),
              onDotClicked: (index) {
                final targetPage = (currentPageDetalles - currentPageDetalles % titulos.length) + index;
                _pageControllerDetalles.animateToPage(targetPage, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
              },
            ),
            IconButton(
              onPressed: () {
                final nextPage = _pageControllerDetalles.page!.toInt() + 1;
                _pageControllerDetalles.animateToPage(nextPage, duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
              },
              icon: Icon(Icons.arrow_forward_ios_outlined, color: Color(0XFF014C82), size: 20),
            ),
          ],
        ),
      ],
    );
  }
}

// TERMINA LA SECCION DE FECHA DE SALIDA

// INICIA LA SECCION DE PASAJEROS
class PasajerosData {
  final int adultos;
  final int ninos;
  final int infantes;
  final int tipoHabitacionSeleccionada;

  PasajerosData({required this.adultos, required this.ninos, required this.infantes, required this.tipoHabitacionSeleccionada});
}

class PasajerosPop extends StatefulWidget {
  final List<List<String>> pasajeros;
  final String idClave;
  final double precioss;
  const PasajerosPop({super.key, required this.pasajeros, required this.idClave, required this.precioss});

  @override
  State<PasajerosPop> createState() => _PasajerosPop();
}

class _PasajerosPop extends State<PasajerosPop> {
  int? selectedRadioIndex;
  List<List<String>> bodys = [];
  List<List<String>> bodysOrdenados = [];
  bool _isNavigating = false;
  List<List<String>> totalHab = [];
  int passengersTotal = 0;
  double suplementoInfantess = 0.0;
  double suplementoMenoress = 0.0;
  double suplementoNegativoInfantess = 0.0;
  double suplementoNegativoMenoress = 0.0;
  String supMenores = '';
  String supInfantes = '';

  @override
  void initState() {
    super.initState();
    bodys = List.from(widget.pasajeros);
    selectedRadioIndex = 0;
  }

  void asignarValoresInicialesSiEsNecesario(List<List<String>> ordenados) {
    if (selectedRadioIndex == 0 && ordenados.isNotEmpty) {
      montoSuplemento = double.parse(calcularTotalHabitacion(ordenados[0]).toStringAsFixed(2));
      idObjetoSuplemento = ordenados[0][4];
      lSuplementoHab = suplementoHabitacion(ordenados[0]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    bodysOrdenados = List.from(bodys);
    bodysOrdenados.sort((a, b) {
      double totalA = calcularTotalHabitacion(a);
      double totalB = calcularTotalHabitacion(b);
      return totalA.compareTo(totalB);
    });
    asignarValoresInicialesSiEsNecesario(bodysOrdenados);

    passengersTotal = adultos + menores + infantesss;
    double precioPorPasajero = double.parse(((precios! + precioFechaSalida!) * passengersTotal).toStringAsFixed(2));
    //print('Este es el precio: ${widget.precioss}');
    late double precioVisible;
    if (montoSuplemento == null) {
      precioVisible = precioPorPasajero;
    } else {
      precioVisible = precioPorPasajero + montoSuplemento!;
    }

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Stack(
        children: <Widget>[
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5), child: Container()),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      child: Row(
                        children: [
                          IconButton(onPressed: () => Navigator.pop(context), icon: Image.asset('assets/images/cancelar.png', width: 30, height: 30)),
                          SizedBox(width: 5),
                          Text(
                            'Pasajeros',
                            style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600, fontSize: 22),
                          ),
                        ],
                      ),
                    ),
                    //SizedBox(height: 10),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          PassengerCounter(
                            title: 'Adultos',
                            subtitle: '16 años o más',
                            count: adultos,
                            onIncrement: () async {
                              setState(() {
                                adultos++;
                                selectedRadioIndex = 0;
                                montoSuplemento = double.parse(calcularTotalHabitacion(bodysOrdenados[0]).toStringAsFixed(2));
                                lSuplementoHab = suplementoHabitacion(bodysOrdenados[0]);
                                passengersTotal = adultos + menores + infantesss;
                              });
                              //print('Esto es la variable adultos del final = $adultos');
                              bodys.clear();
                              totalHab.clear();
                              List<List<String>> acomodo = [];
                              final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                              final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);
                              //print(response);
                              Map<String, double> preciosPorId = {};
                              Map<String, String> objetoPorId = {};
                              for (var item in response2) {
                                final precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                final idObjeto = item[4];
                                preciosPorId[item[1].toString()] = precio;
                                objetoPorId[item[1].toString()] = idObjeto;
                              }
                              for (var item in response) {
                                final acomodos = item['lHabitacionAcomodo'];
                                if (acomodos is List) {
                                  List<String> fila = [];
                                  for (var acomodoItem in acomodos) {
                                    final id = acomodoItem['IdTipoHabiacion'].toString();
                                    final descripcion = acomodoItem['Descripcion'].toString();
                                    final cantidad = acomodoItem['Cantidad'].toString();
                                    final precio = preciosPorId[id]?.toString() ?? "0.0";
                                    final idObjeto = objetoPorId[id]?.toString() ?? "";

                                    fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                  }
                                  acomodo.add(fila);
                                }
                              }
                              setState(() {
                                bodys = acomodo;
                              });
                              // print(bodys);
                            },
                            onDecrement: () async {
                              if (adultos > 0) {
                                setState(() {
                                  adultos--;
                                  selectedRadioIndex = 0;
                                  montoSuplemento = double.parse(calcularTotalHabitacion(bodysOrdenados[0]).toStringAsFixed(2));
                                  lSuplementoHab = suplementoHabitacion(bodysOrdenados[0]);
                                  passengersTotal = adultos + menores + infantesss;
                                });
                                //print('Esto es la variable adultos del final = $adultos');

                                bodys.clear();
                                totalHab.clear();
                                List<List<String>> acomodo = [];
                                final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                                final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);
                                Map<String, double> preciosPorId = {};
                                Map<String, String> objetoPorId = {};
                                for (var item in response2) {
                                  final precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                  final idObjeto = item[4];
                                  preciosPorId[item[1].toString()] = precio;
                                  objetoPorId[item[1].toString()] = idObjeto;
                                }
                                for (var item in response) {
                                  final acomodos = item['lHabitacionAcomodo'];
                                  if (acomodos is List) {
                                    List<String> fila = [];
                                    for (var acomodoItem in acomodos) {
                                      final id = acomodoItem['IdTipoHabiacion'].toString();
                                      final descripcion = acomodoItem['Descripcion'].toString();
                                      final cantidad = acomodoItem['Cantidad'].toString();
                                      final precio = preciosPorId[id]?.toString() ?? "0.0";
                                      final idObjeto = objetoPorId[id]?.toString() ?? "";

                                      fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                    }
                                    acomodo.add(fila);
                                  }
                                }
                                setState(() {
                                  bodys = acomodo;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          PassengerCounter(
                            title: 'Niños',
                            subtitle: '1 a 11 años',
                            count: menores,
                            onIncrement: () async {
                              setState(() {
                                menores++;
                                selectedRadioIndex = 0;
                                passengersTotal = adultos + menores + infantesss;
                              });
                              bodys.clear();
                              totalHab.clear();

                              List<List<String>> acomodo = [];
                              final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                              final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);
                              Map<String, double> preciosPorId = {};
                              Map<String, String> objetoPorId = {};

                              for (var item in response2) {
                                final descripcion = item[0].toString();
                                double precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                final idObjeto = item[4];

                                if (precio < 0) precio = 0.0;

                                if (descripcion == "Menor e infante") {
                                  if (menores <= 0 || precio <= 0) {
                                    continue;
                                  }
                                }
                                preciosPorId[item[1].toString()] = precio;
                                objetoPorId[item[1].toString()] = idObjeto;
                              }

                              if (menores >= 0) {
                                final menoresItems = response2.where((e) => e[0].toString() == "Menor e infante");
                                if (menoresItems.isNotEmpty) {
                                  final menoresItem = menoresItems.first;
                                  final descripcion = menoresItem[0].toString();
                                  if (descripcion == 'Menor e infante') {
                                    supMenores = menoresItem[4];
                                  }
                                  double precioInf = menoresItem[2] is num ? (menoresItem[2] as num).toDouble() : double.tryParse(menoresItem[2].toString()) ?? 0.0;
                                  suplementoMenoress = precioInf > 0 ? precioInf * menores : 0.0;
                                  suplementoNegativoMenoress = precioInf > 0 ? 0.0 : precioInf * menores;
                                  //print(supMenores);
                                }
                              }
                              /*
                              print('Este es el valor de suplementoInfantess: $suplementoInfantess');
                              print('Este es el valor de suplementoMEnores: $suplementoMenoress');
                              print('Este es el valor de suplementoNegativoInfantess: $suplementoInfantess');
                              print('Este es el valor de suplementoNegativoMEnores: $suplementoNegativoMenoress');
                              */
                              for (var item in response) {
                                final acomodos = item['lHabitacionAcomodo'];
                                if (acomodos is List) {
                                  List<String> fila = [];
                                  for (var acomodoItem in acomodos) {
                                    final id = acomodoItem['IdTipoHabiacion'].toString();
                                    final descripcion = acomodoItem['Descripcion'].toString();
                                    final cantidad = acomodoItem['Cantidad'].toString();
                                    final precio = preciosPorId[id]?.toString() ?? "0.0";
                                    final idObjeto = objetoPorId[id]?.toString() ?? "";

                                    fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                  }
                                  acomodo.add(fila);
                                }
                              }
                              setState(() {
                                bodys = acomodo;
                              });
                              //print(bodys);
                            },
                            onDecrement: () async {
                              if (menores > 0) {
                                setState(() {
                                  menores--;
                                  selectedRadioIndex = 0;
                                  passengersTotal = adultos + menores + infantesss;
                                });
                                bodys.clear();
                                totalHab.clear();
                                List<List<String>> acomodo = [];
                                final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                                final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);
                                Map<String, double> preciosPorId = {};
                                Map<String, String> objetoPorId = {};

                                for (var item in response2) {
                                  final descripcion = item[0].toString();
                                  double precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                  final idObjeto = item[4];

                                  if (precio < 0) precio = 0.0;

                                  if (descripcion == "Menor e infante") {
                                    if (menores <= 0 || precio <= 0) {
                                      continue;
                                    }
                                  }
                                  preciosPorId[item[1].toString()] = precio;
                                  objetoPorId[item[1].toString()] = idObjeto;
                                }

                                if (menores >= 0) {
                                  final menoresItems = response2.where((e) => e[0].toString() == "Menor e infante");
                                  if (menoresItems.isNotEmpty) {
                                    final menoresItem = menoresItems.first;
                                    double precioInf = menoresItem[2] is num ? (menoresItem[2] as num).toDouble() : double.tryParse(menoresItem[2].toString()) ?? 0.0;

                                    suplementoMenoress = precioInf > 0 ? precioInf * menores : 0.0;
                                    suplementoNegativoMenoress = precioInf > 0 ? 0.0 : precioInf * menores;
                                  }
                                }
                                /*
                                print('Este es el valor de suplementoInfantess: $suplementoInfantess');
                                print('Este es el valor de suplementoMEnores: $suplementoMenoress');
                                print('Este es el valor de suplementoNegativoInfantess: $suplementoInfantess');
                                print('Este es el valor de suplementoNegativoMEnores: $suplementoNegativoMenoress');
                                */
                                for (var item in response) {
                                  final acomodos = item['lHabitacionAcomodo'];
                                  if (acomodos is List) {
                                    List<String> fila = [];
                                    for (var acomodoItem in acomodos) {
                                      final id = acomodoItem['IdTipoHabiacion'].toString();
                                      final descripcion = acomodoItem['Descripcion'].toString();
                                      final cantidad = acomodoItem['Cantidad'].toString();
                                      final precio = preciosPorId[id]?.toString() ?? "0.0";
                                      final idObjeto = objetoPorId[id]?.toString() ?? "";

                                      fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                    }
                                    acomodo.add(fila);
                                  }
                                }
                                setState(() {
                                  bodys = acomodo;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          PassengerCounter(
                            title: 'Infantes',
                            subtitle: '11 meses a 1 año',
                            count: infantesss,
                            onIncrement: () async {
                              setState(() {
                                infantesss++;
                                selectedRadioIndex = 0;
                                passengersTotal = adultos + menores + infantesss;
                              });

                              bodys.clear();
                              totalHab.clear();
                              List<List<String>> acomodo = [];

                              final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                              final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);

                              Map<String, double> preciosPorId = {};
                              Map<String, String> objetoPorId = {};

                              for (var item in response2) {
                                final descripcion = item[0].toString();
                                double precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                final idObjeto = item[4];

                                if (precio < 0) precio = 0.0;
                                if (descripcion == "Infante" && (infantesss <= 0 || precio <= 0)) {
                                  continue;
                                }

                                preciosPorId[item[1].toString()] = precio;
                                objetoPorId[item[1].toString()] = idObjeto;
                                if (descripcion == 'Infante') {
                                  supInfantes = item[4];
                                }
                              }

                              if (infantesss > 0) {
                                final infanteItems = response2.where((e) => e[0].toString() == "Infante");
                                if (infanteItems.isNotEmpty) {
                                  final infanteItem = infanteItems.first;
                                  double precioInf = infanteItem[2] is num ? (infanteItem[2] as num).toDouble() : double.tryParse(infanteItem[2].toString()) ?? 0.0;

                                  suplementoInfantess = precioInf > 0 ? precioInf * infantesss : 0.0;
                                  suplementoNegativoInfantess = precioInf > 0 ? 0.0 : precioInf * infantesss;
                                }
                              }
                              /*
                              print('Este es el valor de suplementoInfantess: $suplementoInfantess');
                              print('Este es el valor de suplementoMEnores: $suplementoMenoress');
                              print('Este es el valor de suplementoNegativoInfantess: $suplementoInfantess');
                              print('Este es el valor de suplementoNegativoMEnores: $suplementoNegativoMenoress');
                              */
                              for (var item in response) {
                                final acomodos = item['lHabitacionAcomodo'];
                                if (acomodos is List) {
                                  List<String> fila = [];

                                  for (var acomodoItem in acomodos) {
                                    final id = acomodoItem['IdTipoHabiacion'].toString();
                                    final descripcion = acomodoItem['Descripcion'].toString();
                                    final cantidad = acomodoItem['Cantidad'].toString();
                                    final precio = preciosPorId[id]?.toString() ?? "0.0";
                                    final idObjeto = objetoPorId[id]?.toString() ?? "";

                                    fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                  }

                                  acomodo.add(fila);
                                }
                              }

                              setState(() {
                                bodys = acomodo;
                              });
                              //print(bodys);
                            },
                            onDecrement: () async {
                              if (infantesss > 0) {
                                setState(() {
                                  infantesss--;
                                  selectedRadioIndex = 0;
                                  passengersTotal = adultos + menores + infantesss;
                                });
                                bodys.clear();
                                totalHab.clear();
                                List<List<String>> acomodo = [];
                                final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.idClave, passengersTotal);
                                final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.idClave);

                                Map<String, double> preciosPorId = {};
                                Map<String, String> objetoPorId = {};

                                for (var item in response2) {
                                  final descripcion = item[0].toString();
                                  double precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                                  final idObjeto = item[4];

                                  if (precio < 0) precio = 0.0;

                                  if (descripcion == "Infante" && (infantesss <= 0 || precio <= 0)) {
                                    continue;
                                  }

                                  preciosPorId[item[1].toString()] = precio;
                                  objetoPorId[item[1].toString()] = idObjeto;
                                }

                                if (infantesss >= 0) {
                                  final infanteItems = response2.where((e) => e[0].toString() == "Infante");
                                  if (infanteItems.isNotEmpty) {
                                    final infanteItem = infanteItems.first;
                                    double precioInf = infanteItem[2] is num ? (infanteItem[2] as num).toDouble() : double.tryParse(infanteItem[2].toString()) ?? 0.0;

                                    suplementoInfantess = precioInf > 0 ? precioInf * infantesss : 0.0;
                                    suplementoNegativoInfantess = precioInf > 0 ? 0.0 : precioInf * infantesss;
                                  }
                                }
                                /*
                                print('Este es el valor de suplementoInfantess: $suplementoInfantess');
                                print('Este es el valor de suplementoMEnores: $suplementoMenoress');
                                */
                                for (var item in response) {
                                  final acomodos = item['lHabitacionAcomodo'];
                                  if (acomodos is List) {
                                    List<String> fila = [];

                                    for (var acomodoItem in acomodos) {
                                      final id = acomodoItem['IdTipoHabiacion'].toString();
                                      final descripcion = acomodoItem['Descripcion'].toString();
                                      final cantidad = acomodoItem['Cantidad'].toString();
                                      final precio = preciosPorId[id]?.toString() ?? "0.0";
                                      final idObjeto = objetoPorId[id]?.toString() ?? "";

                                      fila.addAll([id, descripcion, cantidad, precio, idObjeto]);
                                    }

                                    acomodo.add(fila);
                                  }
                                }

                                setState(() {
                                  bodys = acomodo;
                                });
                              }
                            },
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 18, bottom: 10),
                            child: Divider(color: Color(0xFFFF8027), thickness: 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(left: 20, right: 10),
                        child: Column(
                          children: List.generate(bodysOrdenados.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ...List.generate(obtenerNombresHabitaciones(bodysOrdenados[index]).length, (i) {
                                        final nombres = obtenerNombresHabitaciones(bodysOrdenados[index]);
                                        final esUltimo = i == nombres.length - 1;
                                        return Text(esUltimo ? nombres[i] : '${nombres[i]} +', style: TextStyle(fontSize: 13.5, fontWeight: selectedRadioIndex == index ? FontWeight.bold : FontWeight.normal));
                                      }),
                                    ],
                                  ),
                                  Row(
                                    children: <Widget>[
                                      Text(
                                        auth.isUSD
                                            ? (datosNecesarios[5] == 'MXN')
                                                ? '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]) + suplementoInfantess + suplementoMenoress)} MXN'
                                                : '+ \$${NumberFormat("#,###", "en_Es").format((calcularTotalHabitacion(bodysOrdenados[index]) + suplementoInfantess + suplementoMenoress) * double.parse(tC))} MXN'
                                            : (datosNecesarios[5] == 'MXN')
                                                ? '+ \$${NumberFormat("#,###", "en_Es").format((calcularTotalHabitacion(bodysOrdenados[index]) + suplementoInfantess + suplementoMenoress) / double.parse(tC))} USD'
                                                : '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]) + suplementoInfantess + suplementoMenoress)} USD',
                                        style: TextStyle(fontSize: 13, fontWeight: selectedRadioIndex == index ? FontWeight.bold : FontWeight.normal),
                                      ),
                                      Radio<int>(
                                        value: index,
                                        groupValue: selectedRadioIndex,
                                        visualDensity: VisualDensity(horizontal: -4),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        activeColor: const Color(0xFFFF8027),
                                        onChanged: (value) {
                                          setState(() {
                                            selectedRadioIndex = value;
                                            idObjetoSuplemento = bodysOrdenados[index][4];
                                            montoSuplemento = double.parse(calcularTotalHabitacion(bodysOrdenados[index]).toStringAsFixed(2));
                                            lSuplementoHab = suplementoHabitacion(bodysOrdenados[index]);
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, spreadRadius: 0.3, offset: Offset(0, 4))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'TOTAL:',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                              Text(
                                auth.isUSD
                                    ? (datosNecesarios[5] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format(precioVisible + suplementoInfantess + suplementoMenoress + suplementoNegativoInfantess + suplementoNegativoMenoress)} MXN'
                                        : '\$${NumberFormat("#,###", "en_US").format((precioVisible + suplementoInfantess + suplementoMenoress + suplementoNegativoInfantess + suplementoNegativoMenoress) * double.parse(tC))} MXN'
                                    : (datosNecesarios[5] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format((precioVisible + suplementoInfantess + suplementoMenoress + suplementoNegativoInfantess + suplementoNegativoMenoress) / double.parse(tC))} USD'
                                        : '\$${NumberFormat("#,###", "en_US").format(precioVisible + suplementoInfantess + suplementoMenoress + suplementoNegativoInfantess + suplementoNegativoMenoress)} USD',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                auth.isUSD
                                    ? (datosNecesarios[5] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} MXN + ${NumberFormat("#,###", "en_US").format(montoSuplemento! + suplementoInfantess + suplementoMenoress)} MXN'
                                        : '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) * double.parse(tC))} MXN + ${NumberFormat("#,###", "en_US").format((montoSuplemento! + suplementoInfantess + suplementoMenoress) * double.parse(tC))} MXN'
                                    : (datosNecesarios[5] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) / double.parse(tC))} USD + ${NumberFormat("#,###", "en_US").format((montoSuplemento! + suplementoInfantess + suplementoMenoress) / double.parse(tC))} USD'
                                        : '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} USD + ${NumberFormat("#,###", "en_US").format(montoSuplemento! + suplementoInfantess + suplementoMenoress)} USD',
                                style: TextStyle(color: (montoSuplemento! == 0.0 && (suplementoInfantess == 0.0 || suplementoMenoress != 0.0)) ? Colors.white : Color(0XFFFF8027), fontSize: 12.5),
                              ),
                              /*
                              if (montoSuplemento! == 0.0 && suplementoInfantess == 0.0)
                                Text(
                                  auth.isUSD
                                      ? (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} MXN + ${NumberFormat("#,###", "en_US").format(suplementoInfantess + suplementoMenoress)} MXN'
                                      : '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) * double.parse(tC))} MXN + ${NumberFormat("#,###", "en_US").format((suplementoInfantess + suplementoMenoress) * double.parse(tC))} MXN'
                                      : (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) / double.parse(tC))} USD + ${NumberFormat("#,###", "en_US").format((suplementoInfantess + suplementoMenoress) / double.parse(tC))} USD'
                                      : '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} USD + ${NumberFormat("#,###", "en_US").format(suplementoInfantess + suplementoMenoress)} USD',
                                  style: TextStyle(color: Colors.white, fontSize: 12.5),
                                ),
                              if (montoSuplemento! == 0.0 && suplementoInfantess != 0.0 || suplementoMenoress != 0.0)
                                Text(
                                  auth.isUSD
                                      ? (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} MXN + ${NumberFormat("#,###", "en_US").format(suplementoInfantess + suplementoMenoress)} MXN'
                                      : '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) * double.parse(tC))} MXN + ${NumberFormat("#,###", "en_US").format((suplementoInfantess + suplementoMenoress) * double.parse(tC))} MXN'
                                      : (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format((precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress) / double.parse(tC))} USD + ${NumberFormat("#,###", "en_US").format((suplementoInfantess + suplementoMenoress) / double.parse(tC))} USD'
                                      : '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero + suplementoNegativoInfantess + suplementoNegativoMenoress)} USD + ${NumberFormat("#,###", "en_US").format(suplementoInfantess + suplementoMenoress)} USD',
                                  style: TextStyle(color:(suplementoInfantess != 0.0) ? Color(0XFFFF8027) : Colors.white, fontSize: 12.5),
                                ),
                              if (montoSuplemento != 0.0 && montoSuplemento != null && suplementoInfantess != 0.0 || suplementoMenoress != 0.0)
                                Text(
                                  auth.isUSD
                                      ? (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero)} MXN + ${NumberFormat("#,###", "en_US").format(montoSuplemento! + suplementoInfantess + suplementoMenoress)} MXN'
                                      : '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero * double.parse(tC))} MXN + ${NumberFormat("#,###", "en_US").format((montoSuplemento! + suplementoInfantess + suplementoMenoress) * double.parse(tC))} MXN'
                                      : (datosNecesarios[5] == 'MXN')
                                      ? '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero / double.parse(tC))} USD + ${NumberFormat("#,###", "en_US").format((montoSuplemento! + suplementoInfantess + suplementoMenoress) / double.parse(tC))} USD'
                                      : '\$${NumberFormat("#,###", "en_US").format(precioPorPasajero)} USD + ${NumberFormat("#,###", "en_US").format(montoSuplemento! + suplementoInfantess + suplementoMenoress)} USD',
                                  style: TextStyle(color: Color(0XFFFF8027), fontSize: 12.5),
                                ),
                              */
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 10, bottom: 10, left: 0),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFFF8027),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: EdgeInsets.symmetric(horizontal: 30),
                              ),
                              onPressed: selectedRadioIndex != null && adultos > 0
                                  ? () async {
                                      String passenger = '';
                                      if (_isNavigating) return;
                                      setState(() => _isNavigating = true);
                                      try {
                                        if (adultos > 0) {
                                          if (adultos == 1) {
                                            passenger += '$adultos adulto';
                                          } else if (adultos > 1) {
                                            passenger += '$adultos adultos';
                                          }
                                        }

                                        if (menores > 0) {
                                          if (menores == 1) {
                                            passenger += ' $menores niño';
                                          } else if (menores > 1) {
                                            passenger += ' $menores niños';
                                          }
                                        }

                                        if (infantesss > 0) {
                                          if (infantesss == 1) {
                                            passenger += ' $infantesss infante';
                                          } else if (infantesss > 1) {
                                            passenger += ' $infantesss infantes';
                                          }
                                        }
                                        pasajeros = passenger;

                                        if (menores > 0) {
                                          final index = lSuplementoHabMeI.indexWhere((item) => item[0] == supMenores);
                                          if (index != -1) {
                                            lSuplementoHabMeI[index][1] = menores.toString();
                                          } else {
                                            lSuplementoHabMeI.add([supMenores, menores.toString()]);
                                          }
                                        } else if (menores == 0) {
                                          lSuplementoHabMeI.removeWhere((item) => item[0] == supMenores);
                                        }
                                        if (infantesss > 0) {
                                          final index = lSuplementoHabMeI.indexWhere((item) => item[0] == supInfantes);
                                          if (index != -1) {
                                            lSuplementoHabMeI[index][1] = infantesss.toString();
                                          } else {
                                            lSuplementoHabMeI.add([supInfantes, infantesss.toString()]);
                                          }
                                        } else if (menores == 0) {
                                          lSuplementoHabMeI.removeWhere((item) => item[0] == supInfantes);
                                        }

                                        double precioPruebass = ((montoSuplemento! + precios! + precioFechaSalida!) * passengersTotal) + suplementoNegativoInfantess + suplementoInfantess + suplementoNegativoMenoress + suplementoMenoress;
                                        totalDePasajeros = adultos + menores + infantesss;

                                        //double precioPasajero = double.parse(((precios! + precioFechaSalida!) * passengersTotal).toStringAsFixed(2));
                                        montoTotaldelPaquete = precioPruebass;
                                        /*
                                  double precioCoti;
                                  if (montoSuplemento == null) {
                                    precioCoti = precioPasajero;
                                  } else {
                                    precioCoti = precioPasajero + montoSuplemento!;
                                  }
                                  */
                                        /*
                                        print("Estos son los Pasajeros: $pasajeros");
                                        print('Esto es idObjetoSuplemento $idObjetoSuplemento');
                                        print('Esto es lSuplementoHab $lSuplementoHab');
                                        print('Esto es precio final $precioPruebass');
                                        print(widget.idClave);
                                        */

                                        //final response2 = await FormaAhorro().formaahorro(auth.token, widget.idClave, precioPruebass, fechaSalida.toString());
                                        MixpanelService.instance.track("Boton de Pasajeros", properties: {"numero de Pasajeros": pasajeros});
                                        //print(response2);
                                        final cuotas = await FormaAhorro().formaahorro(auth.token, widget.idClave, precioPruebass, fechaSalida.toString());
                                        final credito = await FormaCredito().formacredito(auth.token, widget.idClave, precioPruebass, 1, fechaSalida.toString());
                                        DateTime fecha = DateTime.parse(fechaSalida.toString());
                                        String fechaSalidass = DateFormat('MMddyyyy', 'es_ES').format(fecha);
                                        final cie = await ObtenerCIE().obtenercie(auth.token, fechaSalidass);
                                        final hibrido = await FormaHibrida().formahibrida(auth.token, widget.idClave, precioPruebass, fechaSalida.toString(), 1, cie);
                                        Navigator.pop(context);
                                        showDialog(
                                          context: (context.mounted) ? context : context,
                                          builder: (context) => FormasPagoList(precio: precioPruebass.toString(), fechaSalida: fechaSalida.toString(), listado: cuotas, credito: credito, creditCard: credito, michaMicha: hibrido),
                                        );
                                        //print('Esto es montoSuplemento $montoSuplemento');
                                        //print('Precio por pasajero: $precioPasajero');
                                        //print('Precio Coti: $precioCoti');
                                        //print('Precio precios: $precios');
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isNavigating = false);
                                        }
                                      }
                                    }
                                  : null,
                              child: Center(
                                child: Text(
                                  "Continuar",
                                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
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
  }
}

String numeroALetras(int numero) {
  const unidades = ['cero', 'una', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve'];

  const especiales = {10: 'diez', 11: 'once', 12: 'doce', 13: 'trece', 14: 'catorce', 15: 'quince', 16: 'dieciséis', 17: 'diecisiete', 18: 'dieciocho', 19: 'diecinueve', 20: 'veinte', 100: 'cien'};

  const decenas = ['', '', 'veinti', 'treinta', 'cuarenta', 'cincuenta', 'sesenta', 'setenta', 'ochenta', 'noventa'];

  if (especiales.containsKey(numero)) {
    return especiales[numero]!;
  }

  if (numero < 10) {
    return unidades[numero];
  } else if (numero < 30) {
    // veintiuno, veintidós, etc.
    return 'veinti${unidades[numero % 10]}';
  } else if (numero < 100) {
    int dec = numero ~/ 10;
    int uni = numero % 10;
    if (uni == 0) {
      return decenas[dec];
    } else {
      return '${decenas[dec]} y ${unidades[uni]}';
    }
  } else if (numero == 100) {
    return 'cien';
  } else {
    return numero.toString(); // fuera de rango
  }
}

List<List<String>> suplementoHabitacion(List<dynamic> data) {
  List<List<String>> resultados = [];

  for (int i = 2; i + 2 < data.length; i += 5) {
    var valor1 = data[i];
    var valor2 = data[i + 2];
    resultados.add([valor2.toString(), valor1.toString()]);
  }

  return resultados;
}

List<String> obtenerNombresHabitaciones(List<dynamic> data) {
  List<String> nombres = [];

  for (int i = 1; i < data.length; i += 5) {
    var nombreRaw = data[i];
    var cantidadRaw = data[i + 1];

    if (nombreRaw != null && cantidadRaw != null) {
      int? cantidad = int.tryParse(cantidadRaw.toString());

      if (cantidad != null && cantidad >= 0) {
        String cantidadEnLetras = numeroALetras(cantidad);
        String palabraHabitacion = cantidad == 1 ? 'habitación' : 'habitaciones';

        nombres.add('$cantidadEnLetras $palabraHabitacion ${nombreRaw.toString()}');
      }
    }
  }
  return nombres;
}

double calcularTotalHabitacion(List<dynamic> data) {
  double total = 0.0;

  for (int i = 0; i < data.length; i += 5) {
    if (i + 3 < data.length) {
      int cantidad = 0;
      double precio = 0.0;

      var cantidadRaw = data[i + 2];
      if (cantidadRaw is int) {
        cantidad = cantidadRaw;
      } else if (cantidadRaw is String) {
        cantidad = int.tryParse(cantidadRaw) ?? 0;
      }

      var precioRaw = data[i + 3];
      if (precioRaw is double) {
        precio = precioRaw;
      } else if (precioRaw is int) {
        precio = precioRaw.toDouble();
      } else if (precioRaw is String) {
        precio = double.tryParse(precioRaw) ?? 0.0;
      }

      total += cantidad * precio;
    }
  }
  return total;
}

class PassengerCounter extends StatelessWidget {
  final String title;
  final String subtitle;
  final int count;
  final Future<void> Function() onIncrement;
  final Future<void> Function() onDecrement;

  const PassengerCounter({super.key, required this.title, required this.subtitle, required this.count, required this.onIncrement, required this.onDecrement});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(color: Color(0xFF060606), fontWeight: FontWeight.w400, fontSize: 20),
            ),
            Text(subtitle, style: const TextStyle(color: Color(0xFF060606), fontSize: 10)),
          ],
        ),
        Container(
          height: 25,
          width: 110,
          decoration: BoxDecoration(color: const Color(0xFFFF8027), borderRadius: BorderRadius.circular(30)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.white),
                iconSize: 12,
                //constraints: const BoxConstraints(),
                //padding: const EdgeInsets.all(2),
                onPressed: () {
                  onDecrement();
                },
              ),
              Text('$count', style: const TextStyle(color: Colors.white, fontSize: 15)),
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                iconSize: 12,
                //constraints: const BoxConstraints(),
                //padding: const EdgeInsets.all(2),
                onPressed: () {
                  onIncrement();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// TERMINA LA SECCION DE PASAJEROS
//
class FormasPagoList extends StatefulWidget {
  final String precio;
  final String fechaSalida;
  final List<List<String>> listado;
  final List<List<String>> credito;
  final List<List<String>> creditCard;
  final List<List<String>> michaMicha;
  const FormasPagoList({super.key, required this.precio, required this.fechaSalida, required this.listado, required this.credito, required this.creditCard, required this.michaMicha});

  @override
  State<FormasPagoList> createState() => _FormasPagoList();
}

class _FormasPagoList extends State<FormasPagoList> {
  int? expandedIndex;
  bool _isNavigating = false;
  double total = 0.0;
  List<List<String>> planesPagoList = [
    ['Cuotas'],
    ['Meses Diferidos'],
    ['Plan MIX'],
  ];
  bool isUSD = true;
  int? _selectedMes = 3;
  int? _selectedMesH = 3;
  List<String> diferido = [];
  List<String> hibrido = [];
  double precioFHM = 0.0;
  double precioFHD = 0.0;
  String totalFormateadoD = '';
  String totalFormateadoPM = '';
  String precioFCCM = '';
  String precioFCCD = '';
  String totalFormateadoPMD = '';
  Map<dynamic, dynamic> mensualidadesMap = {};
  Map<dynamic, dynamic> mensualidadesMMap = {};
  @override
  Widget build(BuildContext context) {
    final filteredList = widget.michaMicha.where((item) => item[0].toString() == _selectedMesH.toString()).toList();
    final listaFiltrada = widget.credito.where((item) => item[0].toString() == _selectedMes.toString()).toList();
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
              child: Scaffold(
                backgroundColor: Colors.white,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(left: 0, right: 0, top: 10),
                      child: Row(
                        children: <Widget>[
                          IconButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: Image.asset('assets/images/cancelar.png', width: 30, height: 30),
                          ),
                          Text(
                            'Formas de Pago',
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
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 25, bottom: 15, top: 15),
                      child: Text('Fecha de Salida: ${DateFormat("d 'de' MMMM 'de' y", 'es_ES').format(fechaSalida!)}', style: TextStyle(color: Color(0XFF7A7474))),
                    ),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                        itemCount: planesPagoList.length,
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
                                            planesPagoList[index][0],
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
                                        if (planesPagoList[index][0] == 'Cuotas')
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              ...List.generate(widget.listado.length, (index) {
                                                total = widget.listado.fold(0.0, (suma, item) {
                                                  return suma + (double.tryParse(item[2].toString()) ?? 0.0);
                                                });
                                                ahorroLength = widget.listado.length;
                                                DateTime fechaNormal = DateTime.parse(widget.listado[index][0]);
                                                String fechaEspanol = DateFormat('dd MMM yyyy', 'es_ES').format(fechaNormal);
                                                formatoPago.clear();
                                                formatoPago = ['1', '100', '${widget.listado.length}', '0', '0.0', '0.0', '1'];
                                                double cantidadD = double.parse(widget.listado[index][2]) * double.parse(tC);
                                                double cantidadP = double.parse(widget.listado[index][2]) / double.parse(tC);
                                                final resultadoLista = NumberFormat("#,###", "en_US").format(cantidadD);
                                                final resultadoDD = NumberFormat("#,###", "en_US").format(cantidadP);
                                                tasaGeneral = 0.0;
                                                return Column(
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Text('${widget.listado[index][1]}.° pago:', style: TextStyle(fontWeight: FontWeight.w600)),
                                                        Text(
                                                          fechaEspanol,
                                                          style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 11),
                                                        ),
                                                        Text(
                                                          isUSD
                                                              ? (datosNecesarios[5] == 'MXN')
                                                                  ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]))} MXN' //
                                                                  : '\$$resultadoLista MXN'
                                                              : (datosNecesarios[5] == 'MXN')
                                                                  ? '\$$resultadoDD MXN'
                                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]))} USD',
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
                                                                ? (datosNecesarios[5] == 'MXN')
                                                                    ? '${NumberFormat("#,###", "en_US").format(total)} MXN'
                                                                    : '${NumberFormat("#,###", "en_US").format(total * double.parse(tC))} MXN'
                                                                : (datosNecesarios[5] == 'MXN')
                                                                    ? '${NumberFormat("#,###", "en_US").format(total / double.parse(tC))} MXN'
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
                                        if (planesPagoList[index][0] == 'Meses Diferidos')
                                          Column(
                                            children: <Widget>[
                                              SizedBox(height: 5),
                                              ...List.generate(listaFiltrada.length, (index) {
                                                diferido = widget.credito.firstWhere((elemento) => elemento[0] == _selectedMes.toString(), orElse: () => []);
                                                List<String> tres = widget.credito.firstWhere((elemento) => elemento[0] == 3.toString(), orElse: () => []);
                                                List<String> seis = widget.credito.firstWhere((elemento) => elemento[0] == 6.toString(), orElse: () => []);
                                                List<String> doce = widget.credito.firstWhere((elemento) => elemento[0] == 12.toString(), orElse: () => []);

                                                double tresss = (double.parse(tres[1]) / double.parse(tres[0]));
                                                double tress = (double.parse(tres[1]) / double.parse(tres[0])) * double.parse(tC);
                                                double tressss = (double.parse(tres[1]) / double.parse(tres[0])) / double.parse(tC);

                                                double seiss = (double.parse(seis[1]) / double.parse(seis[0]));
                                                double seisss = (double.parse(seis[1]) / double.parse(seis[0])) * double.parse(tC);
                                                double seissss = (double.parse(seis[1]) / double.parse(seis[0])) / double.parse(tC);

                                                double doces = (double.parse(doce[1]) / double.parse(doce[0]));
                                                double docess = (double.parse(doce[1]) / double.parse(doce[0])) * double.parse(tC);
                                                double docesss = (double.parse(doce[1]) / double.parse(doce[0])) / double.parse(tC);
                                                mensualidadesMap = {
                                                  3: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(tresss)
                                                          : NumberFormat("#,###", "en_US").format(tress)
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(tressss)
                                                          : NumberFormat("#,###", "en_US").format(tresss),
                                                  6: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(seiss)
                                                          : NumberFormat("#,###", "en_US").format(seisss)
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(seissss)
                                                          : NumberFormat("#,###", "en_US").format(seiss),
                                                  12: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(doces)
                                                          : NumberFormat("#,###", "en_US").format(docess)
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(docesss)
                                                          : NumberFormat("#,###", "en_US").format(doces),
                                                };
                                                formatoPago.clear();
                                                formatoPago = ['2', '100', '$_selectedMes', '1', (diferido[4]), (diferido[5]), '2'];
                                                DateTime fecha = DateTime.parse(diferido[6]);
                                                String fechaSalida = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
                                                final cantidadTC = double.parse(diferido[1]);
                                                totalCredito = isUSD
                                                    ? (datosNecesarios[5] == 'MXN')
                                                        ? NumberFormat("#,###", "en_US").format(cantidadTC)
                                                        : NumberFormat("#,###", "en_US").format(cantidadTC * double.parse(tC))
                                                    : (datosNecesarios[5] == 'MXN')
                                                        ? NumberFormat("#,###", "en_US").format(cantidadTC / double.parse(tC))
                                                        : NumberFormat("#,###", "en_US").format(cantidadTC);

                                                mesesCredito = _selectedMes;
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
                                                              ? (datosNecesarios[5] == 'MXN')
                                                                  ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} MXN'
                                                                  : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) * double.parse(tC))} MXN'
                                                              : (datosNecesarios[5] == 'MXN')
                                                                  ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) / double.parse(tC))} USD'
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
                                                                ? (datosNecesarios[5] == 'MXN')
                                                                    ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]))} MXN'
                                                                    : '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) * double.parse(tC))} MXN'
                                                                : (datosNecesarios[5] == 'MXN')
                                                                    ? '${NumberFormat("#,###", "en_US").format(double.parse(diferido[1]) / double.parse(tC))} USD'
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
                                        if (planesPagoList[index][0] == 'Plan MIX')
                                          Column(
                                            children: <Widget>[
                                              ...List.generate(filteredList.length, (index) {
                                                smartLength = filteredList.length - 1;
                                                diferido = widget.creditCard.firstWhere((elemento) => elemento[0] == _selectedMesH.toString(), orElse: () => []);
                                                List<List<String>> tres = widget.michaMicha.where((item) => item[0].toString() == 3.toString()).toList();
                                                List<List<String>> seis = widget.michaMicha.where((item) => item[0].toString() == 6.toString()).toList();
                                                List<List<String>> doce = widget.michaMicha.where((item) => item[0].toString() == 12.toString()).toList();
                                                double tress = (double.parse(tres[index][2]) / double.parse(tres[index][0]));
                                                double tresss = (double.parse(tres[index][2]) / double.parse(tres[index][0])) * double.parse(tC);
                                                double tressss = (double.parse(tres[index][2]) / double.parse(tres[index][0])) / double.parse(tC);
                                                double seiss = (double.parse(seis[index][2]) / double.parse(seis[index][0]));
                                                double seisss = (double.parse(seis[index][2]) / double.parse(seis[index][0])) * double.parse(tC);
                                                double seissss = (double.parse(seis[index][2]) / double.parse(seis[index][0])) / double.parse(tC);
                                                double doces = (double.parse(doce[index][2]) / double.parse(doce[index][0]));
                                                double docess = (double.parse(doce[index][2]) / double.parse(doce[index][0])) * double.parse(tC);
                                                double docesss = (double.parse(doce[index][2]) / double.parse(doce[index][0])) / double.parse(tC);
                                                mensualidadesMMap = {
                                                  3: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(tress)
                                                          : NumberFormat("#,###", "en_US").format(tresss)
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(tressss)
                                                          : NumberFormat("#,###", "en_US").format(tress),
                                                  6: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(seiss)
                                                          : NumberFormat("#,###", "en_US").format(seisss)
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(seissss)
                                                          : NumberFormat("#,###", "en_US").format(tress),
                                                  12: isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(doces)
                                                          : NumberFormat("#,###", "en_US").format(docess)
                                                      : (datosNecesarios[5] == 'MXN')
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
                                                final cantidadTCE = double.parse(filteredList[index][2].toString()) / double.parse(tC);
                                                final cantidadL = double.parse(filteredList[index][2].toString()) * double.parse(tC);
                                                final cantidadLD = double.parse(filteredList[index][2].toString()) / double.parse(tC);
                                                final resultadoTC = formatter.format(cantidadTC * double.parse(tC));
                                                final resultadoTCE = formatter.format(cantidadTCE);
                                                final resultadoL = formatter.format(cantidadL);
                                                final resultadoLD = formatter.format(cantidadLD);

                                                if (filteredList[index][1].toString() == '1') {
                                                  final cantidadCoti = double.parse(filteredList[0][2].toString());
                                                  smartMonto = isUSD
                                                      ? (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(cantidadCoti)
                                                          : NumberFormat("#,###", "en_US").format(cantidadCoti * double.parse(tC))
                                                      : (datosNecesarios[5] == 'MXN')
                                                          ? NumberFormat("#,###", "en_US").format(cantidadCoti / double.parse(tC))
                                                          : NumberFormat("#,###", "en_US").format(cantidadCoti);
                                                }
                                                tasaGeneral = double.tryParse(diferido[4]) ?? 0.0;
                                                totalSmart = isUSD
                                                    ? (datosNecesarios[5] == 'MXN')
                                                        ? NumberFormat("#,###", "en_US").format(cantidadTC)
                                                        : NumberFormat("#,###", "en_US").format(cantidadTC * double.parse(tC))
                                                    : (datosNecesarios[5] == 'MXN')
                                                        ? NumberFormat("#,###", "en_US").format(cantidadTC / double.parse(tC))
                                                        : NumberFormat("#,###", "en_US").format(cantidadTC);
                                                mesesSmart = _selectedMesH;
                                                precioFHD = filteredList.fold(0.0, (sum, item) {
                                                  final value = double.tryParse(item[2].toString()) ?? 0.0;
                                                  return sum + value;
                                                });
                                                precioFHM = filteredList.fold(0.0, (sum, item) {
                                                  final value = double.tryParse(item[2].toString()) ?? 0.0;
                                                  return sum + value;
                                                });
                                                double sumaTPMXN = precioFHM * double.parse(tC);
                                                double divisionTPMXN = precioFHM / double.parse(tC);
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
                                                                          ? (datosNecesarios[5] == 'MXN')
                                                                              ? '\$${formatter.format(double.parse(filteredList[index][2]))} MXN'
                                                                              : '\$$resultadoTC MXN'
                                                                          : (datosNecesarios[5] == 'MXN')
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
                                                                    ? (datosNecesarios[5] == 'MXN')
                                                                        ? '\$${formatter.format(double.parse(filteredList[index][2]))} MXN'
                                                                        : '\$$resultadoL MXN'
                                                                    : (datosNecesarios[5] == 'MXN')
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
                                                                ? (datosNecesarios[5] == 'MXN')
                                                                    ? '$totalFormateadoD MXN'
                                                                    : '$totalFormateadoPM MXN'
                                                                : (datosNecesarios[5] == 'MXN')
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
