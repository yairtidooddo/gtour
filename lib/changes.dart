import 'dart:convert' show jsonDecode;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_switch/flutter_switch.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:table_calendar/table_calendar.dart';
import 'auth_provider.dart';
import 'endDrawer.dart';
import 'mixpanel_service.dart';
import 'main.dart';
import 'apis_conecction.dart';
import 'popups.dart';

String? supSalida;

String formatearNumero(String numero) {
  double valor = double.tryParse(numero) ?? 0;

  return valor % 1 == 0 ? valor.toInt().toString() : valor.toStringAsFixed(2).replaceAll(RegExp(r"0+$"), "").replaceAll(RegExp(r"\.$"), "");
}

class Cambios extends StatefulWidget {
  final List<String> datos;
  final int categoria;
  final String idPaquete;

  const Cambios({super.key, required this.datos, required this.categoria, required this.idPaquete});

  @override
  State<Cambios> createState() => _Cambios();
}

class _Cambios extends State<Cambios> {
  String tC = '';
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    //print(widget.datos);
    tC = widget.datos[9];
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
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
        /*CircleAvatar(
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
                MixpanelService.instance.track("Menu Deslizable Compartir", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                      Text(widget.datos[0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
            Padding(
              padding: EdgeInsets.only(left: 20, right: 20, top: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: '1. ',
                          style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                        ),
                        TextSpan(
                          text: ' ¿Qué cambio necesitas?',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 80),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFFF8C2E), width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text('Agregar pasajero', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(width: 10),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: TextButton.styleFrom(padding: EdgeInsets.all(4), minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                  onPressed: () {},
                                  icon: Icon(Icons.help_outline_rounded, color: Color(0XFFFF8027), size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            if (_isNavigating) return;
                            setState(() => _isNavigating = true);
                            if (widget.datos[8] == '1') {
                              List<String> datosPago = [
                                (widget.datos[0]),
                                (widget.datos[1]),
                                (widget.datos[2]),
                                (widget.datos[3]),
                                (tC),
                                (widget.datos[5]),
                                (widget.datos[6]),
                                (widget.datos[7]),
                                (widget.datos[10]),
                                (widget.datos[11]),
                              ];
                              showDialog(context: context, builder: (context) => PopUpRechazarCambios(idViaje: widget.datos[7], datosPagos: datosPago));
                            } else {
                              try {
                                List<String> descripciones = [];
                                String habContratada;
                                final tipoHab = await InfoViaje().infoviaje(auth.token, int.parse(widget.datos[7]));
                                final lista = tipoHab['Contratacion']['PaqueteContratado']['ListaSuplementoContratado'];
                                for (var index in lista) {
                                  if (index['TipoSuplemento'] == 'PLAZA') {
                                    descripciones.add(index['Descripcion']);
                                  }
                                }
                                habContratada = descripciones.join(" + ");
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AgregarPasajero(datos: widget.datos, idPaquete: widget.idPaquete, habContratada: habContratada),
                                  ),
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _isNavigating = false);
                                }
                              }
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ir',
                                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, decoration: TextDecoration.underline, decorationColor: Color(0XFF014C82)),
                              ),
                              Icon(Icons.chevron_right, color: Color(0XFF014C82)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFFF8C2E), width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text('Cambiar fecha', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(width: 10),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: TextButton.styleFrom(padding: EdgeInsets.all(4), minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                  onPressed: () {},
                                  icon: Icon(Icons.help_outline_rounded, color: Color(0XFFFF8027), size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            //padding: EdgeInsets.zero,
                            minimumSize: Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            if (widget.datos[8] == '1') {
                              List<String> datosPago = [
                                (widget.datos[0]),
                                (widget.datos[1]),
                                (widget.datos[2]),
                                (widget.datos[3]),
                                (tC),
                                (widget.datos[5]),
                                (widget.datos[6]),
                                (widget.datos[7]),
                                (widget.datos[10]),
                                (widget.datos[11]),
                              ];
                              showDialog(context: context, builder: (context) => PopUpRechazarCambios(idViaje: widget.datos[7], datosPagos: datosPago));
                            } else {
                              if (_isNavigating) return;
                              setState(() => _isNavigating = true);
                              try {
                                final response = await Calendario().calendario(auth.token, widget.datos[3]);
                                final calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, widget.datos[3]);
                                print(response);
                                List<String> solo = [];
                                List<List<String>> vuelos = [];
                                final Map<DateTime, String> _copia = {};
                                final fechaReferencia = DateTime.parse(widget.datos[1]);
                                for (var element in response) {
                                  DateTime fecha = DateTime.parse(element[0]);
                                  if (fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month)) {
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
                                }
                                final fechasFiltradas = calendario.where((element) {
                                  final fecha = DateTime.parse(element[0]);
                                  return fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month);
                                }).toList();
                                print(vuelos);
                                print(calendario);
                                print('Esto es WidgetPaquete${widget.idPaquete}');

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CambiarFecha(vuelos: vuelos, listaCalendario: fechasFiltradas, datos: widget.datos, idPaquete: widget.idPaquete),
                                  ),
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _isNavigating = false);
                                }
                              }
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ir',
                                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, decoration: TextDecoration.underline, decorationColor: Color(0XFF014C82)),
                              ),
                              Icon(Icons.chevron_right, color: Color(0XFF014C82)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Color(0xFFFF8C2E), width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text('Cambiar paquete', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(width: 10),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: TextButton.styleFrom(padding: EdgeInsets.all(4), minimumSize: Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                                  onPressed: () {},
                                  icon: Icon(Icons.help_outline_rounded, color: Color(0XFFFF8027), size: 22),
                                ),
                              ],
                            ),
                          ],
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            //padding: EdgeInsets.all(4),
                            minimumSize: Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            if (_isNavigating) return;
                            setState(() => _isNavigating = true);
                            if (widget.datos[8] == '1') {
                              List<String> datosPago = [
                                (widget.datos[0]),
                                (widget.datos[1]),
                                (widget.datos[2]),
                                (widget.datos[3]),
                                (tC),
                                (widget.datos[5]),
                                (widget.datos[6]),
                                (widget.datos[7]),
                                (widget.datos[10]),
                                (widget.datos[11]),
                              ];
                              showDialog(context: context, builder: (context) => PopUpRechazarCambios(idViaje: widget.datos[7], datosPagos: datosPago));
                            } else {
                              try {
                                List<String> continente = [];
                                final informacion = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                final paquetes = await ClavePaqueteFiltro().clavepaquetefiltro(auth.token, widget.categoria, widget.datos[3], informacion[7], auth.idRegion);
                                final nomContinente = await CategoriaPaquete().categoriapaquete(auth.token);

                                for (var item in nomContinente) {
                                  if (item[0] == widget.categoria.toString()) {
                                    continente.add(item[0].toString());
                                    continente.add(item[1].toString());
                                  }
                                }
                                if (kDebugMode) {
                                  print(paquetes);
                                  print(continente);
                                }
                                /*
                            final paquetes = await ClavePaquete().clavepaquete(auth.token, widget.categoria);
                            int count = 0;
                            for (var element in paquetes) {
                              if (count >= 10) break;
                              //if(element['Dias'].toString() <=  ){}
                              nuevaPrueba = [];
                              nuevaPrueba.add(widget.categoria.toString()); // 0 CategoriaPertenece
                              nuevaPrueba.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                              nuevaPrueba.add(element['Nombre']); // 2 Nombre
                              nuevaPrueba.add(element['Dias'].toString()); // 3 Dias
                              nuevaPrueba.add(element['Noches'].toString()); // 4 Noches
                              final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                              nuevaPrueba.add(precioPublico.toString()); // 5 PrecioPublico
                              nuevaPrueba.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                              nuevaPrueba.add(element['Moneda']['Clave']); // 7 Moneda Clave
                              nuevaPrueba.add(element['IdPaquete'].toString()); // 8 idPaquete
                              nuevaPrueba.add(element['Descripcion']); //10 Descripcion
                              nuevaPrueba.add(element['Internacional'].toString()); // 11 Internacional
                              nuevaPrueba.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                              nuevaPrueba.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                              nuevaPrueba.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                              nuevaPrueba.add(element['TipoCambioPrevisto'].toString()); //15 Cambio
                              nuevaPrueba.add(informacion[7]); //
                              pruebas.add(List.from(nuevaPrueba));

                              count++;
                            }
                            */
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CambiarPaquete(datos: widget.datos, paquetes: paquetes, continente: continente, idPaquete: widget.idPaquete, tC: tC),
                                  ),
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _isNavigating = false);
                                }
                              }
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ir',
                                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, decoration: TextDecoration.underline, decorationColor: Color(0XFF014C82)),
                              ),
                              Icon(Icons.chevron_right, color: Color(0XFF014C82)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AgregarPasajero extends StatefulWidget {
  final List<String> datos;
  final String idPaquete;
  final String habContratada;
  const AgregarPasajero({super.key, required this.datos, required this.idPaquete, required this.habContratada});

  @override
  State<AgregarPasajero> createState() => _AgregarPasajeroState();
}

class _AgregarPasajeroState extends State<AgregarPasajero> {
  String tC = '';
  int _adultCount = 1;
  int _childCount = 0;
  int _infantCount = 0;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon:ImagenPerfil(radius: 45 / 2),
        /*CircleAvatar(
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                        'N. de pasajeros actualmente',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 5),
                      Text('${widget.datos[2]} pasajeros'),
                      Text('Habitacion ${widget.habContratada}'),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 20),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '2. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Agrega pasajeros',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  PassengerCounter(
                    title: 'Adultos',
                    subtitle: '16 años o más',
                    count: _adultCount,
                    onIncrement: () async {
                      setState(() {
                        _adultCount++;
                      });

                      setState(() {});
                    },
                    onDecrement: () async {},
                  ),
                  const SizedBox(height: 12),
                  PassengerCounter(
                    title: 'Niños',
                    subtitle: '1 a 11 años',
                    count: _childCount,
                    onIncrement: () async {
                      setState(() {
                        _childCount++;
                      });
                    },
                    onDecrement: () async {},
                  ),
                  const SizedBox(height: 12),
                  PassengerCounter(
                    title: 'Infantes',
                    subtitle: '11 meses a 1 año',
                    count: _infantCount,
                    onIncrement: () async {
                      setState(() {
                        _infantCount++;
                      });
                    },
                    onDecrement: () async {},
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFFF8027),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (_isNavigating) return;
                setState(() => _isNavigating = true);
                try {
                  int totalAgregados = 0;
                  List<List<String>> acomodo = [];
                  setState(() {
                    totalAgregados = _adultCount + _childCount + _infantCount;
                  });
                  print(totalAgregados);
                  int personasFinales = int.parse(widget.datos[2]) + totalAgregados;
                  final response = await TipodeHabitaciones().tipodehabitaciones(auth.token, widget.datos[3], personasFinales);
                  final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.datos[3]);
                  Map<String, double> preciosPorId = {};
                  Map<String, String> objetoPorId = {};
                  for (var item in response2) {
                    final precio = item[2] is num ? (item[2] as num).toDouble() : double.tryParse(item[2].toString()) ?? 0.0;
                    final idObjeto = item[5];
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
                  print(response2);
                  print(acomodo);
                  String distincionPasajeros = '$_adultCount adultos $_childCount niños $_infantCount infantes';

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BuscarHabitacion(
                          datos: widget.datos,
                          pasajeros: acomodo,
                          pasajerosNuevos: personasFinales,
                          distincionPasajeros: distincionPasajeros,
                          tC: tC,
                          pasajerosAgregados: totalAgregados.toString(),
                          idPaquete: widget.idPaquete,
                          habContratada: widget.habContratada),
                    ),
                  );
                } finally {
                  if (mounted) {
                    setState(() => _isNavigating = false);
                  }
                }
              },
              child: Text(
                'Continuar',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
          padding: EdgeInsets.only(left: 10),
          height: 25,
          width: 70,
          decoration: BoxDecoration(color: const Color(0xFFFF8027), borderRadius: BorderRadius.circular(30)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                iconSize: 12,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(2),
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

class BuscarHabitacion extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> pasajeros;
  final int pasajerosNuevos;
  final String distincionPasajeros;
  final String tC;
  final String pasajerosAgregados;
  final String idPaquete;
  final String habContratada;
  const BuscarHabitacion(
      {super.key, required this.datos, required this.pasajeros, required this.pasajerosNuevos, required this.distincionPasajeros, required this.tC, required this.pasajerosAgregados, required this.idPaquete, required this.habContratada});

  @override
  State<BuscarHabitacion> createState() => _BuscarHabitacion();
}

class _BuscarHabitacion extends State<BuscarHabitacion> {
  bool isLoading = false;
  int? selectedRadioIndex;
  List<List<String>> lSuplementoHab = [];
  List<List<String>> bodys = [];
  List<List<String>> bodysOrdenados = [];
  dynamic selectedHabitacion;
  dynamic nuevasHabitaciones;

  @override
  void initState() {
    super.initState();
    bodys = List.from(widget.pasajeros);
    selectedRadioIndex = 0;
  }

  void asignarValoresInicialesSiEsNecesario(List<List<String>> ordenados) {
    if (selectedRadioIndex == 0 && ordenados.isNotEmpty) {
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
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /*CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '')
                        ? NetworkImage(auth.fotoPerfilRS)
                        : (auth.userID != '')
                            ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                            : AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),*/
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                        'N. de pasajeros actualmente',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 5),
                      Text('${widget.datos[2]} pasajeros'),
                      Text('Habitacion ${widget.habContratada}'),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 20),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Expanded(
              child: Stack(
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text.rich(
                            TextSpan(
                              children: <TextSpan>[
                                TextSpan(
                                  text: '3. ',
                                  style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                                ),
                                TextSpan(
                                  text: ' Selecciona las habitaciones',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 30),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          child: Column(
                            children: [
                              ...List.generate(bodysOrdenados.length, (index) {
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
                                            return Text(esUltimo ? nombres[i] : '${nombres[i]} +', style: TextStyle(fontSize: 12.5, fontWeight: selectedRadioIndex == index ? FontWeight.bold : FontWeight.normal));
                                          }),
                                        ],
                                      ),
                                      Row(
                                        children: <Widget>[
                                          Text(
                                            auth.isUSD
                                                ? (widget.datos[6] == 'Pesos')
                                                    ? '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]))} MXN'
                                                    : '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]) * double.parse(widget.tC))} MXN'
                                                : (widget.datos[6] == 'Pesos')
                                                    ? '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]) / double.parse(widget.tC))} USD'
                                                    : '+ \$${NumberFormat("#,###", "en_Es").format(calcularTotalHabitacion(bodysOrdenados[index]))} USD',
                                            style: TextStyle(fontSize: 12.5, fontWeight: selectedRadioIndex == index ? FontWeight.bold : FontWeight.normal),
                                          ),
                                          Radio<int>(
                                            value: index,
                                            groupValue: selectedRadioIndex,
                                            activeColor: const Color(0xFFFF8027),
                                            onChanged: (value) {
                                              setState(() {
                                                selectedRadioIndex = value;
                                                selectedHabitacion = bodysOrdenados[index];
                                                lSuplementoHab = suplementoHabitacion(bodysOrdenados[index]);
                                                nuevasHabitaciones = obtenerNombresHabitaciones(bodysOrdenados[index]);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              SizedBox(height: 40),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0XFFFF8027),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () async {
                                  String lugar = '';
                                  setState(() {
                                    isLoading = true;
                                  });

                                  try {
                                    print(lSuplementoHab);
                                    final response = await Calendario().calendario(auth.token, widget.datos[3]);
                                    print('Respuesta del API: $response');

                                    DateTime fechaSalida = DateTime.parse(widget.datos[1]);
                                    DateTime fechaSalidaTruncada = DateTime(fechaSalida.year, fechaSalida.month, fechaSalida.day);

                                    for (var item in response) {
                                      DateTime fechaItem = DateTime.parse(item[0]);
                                      DateTime fechaItemTruncada = DateTime(fechaItem.year, fechaItem.month, fechaItem.day);

                                      if (fechaItemTruncada == fechaSalidaTruncada) {
                                        print('Dato encontrado: $item');
                                        lugar = item[4].toString();
                                        break; // Sale del for cuando encuentra el primer match
                                      }
                                    }
                                  } catch (e) {
                                    if (kDebugMode) {
                                      print("Error: $e");
                                    }
                                  } finally {
                                    setState(() {
                                      isLoading = false;
                                    });
                                  }

                                  print("Lugar encontrado: '$lugar'");

                                  int lugarInt = int.tryParse(lugar) ?? -1; // Si no es número, usamos -1 como valor inválido

                                  if (lugarInt == -1 || lugar == '' && lugarInt < widget.pasajerosNuevos) {
                                    print('⚠️ No se encontró disponibilidad para la fecha seleccionada.');
                                    print('No hay disponibilidad');
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PantallaEleccion(
                                          datos: widget.datos,
                                          opcion: '1',
                                          pasajeros: widget.pasajerosNuevos.toString(),
                                          distincionPasajeros: '',
                                          suplemento: [],
                                          nomHabitaciones: [],
                                          pasajerosAgregados: '',
                                          idPaquete: widget.idPaquete,
                                          habContratada: widget.habContratada,
                                        ),
                                      ),
                                    );
                                  } else {
                                    print('Hay disponibilidad');
                                    List<String> nombreHabitaciones = [];
                                    if (nuevasHabitaciones == null) {
                                      nombreHabitaciones = obtenerNombresHabitaciones(bodysOrdenados[0]);
                                    } else {
                                      nombreHabitaciones = nuevasHabitaciones;
                                    }
                                    print(nombreHabitaciones);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PantallaEleccion(
                                          datos: widget.datos,
                                          opcion: '2',
                                          pasajeros: widget.pasajerosNuevos.toString(),
                                          distincionPasajeros: widget.distincionPasajeros,
                                          suplemento: lSuplementoHab,
                                          nomHabitaciones: nombreHabitaciones,
                                          pasajerosAgregados: widget.pasajerosAgregados,
                                          idPaquete: widget.idPaquete,
                                          habContratada: widget.habContratada,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Text(
                                  'Buscar disponibilidad',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (isLoading)
                    Positioned.fill(
                      child: Container(
                        color: Colors.white,
                        width: double.infinity,
                        height: double.infinity,
                        child: Center(child: Image.asset('assets/images/calculando.gif', fit: BoxFit.cover)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
}

class PantallaEleccion extends StatefulWidget {
  final List<String> datos;
  final String opcion;
  final String pasajeros;
  final String distincionPasajeros;
  final String pasajerosAgregados;
  final List<List<String>> suplemento;
  final List<String> nomHabitaciones;
  final String idPaquete;
  final String habContratada;

  const PantallaEleccion({
    super.key,
    required this.datos,
    required this.opcion,
    required this.pasajeros,
    required this.distincionPasajeros,
    required this.suplemento,
    required this.nomHabitaciones,
    required this.pasajerosAgregados,
    required this.idPaquete,
    required this.habContratada,
  });

  @override
  State<PantallaEleccion> createState() => _PantallaEleccion();
}

class _PantallaEleccion extends State<PantallaEleccion> {
  String tC = '';
  bool isLoading = false;
  int? numeroGenerado;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
    /*CircleAvatar(
                radius: 45 / 2,
                backgroundImage: auth.isLoggedIn
                    ? ((auth.fotoPerfilRS != '')
                        ? NetworkImage(auth.fotoPerfilRS)
                        : (auth.userID != '')
                            ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                            : AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),*/
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                        'N. de pasajeros actualmente',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 5),
                      Text('${widget.datos[2]} pasajeros'),
                      Text('Habitacion ${widget.habContratada}'),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 20),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            if (widget.opcion == '1')
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Lo siento, este paquete ya no cuenta con más lugares disponibles.',
                                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 20),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    '¿Quieres que revisemos alguna fecha en la que puedan viajar ${widget.pasajeros} pasajeros?',
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 30),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () async {
                                          if (_isNavigating) return;
                                          setState(() {
                                            _isNavigating = true;
                                          });
                                          try {
                                            final response = await Calendario().calendario(auth.token, widget.datos[3]);
                                            final calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, widget.datos[3]);
                                            print(response);
                                            List<String> solo = [];
                                            List<List<String>> vuelos = [];
                                            final Map<DateTime, String> _copia = {};
                                            final fechaReferencia = DateTime.parse(widget.datos[1]);
                                            for (var element in response) {
                                              DateTime fecha = DateTime.parse(element[0]);
                                              if (fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month)) {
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
                                            }
                                            final fechasFiltradas = calendario.where((element) {
                                              final fecha = DateTime.parse(element[0]);

                                              // Condición: mismo año/mes o posteriores
                                              return fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month);
                                            }).toList();
                                            print(vuelos);
                                            print(calendario);
                                            print('Esto es WidgetPaquete${widget.idPaquete}');

                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => CambiarFecha(vuelos: vuelos, listaCalendario: fechasFiltradas, datos: widget.datos, idPaquete: widget.idPaquete),
                                              ),
                                            );
                                          } finally {
                                            if (mounted) {
                                              setState(() {
                                                _isNavigating = false;
                                              });
                                            }
                                          }
                                        },
                                        child: Text(
                                          'Ver fechas',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                                        ),
                                      ),
                                      ElevatedButton(
                                        child: Text(
                                          '  Cancelar ',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            if (widget.opcion == '2')
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    '!Felicidades!',
                                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 25),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 50),
                                  Text(
                                    'Hemos encontrado disponibilidad.',
                                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 50),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () async {
                                          if (_isNavigating) return;
                                          setState(() {
                                            isLoading = true;
                                            _isNavigating = true;
                                          });
                                          try {
                                            List<Map<String, dynamic>> suplementoFinal = [];
                                            Map<String, dynamic> solicitud = {};
                                            Map<String, dynamic> solicitudes = {};
                                            List<String> partes = widget.distincionPasajeros.split(" ");
                                            int adultos = int.parse(partes[0]);
                                            int menores = int.parse(partes[2]);
                                            int infantes = int.parse(partes[4]);
                                            for (var hab in widget.suplemento) {
                                              print('Procesando hab: $hab');

                                              if (hab.length >= 2) {
                                                final idObjeto = hab[0].toString().trim();
                                                final cantidadStr = hab[1].toString().trim();

                                                try {
                                                  final cantidad = int.parse(cantidadStr);
                                                  suplementoFinal.add({"IdExtraPaqueteProveedor": idObjeto, "Cantidad": cantidad});
                                                  print('Agregado desde lSuplementoHab: $idObjeto, $cantidad');
                                                } catch (e) {
                                                  print('Error al parsear cantidad en lSuplementoHab: $cantidadStr');
                                                }
                                              } else {
                                                print('hab no tiene dos elementos: $hab');
                                              }
                                            }
                                            final response2 = await CostoHabitacion().costohabitacion(auth.token, widget.datos[3]);
                                            print('Esto es reponse2 $response2');
                                            String? idExtras;
                                            if (menores > 0) {
                                              final encontrados = response2.where((item) => item[0] == "Menor e infante");
                                              if (encontrados.isEmpty) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text("No se pueden agregar Menores a este viaje"),
                                                  ),
                                                );
                                              } else {
                                                idExtras = encontrados.first[5].toString();
                                                print("idExtra: $idExtras");
                                              }
                                              suplementoFinal.add({"IdExtraPaqueteProveedor": idExtras, "Cantidad": menores});
                                            }
                                            String? idExtra;
                                            if (infantes > 0) {
                                              final encontrados = response2.where((item) => item[0] == "Infante");
                                              if (encontrados.isEmpty) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text("No se pueden agregar infantes a este viaje"),
                                                  ),
                                                );
                                              } else {
                                                idExtra = encontrados.first[5].toString();
                                                print("idExtra: $idExtra");
                                              }
                                              suplementoFinal.add({"IdExtraPaqueteProveedor": idExtra, "Cantidad": infantes});
                                            }
                                            print(suplementoFinal);
                                            List<String> datosPlan = [];
                                            List<String> infoPlan = [];
                                            List<List<String>> infoList = [];
                                            List<List<String>> planpagoList = [];
                                            String numeroPagos = '';
                                            final plan = await PlanPagosG().planpagos(auth.token, int.parse(widget.datos[7]));
                                            for (var item in plan) {
                                              datosPlan = [];
                                              datosPlan.add(item['CatTipoPago']['IdCatTipoPago'].toString());
                                              numeroPagos = item['NumeroPagos'].toString();
                                              planpagoList.add(List.from(datosPlan));
                                            }
                                            List<int> valores = planpagoList.map((e) => int.parse(e.first.toString())).toList();
                                            Set<int> unicos = valores.toSet();
                                            if (unicos.length == 1 && unicos.contains(1)) {
                                              print("Todos son 1");
                                              print(auth.token);
                                              solicitud = {"IdBanco": 0, "NumeroPagos": 0, "Porcentaje": 0};
                                              final cambio = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitud);

                                              for (var i = 0; i < cambio.length; i++) {
                                                var items = cambio[i];
                                                DateTime fecha = DateTime.parse(items['FechaLimitePago']);
                                                String fechaSalidass = DateFormat('MMMM', 'es_ES').format(fecha);

                                                infoPlan = [];
                                                infoPlan.add(items['FechaLimitePago']);
                                                infoPlan.add((i + 1).toString());
                                                infoPlan.add(items['Monto'].toString());
                                                infoPlan.add(items['MontoFaltante'].toString());
                                                infoPlan.add(fechaSalidass);
                                                infoPlan.add(items['Moneda']['id_moneda'].toString());
                                                infoPlan.add(items['Moneda']['Clave'].toString());
                                                infoPlan.add(items['Pagado'].toString());
                                                infoPlan.add(items['Urgente'].toString());

                                                infoList.add(List.from(infoPlan));
                                              }

                                              //final response = await FormaAhorro().formaahorro(auth.token, double.parse(precio), widget.datos[1].toString());
                                              //print(response);
                                              print(infoList);
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => NuevoPlanPagos(
                                                    opcion: '1',
                                                    tituloPlan: 'Cuotas',
                                                    fechaSalida: widget.datos[1].toString(),
                                                    michaMicha: [],
                                                    listado: infoList,
                                                    credito: [],
                                                    creditCard: [],
                                                    datos: widget.datos,
                                                    opcionPantalla: '1',
                                                    banco: solicitud,
                                                    tipoCambio: tC,
                                                    pasajeros: widget.pasajeros,
                                                    nomHabitaciones: widget.nomHabitaciones,
                                                    pasajerosAgregados: widget.pasajerosAgregados,
                                                    prueba: [],
                                                    pasajerosTexto: widget.distincionPasajeros,
                                                    suplemento: suplementoFinal,
                                                    datosPantallaPaquete: [],
                                                    idPaquete: widget.idPaquete,
                                                    contenidoPaquete: [],
                                                  ),
                                                ),
                                              );
                                            } else if (unicos.length == 1 && unicos.contains(2)) {
                                              print("Todos son 2");
                                              print(auth.token);
                                              List<String> planPagos = [];
                                              solicitud = {"IdBanco": 1, "NumeroPagos": int.parse(numeroPagos), "Porcentaje": 100};
                                              final cambio = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitud);
                                              for (var org in cambio) {
                                                if (org['IdPlanPago'] != 0) {
                                                  planPagos = [];
                                                  planPagos.add(numeroPagos);
                                                  planPagos.add(org['Monto'].toString());
                                                  planPagos.add(org['MontoFaltante'].toString());
                                                  planPagos.add(org['Pagado'].toString());
                                                  planPagos.add(org['Urgente'].toString());
                                                  planPagos.add(org['FechaLimitePago'].toString());
                                                  planPagos.add(org['Moneda']['Clave'].toString());
                                                  planPagos.add(org['Moneda']['id_moneda'].toString());
                                                }
                                              }
                                              print(cambio);
                                              print(planPagos);
                                              //print(widget.datos);
                                              List<int> numPagoss = [3, 6, 12];
                                              List<String> mesesPagos = [];
                                              List<List<String>> mesePlan = [];
                                              for (var index in numPagoss) {
                                                solicitudes = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 100};
                                                final cambioMeses = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitudes);
                                                for (var mesess in cambioMeses) {
                                                  if (mesess['IdPlanPago'] == 0) {
                                                    mesesPagos = [];
                                                    mesesPagos.add(index.toString());
                                                    mesesPagos.add(mesess['Monto'].toString());
                                                    mesesPagos.add(mesess['MontoFaltante'].toString());
                                                    mesesPagos.add(mesess['Pagado'].toString());
                                                    mesesPagos.add(mesess['Urgente'].toString());
                                                    mesesPagos.add(mesess['FechaLimitePago'].toString());
                                                    mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                                    mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                                    mesePlan.add(List.from(mesesPagos));
                                                  }
                                                }
                                              }
                                              print(mesePlan);
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => NuevoPlanPagos(
                                                    opcion: '2',
                                                    tituloPlan: 'Meses Diferidos',
                                                    fechaSalida: widget.datos[1].toString(),
                                                    michaMicha: [],
                                                    listado: [],
                                                    credito: mesePlan,
                                                    creditCard: [],
                                                    datos: widget.datos,
                                                    opcionPantalla: '1',
                                                    banco: solicitud,
                                                    tipoCambio: tC,
                                                    pasajeros: widget.pasajeros,
                                                    nomHabitaciones: widget.nomHabitaciones,
                                                    pasajerosAgregados: widget.pasajerosAgregados,
                                                    prueba: planPagos,
                                                    pasajerosTexto: widget.distincionPasajeros,
                                                    suplemento: suplementoFinal,
                                                    datosPantallaPaquete: [],
                                                    idPaquete: widget.idPaquete,
                                                    contenidoPaquete: [],
                                                  ),
                                                ),
                                              );
                                            } else {
                                              print("Hay mezcla de 1 y 2");
                                              print(auth.token);
                                              List<int> numPagoss = [3, 6, 12];
                                              List<String> hibrido = [];
                                              List<List<String>> hybrid = [];
                                              List<String> mesesPagos = [];
                                              List<List<String>> mesePlan = [];
                                              String sobreTasas = '';
                                              final credito = await FormaCredito().formacredito(auth.token, widget.datos[3], double.parse(widget.datos[4]), 1, widget.datos[1].toString());
                                              final solicituddd = {"IdBanco": 1, "NumeroPagos": 12, "Porcentaje": 50};
                                              final ressss = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicituddd);
                                              print('Esto es ress: $ressss');

                                              for (var index in numPagoss) {
                                                solicitud = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 50};
                                                final cambio = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitud);
                                                for (var hib in cambio) {
                                                  hibrido = [];
                                                  hibrido.add(index.toString());
                                                  hibrido.add(hib['CatTipoPago']['IdCatTipoPago'].toString());
                                                  hibrido.add(hib['Monto'].toString());
                                                  hibrido.add(hib['MontoFaltante'].toString());
                                                  hibrido.add(hib['Pagado'].toString());
                                                  hibrido.add(hib['Urgente'].toString());
                                                  hibrido.add(hib['FechaLimitePago'].toString());
                                                  hibrido.add(hib['Moneda']['Clave'].toString());
                                                  hibrido.add(hib['Moneda']['id_moneda'].toString());
                                                  hibrido.add(hib['IdPlanPago'].toString());
                                                  hybrid.add(List.from(hibrido));
                                                }
                                              }

                                              for (var index in numPagoss) {
                                                var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                                if (fila.isNotEmpty) {
                                                  sobreTasas = fila[5].toString();
                                                } else {
                                                  print("No se encontró coincidencia");
                                                }
                                                solicitudes = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 50};
                                                final cambioss = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitudes);
                                                for (var mesess in cambioss) {
                                                  if (mesess['CatTipoPago']['IdCatTipoPago'] == 2) {
                                                    mesesPagos = [];
                                                    mesesPagos.add(index.toString());
                                                    mesesPagos.add(mesess['Monto'].toString());
                                                    mesesPagos.add(mesess['MontoFaltante'].toString());
                                                    mesesPagos.add(mesess['Pagado'].toString());
                                                    mesesPagos.add(mesess['Urgente'].toString());
                                                    mesesPagos.add(mesess['FechaLimitePago'].toString());
                                                    mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                                    mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                                    mesesPagos.add(sobreTasas.toString());
                                                    mesePlan.add(List.from(mesesPagos));
                                                  }
                                                }
                                              }
                                              //print(hybrid);
                                              //print(mesePlan);
                                              //final response = await FormaCredito().formacredito(auth.token, 3356.04, 1, widget.datos[1].toString());
                                              //DateTime fecha = DateTime.parse(widget.datos[1].toString());
                                              //String fechaSalida = DateFormat('MMddyyyy', 'es_ES').format(fecha);
                                              //final cie = await ObtenerCIE().obtenercie(auth.token, fechaSalida);
                                              //final response2 = await FormaHibrida().formahibrida(auth.token, 3356.04, widget.datos[1].toString(), 1, cie);
                                              //print(response);
                                              //print(response2);

                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => NuevoPlanPagos(
                                                    opcion: '3',
                                                    tituloPlan: 'Plan Mix',
                                                    fechaSalida: widget.datos[1].toString(),
                                                    michaMicha: hybrid,
                                                    listado: [],
                                                    credito: [],
                                                    creditCard: mesePlan,
                                                    datos: widget.datos,
                                                    opcionPantalla: '1',
                                                    banco: solicitud,
                                                    tipoCambio: tC,
                                                    pasajeros: widget.pasajeros,
                                                    nomHabitaciones: widget.nomHabitaciones,
                                                    pasajerosAgregados: widget.pasajerosAgregados,
                                                    prueba: [],
                                                    pasajerosTexto: widget.distincionPasajeros,
                                                    suplemento: suplementoFinal,
                                                    datosPantallaPaquete: [],
                                                    idPaquete: widget.idPaquete,
                                                    contenidoPaquete: [],
                                                  ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (kDebugMode) {
                                              print("Error: $e");
                                            }
                                          } finally {
                                            if (mounted) {
                                              setState(() {
                                                isLoading = false;
                                                _isNavigating = false;
                                              });
                                            }
                                          }
                                        },
                                        child: Text(
                                          'Continuar',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                                        ),
                                      ),
                                      SizedBox(height: 15),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFFF8027),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                        },
                                        child: Text(
                                          ' Cancelar ',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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

class CambiarFecha extends StatefulWidget {
  final List<List<String>> vuelos;
  final List<List<String>> listaCalendario;
  final List<String> datos;
  final String idPaquete;

  const CambiarFecha({super.key, required this.vuelos, required this.listaCalendario, required this.datos, required this.idPaquete});

  @override
  State<CambiarFecha> createState() => _CambiarFecha();
}

class _CambiarFecha extends State<CambiarFecha> {
  String tC = '';
  DateTime? _selectedDay;
  late final List<DateTime> fechasOriginales;
  late final List<DateTime> mesesUnicos;
  late final PageController _pageController;
  int _paginaActual = 0;
  late int mesActual;
  late int anioActual;
  List<dynamic> datosEnviados = [];
  String dis = '';

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
    mesActual = 01;
    anioActual = 2026;
    fechasOriginales = widget.listaCalendario.map((item) => DateTime.parse(item[0])).toList();
    _pageController = PageController(initialPage: _paginaActual);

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
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
    });
  }

  bool _esFechaValida(DateTime day) {
    return fechasOriginales.any((f) => f.year == day.year && f.month == day.month && f.day == day.day);
  }

  String? obtenerDatoDeVueloParaDia(DateTime day) {
    for (var vuelo in widget.vuelos) {
      if (vuelo.length > 2) {
        final fechaVuelo = DateTime.tryParse(vuelo[0]);
        if (fechaVuelo != null && fechaVuelo.year == day.year && fechaVuelo.month == day.month && fechaVuelo.day == day.day) {
          return vuelo[2]; // Devuelve el dato que quieres mostrar
        }
      }
    }
    return null; // No hay dato para ese día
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
    print('Mes actual: $mesActual');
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

        print('Mes actual en retroceso: $mesActual');
      }
    }
  }

  Future<Map<String, String>> cargarCiudadesIATA() async {
    final String contenido = await rootBundle.loadString('assets/ciudades_iata_ampliado.json');
    final List<dynamic> datos = jsonDecode(contenido);
    return {for (var item in datos) item['ciudad'].toString().toLowerCase(): item['codigo_iata'].toString().toUpperCase()};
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Fecha de salida actual',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 10),
                      Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 20),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '2. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Selecciona tu nueva fecha',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      IconButton(
                        onPressed: _paginaActual > 0
                            //(mesActual < int.parse(mes) && int.parse(anio) <= anioActual) ?
                            ? () async {
                                //vuelos.clear();
                                /*
                    String fechas = DateFormat('yyyy-MM', 'es_ES').format(DateTime(anioActual, mesActual));
                    final response = await CalendarioCoti().calendario(auth.token, widget.idClave, fechas);

                    for (var element in response) {
                      DateTime fechass = DateTime.parse(element[0]);
                      String dia = DateFormat('d', 'es_ES').format(fechass);
                      String mes = DateFormat('MM', 'es_ES').format(fechass);
                      String anio = DateFormat('yyyy', 'es_ES').format(fechass);
                      fecha[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] =
                      '\$${element[5]} USD'
                          '${element[2]}';
                    }
                    */
                                retrocederMes();
                                _pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                                setState(() {
                                  //idSumplementoYPrecio();
                                });
                              }
                            : null,
                        icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                      ),
                      Container(
                        //decoration: BoxDecoration(color: Color(0xFFFF8027), borderRadius: BorderRadius.circular(15)),
                        padding: EdgeInsets.symmetric(horizontal: 15),
                        child: Text(
                          //'${DateFormat('MMMM', 'es_ES').format(DateTime(int.parse(mesesUnicos[_paginaActual].toString())))} $anioActual',
                          _paginaActual < mesesUnicos.length ? 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual])}' : 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual - 1])}',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(
                        onPressed: _paginaActual < mesesUnicos.length
                            ? () async {
                                /*
                    print('Se imprime la variable mesActual: $mesActual');
                    String fechas = DateFormat('yyyy-MM', 'es_ES').format(DateTime(anioActual, mesActual));
                    final response = await CalendarioCoti().calendario(auth.token, widget.idClave, fechas);
                    print(response);
                    for (var element in response) {
                      DateTime fechass = DateTime.parse(element[0]);
                      String dia = DateFormat('d', 'es_ES').format(fechass);
                      String mes = DateFormat('MM', 'es_ES').format(fechass);
                      String anio = DateFormat('yyyy', 'es_ES').format(fechass);
                      fecha[DateTime.utc(int.parse(anio), int.parse(mes), int.parse(dia))] =
                      '\$${element[5]} USD'
                          '${element[2]}';
                    }
                    */
                                avanzarMes();
                                _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                                setState(() {
                                  //idSumplementoYPrecio();
                                });
                              }
                            : null,
                        icon: Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    height: 260,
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
                          rowHeight: 40,
                          calendarStyle: CalendarStyle(
                            cellMargin: EdgeInsets.zero,
                            cellPadding: EdgeInsets.zero,
                            selectedDecoration: BoxDecoration(),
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
                          onDaySelected: (selectedDay, focusedDay) async {
                            print('Esta es la fecha seleccionada: ${selectedDay.toString()}');
                            //print(vuelos);
                            //DateTime fechaSeleccionada =

                            List<String>? buscarVueloPorFecha(List<List<String>> listaVuelos, DateTime fecha) {
                              for (var vuelo in listaVuelos) {
                                DateTime fechaVuelo = DateTime.parse(vuelo[0]);

                                if (fechaVuelo.year == fecha.year && fechaVuelo.month == fecha.month && fechaVuelo.day == fecha.day) {
                                  return vuelo;
                                }
                              }
                              return null;
                            }

                            setState(() {
                              _selectedDay = selectedDay;
                            });

                            final vueloEncontrado = buscarVueloPorFecha(widget.vuelos, selectedDay);

                            if (vueloEncontrado != null) {
                              print("Vuelo encontrado: $vueloEncontrado");
                              print("Precio: ${vueloEncontrado[5]}");
                              dis = vueloEncontrado[2];
                              print(dis);
                              //disPorFecha = int.parse(vueloEncontrado[2]);

                              datosEnviados = [
                                vueloEncontrado[2], //disponibilidadPorFecha[_selectedDay],
                                vueloEncontrado[5], //totalPrecio[_selectedDay],
                                selectedDay,
                                vueloEncontrado[6], //idSuplemento[_selectedDay],
                                widget.datos[3],
                                widget.datos[4],
                                vueloEncontrado[3], //disponibilidadLugares[_selectedDay],
                                vueloEncontrado[4], //totalLugares[_selectedDay],
                              ];
                              final provedor = await ProvedorVuelo().provedorvuelo(auth.token, widget.datos[3]);
                              final boletos = await IncluyePaquete().incluyepaquete(token, int.parse(widget.idPaquete));
                              final incluyeHtml = boletos['Incluye'] as String;
                              final exp = RegExp(r'<li>(.*?)</li>', caseSensitive: false);
                              final match = exp.firstMatch(incluyeHtml);
                              String? primerLi = '';
                              if (match != null) {
                                primerLi = match.group(1);
                                print(primerLi);
                              } else {
                                print('No se encontró ningún <li>');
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

                                    print("Ciudad origen: $orgg");
                                    print("Ciudad destino: $ddess");

                                    Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                                    String? iataOrigen = mapaCiudades[orgg.toLowerCase()];
                                    String? iataDestino = mapaCiudades[ddess.toLowerCase()];

                                    if (iataOrigen != null && iataDestino != null) {
                                      origenes = '$iataOrigen - $iataDestino';
                                      destinos = '$iataDestino - $iataOrigen';
                                      print("✅ Código IATA Origen: $iataOrigen");
                                      print("✅ Código IATA Destino: $iataDestino");
                                    } else {
                                      print("❌ No se encontró alguna ciudad en el archivo.");
                                    }
                                  }
                                } else {
                                  String primerOrigen = ciu.first[0]; // México
                                  String primerDestino = ciu.first[1]; // Bogotá

                                  String ultimoOrigen = ciu.last[0]; // Bogotá
                                  String ultimoDestino = ciu.last[1]; // México

                                  print("🛫 IDA: $primerOrigen - $primerDestino");
                                  print("🛬 VUELTA: $ultimoOrigen - $ultimoDestino");

                                  Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                                  String? iataOrigen = mapaCiudades[primerOrigen.toLowerCase()];
                                  String? iataDestino = mapaCiudades[primerDestino.toLowerCase()];
                                  String? iataVueltaOrigen = mapaCiudades[ultimoOrigen.toLowerCase()];
                                  String? iataVueltaDestino = mapaCiudades[ultimoDestino.toLowerCase()];

                                  if (iataOrigen != null && iataDestino != null && iataVueltaOrigen != null && iataVueltaDestino != null) {
                                    origenes = '$iataOrigen - $iataDestino';
                                    destinos = '$iataVueltaOrigen - $iataVueltaDestino';

                                    print("✅ Origen IATA ida: $origenes");
                                    print("✅ Origen IATA regreso: $destinos");
                                  } else {
                                    print("❌ No se encontraron todas las ciudades en el mapa.");
                                  }
                                  /*
                          for (var par in ciu) {
                            print(par);
                          }
                          */
                                }
                                return {'origenes': origenes, 'destinos': destinos};
                              }

                              final codigos = await obtenerCodigosIATA(ciu);
                              String destinos = codigos['origenes']!;
                              String origenes = codigos['destinos']!;

                              print('Estos son los origenes $origenes');
                              print('Estos son los destinos $destinos');

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => NuevaFecha(
                                    origen: origenes,
                                    destino: destinos,
                                    fecha: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2]),
                                    fechaRegreso: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2].add(Duration(days: 8))),
                                    provedor: (provedor.length > 2 && provedor[2].isNotEmpty) ? int.parse(provedor[2]) : 0,
                                    datosEnviados: datosEnviados,
                                    datos: widget.datos,
                                    idPaquete: widget.idPaquete,
                                  ),
                                ),
                              );
                            } else {
                              print("No se encontró vuelo para esa fecha");
                            }
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Column(
                          children: <Widget>[
                            Container(
                              height: 5, // Grosor
                              width: 50, // Largo de la línea
                              color: Colors.green, // Color
                            ),
                            SizedBox(height: 10),
                            Text('Plazas\ndisponibles', textAlign: TextAlign.center),
                          ],
                        ),
                        Column(
                          children: <Widget>[
                            Container(
                              height: 5, // Grosor
                              width: 50, // Largo de la línea
                              color: Colors.orange, // Color
                            ),
                            SizedBox(height: 10),
                            Text('Plazas\nlimitadas', textAlign: TextAlign.center),
                          ],
                        ),
                        Column(
                          children: <Widget>[
                            Container(
                              height: 5, // Grosor
                              width: 50, // Largo de la línea
                              color: Colors.red, // Color
                            ),
                            SizedBox(height: 10),
                            Text('Últimas\nplazas', textAlign: TextAlign.center),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(children: [Image.asset('assets/images/soldout.png', height: 30, width: 30), Text('Agotado')]),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      /*bottomNavigationBar: Container(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.only(left: 20, bottom: 30, right: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: (_selectedDay != null && dis != '1')
                    ? () async {
                        final provedor = await ProvedorVuelo().provedorvuelo(auth.token, widget.datos[3]);
                        final boletos = await IncluyePaquete().incluyepaquete(token, int.parse(widget.idPaquete));
                        final incluyeHtml = boletos['Incluye'] as String;
                        final exp = RegExp(r'<li>(.*?)</li>', caseSensitive: false);
                        final match = exp.firstMatch(incluyeHtml);
                        String? primerLi = '';
                        if (match != null) {
                          primerLi = match.group(1);
                          print(primerLi);
                        } else {
                          print('No se encontró ningún <li>');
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

                              print("Ciudad origen: $orgg");
                              print("Ciudad destino: $ddess");

                              Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                              String? iataOrigen = mapaCiudades[orgg.toLowerCase()];
                              String? iataDestino = mapaCiudades[ddess.toLowerCase()];

                              if (iataOrigen != null && iataDestino != null) {
                                origenes = '$iataOrigen - $iataDestino';
                                destinos = '$iataDestino - $iataOrigen';
                                print("✅ Código IATA Origen: $iataOrigen");
                                print("✅ Código IATA Destino: $iataDestino");
                              } else {
                                print("❌ No se encontró alguna ciudad en el archivo.");
                              }
                            }
                          } else {
                            String primerOrigen = ciu.first[0]; // México
                            String primerDestino = ciu.first[1]; // Bogotá

                            String ultimoOrigen = ciu.last[0]; // Bogotá
                            String ultimoDestino = ciu.last[1]; // México

                            print("🛫 IDA: $primerOrigen - $primerDestino");
                            print("🛬 VUELTA: $ultimoOrigen - $ultimoDestino");

                            Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                            String? iataOrigen = mapaCiudades[primerOrigen.toLowerCase()];
                            String? iataDestino = mapaCiudades[primerDestino.toLowerCase()];
                            String? iataVueltaOrigen = mapaCiudades[ultimoOrigen.toLowerCase()];
                            String? iataVueltaDestino = mapaCiudades[ultimoDestino.toLowerCase()];

                            if (iataOrigen != null && iataDestino != null && iataVueltaOrigen != null && iataVueltaDestino != null) {
                              origenes = '$iataOrigen - $iataDestino';
                              destinos = '$iataVueltaOrigen - $iataVueltaDestino';

                              print("✅ Origen IATA ida: $origenes");
                              print("✅ Origen IATA regreso: $destinos");
                            } else {
                              print("❌ No se encontraron todas las ciudades en el mapa.");
                            }
                            /*
                          for (var par in ciu) {
                            print(par);
                          }
                          */
                          }
                          return {'origenes': origenes, 'destinos': destinos};
                        }

                        final codigos = await obtenerCodigosIATA(ciu);
                        String destinos = codigos['origenes']!;
                        String origenes = codigos['destinos']!;

                        print('Estos son los origenes $origenes');
                        print('Estos son los destinos $destinos');

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NuevaFecha(
                              origen: origenes,
                              destino: destinos,
                              fecha: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2]),
                              fechaRegreso: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2].add(Duration(days: 8))),
                              provedor: (provedor.length > 2 && provedor[2].isNotEmpty) ? int.parse(provedor[2]) : 0,
                              datosEnviados: datosEnviados,
                              datos: widget.datos,
                              idPaquete: widget.idPaquete,
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Continuar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      */
    );
  }
}

