import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_stars/flutter_rating_stars.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:intl/intl.dart' show NumberFormat, DateFormat;
import 'dart:convert';
import 'apis_conecction.dart';
import 'db_favorites.dart';
import 'endDrawer.dart';
import 'popups.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import 'main.dart';
import 'dart:async';
import 'mixpanel_service.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';


String formatearNumero(String numero) {
  double valor = double.tryParse(numero) ?? 0;

  return valor % 1 == 0 ? valor.toInt().toString() : valor.toStringAsFixed(2).replaceAll(RegExp(r"0+$"), "").replaceAll(RegExp(r"\.$"), "");
}

class SeleccionPaqueteP extends StatefulWidget {
  const SeleccionPaqueteP({super.key});
  @override
  State<SeleccionPaqueteP> createState() => _SeleccionPaqueteP();
}

class _SeleccionPaqueteP extends State<SeleccionPaqueteP> with TickerProviderStateMixin {
  bool _isNavigating = false;
  List<String> conjunto = [];
  String tC = '';
  bool isLoading = false;
  bool isFavorito = false;
  bool isLoadingDetalles = true;
  final ScrollController _scrollControllerAll = ScrollController();
  int selectedIndexX = 0;
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  final double itemWidth = 195 + 16;
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  late List<Map<String, dynamic>> tabsLoop;
  int _seccionActual = 0;
  bool _init = false;
  String botonTexto = "Agregar al carrito";
  Timer? _timer;
  late String textoAlterno;
  bool _mostrandoAlterno = false;
  List<dynamic> detalles = [];
  List<List<String>> comentarios = [];
  List<List<String>> anios = [];
  List<List<String>> mesesDias = [];
  List<List<String>> diass = [];
  List<List<String>> ciudades = [];
  List<List<String>> descripciones = [];
  String incluyes = '';
  double precioMensual = 0.0;
  final List<Uint8List> imagenes = [];
  List<List<String>> nomHotel = [];
  List<List<String>> descripcionHot = [];
  final List<Map<String, dynamic>> tabss = [
    {"icon": Icons.search, "label": "Detalles"},
    {"icon": Icons.airline_seat_individual_suite, "label": "Hoteles"},
    {"icon": Icons.map_outlined, "label": "Itinerario"},
    {"icon": Icons.event, "label": "Fechas de salida"},
    {"icon": Icons.chat, "label": "Opiniones"},
  ];
  final List<Map<String, dynamic>> tabs = [
    {"icon": Icons.search, "label": "Incluye"},
    {"icon": Icons.airline_seat_individual_suite, "label": "Hoteles"},
    {"icon": Icons.map_outlined, "label": "Itinerario"},
    {"icon": Icons.event, "label": "Salidas"},
    {"icon": Icons.chat, "label": "Opiniones"},
  ];
  List<List<String>> continentes = [
    ['Europa'],
    ['Norte américa'],
    ['Sud américa'],
    ['Asia'],
    ['África'],
    ['Medio oriente'],
  ];
  List<List<String>> nomContinentes = [
    ['Europa'],
    ['Norte\namérica'],
    ['Sud\namérica'],
    ['Asia'],
    ['África'],
    ['Medio\noriente'],
  ];
  bool _isDisposed = false;