class NuevaFecha extends StatefulWidget {
  final String origen;
  final String destino;
  final String fecha;
  final String fechaRegreso;
  final String idPaquete;
  final int provedor;
  final List<dynamic> datosEnviados;
  final List<String> datos;

  const NuevaFecha({super.key, required this.datosEnviados, required this.origen, required this.destino, required this.fecha, required this.fechaRegreso, required this.provedor, required this.datos, required this.idPaquete});

  @override
  State<NuevaFecha> createState() => _NuevaFecha();
}

class _NuevaFecha extends State<NuevaFecha> {
  String tC = '';
  List<List<String>> titulos = [
    ['Información del vuelo'],
    ['Información del grupo'],
  ];
  late PageController _pageControllerDetalles;
  late int initialPageDetalles;
  late int currentPageDetalles;
  bool isLoading = false;
  bool _isNavigating = false;
  int? numeroGenerado;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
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

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                    ? ((auth.fotoPerfilRS != '')
                        ? NetworkImage(auth.fotoPerfilRS)
                        : (auth.userID != '')
                            ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                            : AssetImage('assets/images/avatar.png'))
                    : AssetImage('assets/images/avatar.png'),
                backgroundColor: Colors.transparent,
              ),*/
              onPressed: () {
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Fecha de salida actual',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 10),
                      Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 15),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '3. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Confirma tu nueva fecha',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    children: <Widget>[
                      _informacionVuelo(),
                      SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Elegir otra fecha'),
                          ),
                          SizedBox(width: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: EdgeInsets.symmetric(horizontal: 40),
                            ),
                            onPressed: widget.datosEnviados[0] != '1'
                                ? () async {
                                    if (_isNavigating) return;
                                    setState(() {
                                      isLoading = true;
                                      _isNavigating = false;
                                    });
                                    try {
                                      List<String> datosPlan = [];
                                      List<String> infoPlan = [];
                                      List<List<String>> infoList = [];
                                      List<List<String>> planpagoList = [];
                                      Map<String, dynamic> solicitud = {};
                                      Map<String, dynamic> solicitudes = {};
                                      String numeroPagos = '';
                                      final plan = await PlanPagosG().planpagos(auth.token, int.parse(widget.datos[7]));
                                      for (var item in plan) {
                                        datosPlan = [];
                                        datosPlan.add(item['CatTipoPago']['IdCatTipoPago'].toString());
                                        numeroPagos = item['NumeroPagos'].toString();
                                        planpagoList.add(List.from(datosPlan));
                                      }

                                      List<int> valores = planpagoList.map((e) => int.parse(e.first.toString())).toList();
                                      Set<int> unicos = valores.toSet();

                                      if (unicos.length == 1 && unicos.contains(1)) {
                                        print("Todos son 1");
                                        print(auth.token);
                                        solicitud = {"IdBanco": 0, "NumeroPagos": 0, "Porcentaje": 0};
                                        //final cambio = await CambioPlanPagosPasajeros().cambioplanpagospasajeros(auth.token, widget.datos[5].toString(), adultos, menores, infantes, suplementoFinal, solicitud);
                                        final cambio = await CambioPlanPagosFecha().cambioplanpagosfecha(auth.token, widget.datos[5].toString(), widget.datosEnviados[2].toString(), solicitud);
                                        print(cambio);
                                        for (var i = 0; i < cambio.length; i++) {
                                          var items = cambio[i];
                                          DateTime fecha = DateTime.parse(items['FechaLimitePago']);
                                          String fechaSalidass = DateFormat('MMMM', 'es_ES').format(fecha);

                                          infoPlan = [];
                                          infoPlan.add(items['FechaLimitePago']);
                                          infoPlan.add((i + 1).toString());
                                          infoPlan.add(items['Monto'].toString());
                                          infoPlan.add(items['MontoFaltante'].toString());
                                          infoPlan.add(fechaSalidass);
                                          infoPlan.add(items['Moneda']['id_moneda'].toString());
                                          infoPlan.add(items['Moneda']['Clave'].toString());
                                          infoPlan.add(items['Pagado'].toString());
                                          infoPlan.add(items['Urgente'].toString());

                                          infoList.add(List.from(infoPlan));
                                        }
                                        print(infoList);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => NuevoPlanPagos(
                                              opcion: '1',
                                              tituloPlan: 'Cuotas',
                                              fechaSalida: widget.datosEnviados[2].toString(),
                                              michaMicha: [],
                                              listado: infoList,
                                              credito: [],
                                              creditCard: [],
                                              datos: widget.datos,
                                              opcionPantalla: '2',
                                              banco: solicitud,
                                              tipoCambio: tC,
                                              pasajeros: '',
                                              nomHabitaciones: [],
                                              pasajerosAgregados: '',
                                              prueba: [],
                                              pasajerosTexto: '',
                                              suplemento: [],
                                              datosPantallaPaquete: [],
                                              idPaquete: widget.idPaquete,
                                              contenidoPaquete: [],
                                            ),
                                          ),
                                        );
                                      } else if (unicos.length == 1 && unicos.contains(2)) {
                                        print("Todos son 2");
                                        print(auth.token);
                                        List<String> planPagos = [];
                                        solicitud = {"IdBanco": 1, "NumeroPagos": int.parse(numeroPagos), "Porcentaje": 100};
                                        final cambio = await CambioPlanPagosFecha().cambioplanpagosfecha(auth.token, widget.datos[5].toString(), widget.datosEnviados[2].toString(), solicitud);
                                        print(cambio);
                                        if (cambio.length == 1) {
                                          print('Hay un solo resultado');
                                          for (var org in cambio) {
                                            if (org['IdPlanPago'] != 0) {
                                              planPagos = [];
                                              planPagos.add(numeroPagos);
                                              planPagos.add(org['Monto'].toString());
                                              planPagos.add(org['MontoFaltante'].toString());
                                              planPagos.add(org['Pagado'].toString());
                                              planPagos.add(org['Urgente'].toString());
                                              planPagos.add(org['FechaLimitePago'].toString());
                                              planPagos.add(org['Moneda']['Clave'].toString());
                                              planPagos.add(org['Moneda']['id_moneda'].toString());
                                            }
                                          }
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => NuevoPlanPagos(
                                                opcion: '2',
                                                tituloPlan: 'Meses Diferidos',
                                                fechaSalida: widget.datosEnviados[2].toString(),
                                                michaMicha: [],
                                                listado: [],
                                                credito: [],
                                                creditCard: [],
                                                datos: widget.datos,
                                                opcionPantalla: '2',
                                                banco: solicitud,
                                                tipoCambio: tC,
                                                pasajeros: '',
                                                nomHabitaciones: [],
                                                pasajerosAgregados: '',
                                                prueba: planPagos,
                                                pasajerosTexto: '',
                                                suplemento: [],
                                                datosPantallaPaquete: [],
                                                idPaquete: widget.idPaquete,
                                                contenidoPaquete: [],
                                              ),
                                            ),
                                          );
                                        } else {
                                          print('Hay mas de 1 resultado');
                                          for (var org in cambio) {
                                            if (org['IdPlanPago'] != 0) {
                                              planPagos = [];
                                              planPagos.add(numeroPagos);
                                              planPagos.add(org['Monto'].toString());
                                              planPagos.add(org['MontoFaltante'].toString());
                                              planPagos.add(org['Pagado'].toString());
                                              planPagos.add(org['Urgente'].toString());
                                              planPagos.add(org['FechaLimitePago'].toString());
                                              planPagos.add(org['Moneda']['Clave'].toString());
                                              planPagos.add(org['Moneda']['id_moneda'].toString());
                                            }
                                          }
                                          List<int> numPagoss = [3, 6, 12];
                                          List<String> mesesPagos = [];
                                          List<List<String>> mesePlan = [];
                                          for (var index in numPagoss) {
                                            solicitudes = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 100};
                                            final cambioFecha = await CambioPlanPagosFecha().cambioplanpagosfecha(auth.token, widget.datos[5].toString(), widget.datosEnviados[2].toString(), solicitudes);
                                            bool hayCero = cambioFecha.any((mes) => mes['IdPlanPago'] == 0);

                                            for (var mesess in cambioFecha) {
                                              mesesPagos = [];
                                              mesesPagos.add(index.toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['MontoFaltante'].toString());
                                              mesesPagos.add(mesess['Pagado'].toString());
                                              mesesPagos.add(mesess['Urgente'].toString());
                                              mesesPagos.add(mesess['FechaLimitePago'].toString());
                                              mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                              mesesPagos.add(mesess['Moneda']['id_moneda'].toString());

                                              if (hayCero) {
                                                if (mesess['IdPlanPago'] == 0) {
                                                  mesePlan.add(List.from(mesesPagos));
                                                }
                                              } else {
                                                mesePlan.add(List.from(mesesPagos));
                                              }
                                            }
                                          }
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => NuevoPlanPagos(
                                                opcion: '2',
                                                tituloPlan: 'Meses Diferidos',
                                                fechaSalida: widget.datosEnviados[2].toString(),
                                                michaMicha: [],
                                                listado: [],
                                                credito: mesePlan,
                                                creditCard: [],
                                                datos: widget.datos,
                                                opcionPantalla: '2',
                                                banco: solicitud,
                                                tipoCambio: tC,
                                                pasajeros: '',
                                                nomHabitaciones: [],
                                                pasajerosAgregados: '',
                                                prueba: planPagos,
                                                pasajerosTexto: '',
                                                suplemento: [],
                                                datosPantallaPaquete: [],
                                                idPaquete: widget.idPaquete,
                                                contenidoPaquete: [],
                                              ),
                                            ),
                                          );
                                        }
                                        //print(cambio);
                                        print(planPagos);
                                        //print(widget.datos);

                                        //print('meses del PLan: $mesePlan');
                                      } else {
                                        print("Hay mezcla de 1 y 2");
                                        print(auth.token);
                                        print('Esto es Datos Enviados ${widget.datosEnviados}');
                                        print('Esto es Datos ${widget.datos}');
                                        List<int> numPagoss = [3, 6, 12];
                                        String sobreTasas = '';
                                        List<String> hibrido = [];
                                        List<List<String>> hybrid = [];
                                        List<String> mesesPagos = [];
                                        List<List<String>> mesePlan = [];
                                        /*
                                        print(widget.datos[3]);
                                        print(widget.datos[4]);
                                        final credito = await FormaCredito().formacredito(auth.token, widget.datos[3].toString(), double.parse(widget.datos[4]), 1, widget.datosEnviados[2].toString());
                                        for (var index in numPagoss) {
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasa = fila[5].toString();
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                        }
                                        print(sobreTasa);
                                        */
                                        final credito = await FormaCredito().formacredito(auth.token, widget.datos[3], double.parse(widget.datos[4]), 1, widget.datos[1].toString());
                                        for (var index in numPagoss) {
                                          solicitud = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 50};
                                          final cambio = await CambioPlanPagosFecha().cambioplanpagosfecha(auth.token, widget.datos[5].toString(), widget.datosEnviados[2].toString(), solicitud);
                                          for (var hib in cambio) {
                                            hibrido = [];
                                            hibrido.add(index.toString());
                                            hibrido.add(hib['CatTipoPago']['IdCatTipoPago'].toString());
                                            hibrido.add(hib['Monto'].toString());
                                            hibrido.add(hib['MontoFaltante'].toString());
                                            hibrido.add(hib['Pagado'].toString());
                                            hibrido.add(hib['Urgente'].toString());
                                            hibrido.add(hib['FechaLimitePago'].toString());
                                            hibrido.add(hib['Moneda']['Clave'].toString());
                                            hibrido.add(hib['Moneda']['id_moneda'].toString());
                                            hibrido.add(hib['IdPlanPago'].toString());
                                            hybrid.add(List.from(hibrido));
                                          }
                                        }

                                        for (var index in numPagoss) {
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasas = fila[5].toString();
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                          solicitudes = {"IdBanco": 1, "NumeroPagos": index, "Porcentaje": 50};
                                          final cambioss = await CambioPlanPagosFecha().cambioplanpagosfecha(auth.token, widget.datos[5].toString(), widget.datosEnviados[2].toString(), solicitudes);
                                          for (var mesess in cambioss) {
                                            if (mesess['CatTipoPago']['IdCatTipoPago'] == 2) {
                                              mesesPagos = [];
                                              mesesPagos.add(index.toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['MontoFaltante'].toString());
                                              mesesPagos.add(mesess['Pagado'].toString());
                                              mesesPagos.add(mesess['Urgente'].toString());
                                              mesesPagos.add(mesess['FechaLimitePago'].toString());
                                              mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                              mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                              mesesPagos.add(sobreTasas.toString());
                                              mesePlan.add(List.from(mesesPagos));
                                            }
                                          }
                                        }
                                        print(hybrid);
                                        print(mesePlan);

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => NuevoPlanPagos(
                                              opcion: '3',
                                              tituloPlan: 'Plan Mix',
                                              fechaSalida: widget.datosEnviados[2].toString(),
                                              michaMicha: hybrid,
                                              listado: [],
                                              credito: [],
                                              creditCard: mesePlan,
                                              datos: widget.datos,
                                              opcionPantalla: '2',
                                              banco: solicitud,
                                              tipoCambio: tC,
                                              pasajeros: '',
                                              nomHabitaciones: [],
                                              pasajerosAgregados: '',
                                              prueba: [],
                                              pasajerosTexto: '',
                                              suplemento: [],
                                              datosPantallaPaquete: [],
                                              idPaquete: widget.idPaquete,
                                              contenidoPaquete: [],
                                            ),
                                          ),
                                        );
                                      }
                                      print(widget.datos[5]);
                                      print(widget.datosEnviados[2].toString());
                                    } catch (e) {
                                      if (kDebugMode) {
                                        print("Error: $e");
                                      }
                                    } finally {
                                      setState(() {
                                        isLoading = false;
                                        _isNavigating = false;
                                      });
                                    }
                                  }
                                : null,
                            child: Text('Continuar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.white,
                      width: double.infinity,
                      height: double.infinity,
                      child: Center(child: Image.asset('assets/images/calculando.gif', fit: BoxFit.cover)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _informacionVuelo() {
    final auth = Provider.of<AuthProvider>(context);
    List<String> iconos = ['1comida', '3wifi', '4enchufe', '2maleta'];
    int lugaresVendidos = (int.parse(widget.datosEnviados[7]) - int.parse(widget.datosEnviados[6]));
    String monedaClave = 'USD';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 360,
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
                        if (realIndex == 0) ...[
                          Text('Aerolínea', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Image.network('https://service.dooddo.com/api/Supplier/${widget.provedor}/Logo', height: 70, fit: BoxFit.cover),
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
                          SizedBox(height: 20),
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
                                      ? (monedaClave == 'MXN')
                                          ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]))} MXN'
                                          : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]) * double.parse(tC))} MXN'
                                      : (monedaClave == 'MXN')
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

class CambiarPaquete extends StatefulWidget {
  final String idPaquete;
  final List<String> datos;
  final List<List<String>> paquetes;
  final List<String> continente;
  final String tC;
  const CambiarPaquete({super.key, required this.datos, required this.paquetes, required this.continente, required this.idPaquete, required this.tC});

  @override
  State<CambiarPaquete> createState() => _CambiarPaquete();
}

class _CambiarPaquete extends State<CambiarPaquete> {
  final ScrollController _scrollController = ScrollController();
  List<String> infoPaquete = [];
  String textoIncluye = '';
  String textoNoIncluye = '';
  List<String> contenidoPaquete = [];
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {});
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
            Navigator.pop(context);
            infoPaquete.clear();
            textoIncluye = '';
            textoNoIncluye = '';
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Paquete contratado',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 1),
                      Text(widget.continente[1]),
                      Text(widget.datos[0]),
                      Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 10),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '2. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Selecciona tu nuevo paquete',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Expanded(
              child: RawScrollbar(
                thumbVisibility: true,
                trackVisibility: true,
                controller: _scrollController,
                thumbColor: Colors.orange,
                trackColor: Colors.white,
                thickness: 6,
                radius: Radius.circular(10),
                child: Padding(
                  padding: EdgeInsets.only(right: 18),
                  child: GridView.count(
                    crossAxisCount: 2,
                    // 2 paquetes por fila
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.78,
                    children: widget.paquetes.map((detalle) {
                      return GestureDetector(
                        onTap: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            //print(detalle[2]);
                            //print(detalle[3]);
                            contenidoPaquete = detalle;
                            final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                            setState(() {
                              infoPaquete = [(detalle[2]), detalle[3], detalle[1]];
                              textoIncluye = response['Incluye'];
                              textoNoIncluye = response['NoIncluye'];
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaqueteSeleccionado(
                                  datos: widget.datos,
                                  infoPaquete: [(detalle[2]), detalle[3], detalle[1]],
                                  incluye: response['Incluye'],
                                  noIncluye: response['NoIncluye'],
                                  continente: widget.continente,
                                  contenidoPaquete: detalle,
                                  idPaquete: widget.idPaquete,
                                ),
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.all(Radius.circular(10)),
                              child: PackageImage(
                                url: 'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                width: 175,
                                height: 230,
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (detalle[16] != '0.0')
                                    Padding(
                                      padding: const EdgeInsets.only(right: 5),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                        child: Text(
                                          '${formatearNumero(detalle[16])}% de descuento',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                        ),
                                      ),
                                    ),
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 7, left: 5, right: 5),
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(detalle[2], style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${detalle[3]} días',
                                              style: const TextStyle(fontSize: 8.5, color: Color(0xFF7A7474), fontWeight: FontWeight.w600),
                                            ),
                                            Text(
                                              auth.isUSD
                                                  ? (detalle[7] == 'MXN')
                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(widget.tC))} MXN'
                                                  : (detalle[7] == 'MXN')
                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(widget.tC))} USD'
                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                              style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        /*
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                    child: Image.network(
                                      'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                      height: 129,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          height: 129,
                                          color: Colors.grey.shade300,
                                          child: const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 40)),
                                        );
                                      },
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          height: 129,
                                          color: Colors.grey.shade200,
                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                decoration: const BoxDecoration(color: Color(0XFFFF8027)),
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                child: Text(
                                  detalle[2],
                                  style: const TextStyle(fontSize: 10.6, fontWeight: FontWeight.w900),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10, top: 2.5),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${detalle[3]} días',
                                    style: const TextStyle(fontSize: 9, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.only(right: 10, bottom: 5),
                                child: Align(
                                  alignment: Alignment.bottomRight,
                                  child: Text(
                                    auth.isUSD
                                        ? (detalle[7] == 'MXN')
                                              ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                              : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                        : (detalle[7] == 'MXN')
                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        */
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      /*
      floatingActionButton: SizedBox(
        width: 200,
        height: 45,
        child: FloatingActionButton(
          backgroundColor: Color(0XFFFF8027),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          onPressed: infoPaquete.isNotEmpty
              ? () {
                  print(contenidoPaquete);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaqueteSeleccionado(
                        datos: widget.datos,
                        infoPaquete: infoPaquete,
                        incluye: textoIncluye,
                        noIncluye: textoNoIncluye,
                        continente: widget.continente,
                        contenidoPaquete: contenidoPaquete,
                        idPaquete: widget.idPaquete,
                      ),
                    ),
                  );
                }
              : null,
          child: Text("Continuar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      */
    );
  }
}

class PaqueteSeleccionado extends StatefulWidget {
  final List<String> datos;
  final List<String> infoPaquete;
  final List<String> continente;
  final List<String> contenidoPaquete;
  final String incluye;
  final String noIncluye;
  final String idPaquete;

  const PaqueteSeleccionado({super.key, required this.datos, required this.infoPaquete, required this.incluye, required this.noIncluye, required this.continente, required this.contenidoPaquete, required this.idPaquete});

  @override
  State<PaqueteSeleccionado> createState() => _PaqueteSeleccionado();
}

class _PaqueteSeleccionado extends State<PaqueteSeleccionado> {
  String tC = '';
  List<List<String>> titulos = [
    ['Incluye'],
    ['No Incluye'],
  ];
  late PageController _pageControllerDetalles;
  late int initialPageDetalles;
  late int currentPageDetalles;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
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

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
    final List<List<String>> descripcion = [
      [widget.incluye],
      [widget.noIncluye],
    ];
    print(widget.contenidoPaquete);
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
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: ListView(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    color: Color(0XFFB1DEF8),
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Paquete contratado',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                          ),
                          SizedBox(height: 1),
                          Text(widget.continente[1]),
                          Text(widget.datos[0]),
                          Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 20, left: 5, bottom: 10),
                  child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
                ),
                Row(
                  children: <Widget>[
                    Text.rich(
                      TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: '3. ',
                            style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                          ),
                          TextSpan(
                            text: ' Detalles del paquete',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(left: 30, top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(widget.infoPaquete[0], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      Text('${widget.infoPaquete[1]} días', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 250,
                      child: PageView.builder(
                        controller: _pageControllerDetalles,
                        itemBuilder: (context, index) {
                          final realIndex = index % titulos.length;
                          return LayoutBuilder(
                            builder: (context, constraints) {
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

                              return SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                  child: IntrinsicHeight(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            titulos[realIndex][0],
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                                          ),
                                          SizedBox(height: 10),
                                          RichText(
                                            textAlign: TextAlign.justify,
                                            text: TextSpan(
                                              children: agregarVinetas(descripcion[realIndex][0]),
                                              style: TextStyle(fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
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
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0XFFFF8027),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: EdgeInsets.symmetric(horizontal: 40),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text('Elegir otro'),
                    ),
                    SizedBox(width: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0XFFFF8027),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: EdgeInsets.symmetric(horizontal: 40),
                      ),
                      onPressed: () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          final response = await Calendario().calendario(auth.token, widget.infoPaquete[2]);
                          final calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, widget.infoPaquete[2]);
                          print(response);
                          List<String> solo = [];
                          List<List<String>> vuelos = [];
                          final Map<DateTime, String> _copia = {};
                          final fechaReferencia = DateTime.parse(widget.datos[1]);
                          for (var element in response) {
                            DateTime fecha = DateTime.parse(element[0]);
                            if (fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month)) {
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
                          }
                          final fechasFiltradas = calendario.where((element) {
                            final fecha = DateTime.parse(element[0]);
                            return fecha.year > fechaReferencia.year || (fecha.year == fechaReferencia.year && fecha.month >= fechaReferencia.month);
                          }).toList();
                          print(vuelos);
                          print(calendario);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PaqueteSeleccionadoFecha(vuelos: vuelos, listaCalendario: fechasFiltradas, datos: widget.datos, continente: widget.continente, contenidoPaquete: widget.contenidoPaquete, idPaquete: widget.idPaquete),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      },
                      child: Text('Continuar'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PaqueteSeleccionadoFecha extends StatefulWidget {
  final String idPaquete;
  final List<List<String>> vuelos;
  final List<List<String>> listaCalendario;
  final List<String> contenidoPaquete;
  final List<String> datos;
  final List<String> continente;

  const PaqueteSeleccionadoFecha({super.key, required this.vuelos, required this.listaCalendario, required this.datos, required this.continente, required this.contenidoPaquete, required this.idPaquete});

  @override
  State<PaqueteSeleccionadoFecha> createState() => _PaqueteSeleccionadoFecha();
}

class _PaqueteSeleccionadoFecha extends State<PaqueteSeleccionadoFecha> {
  String tC = '';
  DateTime? _selectedDay;
  late final List<DateTime> fechasOriginales;
  late final List<DateTime> mesesUnicos;
  late final PageController _pageController;
  int _paginaActual = 0;
  late int mesActual;
  late int anioActual;
  List<dynamic> datosEnviados = [];
  String dis = '';
  bool _isNavigating = false;
  @override
  void initState() {
    super.initState();
    tipoDeCambios();
    mesActual = 01;
    anioActual = 2026;
    fechasOriginales = widget.listaCalendario.map((item) => DateTime.parse(item[0])).toList();
    _pageController = PageController(initialPage: _paginaActual);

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
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
    });
  }

  bool _esFechaValida(DateTime day) {
    return fechasOriginales.any((f) => f.year == day.year && f.month == day.month && f.day == day.day);
  }

  String? obtenerDatoDeVueloParaDia(DateTime day) {
    for (var vuelo in widget.vuelos) {
      if (vuelo.length > 2) {
        final fechaVuelo = DateTime.tryParse(vuelo[0]);
        if (fechaVuelo != null && fechaVuelo.year == day.year && fechaVuelo.month == day.month && fechaVuelo.day == day.day) {
          return vuelo[2]; // Devuelve el dato que quieres mostrar
        }
      }
    }
    return null; // No hay dato para ese día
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
    print('Mes actual: $mesActual');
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

        print('Mes actual en retroceso: $mesActual');
      }
    }
  }

  Future<Map<String, String>> cargarCiudadesIATA() async {
    final String contenido = await rootBundle.loadString('assets/ciudades_iata_ampliado.json');
    final List<dynamic> datos = jsonDecode(contenido);

    // Convertimos a Map<String, String>
    return {for (var item in datos) item['ciudad'].toString().toLowerCase(): item['codigo_iata'].toString().toUpperCase()};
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Paquete contratado',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 1),
                      Text(widget.continente[1]),
                      Text(widget.datos[0]),
                      Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 20),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '4. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Selecciona tu nueva fecha',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            if (mesesUnicos.isEmpty) SizedBox(height: 50),
            if (mesesUnicos.isEmpty)
              Center(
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
              ),
            if (mesesUnicos.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    onPressed: _paginaActual > 0
                        ? () async {
                            retrocederMes();
                            _pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                          }
                        : null,
                    icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      _paginaActual < mesesUnicos.length ? 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual])}' : 'Grupo ${DateFormat('MMMM yyyy', 'es_ES').format(mesesUnicos[_paginaActual - 1])}',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    onPressed: _paginaActual < mesesUnicos.length
                        ? () async {
                            avanzarMes();
                            _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                          }
                        : null,
                    icon: Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
                  ),
                ],
              ),
            if (mesesUnicos.isNotEmpty) SizedBox(height: 10),
            if (mesesUnicos.isNotEmpty)
              SizedBox(
                height: 260,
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
                      rowHeight: 40,
                      calendarStyle: CalendarStyle(
                        cellMargin: EdgeInsets.zero,
                        cellPadding: EdgeInsets.zero,
                        selectedDecoration: BoxDecoration(),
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
                        print('Esta es la fecha seleccionada: ${selectedDay.toString()}');

                        List<String>? buscarVueloPorFecha(List<List<String>> listaVuelos, DateTime fecha) {
                          for (var vuelo in listaVuelos) {
                            DateTime fechaVuelo = DateTime.parse(vuelo[0]);

                            if (fechaVuelo.year == fecha.year && fechaVuelo.month == fecha.month && fechaVuelo.day == fecha.day) {
                              return vuelo;
                            }
                          }
                          return null;
                        }

                        setState(() {
                          _selectedDay = selectedDay;
                        });

                        final vueloEncontrado = buscarVueloPorFecha(widget.vuelos, selectedDay);

                        if (vueloEncontrado != null) {
                          print("Vuelo encontrado: $vueloEncontrado");
                          print("Precio: ${vueloEncontrado[5]}");
                          dis = vueloEncontrado[2];
                          print(dis);
                          //disPorFecha = int.parse(vueloEncontrado[2]);

                          datosEnviados = [
                            vueloEncontrado[2], //disponibilidadPorFecha[_selectedDay],
                            vueloEncontrado[5], //totalPrecio[_selectedDay],
                            selectedDay,
                            vueloEncontrado[6], //idSuplemento[_selectedDay],
                            widget.datos[3],
                            widget.datos[4],
                            vueloEncontrado[3], //disponibilidadLugares[_selectedDay],
                            vueloEncontrado[4], //totalLugares[_selectedDay],
                          ];
                        } else {
                          print("No se encontró vuelo para esa fecha");
                        }
                      },
                    );
                  },
                ),
              ),
            if (mesesUnicos.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Column(
                      children: <Widget>[
                        Container(
                          height: 5, // Grosor
                          width: 50, // Largo de la línea
                          color: Colors.green, // Color
                        ),
                        SizedBox(height: 10),
                        Text('Plazas\ndisponibles', textAlign: TextAlign.center),
                      ],
                    ),
                    Column(
                      children: <Widget>[
                        Container(
                          height: 5, // Grosor
                          width: 50, // Largo de la línea
                          color: Colors.orange, // Color
                        ),
                        SizedBox(height: 10),
                        Text('Plazas\nlimitadas', textAlign: TextAlign.center),
                      ],
                    ),
                    Column(
                      children: <Widget>[
                        Container(
                          height: 5, // Grosor
                          width: 50, // Largo de la línea
                          color: Colors.red, // Color
                        ),
                        SizedBox(height: 10),
                        Text('Últimas\nplazas', textAlign: TextAlign.center),
                      ],
                    ),
                  ],
                ),
              ),
            if (mesesUnicos.isNotEmpty) SizedBox(height: 20),
            if (mesesUnicos.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(children: [Image.asset('assets/images/soldout.png', height: 30, width: 30), Text('Agotado')]),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.only(left: 20, bottom: 30, right: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: (_selectedDay != null && dis != '1')
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          final provedor = await ProvedorVuelo().provedorvuelo(auth.token, widget.datos[3]);
                          final boletos = await IncluyePaquete().incluyepaquete(token, int.parse(widget.idPaquete));
                          final incluyeHtml = boletos['Incluye'] as String;
                          final exp = RegExp(r'<li>(.*?)</li>', caseSensitive: false);
                          final match = exp.firstMatch(incluyeHtml);
                          String? primerLi = '';
                          if (match != null) {
                            primerLi = match.group(1);
                            print(primerLi);
                          } else {
                            print('No se encontró ningún <li>');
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

                                print("Ciudad origen: $orgg");
                                print("Ciudad destino: $ddess");

                                Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                                String? iataOrigen = mapaCiudades[orgg.toLowerCase()];
                                String? iataDestino = mapaCiudades[ddess.toLowerCase()];

                                if (iataOrigen != null && iataDestino != null) {
                                  origenes = '$iataOrigen - $iataDestino';
                                  destinos = '$iataDestino - $iataOrigen';
                                  print("✅ Código IATA Origen: $iataOrigen");
                                  print("✅ Código IATA Destino: $iataDestino");
                                } else {
                                  print("❌ No se encontró alguna ciudad en el archivo.");
                                }
                              }
                            } else {
                              String primerOrigen = ciu.first[0]; // México
                              String primerDestino = ciu.first[1]; // Bogotá

                              String ultimoOrigen = ciu.last[0]; // Bogotá
                              String ultimoDestino = ciu.last[1]; // México

                              print("🛫 IDA: $primerOrigen - $primerDestino");
                              print("🛬 VUELTA: $ultimoOrigen - $ultimoDestino");

                              Map<String, String> mapaCiudades = await cargarCiudadesIATA();

                              String? iataOrigen = mapaCiudades[primerOrigen.toLowerCase()];
                              String? iataDestino = mapaCiudades[primerDestino.toLowerCase()];
                              String? iataVueltaOrigen = mapaCiudades[ultimoOrigen.toLowerCase()];
                              String? iataVueltaDestino = mapaCiudades[ultimoDestino.toLowerCase()];

                              if (iataOrigen != null && iataDestino != null && iataVueltaOrigen != null && iataVueltaDestino != null) {
                                origenes = '$iataOrigen - $iataDestino';
                                destinos = '$iataVueltaOrigen - $iataVueltaDestino';

                                print("✅ Origen IATA ida: $origenes");
                                print("✅ Origen IATA regreso: $destinos");
                              } else {
                                print("❌ No se encontraron todas las ciudades en el mapa.");
                              }
                            }
                            return {'origenes': origenes, 'destinos': destinos};
                          }

                          final codigos = await obtenerCodigosIATA(ciu);
                          String destinos = codigos['origenes']!;
                          String origenes = codigos['destinos']!;

                          print('Estos son los origenes $origenes');
                          print('Estos son los destinos $destinos');

                          print(datosEnviados);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PaqueteSeleccionadoNuevaFecha(
                                origen: origenes,
                                destino: destinos,
                                fecha: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2]),
                                fechaRegreso: DateFormat('EEE dd MMM', 'es_MX').format(datosEnviados[2].add(Duration(days: 8))),
                                provedor: (provedor.length > 2 && provedor[2].isNotEmpty) ? int.parse(provedor[2]) : 0,
                                datosEnviados: datosEnviados,
                                datos: widget.datos,
                                continente: widget.continente,
                                contenidoPaquete: widget.contenidoPaquete,
                                idPaquete: widget.idPaquete,
                              ),
                            ),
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
                ),
                child: Text(
                  'Continuar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaqueteSeleccionadoNuevaFecha extends StatefulWidget {
  final String origen;
  final String destino;
  final String fecha;
  final String fechaRegreso;
  final String idPaquete;
  final int provedor;
  final List<dynamic> datosEnviados;
  final List<String> datos;
  final List<String> continente;
  final List<String> contenidoPaquete;

  const PaqueteSeleccionadoNuevaFecha({
    super.key,
    required this.datosEnviados,
    required this.origen,
    required this.destino,
    required this.fecha,
    required this.fechaRegreso,
    required this.provedor,
    required this.datos,
    required this.continente,
    required this.contenidoPaquete,
    required this.idPaquete,
  });

  @override
  State<PaqueteSeleccionadoNuevaFecha> createState() => _PaqueteSeleccionadoNuevaFecha();
}