  void _onScroll() {
    int index = (_scrollController.offset / itemWidth).round();
    if (index != _currentIndex && index >= 0 && index < nomContinentes.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args is Map) {
        conjunto = List<String>.from(args['conjunto']);
        tC = args['tC'];
        precioMensual = args['precioMensual'];
        _cargarDetalles();
      } else {
        if (kDebugMode) {
          print('❌ Arguments no es un Map');
        }
      }
      _init = true;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      verificarFavorito();
    });
    _scrollController.addListener(_onScroll);
    _iniciarCiclo();
    tabsLoop = tabs;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _itemScrollController.jumpTo(index: 0);
      _seccionActual = 0;
    });
    _itemPositionsListener.itemPositions.addListener(() {
      final positions = _itemPositionsListener.itemPositions.value;
      if (positions.isEmpty) return;
      final visible = positions.where((item) => item.itemTrailingEdge > 0 && item.itemLeadingEdge < 1).toList();
      if (visible.isEmpty) return;
      visible.sort((a, b) => a.itemLeadingEdge.compareTo(b.itemLeadingEdge));
      final firstVisible = visible.first;
      if (_seccionActual != firstVisible.index) {
        if (mounted) {
          setState(() {
            _seccionActual = firstVisible.index;
          });
        }
      }
    });
  }

  Future<void> verificarFavorito() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (auth.isLoggedIn) {
      final existe = await DBHelper.existeViaje(
        auth.email,
        conjunto[7],
      );
      setState(() {
        isFavorito = existe;
      });
    }
  }

  Future<void> _cargarDetalles() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final incluye = await IncluyePaquete().incluyepaquete(auth.token, int.parse(conjunto[6]));
      if (_isDisposed) return;
      setState(() {
        incluyes = incluye['Incluye'];
      });
      print('Esto es el conjunto 6 ${conjunto[6]}');
      print('Esto es el conjunto 7 ${conjunto[7]}');
      final datosHotel = await DatosHotel().datoshotel(auth.token, int.parse(conjunto[6]));
      if (_isDisposed) return;
      //print(datosHotel);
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

      for (var element in datosHotel) {
        final hotel = element["Hotel"];
        nomHotel.add(['Hotel en ${hotel["Origen"]["Nombre"].trim()}']);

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
        print('Esto es imagenes s ${imagenes.length}');
      }
      final itinerario = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(conjunto[6]));
      if (_isDisposed) return;
      Map<String, dynamic> itinerarios = itinerario;
      String itinerarioHtml = itinerarios['Itinerario'] ?? '';
      String limpiarNotaEnCiudad(String texto) {
        final regexNota = RegExp(r'NOTA:.*$', caseSensitive: false, dotAll: true);
        return texto.replaceAll(regexNota, '').trim();
      }

      print('Esto es: $limpiarNotaEnCiudad');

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
      final calendario = await CalendarioInfoViaje().calendarioinfo(auth.token, conjunto[7]);
      if (_isDisposed) return;
      //print(calendario);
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

      final comentarioss = await DatosComentarios().datoscomentarios(auth.token, int.parse(conjunto[7]));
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

      if (kDebugMode) {
        print(datosHotel);
      }
      if (_isDisposed) return;
      if (mounted) {
        setState(() {
          detalles = datosHotel;
          comentarios = datosComentarios2;
          anios = aniosUnicos.map((anio) => [anio]).toList();
          mesesDias = fechass;
          isLoadingDetalles = false;
        });
      }
    } catch (e) {
      if (_isDisposed) return;
      if (!mounted) {
        setState(() {
          detalles = [];
          isLoadingDetalles = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollControllerAll.dispose();
    _timer?.cancel();
    _isDisposed = true;
    super.dispose();
  }

  void _irASeccion(int index) {
    _itemScrollController.scrollTo(index: index, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
  }

  Widget _buildSectionContent(String title) {
    switch (title) {
      case 'Incluye':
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
                      style: TextStyle(color: Colors.black, fontSize: 16, height: 1.6),
                    ),
                  ],
                ),
              )
              .toList();
        }
        return _sectionBody(
          title,
          List.generate(
            1,
            (i) => RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(children: agregarVinetas(incluyes)),
            ),
          ),
        );

      case 'Hoteles':
        return _sectionBody(
          title,
          List.generate(
            nomHotel.length,
            (i) => Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                GestureDetector(
                  onTap: () async {
                    final datosHotel = [descripcionHot[i][1], descripcionHot[i][4], descripcionHot[i][3], descripcionHot[i][5]];
                    //print(descripcionHot[i][2]);
                    int idHotel = int.parse(descripcionHot[i][2]);
                    showDialog(
                      context: (context.mounted) ? context : context,
                      builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                    );
                  },
                  child: Card(
                    color: Color(0xFFB1DEF8),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final datosHotel = [descripcionHot[i][1], descripcionHot[i][4], descripcionHot[i][3], descripcionHot[i][5]];
                            int idHotel = int.parse(descripcionHot[i][2]);
                            showDialog(
                              context: (context.mounted) ? context : context,
                              builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                            );
                          }, // Imagen click
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 140,
                              height: 160,
                              child: Stack(
                                children: [
                                  if (imagenes.isNotEmpty)
                                    Image.memory(
                                      imagenes[i],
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
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nomHotel[i][0],
                                style: TextStyle(color: Color(0xFF014C82), fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                              RatingStars(
                                value: double.parse(descripcionHot[i][0]),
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
                              SizedBox(height: 12),
                              Text(descripcionHot[i][1], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                              TextButton(
                                child: Text('Ver ubicación', style: TextStyle(color: Color(0xFF014C82))),
                                onPressed: () async {
                                  final datosHotel = [descripcionHot[i][1], descripcionHot[i][4], descripcionHot[i][3], descripcionHot[i][5]];
                                  int idHotel = int.parse(descripcionHot[i][2]);
                                  showDialog(
                                    context: (context.mounted) ? context : context,
                                    builder: (context) => CargarDetallesHotel(datos: datosHotel, idHotel: idHotel),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
        );
      case 'Itinerario':
        return _sectionBody(
          title,
          List.generate(
            diass.length,
            (i) => ListTile(
              title: Row(
                children: <Widget>[
                  Text(
                    '${diass[i][0]} de 10',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(ciudades[i][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  descripciones[i][0],
                  style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
                ),
              ),
            ),
          ),
        );
      case 'Salidas':
        return _sectionBody(
          title,
          List.generate(
            anios.length,
            (i) => ListTile(
              title: Text(
                'Año ${anios[i][0]}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 20),
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(mesesDias[i].length, (j) {
                    final partes = mesesDias[i][j].split(":");
                    final mes = partes[0];
                    final dias = partes[1].trim();
                    return RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$mes:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0XFF014C82), // azul rey para el mes
                            ),
                          ),
                          WidgetSpan(
                            child: SizedBox(width: 16), // <-- espacio de 16px
                          ),
                          TextSpan(
                            text: dias,
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.black, // negro para los días
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      case 'Opiniones':
        return _sectionBody(
          title,
          List.generate(
            comentarios.length,
            (i) => ListTile(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: '• ',
                          style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 25),
                        ),
                        TextSpan(
                          text: comentarios[i][0],
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        comentarios[i][2],
                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.star, color: Color(0XFFFF8027), size: 30),
                    ],
                  ),
                ],
              ),
              subtitle: Text(comentarios[i][1], style: TextStyle(fontWeight: FontWeight.w500)),
            ),
          ),
        );
      default:
        return SizedBox.shrink();
    }
  }

  Widget _sectionBody(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Color(0XFFB1DEF8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
          ),
          const SizedBox(height: 12),
          ...children,
          const SizedBox(height: 1),
        ],
      ),
    );
  }

  Future<Map<String, String>> cargarCiudadesIATA() async {
    final String contenido = await rootBundle.loadString('assets/ciudades_iata_ampliado.json');
    final List<dynamic> datos = jsonDecode(contenido);
    return {for (var item in datos) item['ciudad'].toString().toLowerCase(): item['codigo_iata'].toString().toUpperCase()};
  }

  void _iniciarCiclo() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 6));
      if (!mounted) break;

      setState(() {
        botonTexto = textoAlterno;
        _mostrandoAlterno = true;
      });

      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) break;

      setState(() {
        botonTexto = "Agregar al carrito";
        _mostrandoAlterno = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    textoAlterno = auth.isUSD
        ? (conjunto[4] == 'MXN')
            ? 'TOTAL \$${NumberFormat("#,###", "en_US").format(double.parse(conjunto[3]))} '
            : 'TOTAL \$${NumberFormat("#,###", "en_US").format(double.parse(conjunto[3]) * double.parse(tC))}'
        : (conjunto[4] == 'MXN')
            ? 'TOTAL \$${NumberFormat("#,###", "en_US").format(double.parse(conjunto[3]) / double.parse(tC))}'
            : 'TOTAL \$${NumberFormat("#,###", "en_US").format(double.parse(conjunto[3]))}';

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0XFFB1DEF8),
          appBar: AppBar(
            backgroundColor: Color(0XFFB1DEF8),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: ImagenPerfil(radius: 35 / 2),
                  /*CircleAvatar(
                    radius: 35 / 2,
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
                    MixpanelService.instance.track("Menu Deslizable Info Viaje", properties: {});
                    Scaffold.of(context).openEndDrawer();
                  },
                ),
              ),
            ],
            leading: IconButton(
              icon: Image.asset('assets/images/back.png', width: 25, height: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          endDrawer: EndDrawer(tC: tC),
          body: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.only(right: 10, left: 20, top: 10, bottom: 3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        conjunto[0],
                                        style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w800, fontSize: 22),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          conjunto[1],
                                          style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w800, fontSize: 22),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(Icons.sunny, color: Color(0XFFFF8027)),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(height: 7),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          auth.isUSD
                                              ? (conjunto[4] == 'MXN')
                                                  ? 'Desde \$${NumberFormat("#,###", "en_US").format(precioMensual)} mensuales'
                                                  : 'Desde \$${NumberFormat("#,###", "en_US").format(precioMensual * double.parse(tC))} mensuales'
                                              : (conjunto[4] == 'MXN')
                                                  ? 'Desde \$${NumberFormat("#,###", "en_US").format(precioMensual / double.parse(tC))} mensuales'
                                                  : 'Desde \$${NumberFormat("#,###", "en_US").format(precioMensual)} mensuales',
                                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                                        ),
                                        if (conjunto[5] != '0.0' || conjunto[5] != '0')
                                          Text(
                                            'Descuento aplicado ${formatearNumero(conjunto[5])}%',
                                            style: TextStyle(color: Color(0XFFFF8027), fontWeight: FontWeight.w500, fontSize: 11),
                                          ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: Icon(isFavorito ? Icons.favorite : Icons.favorite_border, color: Color(0XFF014C82), size: 35),
                                          onPressed: () async {
                                            AppsFlyerService.allEvent(
                                              'add_to_whishlist',
                                              {
                                                'nombre_Paquete': conjunto[0],
                                                'clave_Paquete': conjunto[7],
                                              },
                                            );
                                            if (!auth.isLoggedIn) {
                                              showDialog(context: context, builder: (context) => const DialogPrueba());
                                              return;
                                            }
                                            if (isFavorito) {
                                              // Si ya está guardado → eliminar
                                              await DBHelper.eliminarViaje(
                                                auth.email,
                                                conjunto[7],
                                              );
                                            } else {
                                              // Si no está guardado → insertar
                                              await DBHelper.guardarViaje({
                                                'clavePaquete': conjunto[7],
                                                'usuario': auth.email,
                                                'categoria': conjunto[15],
                                                'tipoCambio': tC,
                                                'nombrePaquete': conjunto[0],
                                                'dias': conjunto[1],
                                                'ciudades': conjunto[5],
                                                'precio': conjunto[3],
                                                'fechaGuardado': DateTime.now().toIso8601String(),
                                              });
                                            }
                                            final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
                                            print(datos);
                                            setState(() {
                                              isFavorito = !isFavorito;
                                              auth.setFavoritos(datos.length);
                                            });
                                            /*
                                            if (auth.isLoggedIn) {
                                              setState(() {
                                                isFavorito = !isFavorito;
                                              });
                                            } else {
                                              showDialog(context: context, builder: (context) => const DialogPrueba());
                                            }
                                            */
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      child: SizedBox(
                        width: double.infinity,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.only(right: 8, left: 8, top: 8, bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: List.generate(tabss.length, (index) {
                                    final isSelected = _seccionActual % tabss.length == index;
                                    return GestureDetector(
                                      onTap: () => _irASeccion(index),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 0, vertical: 3),
                                        decoration: BoxDecoration(color: isSelected ? Color(0XFFB1DEF8) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 30,
                                              height: 30,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  if (isSelected)
                                                    Container(
                                                      width: 28,
                                                      height: 28,
                                                      decoration: BoxDecoration(color: Color(0XFF0033A0), shape: BoxShape.circle),
                                                    ),
                                                  Icon(tabss[index]["icon"], color: isSelected ? Colors.white : Colors.grey),
                                                ],
                                              ),
                                            ),
                                            AnimatedSize(
                                              duration: const Duration(milliseconds: 300),
                                              curve: Curves.easeInOut,
                                              child: isSelected
                                                  ? Padding(
                                                      padding: const EdgeInsets.only(left: 5),
                                                      child: Text(
                                                        tabss[index]["label"],
                                                        style: const TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600),
                                                      ),
                                                    )
                                                  : const SizedBox.shrink(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25),
                      child: Stack(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.43,
                            child: Scrollbar(
                              thumbVisibility: true,
                              thickness: 10,
                              radius: Radius.circular(10),
                              //controller: _scrollControllerAll,
                              child: ScrollablePositionedList.builder(
                                itemCount: tabsLoop.length,
                                itemBuilder: (context, index) => _buildSectionContent(tabsLoop[index]['label']),
                                itemScrollController: _itemScrollController,
                                itemPositionsListener: _itemPositionsListener,
                              ),
                            ),
                          ),
                          if (isLoadingDetalles)
                            Positioned.fill(
                              child: Container(
                                color: Color(0XFFB1DEF8),
                                child: Center(child: Image.asset('assets/images/cargando_info.gif', fit: BoxFit.cover)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 25),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0XFFFF8027),
                          fixedSize: const Size(230, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            final response = await FechaPaquete().fechapaquete(token, conjunto[7]);
                            DateTime fecha = DateTime.parse(response);
                            String mes = DateFormat('MM', 'es_ES').format(fecha);
                            String anio = DateFormat('yyyy', 'es_ES').format(fecha);
                            if (kDebugMode) {
                              print(response);
                              print(mes);
                              print(anio);
                            }
                            final response2 = await ProvedorVuelo().provedorvuelo(token, conjunto[7]);
                            if (kDebugMode) {
                              print('Este es el provedor del vuelo$response2');
                              //print(ciudades[0]);
                              //print(ciudades.last);
                            }

                            final boletos = await IncluyePaquete().incluyepaquete(token, int.parse(conjunto[6]));
                            //print(boletos);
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
                              print(conjunto[14]);
                            }
                            List<String> datosNecesarios = [
                              conjunto[8], //0 id Moneda
                              conjunto[9], //1 Descripcion
                              conjunto[7], //2 Clave Paquete
                              conjunto[10], // 3 Internacional
                              conjunto[11], //4 Moneda Provedor
                              conjunto[12], //5 Moneda Provedor Clave
                              conjunto[13], //6 id Objeto Paquete
                              conjunto[14], //7 Tipo CambioPrevisto
                              conjunto[0], // 8 Categoria del Paquete
                            ];
                            //print('PASAME ESTO: $datosNecesarios');
                            if (kDebugMode) {
                              print('Esto es el conjunto $datosNecesarios');
                              print('id Paquete: ${conjunto[6]}');
                            }
                            MixpanelService.instance.track(
                              "Cotización iniciada",
                              properties: {
                                "paquete_id": conjunto[6],
                                "paquete_clave": conjunto[7],
                                "nombre_paquete": conjunto[0],
                                "origen": origenes,
                                "destino": destinos,
                                "fecha_mes": mes,
                                "fecha_anio": anio,
                                "provedor_id": (response2.length > 2 && response2[2].isNotEmpty) ? int.parse(response2[2]) : 0,
                                "precio": conjunto[3],
                              },
                            );

                            final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                            print('Esto es la Categoria: $Cat');
                            final valor = conjunto[15];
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
                              "add_to_Cart": "categoria: $categoriaNombre",
                            });

                            Navigator.pushNamed(
                              (context.mounted) ? context : context,
                              '/reservation',
                              arguments: {
                                'nombrePaquete': conjunto[0],
                                'idClave': conjunto[7],
                                'precio': conjunto[3],
                                'fecha': int.parse(mes),
                                'anio': int.parse(anio),
                                'provedor': (response2.length > 2 && response2[2].isNotEmpty) ? int.parse(response2[2]) : 0,
                                'diasViaje': int.parse(conjunto[1]),
                                'origen': origenes,
                                'destino': destinos,
                                'datosNecesarios': datosNecesarios,
                                'idPaquete': int.parse(conjunto[6]),
                              },
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AnimatedSwitcher(
                              duration: const Duration(seconds: 1),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(opacity: animation, child: child);
                              },
                              child: Text(
                                botonTexto,
                                key: ValueKey<String>(botonTexto),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 10),
                            AnimatedSwitcher(
                              duration: const Duration(seconds: 1),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(opacity: animation, child: child);
                              },
                              child: (_mostrandoAlterno == false) ? const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 20) : Container(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25),
                      child: Text(
                        '+ PAQUETES',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 22),
                      ),
                    ),
                    Padding(padding: EdgeInsets.only(left: 15, top: 8), child: _sugerencias()),
                    SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          Container(
            color: Color(0XFFB1DEF8),
            width: double.infinity,
            height: double.infinity,
            child: Center(child: Image.asset('assets/images/general.gif', fit: BoxFit.cover)),
          ),
      ],
    );
  }

  Widget _sugerencias() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _scrollController,
              child: Row(
                children: continentes.map((detalle) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: GestureDetector(
                      onTap: () async {
                        setState(() {
                          isLoading = true;
                        });
                        List<String> catPaquetes = [];
                        List<List<String>> unionPaquetes = [];
                        late int idCategoria;
                        try {
                          String continente = detalle[0].toUpperCase();
                          if (continente == 'MEDIO ORIENTE') {
                            continente = detalle[0].toUpperCase();
                          } else {
                            continente = detalle[0].toUpperCase().replaceAll(' ', '');
                          }
                          final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, continente);
                          idCategoria = response;
                          if (kDebugMode) {
                            print(response);
                          }
                          final response2 = await ClavePaquete().clavepaquete(auth.token, response, auth.idRegion);
                          for (var element in response2) {
                            catPaquetes = [];
                            catPaquetes.add(response.toString()); // 0 CategoriaPertenece
                            catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                            catPaquetes.add(element['Nombre']); // 2 Nombre
                            catPaquetes.add(element['Dias'].toString()); // 3 Dias
                            catPaquetes.add(element['Noches'].toString()); // 4 Noches
                            catPaquetes.add(element['PrecioPublico'].toString()); // 5 PrecioPublico
                            catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                            catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                            catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                            //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                            catPaquetes.add('destinosResponse.toString()'); //9 Destinos
                            catPaquetes.add(element['Descripcion']); //10 Descripcion
                            catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                            catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                            catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                            catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                            catPaquetes.add(element['TipoCambioPrevisto'].toString());

                            unionPaquetes.add(List.from(catPaquetes));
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
                        MixpanelService.instance.track("Continente seleccionado", properties: {"nombre_continente": detalle[0], "id_categoria": idCategoria, "cantidad_paquetes": unionPaquetes.length, 'Pantalla': 'Info del Paquete'});
                        Navigator.pushNamed((context.mounted) ? context : context, '/searchregions', arguments: {'continente': detalle[0], 'mes': '', 'numero': 0, 'anio': 0, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC});
                      },
                      child: SizedBox(
                        width: 120,
                        height: 80,
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 4,
                          color: Color(0xFF014C82),
                          child: Center(
                            child: Text(
                              detalle[0],
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, decoration: TextDecoration.underline, decorationColor: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(nomContinentes.length, (index) {
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  width: _currentIndex == index ? 10 : 10,
                  height: _currentIndex == index ? 10 : 10,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: _currentIndex == index ? Color(0XFFFF8027) : Colors.grey),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}