class _PaqueteSeleccionadoNuevaFecha extends State<PaqueteSeleccionadoNuevaFecha> {
  String tC = '';
  List<List<String>> titulos = [
    ['Información del vuelo'],
    ['Información del grupo'],
  ];
  late PageController _pageControllerDetalles;
  late int initialPageDetalles;
  late int currentPageDetalles;
  bool isLoading = false;
  int? numeroGenerado;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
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

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: Card(
                color: Color(0XFFB1DEF8),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Paquete contratado',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 1),
                      Text(widget.continente[1]),
                      Text(widget.datos[0]),
                      Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datos[1]))),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 15),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '5. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Confirma tu nueva fecha',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    children: <Widget>[
                      _informacionVuelo(),
                      SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Elegir otra fecha'),
                          ),
                          SizedBox(width: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: EdgeInsets.symmetric(horizontal: 40),
                            ),
                            onPressed: widget.datosEnviados[0] != '1'
                                ? () async {
                                    if (_isNavigating) return;
                                    setState(() {
                                      isLoading = true;
                                      _isNavigating = true;
                                    });
                                    try {
                                      List<String> datosPlan = [];
                                      List<List<String>> infoList = [];
                                      List<List<String>> planpagoList = [];
                                      List<Map<String, dynamic>> lFormato = [];
                                      String numeroPagos = '';
                                      double montoTotal = 0.0;
                                      double habitacion = 0.0;
                                      double supMenor = 0.0;
                                      double supInfante = 0.0;

                                      final plan = await PlanPagosG().planpagos(auth.token, int.parse(widget.datos[7]));
                                      for (var item in plan) {
                                        datosPlan = [];
                                        datosPlan.add(item['CatTipoPago']['IdCatTipoPago'].toString());
                                        numeroPagos = item['NumeroPagos'].toString();
                                        planpagoList.add(List.from(datosPlan));
                                      }
                                      print(planpagoList);
                                      List<int> valores = planpagoList.map((e) => int.parse(e.first.toString())).toList();
                                      Set<int> unicos = valores.toSet();
                                      final suplementos = await DatosTicketCambioPaquete().datosticketcambiopaquete(auth.token, int.parse(widget.datos[7]));
                                      print(suplementos);
                                      for (var lista in suplementos) {
                                        if (lista.length >= 4) {
                                          String tipo = lista[0].toString().toLowerCase();
                                          int cantidad = int.tryParse(lista[2].toString()) ?? 0;
                                          double valor = double.tryParse(lista[3].toString()) ?? 0.0;

                                          double resultado = cantidad * valor;

                                          if (tipo.contains('menor')) {
                                            supMenor += resultado;
                                          } else if (tipo.contains('infante')) {
                                            supInfante += resultado;
                                          } else {
                                            habitacion += resultado;
                                          }
                                        }
                                      }

                                      montoTotal = ((int.parse(widget.datos[2]) * double.parse(widget.contenidoPaquete[5])) + (int.parse(widget.datos[2]) * double.parse(widget.datosEnviados[1])) + habitacion + supMenor + supInfante);
                                      supSalida = widget.datosEnviados[1];
                                      if (unicos.length == 1 && unicos.contains(1)) {
                                        print("Todos son 1");
                                        print(auth.token);
                                        print(widget.datos);
                                        print(widget.datosEnviados);
                                        print(widget.contenidoPaquete[6]);

                                        print(montoTotal);
                                        lFormato = [
                                          {"IdCatTipoPago": 1, "NumeroPagos": planpagoList.length, "PorcentajePago": 100, "SobreTasa": 0},
                                        ];
                                        /*
                                        final cambio = await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token,  ,int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                        print(cambio);
                                        for (var i = 0; i < cambio.length; i++) {
                                          var items = cambio[i];
                                          DateTime fecha = DateTime.parse(items['FechaLimitePago']);
                                          String fechaSalidass = DateFormat('MMMM', 'es_ES').format(fecha);

                                          infoPlan = [];
                                          infoPlan.add(items['FechaLimitePago']);
                                          infoPlan.add((i + 1).toString());
                                          infoPlan.add(items['Monto'].toString());
                                          infoPlan.add(items['MontoFaltante'].toString());
                                          infoPlan.add(fechaSalidass);
                                          infoPlan.add(items['Moneda']['id_moneda'].toString());
                                          infoPlan.add(items['Moneda']['Clave'].toString());
                                          infoPlan.add(items['Pagado'].toString());
                                          infoPlan.add(items['Urgente'].toString());

                                          infoList.add(List.from(infoPlan));
                                        }
                                        */
                                        print(infoList);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => NuevoPlanPagos(
                                              opcion: '1',
                                              tituloPlan: 'Cuotas',
                                              fechaSalida: widget.datos[1].toString(),
                                              michaMicha: [],
                                              listado: infoList,
                                              credito: [],
                                              creditCard: [],
                                              datos: widget.datos,
                                              opcionPantalla: '3',
                                              banco: {},
                                              tipoCambio: tC,
                                              pasajeros: '',
                                              nomHabitaciones: [],
                                              pasajerosAgregados: '',
                                              prueba: [],
                                              pasajerosTexto: '',
                                              suplemento: [],
                                              //{'suplementoFinal'},
                                              datosPantallaPaquete: [widget.continente[1], widget.contenidoPaquete[2], widget.datosEnviados[2].toString()],
                                              idPaquete: widget.idPaquete,
                                              contenidoPaquete: widget.contenidoPaquete,
                                            ),
                                          ),
                                        );
                                      } else if (unicos.length == 1 && unicos.contains(2)) {
                                        print("Todos son 2");
                                        print(auth.token);
                                        String sobreTasa = '';
                                        final credito = await FormaCredito().formacredito(auth.token, widget.datos[5], montoTotal, 1, widget.datosEnviados[2].toString());
                                        var fila = credito.firstWhere((item) => item[0].toString() == numeroPagos, orElse: () => []);
                                        if (fila.isNotEmpty) {
                                          sobreTasa = fila[5].toString();
                                          print("Dato en la posición 5: $sobreTasa");
                                        } else {
                                          print("No se encontró coincidencia");
                                        }

                                        List<String> planPagos = [];
                                        lFormato = [
                                          {"IdCatTipoPago": 2, "NumeroPagos": numeroPagos, "PorcentajePago": 100, "SobreTasa": double.parse(sobreTasa)},
                                        ];
                                        /*
                                        final cambio = await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token, int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                        for (var org in cambio) {
                                          if (org['IdPlanPago'] == 0) {
                                            planPagos = [];
                                            planPagos.add(numeroPagos);
                                            planPagos.add(org['Monto'].toString());
                                            planPagos.add(org['MontoFaltante'].toString());
                                            planPagos.add(org['Pagado'].toString());
                                            planPagos.add(org['Urgente'].toString());
                                            planPagos.add(org['FechaLimitePago'].toString());
                                            planPagos.add(org['Moneda']['Clave'].toString());
                                            planPagos.add(org['Moneda']['id_moneda'].toString());
                                          }
                                        }
                                        */
                                        //print(cambio);
                                        print('Esto es planPagos: $planPagos');
                                        //print(widget.datos);
                                        List<int> numPagoss = [3, 6, 12];
                                        List<List<String>> mesePlan = [];
                                        for (var index in numPagoss) {
                                          final credito = await FormaCredito().formacredito(auth.token, widget.datos[5], montoTotal, 1, widget.datosEnviados[2].toString());
                                          print(credito);
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasa = fila[5].toString();
                                            print("Dato en la posición 5: $sobreTasa");
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                          lFormato = [
                                            {"IdCatTipoPago": 2, "NumeroPagos": index, "PorcentajePago": 100, "SobreTasa": sobreTasa},
                                          ];
                                          /*
                                          final cambioMeses = await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token, int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                          for (var mesess in cambioMeses) {
                                            if (mesess['IdPlanPago'] == 0) {
                                              mesesPagos = [];
                                              mesesPagos.add(index.toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['MontoFaltante'].toString());
                                              mesesPagos.add(mesess['Pagado'].toString());
                                              mesesPagos.add(mesess['Urgente'].toString());
                                              mesesPagos.add(mesess['FechaLimitePago'].toString());
                                              mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                              mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                              mesePlan.add(List.from(mesesPagos));
                                            }
                                          }
                                          */
                                        }
                                        print(mesePlan);

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => NuevoPlanPagos(
                                              opcion: '2',
                                              tituloPlan: 'Meses Diferidos',
                                              fechaSalida: widget.datos[1].toString(),
                                              michaMicha: [],
                                              listado: [],
                                              credito: mesePlan,
                                              creditCard: [],
                                              datos: widget.datos,
                                              opcionPantalla: '3',
                                              banco: {},
                                              tipoCambio: tC,
                                              pasajeros: '',
                                              nomHabitaciones: [],
                                              pasajerosAgregados: '',
                                              prueba: planPagos,
                                              pasajerosTexto: '',
                                              suplemento: [],
                                              datosPantallaPaquete: [widget.continente[1], widget.contenidoPaquete[2], widget.datosEnviados[2].toString()],
                                              idPaquete: widget.idPaquete,
                                              contenidoPaquete: widget.contenidoPaquete,
                                            ),
                                          ),
                                        );
                                      } else {
                                        print(widget.contenidoPaquete);
                                        print(auth.token);
                                        List<int> numPagoss = [3, 6, 12];
                                        String sobreTasa = '';
                                        String sobreTasas = '';
                                        List<String> hibrido = [];
                                        List<List<String>> hybrid = [];
                                        DateTime fecha = DateTime.parse(widget.datosEnviados[2].toString());
                                        String fechaSalidass = DateFormat('MMddyyyy', 'es_ES').format(fecha);
                                        final cie = await ObtenerCIE().obtenercie(auth.token, fechaSalidass);
                                        print(cie);
                                        final credito = await FormaCredito().formacredito(auth.token, widget.contenidoPaquete[1], montoTotal, 1, widget.datosEnviados[2].toString());
                                        for (var index in numPagoss) {
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasa = fila[5].toString();
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                          lFormato = [
                                            {"IdCatTipoPago": 1, "NumeroPagos": cie, "PorcentajePago": 50, "SobreTasa": 0},
                                            {"IdCatTipoPago": 2, "NumeroPagos": index, "PorcentajePago": 50, "SobreTasa": double.parse(sobreTasa)},
                                          ];
                                          final cambio =
                                              await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token, int.parse(widget.contenidoPaquete[1]), int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);

                                          for (var hib in cambio) {
                                            hibrido = [];
                                            hibrido.add(index.toString());
                                            hibrido.add(hib['CatTipoPago']['IdCatTipoPago'].toString());
                                            hibrido.add(hib['Monto'].toString());
                                            hibrido.add(hib['Monto'].toString());
                                            hibrido.add(hib['Pagado'].toString());
                                            hibrido.add(hib['Urgente'].toString());
                                            hibrido.add(hib['FechaLimitePago'].toString());
                                            hibrido.add(hib['Moneda']['Clave'].toString());
                                            hibrido.add(hib['Moneda']['id_moneda'].toString());
                                            hibrido.add(hib['IdPlanPago'].toString());
                                            hybrid.add(List.from(hibrido));
                                          }
                                        }

                                        List<String> mesesPagos = [];
                                        List<List<String>> mesePlan = [];
                                        for (var index in numPagoss) {
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasas = fila[5].toString();
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                          lFormato = [
                                            {"IdCatTipoPago": 2, "NumeroPagos": index, "PorcentajePago": 50, "SobreTasa": double.parse(sobreTasas)},
                                          ];
                                          final cambioss =
                                              await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token, int.parse(widget.contenidoPaquete[1]), int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                          for (var mesess in cambioss) {
                                            if (mesess['CatTipoPago']['IdCatTipoPago'] == 2) {
                                              mesesPagos = [];
                                              mesesPagos.add(index.toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['Pagado'].toString());
                                              mesesPagos.add(mesess['Urgente'].toString());
                                              mesesPagos.add(mesess['FechaLimitePago'].toString());
                                              mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                              mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                              mesesPagos.add(sobreTasas.toString());
                                              mesePlan.add(List.from(mesesPagos));
                                            }
                                          }
                                        }
                                        print(hybrid);
                                        print(mesePlan);
                                        /*

                                        print('Esto es numeroPagos : $numeroPagos ');
                                        int count = planpagoList.where((item) => item[0] == '1').length;

                                        print(count);

                                        List<int> numPagoss = [3, 6, 12];
                                        String sobreTasa = '';
                                        final credito = await FormaCredito().formacredito(auth.token, widget.contenidoPaquete[1], montoTotal, 1, widget.datosEnviados[2].toString());
                                        var fila = credito.firstWhere((item) => item[0].toString() == numeroPagos, orElse: () => []);
                                        if (fila.isNotEmpty) {
                                          sobreTasa = fila[5].toString();
                                          print("Dato en la posición 5: $sobreTasa");
                                        } else {
                                          print("No se encontró coincidencia");
                                        }

                                        List<String> hibrido = [];
                                        List<List<String>> hybrid = [];
                                        for (var index in numPagoss) {
                                          var fila = credito.firstWhere((item) => item[0].toString() == index.toString(), orElse: () => []);
                                          if (fila.isNotEmpty) {
                                            sobreTasa = fila[5].toString();
                                            print("Dato en la posición 5: $sobreTasa");
                                          } else {
                                            print("No se encontró coincidencia");
                                          }
                                          lFormato = [
                                            {"IdCatTipoPago": 1, "NumeroPagos": count, "PorcentajePago": 50, "SobreTasa": double.parse(sobreTasa)},
                                            {"IdCatTipoPago": 2, "NumeroPagos": index, "PorcentajePago": 50, "SobreTasa": double.parse(sobreTasa)},
                                          ];
                                          final cambio = await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token,int.parse(widget.contenidoPaquete[1]), int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                          for (var hib in cambio) {
                                            hibrido = [];
                                            hibrido.add(index.toString());
                                            hibrido.add(hib['CatTipoPago']['IdCatTipoPago'].toString());
                                            hibrido.add(hib['Monto'].toString());
                                            hibrido.add(hib['Monto'].toString());
                                            hibrido.add(hib['Pagado'].toString());
                                            hibrido.add(hib['Urgente'].toString());
                                            hibrido.add(hib['FechaLimitePago'].toString());
                                            hibrido.add(hib['Moneda']['Clave'].toString());
                                            hibrido.add(hib['Moneda']['id_moneda'].toString());
                                            hybrid.add(List.from(hibrido));
                                          }
                                        }
                                        List<String> mesesPagos = [];
                                        List<List<String>> mesePlan = [];
                                        for (var index in numPagoss) {
                                          lFormato = [
                                            {"IdCatTipoPago": 2, "NumeroPagos": numeroPagos, "PorcentajePago": 50, "SobreTasa": double.parse(sobreTasa)},
                                          ];
                                          final cambioss = await CambioPlanPagosPaquete().cambioplanpagospaquete(auth.token,int.parse(widget.contenidoPaquete[1]) ,int.parse(widget.contenidoPaquete[6]), montoTotal, widget.datosEnviados[2].toString(), lFormato);
                                          for (var mesess in cambioss) {
                                            if (mesess['CatTipoPago']['IdCatTipoPago'] == 2) {
                                              mesesPagos = [];
                                              mesesPagos.add(index.toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['Monto'].toString());
                                              mesesPagos.add(mesess['Pagado'].toString());
                                              mesesPagos.add(mesess['Urgente'].toString());
                                              mesesPagos.add(mesess['FechaLimitePago'].toString());
                                              mesesPagos.add(mesess['Moneda']['Clave'].toString());
                                              mesesPagos.add(mesess['Moneda']['id_moneda'].toString());
                                              mesePlan.add(List.from(mesesPagos));
                                            }
                                          }
                                        }
                                        print(hybrid);
                                        print(mesePlan);
                                        */
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => NuevoPlanPagos(
                                              opcion: '3',
                                              tituloPlan: 'Plan Mix',
                                              fechaSalida: widget.datos[1].toString(),
                                              michaMicha: hybrid,
                                              listado: [],
                                              credito: [],
                                              creditCard: mesePlan,
                                              datos: widget.datos,
                                              opcionPantalla: '3',
                                              banco: {},
                                              tipoCambio: tC,
                                              pasajeros: '',
                                              nomHabitaciones: [],
                                              pasajerosAgregados: '',
                                              prueba: [],
                                              pasajerosTexto: '',
                                              suplemento: [],
                                              datosPantallaPaquete: [widget.continente[1], widget.contenidoPaquete[2], widget.datosEnviados[2].toString(), widget.datosEnviados[3].toString(), sobreTasa.toString()],
                                              idPaquete: widget.idPaquete,
                                              contenidoPaquete: widget.contenidoPaquete,
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (kDebugMode) {
                                        print("Error: $e");
                                      }
                                    } finally {
                                      setState(() {
                                        isLoading = false;
                                        _isNavigating = false;
                                      });
                                    }
                                  }
                                : null,
                            child: Text('Continuar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.white,
                      width: double.infinity,
                      height: double.infinity,
                      child: Center(child: Image.asset('assets/images/calculando.gif', fit: BoxFit.cover)),
                    ),
                ],
              ),
            ),
          ],
        ),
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
          height: 360,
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
                        if (realIndex == 0) ...[
                          Text('Aerolínea', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Image.network('https://service.dooddo.com/api/Supplier/${widget.provedor}/Logo', height: 70, fit: BoxFit.cover),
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
                          SizedBox(height: 20),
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
                                      ? (widget.datos[6] == 'Pesos')
                                          ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]))} MXN'
                                          : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.datosEnviados[1]) * double.parse(tC))} MXN'
                                      : (widget.datos[6] == 'Pesos')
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

class NuevoPlanPagos extends StatefulWidget {
  final String tituloPlan;
  final String fechaSalida;
  final String opcion;
  final String opcionPantalla;
  final String tipoCambio;
  final String pasajeros;
  final String pasajerosAgregados;
  final String pasajerosTexto;
  final String idPaquete;
  final List<String> nomHabitaciones;
  final List<String> datos;
  final List<String> datosPantallaPaquete;
  final List<String> contenidoPaquete;
  final Map<String, dynamic> banco;
  final List<Map<String, dynamic>> suplemento;
  final List<List<String>> listado;
  final List<List<String>> credito;
  final List<List<String>> creditCard;
  final List<List<String>> michaMicha;
  final List<String> prueba;

  const NuevoPlanPagos({
    super.key,
    required this.opcion,
    required this.tituloPlan,
    required this.fechaSalida,
    required this.listado,
    required this.credito,
    required this.creditCard,
    required this.michaMicha,
    required this.opcionPantalla,
    required this.datos,
    required this.banco,
    required this.tipoCambio,
    required this.pasajeros,
    required this.nomHabitaciones,
    required this.pasajerosAgregados,
    required this.prueba,
    required this.pasajerosTexto,
    required this.suplemento,
    required this.datosPantallaPaquete,
    required this.idPaquete,
    required this.contenidoPaquete,
  });

  @override
  State<NuevoPlanPagos> createState() => _NuevoPlanPagos();
}

class _NuevoPlanPagos extends State<NuevoPlanPagos> {
  bool isUSD = true;
  int? _selectedMes = 3;
  int? _selectedMesH = 3;
  List<String> diferido = [];
  List<String> hibrido = [];
  double total = 0.0;
  double precioFHM = 0.0;
  double precioFHD = 0.0;
  String totalFormateadoD = '';
  String totalFormateadoPM = '';
  String precioFCCM = '';
  double precioFCCD = 0.0;
  String precioTCPM = '';
  String preciossssss = '';
  Map<dynamic, dynamic> mensualidadesMap = {};
  Map<String, dynamic> banco = {};
  List<Map<String, dynamic>> lFormatoss = [];
  bool _isNavigating = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(context: context, builder: (context) => CambioPlanPop());
    });
  }

  @override
  Widget build(BuildContext context) {
    //final auth = Provider.of<AuthProvider>(context);
    total = widget.listado.fold(0.0, (suma, item) {
      return suma + (double.tryParse(item[2].toString()) ?? 0.0);
    });
    final filteredList = widget.michaMicha.where((item) => item[0].toString() == _selectedMesH.toString()).toList();
    final listaFiltrada = widget.credito.where((item) => item[0].toString() == _selectedMes.toString()).toList();
    precioFHD = filteredList.fold(0.0, (sum, item) {
      final value = double.tryParse(item[2].toString()) ?? 0.0;
      return sum + value;
    });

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
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tipoCambio),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                      if (widget.opcionPantalla == '1')
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Nuevo n. de pasajeros',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text('${widget.pasajeros} pasajeros'),
                            Text(widget.nomHabitaciones[0]),
                          ],
                        ),
                      if (widget.opcionPantalla == '2')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nueva fecha de salida',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 10),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.fechaSalida))),
                          ],
                        ),
                      if (widget.opcionPantalla == '3')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nuevo Paquete contratado',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text(widget.datosPantallaPaquete[0]),
                            Text(widget.datosPantallaPaquete[1]),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datosPantallaPaquete[2]))),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 15),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Row(
              children: <Widget>[
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: '4. ',
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w700, fontSize: 20),
                      ),
                      TextSpan(
                        text: ' Nuevo plan de pagos',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                widget.tituloPlan,
                                style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600, fontSize: 20),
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
                          SizedBox(height: 10),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (widget.opcion == '3') Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: <Widget>[]),
                                if (widget.opcion == '1')
                                  Column(
                                    children: <Widget>[
                                      SizedBox(height: 15),
                                      ...List.generate(widget.listado.length, (index) {
                                        banco = {"IdBanco": 0, "NumeroPagos": 0, "Porcentaje": 0};
                                        DateTime fechaNormal = DateTime.parse(widget.listado[index][0]);
                                        String fechaEspanol = DateFormat('dd MMM yyyy', 'es_ES').format(fechaNormal);
                                        return Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text('${widget.listado[index][1]}.° pago:', style: TextStyle(fontWeight: FontWeight.w600)),
                                                Row(
                                                  children: <Widget>[
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(6),
                                                        color: (widget.listado[index][7] == 'true')
                                                            ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                            : (widget.listado[index][8] == 'true')
                                                                ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                        border: Border.all(
                                                          color: (widget.listado[index][7] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (widget.listado[index][8] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                      child: Text(
                                                        (widget.listado[index][7] == 'true')
                                                            ? 'Pagado'
                                                            : (widget.listado[index][8] == 'true')
                                                                ? 'Pendiente'
                                                                : 'Pendiente',
                                                        style: TextStyle(
                                                          color: (widget.listado[index][7] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (widget.listado[index][8] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 10),
                                                    Text(
                                                      isUSD
                                                          ? (widget.listado[index][7] == 'false')
                                                              ? (widget.datos[6] == 'Pesos')
                                                                  ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]))} MXN'
                                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]) * double.parse(widget.tipoCambio))} MXN'
                                                              : (widget.datos[6] == 'Pesos')
                                                                  ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]) / double.parse(widget.tipoCambio))} USD'
                                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][2]))} USD'
                                                          : (widget.listado[index][7] == 'true')
                                                              ? (widget.datos[6] == 'Pesos')
                                                                  ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][3]))} MXN'
                                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][3]) * double.parse(widget.tipoCambio))} MXN'
                                                              : (widget.datos[6] == 'Pesos')
                                                                  ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][3]) / double.parse(widget.tipoCambio))} USD'
                                                                  : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.listado[index][3]))} USD',
                                                      style: TextStyle(fontWeight: FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  fechaEspanol,
                                                  style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                ),
                                                if (widget.listado[index][8] == 'true') SizedBox(width: 2),
                                                if (widget.listado[index][8] == 'true') Icon(Icons.access_time_sharp, color: Color(0XFFF5A832)),
                                              ],
                                            ),
                                            SizedBox(height: 15),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                if (widget.opcion == '2')
                                  if (listaFiltrada.isEmpty)
                                    Column(
                                      children: <Widget>[
                                        ...List.generate(1, (index) {
                                          DateTime fecha = DateTime.parse(widget.prueba[5]);
                                          String fechaSalida = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
                                          banco = {"IdBanco": 1, "NumeroPagos": widget.prueba[0], "Porcentaje": 100};
                                          return Column(
                                            children: <Widget>[
                                              SizedBox(height: 20),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('1.er pago con TDC:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                                                  Row(
                                                    children: <Widget>[
                                                      Container(
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(6),
                                                          color: (widget.prueba[3] == 'true')
                                                              ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                              : (widget.prueba[4] == 'true')
                                                                  ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                  : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                          border: Border.all(
                                                            color: (widget.prueba[3] == 'true')
                                                                ? Color(0XFF57AD5A)
                                                                : (widget.prueba[4] == 'true')
                                                                    ? Color(0XFFF5A832)
                                                                    : Color(0XFF7A7474),
                                                            width: 1.5,
                                                          ),
                                                        ),
                                                        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                        child: Text(
                                                          (widget.prueba[3] == 'true')
                                                              ? 'Pagado'
                                                              : (widget.prueba[4] == 'true')
                                                                  ? 'Pendiente'
                                                                  : 'Pendiente',
                                                          style: TextStyle(
                                                            color: (widget.prueba[3] == 'true')
                                                                ? Color(0XFF57AD5A)
                                                                : (widget.prueba[4] == 'true')
                                                                    ? Color(0XFFF5A832)
                                                                    : Color(0XFF7A7474),
                                                            fontWeight: FontWeight.w500,
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 5),
                                                      Text(
                                                        isUSD
                                                            ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]) * double.parse(widget.tipoCambio))} MXN'
                                                            : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]))} USD',
                                                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    fechaSalida,
                                                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [Text('Pago diferido a ${widget.prueba[0]} meses', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600))],
                                              ),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    isUSD
                                                        ? '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) / double.parse(widget.prueba[0])) * double.parse(widget.tipoCambio))} MXN por mes'
                                                        : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]) / double.parse(widget.prueba[0]))} USD por mes',
                                                    style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: 15, bottom: 15),
                                                child: Divider(color: Color(0xFFB1DEF8), thickness: 3),
                                              ),
                                            ],
                                          );
                                        }),
                                      ],
                                    ),
                                if (listaFiltrada.isNotEmpty)
                                  Column(
                                    children: <Widget>[
                                      ...List.generate(listaFiltrada.length, (index) {
                                        precioTCPM = NumberFormat("#,###", "en_US").format((double.parse(listaFiltrada[index][1]) * double.parse(widget.tipoCambio)) + (double.parse(widget.prueba[1]) * double.parse(widget.tipoCambio)));
                                        List<String> tres = widget.credito.firstWhere((elemento) => elemento[0] == '3', orElse: () => []);
                                        List<String> seis = widget.credito.firstWhere((elemento) => elemento[0] == '6', orElse: () => []);
                                        List<String> doce = widget.credito.firstWhere((elemento) => elemento[0] == '12', orElse: () => []);
                                        double tress = (double.parse(tres[1]) / double.parse(tres[0]));
                                        double tresss = (double.parse(tres[1]) / double.parse(tres[0])) * double.parse(widget.tipoCambio);
                                        double tressss = (double.parse(tres[1]) / double.parse(tres[0])) / double.parse(widget.tipoCambio);
                                        double seiss = (double.parse(seis[1]) / double.parse(seis[0]));
                                        double seisss = (double.parse(seis[1]) / double.parse(seis[0])) * double.parse(widget.tipoCambio);
                                        double seissss = (double.parse(seis[1]) / double.parse(seis[0])) / double.parse(widget.tipoCambio);
                                        double doces = (double.parse(doce[1]) / double.parse(doce[0]));
                                        double docess = (double.parse(doce[1]) / double.parse(doce[0])) * double.parse(widget.tipoCambio);
                                        double docesss = (double.parse(doce[1]) / double.parse(doce[0])) / double.parse(widget.tipoCambio);
                                        mensualidadesMap = {
                                          3: isUSD
                                              ? (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(tress)
                                                  : NumberFormat("#,###", "en_US").format(tresss)
                                              : (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(tressss)
                                                  : NumberFormat("#,###", "en_US").format(tress),
                                          6: isUSD
                                              ? (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(seiss)
                                                  : NumberFormat("#,###", "en_US").format(seisss)
                                              : (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(seissss)
                                                  : NumberFormat("#,###", "en_US").format(seiss),
                                          12: isUSD
                                              ? (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(doces)
                                                  : NumberFormat("#,###", "en_US").format(docess)
                                              : (widget.datos[6] == 'Pesos')
                                                  ? NumberFormat("#,###", "en_US").format(docesss)
                                                  : NumberFormat("#,###", "en_US").format(doces),
                                        };
                                        DateTime fecha = DateTime.parse(widget.prueba[5]);
                                        DateTime fechas = DateTime.parse(widget.credito[index][5]);
                                        String fechaSalida = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
                                        String fechaPago = DateFormat('dd MMM yyyy', 'es_ES').format(fechas);
                                        banco = {"IdBanco": 1, "NumeroPagos": _selectedMes, "Porcentaje": 100};
                                        return Column(
                                          children: [
                                            SizedBox(height: 20),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text('1.er pago con TDC:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                                                Row(
                                                  children: <Widget>[
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(6),
                                                        color: (widget.prueba[3] == 'true')
                                                            ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                            : (widget.prueba[4] == 'true')
                                                                ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                        border: Border.all(
                                                          color: (widget.prueba[3] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (widget.prueba[4] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                      child: Text(
                                                        (widget.prueba[3] == 'true')
                                                            ? 'Pagado'
                                                            : (widget.prueba[4] == 'true')
                                                                ? 'Pendiente'
                                                                : 'Pendiente',
                                                        style: TextStyle(
                                                          color: (widget.prueba[3] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (widget.prueba[4] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 5),
                                                    Text(
                                                      isUSD
                                                          ? '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]) * double.parse(widget.tipoCambio))} MXN'
                                                          : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]))} USD',
                                                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  fechaSalida,
                                                  style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [Text('Pago diferido a ${widget.prueba[0]} meses', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600))],
                                            ),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                Text(
                                                  isUSD
                                                      ? '\$${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) / double.parse(widget.prueba[0])) * double.parse(widget.tipoCambio))} MXN por mes'
                                                      : '\$${NumberFormat("#,###", "en_US").format(double.parse(widget.prueba[1]) / double.parse(widget.prueba[0]))} USD por mes',
                                                  style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600, fontSize: 14),
                                                ),
                                              ],
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(top: 15, bottom: 15),
                                              child: Divider(color: Color(0xFFB1DEF8), thickness: 3),
                                            ),
                                            Text(
                                              'Selecciona los meses a diferir',
                                              style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 18),
                                            ),
                                            SizedBox(height: 10),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text('2do pago con TDC:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                                Row(
                                                  children: <Widget>[
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(6),
                                                        color: (listaFiltrada[index][3] == 'true')
                                                            ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                            : (listaFiltrada[index][4] == 'true')
                                                                ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                        border: Border.all(
                                                          color: (listaFiltrada[index][3] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (listaFiltrada[index][4] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                      child: Text(
                                                        (listaFiltrada[index][3] == 'true')
                                                            ? 'Pagado'
                                                            : (listaFiltrada[index][4] == 'true')
                                                                ? 'Pendiente'
                                                                : 'Pendiente',
                                                        style: TextStyle(
                                                          color: (listaFiltrada[index][3] == 'true')
                                                              ? Color(0XFF57AD5A)
                                                              : (listaFiltrada[index][4] == 'true')
                                                                  ? Color(0XFFF5A832)
                                                                  : Color(0XFF7A7474),
                                                          fontWeight: FontWeight.w500,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 5),
                                                    Text(
                                                      isUSD
                                                          ? '\$${NumberFormat("#,###", "en_US").format(double.parse(listaFiltrada[index][1]) * double.parse(widget.tipoCambio))} MXN'
                                                          : '\$${NumberFormat("#,###", "en_US").format(double.parse(listaFiltrada[index][1]))} USD',
                                                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 10),
                                            Row(
                                              children: [
                                                Text(
                                                  fechaPago,
                                                  style: TextStyle(color: Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                ),
                                                SizedBox(width: 2),
                                                if (listaFiltrada[index][4] == 'true') Icon(Icons.access_time_sharp, color: Color(0XFFF5A832)),
                                              ],
                                            ),
                                            SizedBox(height: 20),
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
                                                  final bool isSelected = _selectedMes == mes;
                                                  return Row(
                                                    children: [
                                                      Radio<int>(
                                                        visualDensity: VisualDensity(horizontal: -4),
                                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                        activeColor: const Color(0xFFFF8027),
                                                        value: mes,
                                                        groupValue: _selectedMes,
                                                        onChanged: (int? value) async {
                                                          setState(() {
                                                            _selectedMes = value;
                                                          });
                                                          print(_selectedMes);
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
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                if (widget.opcion == '3')
                                  Column(
                                    children: <Widget>[
                                      SizedBox(height: 5),
                                      if (filteredList.isNotEmpty)
                                        ...List.generate(filteredList.length, (index) {
                                          List<String> tres = widget.creditCard.firstWhere((elemento) => elemento[0] == '3', orElse: () => []);
                                          List<String> seis = widget.creditCard.firstWhere((elemento) => elemento[0] == '6', orElse: () => []);
                                          List<String> doce = widget.creditCard.firstWhere((elemento) => elemento[0] == '12', orElse: () => []);
                                          double tress = (double.parse(tres[1]) / double.parse(tres[0]));
                                          double tresss = (double.parse(tres[1]) / double.parse(tres[0])) * double.parse(widget.tipoCambio);
                                          double tressss = (double.parse(tres[1]) / double.parse(tres[0])) / double.parse(widget.tipoCambio);
                                          double seiss = (double.parse(seis[1]) / double.parse(seis[0]));
                                          double seisss = (double.parse(seis[1]) / double.parse(seis[0])) * double.parse(widget.tipoCambio);
                                          double seissss = (double.parse(seis[1]) / double.parse(seis[0])) / double.parse(widget.tipoCambio);
                                          double doces = (double.parse(doce[1]) / double.parse(doce[0]));
                                          double docess = (double.parse(doce[1]) / double.parse(doce[0])) * double.parse(widget.tipoCambio);
                                          double docesss = (double.parse(doce[1]) / double.parse(doce[0])) / double.parse(widget.tipoCambio);
                                          mensualidadesMap = {
                                            3: isUSD
                                                ? (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(tress)
                                                    : NumberFormat("#,###", "en_US").format(tresss)
                                                : (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(tressss)
                                                    : NumberFormat("#,###", "en_US").format(tress),
                                            6: isUSD
                                                ? (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(seiss)
                                                    : NumberFormat("#,###", "en_US").format(seisss)
                                                : (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(seissss)
                                                    : NumberFormat("#,###", "en_US").format(seiss),
                                            12: isUSD
                                                ? (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(doces)
                                                    : NumberFormat("#,###", "en_US").format(docess)
                                                : (widget.datos[6] == 'Pesos')
                                                    ? NumberFormat("#,###", "en_US").format(docesss)
                                                    : NumberFormat("#,###", "en_US").format(doces),
                                          };

                                          banco = {"IdBanco": 1, "NumeroPagos": _selectedMesH, "Porcentaje": 50};
                                          double sobretasas = 0.0;
                                          if (_selectedMesH == 3) {
                                            sobretasas = double.parse(tres[8]);
                                          } else if (_selectedMesH == 6) {
                                            sobretasas = double.parse(seis[8]);
                                          } else if (_selectedMesH == 12) {
                                            sobretasas = double.parse(doce[8]);
                                          }

                                          lFormatoss = [
                                            {
                                              'IdCatTipoPago': 1,
                                              "PorcentajePago": 50,
                                              "NumeroPagos": filteredList.length - 1,
                                              "BancoFormatoPago": {"IdBanco": 0, "TasaGeneral": 0, "SobreTasa": 0},
                                            },
                                            {
                                              'IdCatTipoPago': 2,
                                              "PorcentajePago": 50,
                                              "NumeroPagos": _selectedMesH,
                                              "BancoFormatoPago": {"IdBanco": 1, "TasaGeneral": 0, "SobreTasa": sobretasas},
                                            },
                                          ];
                                          precioFHD = filteredList.fold(0.0, (sum, item) {
                                            final value = double.tryParse(item[2].toString()) ?? 0.0;
                                            return sum + value;
                                          });
                                          bool isLastIndex = filteredList[index][1].toString() == '2';
                                          DateTime fecha = DateTime.parse(filteredList[index][6]);
                                          String fechaListaPago = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
                                          return isLastIndex
                                              ? Column(
                                                  children: [
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        if (filteredList[index][9] == '0' && filteredList[index][1].toString() == '2') SizedBox(height: 20),
                                                        if (filteredList[index][9] == '0' && filteredList[index][1].toString() == '2')
                                                          Text(
                                                            'Selecciona los meses a diferir',
                                                            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 18),
                                                          ),
                                                        if (filteredList[index][9] == '0' && filteredList[index][1].toString() == '2') SizedBox(height: 10),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            Text('${index + 1}.° pago con TDC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                            Row(
                                                              children: <Widget>[
                                                                Container(
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.circular(6),
                                                                    color: (filteredList[index][4] == 'true')
                                                                        ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                                        : (filteredList[index][5] == 'true')
                                                                            ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                            : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                                    border: Border.all(
                                                                      color: (filteredList[index][4] == 'true')
                                                                          ? Color(0XFF57AD5A)
                                                                          : (filteredList[index][5] == 'true')
                                                                              ? Color(0XFFF5A832)
                                                                              : Color(0XFF7A7474),
                                                                      width: 1.5,
                                                                    ),
                                                                  ),
                                                                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                                  child: Text(
                                                                    (filteredList[index][4] == 'true')
                                                                        ? 'Pagado'
                                                                        : (filteredList[index][5] == 'true')
                                                                            ? 'Pendiente'
                                                                            : 'Pendiente',
                                                                    style: TextStyle(
                                                                      color: (filteredList[index][4] == 'true')
                                                                          ? Color(0XFF57AD5A)
                                                                          : (filteredList[index][5] == 'true')
                                                                              ? Color(0XFFF5A832)
                                                                              : Color(0XFF7A7474),
                                                                      fontWeight: FontWeight.w500,
                                                                      fontSize: 13,
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(width: 5),
                                                                Text(
                                                                  isUSD
                                                                      ? (widget.datos[6] == 'Pesos')
                                                                          ? '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][2]))} MXN'
                                                                          : '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][2]) * double.parse(widget.tipoCambio))} MXN'
                                                                      : (widget.datos[6] == 'Pesos')
                                                                          ? '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][2]) / double.parse(widget.tipoCambio))} USD'
                                                                          : '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][2]))} USD',
                                                                  style: TextStyle(fontWeight: FontWeight.bold),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                        Text(fechaListaPago, style: TextStyle(fontSize: 14, color: Color(0XFF7A7474))),
                                                        if (filteredList[index][9] == '0' && filteredList[index][1].toString() == '2')
                                                          Column(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              ...[3, 6, 12].map((mes) {
                                                                final bool isSelected = _selectedMesH == mes;
                                                                return Row(
                                                                  children: [
                                                                    Radio<int>(
                                                                      visualDensity: VisualDensity(horizontal: -4),
                                                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                                      activeColor: const Color(0xFFFF8027),
                                                                      value: mes,
                                                                      groupValue: _selectedMesH,
                                                                      onChanged: (int? value) async {
                                                                        setState(() {
                                                                          _selectedMesH = value;
                                                                        });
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
                                                                      isUSD ? '\$${mensualidadesMap[mes]} MXN' : '\$${mensualidadesMap[mes]} USD',
                                                                      style: TextStyle(color: isSelected ? Colors.black : Color(0XFF7A7474), fontWeight: FontWeight.w600),
                                                                    ),
                                                                  ],
                                                                );
                                                              }),
                                                            ],
                                                          ),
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
                                                        Row(
                                                          children: <Widget>[
                                                            Container(
                                                              decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(6),
                                                                color: (filteredList[index][4] == 'true')
                                                                    ? Color(0XFF57AD5A).withValues(alpha: 0.2)
                                                                    : (filteredList[index][5] == 'true')
                                                                        ? Color(0XFFF5A832).withValues(alpha: 0.2)
                                                                        : Color(0XFF7A7474).withValues(alpha: 0.2),
                                                                border: Border.all(
                                                                  color: (filteredList[index][4] == 'true')
                                                                      ? Color(0XFF57AD5A)
                                                                      : (filteredList[index][5] == 'true')
                                                                          ? Color(0XFFF5A832)
                                                                          : Color(0XFF7A7474),
                                                                  width: 1.5,
                                                                ),
                                                              ),
                                                              padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                              child: Text(
                                                                (filteredList[index][4] == 'true')
                                                                    ? 'Pagado'
                                                                    : (filteredList[index][5] == 'true')
                                                                        ? 'Pendiente'
                                                                        : 'Pendiente',
                                                                style: TextStyle(
                                                                  color: (filteredList[index][4] == 'true')
                                                                      ? Color(0XFF57AD5A)
                                                                      : (filteredList[index][5] == 'true')
                                                                          ? Color(0XFFF5A832)
                                                                          : Color(0XFF7A7474),
                                                                  fontWeight: FontWeight.w500,
                                                                  fontSize: 13,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(width: 5),
                                                            Text(
                                                              isUSD
                                                                  ? (widget.datos[6] == 'Pesos')
                                                                      ? '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][3]))} MXN'
                                                                      : '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][3]) * double.parse(widget.tipoCambio))} MXN'
                                                                  : (widget.datos[6] == 'Pesos')
                                                                      ? '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][3]) / double.parse(widget.tipoCambio))} USD'
                                                                      : '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][3]))} USD',
                                                              style: TextStyle(fontWeight: FontWeight.bold),
                                                            ),
                                                          ],
                                                        ),
                                                        /*
                                                        Text(
                                                          isUSD ? '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][3]) * double.parse(widget.tipoCambio))} MXN' : '\$${NumberFormat("#,###", "en_US").format(double.parse(filteredList[index][2]))} USD',
                                                          style: TextStyle(fontWeight: FontWeight.bold),
                                                        ),
                                                        */
                                                      ],
                                                    ),
                                                    Row(
                                                      children: [
                                                        Text(fechaListaPago, style: TextStyle(color: Color(0XFF7A7474))),
                                                        if (filteredList[index][5] == 'true') Icon(Icons.access_time_sharp, color: Color(0XFFF5A832)),
                                                      ],
                                                    ),
                                                    SizedBox(height: 15),
                                                  ],
                                                );
                                        }),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total: \$', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (widget.opcion == '1')
                        Text(
                          isUSD
                              ? (widget.datos[6] == 'Pesos')
                                  ? '${NumberFormat("#,###", "en_US").format(total)} MXN'
                                  : '${NumberFormat("#,###", "en_US").format(total * double.parse(widget.tipoCambio))} MXN'
                              : (widget.datos[6] == 'Pesos')
                                  ? '${NumberFormat("#,###", "en_US").format(total / double.parse(widget.tipoCambio))} USD'
                                  : '${NumberFormat("#,###", "en_US").format(total)} USD',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      if (widget.opcion == '2')
                        if (listaFiltrada.isNotEmpty)
                          Text(
                            isUSD
                                ? (widget.datos[6] == 'Pesos')
                                    ? '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1])) + (double.parse(listaFiltrada[0][1])))} MXN'
                                    : '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) * double.parse(widget.tipoCambio)) + (double.parse(listaFiltrada[0][1]) * double.parse(widget.tipoCambio)))} MXN'
                                : (widget.datos[6] == 'Pesos')
                                    ? '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) / double.parse(widget.tipoCambio)) + (double.parse(listaFiltrada[0][1]) / double.parse(widget.tipoCambio)))} USD'
                                    : '${NumberFormat("#,###", "en_US").format(double.parse(listaFiltrada[0][1]) + double.parse(widget.prueba[1]))} USD',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                      if (widget.opcion == '2')
                        if (listaFiltrada.isEmpty)
                          Text(
                            isUSD
                                ? (widget.datos[6] == 'Pesos')
                                    ? '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1])) + (double.parse(listaFiltrada[0][1])))} MXN'
                                    : '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) * double.parse(widget.tipoCambio)))} MXN'
                                : (widget.datos[6] == 'Pesos')
                                    ? '${NumberFormat("#,###", "en_US").format((double.parse(widget.prueba[1]) / double.parse(widget.tipoCambio)))} USD'
                                    : '${NumberFormat("#,###", "en_US").format(double.parse(listaFiltrada[0][1]) + double.parse(widget.prueba[1]))} USD',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                      if (widget.opcion == '3')
                        Text(
                          isUSD
                              ? (widget.datos[6] == 'Pesos')
                                  ? '${NumberFormat("#,###", "en_US").format(precioFHD)} MXN'
                                  : '${NumberFormat("#,###", "en_US").format(precioFHD * double.parse(widget.tipoCambio))} MXN'
                              : (widget.datos[6] == 'Pesos')
                                  ? '${NumberFormat("#,###", "en_US").format(precioFHD / double.parse(widget.tipoCambio))} USD'
                                  : '${NumberFormat("#,###", "en_US").format(precioFHD)} USD',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                    ],
                  ),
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
                onPressed: () async {
                  if (_isNavigating) return;
                  setState(() => _isNavigating = true);
                  try {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PantallaConfirmacion(
                          datos: widget.datos,
                          refrencia: widget.datos[5],
                          fechaSalida: widget.fechaSalida,
                          datosBanco: banco,
                          pasajeros: widget.pasajeros,
                          nomHabitaciones: widget.nomHabitaciones,
                          pasajerosAgregados: widget.pasajerosAgregados,
                          suplemento: widget.suplemento,
                          opcionPantalla: widget.opcionPantalla,
                          pasajerosTexto: widget.pasajerosTexto,
                          idPaquete: widget.idPaquete,
                          datosPantallaPaquete: widget.datosPantallaPaquete,
                          contenidoPaquete: widget.contenidoPaquete,
                          lformato: lFormatoss,
                          precioPaquete: precioFHD,
                        ),
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _isNavigating = false);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Continuar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PantallaConfirmacion extends StatefulWidget {
  final List<String> datos;
  final List<Map<String, dynamic>> lformato;
  final String refrencia;
  final String fechaSalida;
  final String pasajerosAgregados;
  final String pasajeros;
  final String opcionPantalla;
  final String pasajerosTexto;
  final String idPaquete;
  final List<Map<String, dynamic>> suplemento;
  final List<String> nomHabitaciones;
  final List<String> datosPantallaPaquete;
  final List<String> contenidoPaquete;
  final Map<String, dynamic> datosBanco;
  final double precioPaquete;

  const PantallaConfirmacion({
    super.key,
    required this.datos,
    required this.refrencia,
    required this.fechaSalida,
    required this.datosBanco,
    required this.pasajerosAgregados,
    required this.pasajeros,
    required this.nomHabitaciones,
    required this.opcionPantalla,
    required this.pasajerosTexto,
    required this.suplemento,
    required this.idPaquete,
    required this.datosPantallaPaquete,
    required this.contenidoPaquete,
    required this.lformato,
    required this.precioPaquete,
  });

  @override
  State<PantallaConfirmacion> createState() => _PantallaConfirmacion();
}

class _PantallaConfirmacion extends State<PantallaConfirmacion> {
  String tC = '';
  bool _isNavigating = false;
  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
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
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                      if (widget.opcionPantalla == '1')
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Nuevo n. de pasajeros',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text('${widget.pasajeros} pasajeros'),
                            Text(widget.nomHabitaciones[0]),
                          ],
                        ),
                      if (widget.opcionPantalla == '2')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nueva fecha de salida',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 10),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.fechaSalida))),
                          ],
                        ),
                      if (widget.opcionPantalla == '3')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nuevo Paquete contratado',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text(widget.datosPantallaPaquete[0]),
                            Text(widget.datosPantallaPaquete[1]),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(widget.datosPantallaPaquete[2]))),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 15),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Text(
                                      'IMPORTANTE:',
                                      style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600, fontSize: 20),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                Text.rich(
                                  TextSpan(
                                    children: <TextSpan>[
                                      TextSpan(
                                        text: 'Este proceso tarda ',
                                        style: TextStyle(fontWeight: FontWeight.w500),
                                      ),
                                      TextSpan(
                                        text: '48 horas.',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: '\nSi haces clic en ',
                                        style: TextStyle(fontWeight: FontWeight.w500),
                                      ),
                                      TextSpan(
                                        text: ' \'Continuar\' ',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(
                                        text: 'se iniciará el proceso y, una vez confirmado, no podrás volver a la configuración anterior de tu plan.',
                                        style: TextStyle(fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 30),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0XFFDB2A2A),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        'Cancelar',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0XFF57AD5A),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: () async {
                                        //print(widget.datosBanco);
                                        //print(widget.datos);
                                        String opcionRegreso = 'cambios';
                                        if (_isNavigating) return;
                                        setState(() => _isNavigating = true);
                                        try {
                                          if (widget.opcionPantalla == '1') {
                                            List<String> partes = widget.pasajerosTexto.split(" ");

                                            int adultos = (int.parse(partes[0]));
                                            int menores = int.parse(partes[2]);
                                            int infantes = int.parse(partes[4]);
                                            final request = await CreacionTicketCambioPasajeros().creacionticketcambiopasajeros(auth.token, widget.refrencia, adultos, menores, infantes, widget.suplemento, widget.datosBanco);
                                            if (request is int) {
                                              Navigator.pushNamed(
                                                (context.mounted) ? context : context,
                                                '/ticket',
                                                arguments: {
                                                  'opcionRegreso': opcionRegreso,
                                                  'datos': widget.datos,
                                                  'pasajeros': widget.pasajeros,
                                                  'opcionPantalla': widget.opcionPantalla,
                                                  'nomHabitaciones': widget.nomHabitaciones,
                                                  'fechaSalida': widget.fechaSalida,
                                                  'categoria': 1,
                                                  'idPaquete': widget.idPaquete,
                                                  'datosPantallaPaquete': [],
                                                },
                                              );
                                            } else {
                                              print("Respuesta inesperada: $request");
                                            }
                                          } else if (widget.opcionPantalla == '2') {
                                            final request = await CreacionTicketCambioFecha().creacionticketcambiofecha(auth.token, widget.refrencia, widget.fechaSalida.toString(), widget.datosBanco);
                                            print(request);
                                            if (request is int) {
                                              Navigator.pushNamed(
                                                (context.mounted) ? context : context,
                                                '/ticket',
                                                arguments: {
                                                  'opcionRegreso': opcionRegreso,
                                                  'datos': widget.datos,
                                                  'pasajeros': widget.pasajeros,
                                                  'opcionPantalla': widget.opcionPantalla,
                                                  'nomHabitaciones': widget.nomHabitaciones,
                                                  'fechaSalida': widget.fechaSalida,
                                                  'categoria': 1,
                                                  'idPaquete': widget.idPaquete,
                                                  'datosPantallaPaquete': [],
                                                },
                                              );
                                            } else {
                                              print("Respuesta inesperada: $request");
                                            }
                                          } else {
                                            /*
                                          print(widget.contenidoPaquete);
                                          print(widget.datos);
                                          print(widget.fechaSalida);
                                          print(widget.datosPantallaPaquete);
                                          print(widget.datosBanco);
                                          */
                                            //print(widget.contenidoPaquete);
                                            //print(widget.lformato);
                                            //print(widget.precioPaquete);
                                            int menores = 0;
                                            int infantes = 0;
                                            int adultos = 0;
                                            double habitacion = 0.0;
                                            double supInfante = 0.0;
                                            double supMenor = 0.0;
                                            double montoTotal = 0.0;

                                            List<Map<String, dynamic>> resultado = [];
                                            final suplementos = await DatosTicketCambioPaquete().datosticketcambiopaquete(auth.token, int.parse(widget.datos[7]));
                                            for (var item in suplementos) {
                                              resultado.add({"IdObejeto": item[1], "Cantidad": item[2]});
                                            }

                                            resultado.add({"IdObejeto": widget.datosPantallaPaquete[3], "Cantidad": widget.datos[2]});

                                            for (var item in suplementos) {
                                              final nombre = item[0].toString().toLowerCase();
                                              final cantidad = int.parse(item[2].toString());

                                              if (nombre.contains('menor')) {
                                                menores += cantidad;
                                              } else if (nombre.contains('infante')) {
                                                infantes += cantidad;
                                              }
                                            }
                                            for (var lista in suplementos) {
                                              if (lista.length >= 4) {
                                                String tipo = lista[0].toString().toLowerCase();
                                                int cantidad = int.tryParse(lista[2].toString()) ?? 0;
                                                double valor = double.tryParse(lista[3].toString()) ?? 0.0;

                                                double resultado = cantidad * valor;

                                                if (tipo.contains('menor')) {
                                                  supMenor += resultado;
                                                } else if (tipo.contains('infante')) {
                                                  supInfante += resultado;
                                                } else {
                                                  habitacion += resultado;
                                                }
                                              }
                                            }

                                            montoTotal = ((int.parse(widget.datos[2]) * double.parse(widget.contenidoPaquete[5])) + (int.parse(widget.datos[2]) * double.parse(supSalida!)) + habitacion + supMenor + supInfante);
                                            adultos = int.parse(widget.datos[2]) - menores - infantes;
                                            //print('Menores: $menores');
                                            //print('Infantes: $infantes');
                                            //print('adultos: $adultos');
                                            // print(resultado);

                                            widget.datosPantallaPaquete.add(widget.contenidoPaquete[3]);
                                            //print(widget.datosPantallaPaquete);
                                            /*
                                          Navigator.pushNamed(
                                            (context.mounted) ? context : context,
                                            '/ticket',
                                            arguments: {
                                              'opcionRegreso': opcionRegreso,
                                              'datos': widget.datos,
                                              'pasajeros': widget.pasajeros,
                                              'opcionPantalla': widget.opcionPantalla,
                                              'nomHabitaciones': widget.nomHabitaciones,
                                              'fechaSalida': widget.fechaSalida,
                                              'categoria': int.parse(widget.contenidoPaquete[0]),
                                              'idPaquete': widget.idPaquete,
                                              'datosPantallaPaquete': widget.datosPantallaPaquete,
                                            },
                                          );
                                          */

                                            //final request = CreacionTicketCambioPaquete().creacionticketcambiopaquete(auth.token, widget.refrencia, idCliente, idMoneda, nomPaquete, descripcion, montoPaquete, numeroPersona, clavePaquete, widget.fechaSalida.toString(), internacional, idMonedaProveedor, tipoCambioPrevisto, lSuplemento, adultos, menores, infantes, tasaGeneral, idObjetoPaquete, montoTotal, lFormato);

                                            final request = await CreacionTicketCambioPaquete().creacionticketcambiopaquete(
                                                auth.token,
                                                widget.refrencia,
                                                int.parse(widget.contenidoPaquete[15]),
                                                int.parse(widget.contenidoPaquete[6]),
                                                widget.contenidoPaquete[2],
                                                widget.contenidoPaquete[9],
                                                montoTotal,
                                                int.parse(widget.datos[2]),
                                                widget.contenidoPaquete[1],
                                                widget.datosPantallaPaquete[2].toString(),
                                                bool.parse(widget.contenidoPaquete[10]),
                                                int.parse(widget.contenidoPaquete[11]),
                                                double.parse(widget.contenidoPaquete[14]),
                                                resultado,
                                                adultos,
                                                menores,
                                                infantes,
                                                0.0,
                                                widget.contenidoPaquete[13],
                                                widget.precioPaquete,
                                                widget.lformato,
                                                auth.idRegion);
                                            print(request);
                                            if (request is int) {
                                              Navigator.pushNamed(
                                                (context.mounted) ? context : context,
                                                '/ticket',
                                                arguments: {
                                                  'opcionRegreso': opcionRegreso,
                                                  'datos': widget.datos,
                                                  'pasajeros': widget.pasajeros,
                                                  'opcionPantalla': widget.opcionPantalla,
                                                  'nomHabitaciones': widget.nomHabitaciones,
                                                  'fechaSalida': widget.fechaSalida,
                                                  'categoria': int.parse(widget.contenidoPaquete[0]),
                                                  'idPaquete': widget.idPaquete,
                                                  'datosPantallaPaquete': widget.datosPantallaPaquete
                                                },
                                              );
                                            } else {
                                              print("Respuesta inesperada: $request");
                                            }
                                          }
                                        } finally {
                                          if (mounted) {
                                            setState(() => _isNavigating = false);
                                          }
                                        }
                                      },
                                      child: Text(
                                        'Continuar',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 50),
                              ],
                            ),
                          ),
                        ),
                      ),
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

class PantallaTicket extends StatefulWidget {
  const PantallaTicket({super.key});

  @override
  State<PantallaTicket> createState() => _PantallaTicket();
}

class _PantallaTicket extends State<PantallaTicket> {
  String tC = '';
  String opcionRegreso = '';
  String opcionPantalla = '';
  String pasajeros = '';
  String fechaSalida = '';
  List<String> datos = [];
  List<String> nomHabitaciones = [];
  int categoria = 0;
  String idPaquete = '';
  List<dynamic> datosPantallaPaquete = [];

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
  }

  Future<void> tipoDeCambios() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    print(response);
    setState(() {
      tC = response;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    opcionRegreso = arguments['opcionRegreso'];
    datos = arguments['datos'];
    pasajeros = arguments['pasajeros'];
    opcionPantalla = arguments['opcionPantalla'];
    nomHabitaciones = arguments['nomHabitaciones'];
    fechaSalida = arguments['fechaSalida'];
    categoria = arguments['categoria'];
    idPaquete = arguments['idPaquete'];
    datosPantallaPaquete = arguments['datosPantallaPaquete'];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            if (opcionRegreso == 'cambios') {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => Cambios(datos: datos, categoria: categoria, idPaquete: idPaquete),
                ),
                ModalRoute.withName('/infotour'),
              );
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Row(
          children: [
            Text(
              "Cambios",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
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
                MixpanelService.instance.track("Menu Deslizable Cambios", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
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
                      if (opcionPantalla == '1')
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Nuevo n. de pasajeros',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text('$pasajeros pasajeros'),
                            Text(nomHabitaciones[0]),
                          ],
                        ),
                      if (opcionPantalla == '2')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nueva fecha de salida',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 10),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(fechaSalida))),
                          ],
                        ),
                      if (opcionPantalla == '3')
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Nuevo Paquete contratado',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 1),
                            Text(datosPantallaPaquete[0]),
                            Text(datosPantallaPaquete[1]),
                            Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(datosPantallaPaquete[2]))),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 20, left: 5, bottom: 15),
              child: Divider(color: Color(0xFFFF8027), thickness: 1.5),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Image.asset('assets/images/ticket.png'),
                Padding(
                  padding: EdgeInsets.only(left: 20, top: 20),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Solicitud de cambio',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          TextButton(
                            onPressed: () {
                              String titulos = '';
                              if (opcionPantalla == '1') {
                                titulos = 'Pasajero agregado';
                                showDialog(
                                  context: (context.mounted) ? context : context,
                                  builder: (context) => PopUpDatosTickets(titulo: titulos, informacion: nomHabitaciones, opcionPantalla: opcionPantalla),
                                );
                              } else if (opcionPantalla == '2') {
                                titulos = 'Cambio de fecha';
                                List<String> informacion = [fechaSalida];
                                showDialog(
                                  context: (context.mounted) ? context : context,
                                  builder: (context) => PopUpDatosTickets(titulo: titulos, informacion: informacion, opcionPantalla: opcionPantalla),
                                );
                              } else {
                                titulos = 'Cambio de paquete';
                                showDialog(
                                  context: (context.mounted) ? context : context,
                                  builder: (context) => PopUpDatosTickets(titulo: titulos, informacion: datosPantallaPaquete, opcionPantalla: opcionPantalla),
                                );
                              }
                              /*
                              showDialog(
                                context: (context.mounted) ? context : context,
                                builder: (context) => PopUpDatosTickets(titulo: titulos, informacion: []),
                              );*/
                            },
                            child: Text('Ver detalles', style: TextStyle(color: Color(0XFFFF8027))),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            'En Proceso',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 12.5, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 19.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[Icon(Icons.schedule, color: Color(0XFF014C82))],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PackageImage extends StatefulWidget {
  final String url;
  final double width;
  final double height;

  const PackageImage({
    super.key,
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  State<PackageImage> createState() => _PackageImageState();
}

class _PackageImageState extends State<PackageImage> with AutomaticKeepAliveClientMixin {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = fetchImage(widget.url); // 👈 SOLO UNA VEZ
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // requerido por KeepAlive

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
            'assets/images/paqueteNuevo.png',
            width: widget.width,
            height: widget.height,
            fit: BoxFit.cover,
          );
        }

        return Image.memory(
          snapshot.data!,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.cover,
          cacheWidth: 400,
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true; // 🔒 NO se destruye al hacer scroll
}
