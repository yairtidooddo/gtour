import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'endDrawer.dart';
import 'main.dart';
import 'mixpanel_service.dart';

final String baseUrl = "https://service.dooddo.com/api";

String formatearNumero(String numero) {
  double valor = double.tryParse(numero) ?? 0;

  return valor % 1 == 0 ? valor.toInt().toString() : valor.toStringAsFixed(2).replaceAll(RegExp(r"0+$"), "").replaceAll(RegExp(r"\.$"), "");
}

class SearchDate extends StatefulWidget {
  const SearchDate({super.key});
  @override
  State<SearchDate> createState() => _SearchDateState();
}

class _SearchDateState extends State<SearchDate> {
  int currentYear = DateTime.now().year;
  int currentMonth = DateTime.now().month;
  int monthOffset = 0;
  late int selectedYear;
  late String selectedMonth;
  late int isSelectedYear;
  late int selectedMonths;
  List<List<String>> unionPaquetes = [];
  List<String> nombres = [];
  List<String> numeros = [];
  DateTime mesdefault = DateTime.now();
  String pais = '';
  String tC = '';
  bool isLoading = false;
  int currentMonthIndex = DateTime.now().month - 1;
  late int idCategoria;
  bool _isNavigating = false;
  List<ScrollController> _horizontalControllers = [];
  late List<int> _pageIndex;
  final int itemsPerPage = 6;

  List<Map<String, dynamic>> getCurrent6Months() {
    List<Map<String, dynamic>> result = [];

    for (int i = 0; i < 6; i++) {
      DateTime date = DateTime(currentYear, currentMonth + monthOffset + i);
      if (date.year <= currentYear + 1) {
        result.add({'name': months[date.month - 1], 'month': date.month, 'year': date.year});
      }
    }

    return result;
  }

  List<String> months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

  int getMonthNumberFromName(String name) {
    List<String> months = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    return months.indexOf(name) + 1;
  }

  bool isPastMonth(int month, int year) {
    DateTime now = DateTime.now();
    return (year < now.year) || (year == now.year && month < now.month);
  }

  @override
  void initState() {
    super.initState();
    selectedYear = currentYear;
    isSelectedYear = currentYear;
    selectedMonth = '';
    _pageIndex = List.generate(nombres.length, (_) => 0);
    if (_pageIndex.length != nombres.length) {
      _pageIndex = List.generate(nombres.length, (_) => 0);
    }
    if (_horizontalControllers.length < nombres.length) {
      _horizontalControllers = List.generate(
        nombres.length,
        (_) => ScrollController(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;

    double word = orientation == Orientation.portrait ? 19 : 25;
    double padone = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    double padtwo = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    double sbone = orientation == Orientation.portrait ? 50 : 65;
    double wordeb = orientation == Orientation.portrait ? 25 : 25;
    double ebcalendar = orientation == Orientation.portrait ? 2.5 : 5;
    double crcalendar = orientation == Orientation.portrait ? 15 : 20;

    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    unionPaquetes = arguments['unionPaquetes'];
    nombres = arguments['nombres'];
    numeros = arguments['numeros'];
    int maxOffset = (12 - currentMonth) + 12;
    tC = arguments['tC'];

    if (unionPaquetes.isNotEmpty && unionPaquetes[10].isNotEmpty && unionPaquetes[0][10].isNotEmpty) {
      idCategoria = int.parse(unionPaquetes[0][10]);
    } else {
      idCategoria = 1;
    }

    //print(nombres);
    //print(numeros);
    //print(unionPaquetes);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: kIsWeb ? Colors.white : Color(0XFFB1DEF8),
          appBar: AppBar(
            backgroundColor: kIsWeb ? Colors.white : Color(0XFFB1DEF8),
            title: kIsWeb
                ? HeaderWeb(
                    tipoCambio: tC,
                    isLoading: (value) {
                      setState(() => isLoading = value);
                    },
                  )
                : Text(
                    'Selecciona tu fecha de salida',
                    style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: word),
                  ),
            automaticallyImplyLeading: false,
            leading: kIsWeb
                ? null
                : IconButton(
                    icon: Image.asset('assets/images/back.png', width: 25, height: 25),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
            actions: kIsWeb
                ? [
                    Builder(
                      builder: (context) => IconButton(
                        icon: ImagenPerfil(radius: 50 / 2),
                        onPressed: () {
                          MixpanelService.instance.track("Menu Deslizable Home", properties: {});
                          Scaffold.of(context).openEndDrawer();
                        },
                      ),
                    ),
                  ]
                : [],
          ),
          endDrawer: kIsWeb ? EndDrawer(tC: tC) : null,
          body: Column(
            children: <Widget>[
              //No borrar
              /*
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padone, vertical: 1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelectedYear ? Color(0xFFFF8027) : Color(0xFFF5F5F5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  ),
                  onPressed: () {
                    setState(() {
                      selectedYear = currentYear;
                      selectedMonth = '';
                      isSelectedYear = !isSelectedYear;
                      isSelectedNextYear = false;
                    });
                  },
                  child: Text(
                    '$currentYear',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: wordeb,
                      color: isSelectedYear ? Color(0xFFF5F5F5) : Color(0xFFFF8027),
                    ),
                  ),
                ),
                SizedBox(width: sbone),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelectedNextYear ? Color(0xFFFF8027) : Color(0xFFF5F5F5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                  ),
                  onPressed: () {
                    setState(() {
                      selectedYear = currentYear + 1;
                      selectedMonth = '';
                      isSelectedNextYear = !isSelectedNextYear;
                      isSelectedYear = false;
                    });
                  },
                  child: Text(
                    '${currentYear + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: wordeb,
                      color: isSelectedNextYear ? Color(0xFFF5F5F5) : Color(0xFFFF8027),
                    ),
                  ),
                ),
              ],
            ),
          ),
          */
              kIsWeb ? SizedBox(height: 20) : Container(),
              kIsWeb ? Padding(padding: EdgeInsets.only(left: 50), child: Row(children: <Widget>[Text('Selecciona tu fecha de salida', style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 40))])) : Container(),
              kIsWeb ? SizedBox(height: 10) : Container(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padone, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(color: isSelectedYear == currentYear ? Color(0xFFFF8027) : Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        '$currentYear',
                        style: TextStyle(fontSize: wordeb, color: (isSelectedYear == currentYear ? Colors.white : Color(0xFFFF8027)), fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(width: sbone),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(color: isSelectedYear == currentYear + 1 ? Color(0xFFFF8027) : Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        '${currentYear + 1}',
                        style: TextStyle(fontSize: wordeb, color: (isSelectedYear == currentYear + 1 ? Colors.white : Color(0xFFFF8027))),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25),
              //No borrar este codigo
              /*
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padtwo),
            child: GridView.count(
              crossAxisCount: 4,
              crossAxisSpacing: crcalendar,
              mainAxisSpacing: 10,
              childAspectRatio: ebcalendar,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: List.generate(months.length, (index) {
                bool isDisabled = isPastMonth(index + 1, selectedYear);
                bool isSelected = months[index] == selectedMonth;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Color(0xFFFF8027) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.all(0),
                  ),
                  onPressed:
                      isDisabled
                          ? null
                          : () async {
                            setState(() {
                              isLoading = true;
                              selectedMonth = months[index];
                            });
                            unionPaquetes.clear();
                            try {
                              int mes = months.indexOf(selectedMonth) + 1;
                              List<String> catPaquetes = [];
                              for (var index in numeros) {
                                final response = await FiltroDias().filtrodias(token, int.parse(index), selectedYear, mes);
                                int count = 0;
                                for (var element in response) {
                                  if (count >= 7) break;
                                  catPaquetes = [];
                                  catPaquetes.add(nombres[int.parse(index)]);
                                  catPaquetes.add(element['ClavePaquete'].toString());
                                  catPaquetes.add(element['Nombre']);
                                  catPaquetes.add(element['Dias'].toString());
                                  catPaquetes.add(element['Noches'].toString());
                                  catPaquetes.add(element['PrecioPublico'].toString());
                                  catPaquetes.add(element['Moneda']['id_moneda'].toString());
                                  catPaquetes.add(element['Moneda']['Clave']);
                                  catPaquetes.add(element['IdPaquete'].toString());
                                  final destinosResponse = await Destinos().destinos(token, element['IdPaquete']);
                                  catPaquetes.add(destinosResponse.toString());
                                  unionPaquetes.add(List.from(catPaquetes));
                                  count++;
                                }
                              }
                            } catch (e) {
                              print("Error: $e");
                            } finally {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          },
                  child: Text(
                    months[index],
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected ? Colors.white : (isDisabled ? Colors.white : Color(0xFFFF8027)),
                    ),
                    //),
                  ),
                );
              }),
            ),
          ),
          */
              kIsWeb
                  ? Padding(
                      padding: EdgeInsets.symmetric(horizontal: padtwo),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: <Widget>[
                        IconButton(
                          onPressed: monthOffset >= 6
                              ? () {
                                  setState(() {
                                    monthOffset -= 6;
                                    List<Map<String, dynamic>> visibleMonths = getCurrent6Months();
                                    for (var m in visibleMonths) {
                                      if (kDebugMode) {
                                        print('${m['name']} ${m['year']}');
                                      }
                                    }
                                    int countCurrentYear = visibleMonths.where((m) => m['year'] == currentYear).length;
                                    int countNextYear = visibleMonths.where((m) => m['year'] == currentYear + 1).length;
                                    isSelectedYear = countNextYear > countCurrentYear ? currentYear + 1 : currentYear;
                                  });
                                }
                              : null,
                          icon: Icon(Icons.arrow_back_ios, color: Color(0xFFFF8027)),
                        ),
                        ...getCurrent6Months().map(
                          (monthData) {
                            String monthName = monthData['name'];
                            int monthNumber = monthData['month'];
                            int year = monthData['year'];
                            bool isSelected = monthName == selectedMonth && year == isSelectedYear;
                            return TextButton(
                              onPressed: () async {
                                if (_isNavigating) return;
                                setState(() => _isNavigating = true);
                                try {
                                  setState(() {
                                    selectedMonth = monthName;
                                    selectedMonths = monthNumber;
                                    isSelectedYear = year;
                                    isLoading = true;

                                    if (kDebugMode) {
                                      print('Seleccionaste: $selectedMonth de $isSelectedYear');
                                    }
                                  });

                                  MixpanelService.instance.track("Mes seleccionado", properties: {"mes": selectedMonth, "numero_mes": selectedMonths, "anio": isSelectedYear});
                                  unionPaquetes.clear();
                                  try {
                                    List<String> catPaquetes = [];
                                    for (int i = 0; i < numeros.length; i++) {
                                      final nombreCategoria = nombres[i];
                                      final numeroCategoria = int.parse(numeros[i]);
                                      final response = await FiltroDias().filtrodias(auth.token, numeroCategoria, year, monthNumber);
                                      int count = 0;
                                      for (var element in response) {
                                        if (count >= 7) break;
                                        catPaquetes = [];
                                        catPaquetes.add(nombreCategoria);
                                        catPaquetes.add(element['ClavePaquete'].toString());
                                        catPaquetes.add(element['Nombre']);
                                        catPaquetes.add(element['Dias'].toString());
                                        catPaquetes.add(element['Noches'].toString());
                                        catPaquetes.add(element['PrecioPublico'].toString());
                                        catPaquetes.add(element['Moneda']['id_moneda'].toString());
                                        catPaquetes.add(element['Moneda']['Clave']);
                                        catPaquetes.add(element['IdPaquete'].toString());
                                        //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                        catPaquetes.add('destinosResponse.toString()');
                                        catPaquetes.add(numeros[i]);
                                        catPaquetes.add(element['Descripcion']); //11 Descripcion
                                        catPaquetes.add(element['Internacional'].toString()); // 12 Internacional
                                        catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //13 Moneda Provedor id_moneda
                                        catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //14 Moneda Proveedor Clave
                                        catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //15 ID Objeto
                                        catPaquetes.add(element['TipoCambioPrevisto'].toString());
                                        unionPaquetes.add(List.from(catPaquetes));
                                        count++;
                                      }
                                    }
                                    if (kDebugMode) {
                                      print(unionPaquetes);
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
                                } finally {
                                  if (mounted) {
                                    setState(() => _isNavigating = false);
                                  }
                                }
                              },
                              child: Text(monthName,
                                  style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Color(0xFFFF8027) : Colors.black)), //color: isSelected ? Colors.black: Color(0xFFFF8027))),
                            );
                          },
                        ).toList(),
                        IconButton(
                          onPressed: monthOffset + 6 <= maxOffset
                              ? () {
                                  setState(() {
                                    monthOffset += 6;
                                    List<Map<String, dynamic>> visibleMonths = getCurrent6Months();
                                    for (var m in visibleMonths) {
                                      if (kDebugMode) {
                                        print('${m['name']} ${m['year']}');
                                      }
                                    }
                                    int countCurrentYear = visibleMonths.where((m) => m['year'] == currentYear).length;
                                    int countNextYear = visibleMonths.where((m) => m['year'] == currentYear + 1).length;
                                    isSelectedYear = countNextYear > countCurrentYear ? currentYear + 1 : currentYear;
                                  });
                                }
                              : null,
                          icon: Icon(Icons.arrow_forward_ios, color: Color(0xFFFF8027)),
                        ),
                      ]))
                  : Padding(
                      padding: EdgeInsets.symmetric(horizontal: padtwo),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          IconButton(
                            onPressed: monthOffset >= 6
                                ? () {
                                    setState(() {
                                      monthOffset -= 6;
                                      List<Map<String, dynamic>> visibleMonths = getCurrent6Months();
                                      for (var m in visibleMonths) {
                                        if (kDebugMode) {
                                          print('${m['name']} ${m['year']}');
                                        }
                                      }
                                      int countCurrentYear = visibleMonths.where((m) => m['year'] == currentYear).length;
                                      int countNextYear = visibleMonths.where((m) => m['year'] == currentYear + 1).length;
                                      isSelectedYear = countNextYear > countCurrentYear ? currentYear + 1 : currentYear;
                                    });
                                  }
                                : null,
                            icon: Icon(Icons.arrow_back_ios, color: Color(0xFFFF8027)),
                          ),
                          SizedBox(
                            height: 70,
                            width: 255,
                            child: GridView.count(
                              crossAxisCount: 3,
                              crossAxisSpacing: crcalendar,
                              mainAxisSpacing: 10,
                              childAspectRatio: ebcalendar,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              children: getCurrent6Months().map((monthData) {
                                String monthName = monthData['name'];
                                int monthNumber = monthData['month'];
                                int year = monthData['year'];
                                bool isSelected = monthName == selectedMonth && year == isSelectedYear;

                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isSelected ? Color(0xFFFF8027) : Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: EdgeInsets.all(1.5),
                                  ),
                                  onPressed: () async {
                                    if (_isNavigating) return;
                                    setState(() => _isNavigating = true);
                                    try {
                                      setState(() {
                                        selectedMonth = monthName;
                                        selectedMonths = monthNumber;
                                        isSelectedYear = year;
                                        isLoading = true;

                                        if (kDebugMode) {
                                          print('Seleccionaste: $selectedMonth de $isSelectedYear');
                                        }
                                      });
                                      AppsFlyerService.allEvent(
                                        'search_Fechas',
                                        {
                                          'Mes a Buscar': selectedMonth,
                                          'Anio del Viaje': isSelectedYear,
                                        },
                                      );
                                      MixpanelService.instance.track("Mes seleccionado", properties: {"mes": selectedMonth, "numero_mes": selectedMonths, "anio": isSelectedYear});
                                      unionPaquetes.clear();
                                      try {
                                        List<String> catPaquetes = [];
                                        for (int i = 0; i < numeros.length; i++) {
                                          final nombreCategoria = nombres[i];
                                          final numeroCategoria = int.parse(numeros[i]);
                                          final response = await FiltroDias().filtrodias(auth.token, numeroCategoria, year, monthNumber);
                                          int count = 0;
                                          for (var element in response) {
                                            if (count >= 7) break;
                                            catPaquetes = [];
                                            catPaquetes.add(nombreCategoria);
                                            catPaquetes.add(element['ClavePaquete'].toString());
                                            catPaquetes.add(element['Nombre']);
                                            catPaquetes.add(element['Dias'].toString());
                                            catPaquetes.add(element['Noches'].toString());
                                            catPaquetes.add(element['PrecioPublico'].toString());
                                            catPaquetes.add(element['Moneda']['id_moneda'].toString());
                                            catPaquetes.add(element['Moneda']['Clave']);
                                            catPaquetes.add(element['IdPaquete'].toString());
                                            //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                            catPaquetes.add('destinosResponse.toString()');
                                            catPaquetes.add(numeros[i]);
                                            catPaquetes.add(element['Descripcion']); //11 Descripcion
                                            catPaquetes.add(element['Internacional'].toString()); // 12 Internacional
                                            catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //13 Moneda Provedor id_moneda
                                            catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //14 Moneda Proveedor Clave
                                            catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //15 ID Objeto
                                            catPaquetes.add(element['TipoCambioPrevisto'].toString());
                                            unionPaquetes.add(List.from(catPaquetes));
                                            count++;
                                          }
                                        }
                                        if (kDebugMode) {
                                          print(unionPaquetes);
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
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isNavigating = false);
                                      }
                                    }
                                  },
                                  child: Text(monthName, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Color(0xFFFF8027))),
                                );
                              }).toList(),
                            ),
                          ),
                          IconButton(
                            onPressed: monthOffset + 6 <= maxOffset
                                ? () {
                                    setState(() {
                                      monthOffset += 6;
                                      List<Map<String, dynamic>> visibleMonths = getCurrent6Months();
                                      for (var m in visibleMonths) {
                                        if (kDebugMode) {
                                          print('${m['name']} ${m['year']}');
                                        }
                                      }
                                      int countCurrentYear = visibleMonths.where((m) => m['year'] == currentYear).length;
                                      int countNextYear = visibleMonths.where((m) => m['year'] == currentYear + 1).length;
                                      isSelectedYear = countNextYear > countCurrentYear ? currentYear + 1 : currentYear;
                                    });
                                  }
                                : null,
                            icon: Icon(Icons.arrow_forward_ios, color: Color(0xFFFF8027)),
                          ),
                        ],
                      ),
                    ),
              SizedBox(height: 20),
              kIsWeb
                  ? Expanded(
                      child: Stack(
                        children: [
                          if (isLoading) Image.asset('assets/images/disponibilidad.gif', height: 550, fit: BoxFit.cover),
                          SingleChildScrollView(
                            child: Column(children: <Widget>[
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 50),
                                child: Column(children: <Widget>[
                                  ...List.generate(nombres.length, (index) {
                                    if (_horizontalControllers.length != nombres.length) {
                                      _horizontalControllers = List.generate(nombres.length, (_) => ScrollController());
                                    }
                                    String categoria = nombres[index].split(' ')[0];
                                    pais = nombres[index];
                                    List<List<String>> detallesFiltrados = unionPaquetes.where((detalle) {
                                      return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                                    }).toList();
                                    bool contieneElemento = detallesFiltrados.expand((e) => e).contains(nombres[index]);
                                    return Column(
                                      children: <Widget>[
                                        contieneElemento
                                            ? Container(
                                                padding: EdgeInsets.all(20),
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                                  child: Row(
                                                    children: [
                                                      (selectedMonth == '')
                                                          ? Text(
                                                              'Paquetes a ${nombres[index]}',
                                                              style: TextStyle(color: Color(0xFF014C82), fontSize: 20, fontWeight: FontWeight.bold),
                                                              textAlign: TextAlign.right,
                                                            )
                                                          : Text(
                                                              'Paquetes en $selectedMonth a ${nombres[index]}',
                                                              style: TextStyle(color: Color(0xFF014C82), fontSize: 17, fontWeight: FontWeight.bold),
                                                              textAlign: TextAlign.right,
                                                            ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        SingleChildScrollView(
                                          controller: _horizontalControllers[index],
                                          physics: NeverScrollableScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: [
                                              ...detallesFiltrados.map((detalle) {
                                                return Padding(
                                                  padding: EdgeInsets.symmetric(horizontal: 30),
                                                  child: SizedBox(
                                                    width: 175,
                                                    height: 230,
                                                    child: GestureDetector(
                                                      onTap: () async {
                                                        if (_isNavigating) return;
                                                        setState(() => _isNavigating = true);
                                                        try {
                                                          //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                                          final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                                          //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                                          String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                          List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                          List<String> unicos = elementos.toSet().toList();
                                                          List<String> conjunto = [
                                                            detalle[2], // 0 Nombre del Paquete
                                                            detalle[3], // 1 Dias
                                                            detalle[4], // 2 Noches
                                                            detalle[5], // 3 PrecioPublico
                                                            detalle[7], // 4 Moneda Clave
                                                            unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                                            detalle[8], // 6 IdPaquete
                                                            detalle[1], // 7 ClavePaquete
                                                            detalle[6], // 8 Moneda ID_Moneda
                                                            detalle[11], // 9 Descripcion
                                                            detalle[12], // 10 Internacional
                                                            detalle[13], // 11 Moneda Proveedor
                                                            detalle[14], // 12 Moneda Proveedor Clave
                                                            detalle[15], // 13 id Objeto Paquete
                                                            detalle[16], // 14 Tipo de CambioPrevisto
                                                            detalle[0],
                                                          ];

                                                          if (kDebugMode) {
                                                            print(conjunto);
                                                          }
                                                          /*
                                                        late int fecha;
                                                        late int anio;
                                                        if (selectedMonth.isEmpty) {
                                                          fecha = DateTime.now().month;
                                                          anio = DateTime.now().year;
                                                        } else {
                                                          fecha = months.indexOf(selectedMonth) + 1;
                                                          anio = isSelectedYear;
                                                        }
                                                        if (kDebugMode) {
                                                          print(detalle[1]);
                                                        }
                                                        List<String> sugPaquetes = [];
                                                        List<List<String>> suge = [];
                                                        final catPaquetes = await NuevoCategoriaPaquete().categoriapaquete(auth.token, detalle[0]);
                                                        final sugerencias = await ClavePaquete().clavepaquete(auth.token, catPaquetes);
                                                        int count = 0;
                                                        for (var element in sugerencias) {
                                                          if (count >= 10) break;
                                                          sugPaquetes = [];
                                                          sugPaquetes.add(response.toString()); // 0 CategoriaPertenece
                                                          sugPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                                                          sugPaquetes.add(element['Nombre']); // 2 Nombre
                                                          sugPaquetes.add(element['Dias'].toString()); // 3 Dias
                                                          sugPaquetes.add(element['Noches'].toString()); // 4 Noches
                                                          sugPaquetes.add(element['PrecioPublico'].toString()); // 5 PrecioPublico
                                                          sugPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                                                          sugPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                                                          sugPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                                                          //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                                          sugPaquetes.add('destinosResponse.toString()'); //9 Destinos
                                                          sugPaquetes.add(element['Descripcion']); //10 Descripcion
                                                          sugPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                                                          sugPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                                                          sugPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                                                          sugPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                                                          sugPaquetes.add(element['TipoCambioPrevisto'].toString());
                                                          suge.add(List.from(sugPaquetes));
                                                          count++;
                                                        }
                                                        */
                                                          final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);

                                                          Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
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
                                                                if (detalle[9] != '0.0' || detalle[9] != '0')
                                                                  Padding(
                                                                    padding: const EdgeInsets.only(right: 5),
                                                                    child: Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                                      decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                                      child: Text(
                                                                        '${formatearNumero(detalle[9])}% de descuento',
                                                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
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
                                                                                    : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                                : (detalle[7] == 'MXN')
                                                                                    ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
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
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Stack(
                                                            children: [
                                                              ClipRRect(
                                                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                                                child: Image.network(
                                                                  '$baseUrl/Trip/Package/${detalle[1]}/Miniatura',
                                                                  height: 129,
                                                                  width: 190,
                                                                  fit: BoxFit.cover,
                                                                  errorBuilder: (context, error, stackTrace) {
                                                                    return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                                                                  },
                                                                  loadingBuilder: (context, child, loadingProgress) {
                                                                    if (loadingProgress == null) return child;
                                                                    return Container(
                                                                      height: 129,
                                                                      width: 190,
                                                                      color: Colors.grey.shade200,
                                                                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Container(
                                                            decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                            child: Padding(
                                                              padding: const EdgeInsets.only(left: 7),
                                                              child: Row(
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(detalle[2], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                            child: Align(
                                                              alignment: Alignment.centerLeft,
                                                              child: Text(
                                                                '${detalle[3]} días',
                                                                style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                                maxLines: 1,
                                                              ),
                                                            ),
                                                          ),
                                                          Spacer(),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                                color: Color(0XFFFF8027),
                                                                child: Padding(
                                                                  padding: EdgeInsets.only(left: 7, right: 7),
                                                                  child: const Text(
                                                                    '10% de descuento',
                                                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Spacer(),
                                                          Padding(
                                                            padding: const EdgeInsets.only(right: 10),
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Text(
                                                                  auth.isUSD
                                                                      ? (detalle[7] == 'MXN')
                                                                            ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                            : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                      : (detalle[7] == 'MXN')
                                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                  style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Spacer(),
                                                        ],
                                                      ),
                                                    ),

                                                    */
                                                    ),
                                                  ),
                                                );
                                              }),
                                              /*
                                                  contieneElemento
                                                      ? GestureDetector(
                                                          onTap: () async {
                                                            if (_isNavigating) return;
                                                            setState(() => _isNavigating = true);
                                                            try {
                                                              setState(() {
                                                                isLoading = true;
                                                              });
                                                              List<String> catPaquetes = [];
                                                              List<List<String>> unionPaquetes = [];
                                                              print(nombres[index]);
                                                              late int idCategoria;
                                                              try {
                                                                final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, nombres[index]);
                                                                idCategoria = response;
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
                                                                print("Error: $e");
                                                              } finally {
                                                                setState(() {
                                                                  isLoading = false;
                                                                });
                                                              }

                                                              Navigator.pushNamed(
                                                                (context.mounted) ? context : context,
                                                                '/searchregions',
                                                                arguments: {'continente': nombres[index], 'mes': '', 'numero': 0, 'anio': isSelectedYear, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                                                              );
                                                            } finally {
                                                              if (mounted) {
                                                                setState(() => _isNavigating = false);
                                                              }
                                                            }
                                                          },
                                                          child: Card(
                                                            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius: BorderRadius.circular(12),
                                                              side: BorderSide(color: Color(0xFFFF8027), width: 1),
                                                            ),
                                                            child: Container(
                                                              width: 195,
                                                              height: 205,
                                                              decoration: BoxDecoration(color: Color(0XFFB1DEF8), borderRadius: BorderRadius.circular(12)),
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                children: [
                                                                  Icon(Icons.add_circle_outline_outlined, color: Color(0xFFFF8027), size: 65),
                                                                  SizedBox(height: 15),
                                                                  Text(
                                                                    'tours mas',
                                                                    style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.w600, fontSize: 15),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                      : Container(),
                                                  */
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        contieneElemento
                                            ? Padding(
                                                padding: EdgeInsets.only(top: 10, left: MediaQuery.of(context).size.width * 0.04),
                                                child: Row(
                                                  children: [
                                                    ElevatedButton(
                                                      onPressed: () async {
                                                        if (_isNavigating) return;
                                                        setState(() => _isNavigating = true);
                                                        try {
                                                          setState(() {
                                                            isLoading = true;
                                                          });
                                                          List<String> catPaquetes = [];
                                                          List<List<String>> unionPaquetes = [];
                                                          print(nombres[index]);
                                                          //late int idCategoria;
                                                          try {
                                                            final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, nombres[index]);
                                                            idCategoria = response;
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
                                                            print("Error: $e");
                                                          } finally {
                                                            setState(() {
                                                              isLoading = false;
                                                            });
                                                          }
                                                          /*
                                                          Navigator.pushNamed(
                                                            (context.mounted) ? context : context,
                                                            '/searchregions',
                                                            arguments: {'continente': nombres[index], 'mes': '', 'numero': 0, 'anio': isSelectedYear, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                                                          );
                                                          */
                                                          //MaterialPageRoute(builder: (context) => SearchRegionsWeb());
                                                          print(unionPaquetes);
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => SearchRegionsWeb(
                                                                unionPaquetes: unionPaquetes,
                                                                tC: tC,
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
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(20),
                                                        ),
                                                      ),
                                                      child: const Text(
                                                        'Ver más',
                                                        style: TextStyle(color: Colors.white),
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    IconButton(
                                                      icon: const Icon(Icons.arrow_back_ios),
                                                      onPressed: () {
                                                        _horizontalControllers[index].animateTo(
                                                          _horizontalControllers[index].offset - 200,
                                                          duration: const Duration(milliseconds: 300),
                                                          curve: Curves.easeOut,
                                                        );
                                                      },
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(Icons.arrow_forward_ios),
                                                      onPressed: () {
                                                        _horizontalControllers[index].animateTo(
                                                          _horizontalControllers[index].offset + 200,
                                                          duration: const Duration(milliseconds: 300),
                                                          curve: Curves.easeOut,
                                                        );
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                      ],
                                    );
                                  }),
                                ]),
                              ),
                              SizedBox(height: 20),
                              FooterWeb(),
                            ]),
                          ),
                        ],
                      ),
                    )
                  : Expanded(
                      child: Stack(
                        children: [
                          if (isLoading) Image.asset('assets/images/disponibilidad.gif', height: 550, fit: BoxFit.cover),
                          SingleChildScrollView(
                            child: Padding(
                              padding: EdgeInsets.only(left: 20),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return SingleChildScrollView(
                                    child: Column(
                                      children: List.generate(nombres.length, (index) {
                                        String categoria = nombres[index].split(' ')[0];
                                        pais = nombres[index];
                                        List<List<String>> detallesFiltrados = unionPaquetes.where((detalle) {
                                          return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                                        }).toList();
                                        bool contieneElemento = detallesFiltrados.expand((e) => e).contains(nombres[index]);
                                        return Column(
                                          children: <Widget>[
                                            contieneElemento
                                                ? Container(
                                                    padding: EdgeInsets.all(8.0),
                                                    child: Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: 10),
                                                      child: Row(
                                                        children: [
                                                          (selectedMonth == '')
                                                              ? Text(
                                                                  'Paquetes a ${nombres[index]}',
                                                                  style: TextStyle(color: Color(0xFF014C82), fontSize: 20, fontWeight: FontWeight.bold),
                                                                  textAlign: TextAlign.right,
                                                                )
                                                              : Text(
                                                                  'Paquetes en $selectedMonth a ${nombres[index]}',
                                                                  style: TextStyle(color: Color(0xFF014C82), fontSize: 17, fontWeight: FontWeight.bold),
                                                                  textAlign: TextAlign.right,
                                                                ),
                                                        ],
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox.shrink(),
                                            SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                children: [
                                                  ...detallesFiltrados.map((detalle) {
                                                    return Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 5),
                                                      child: SizedBox(
                                                        width: 175,
                                                        height: 230,
                                                        child: GestureDetector(
                                                          onTap: () async {
                                                            if (_isNavigating) return;
                                                            setState(() => _isNavigating = true);
                                                            try {
                                                              //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                                              final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                                              //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                                              String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                              List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                              List<String> unicos = elementos.toSet().toList();
                                                              List<String> conjunto = [
                                                                detalle[2], // 0 Nombre del Paquete
                                                                detalle[3], // 1 Dias
                                                                detalle[4], // 2 Noches
                                                                detalle[5], // 3 PrecioPublico
                                                                detalle[7], // 4 Moneda Clave
                                                                unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                                                detalle[8], // 6 IdPaquete
                                                                detalle[1], // 7 ClavePaquete
                                                                detalle[6], // 8 Moneda ID_Moneda
                                                                detalle[11], // 9 Descripcion
                                                                detalle[12], // 10 Internacional
                                                                detalle[13], // 11 Moneda Proveedor
                                                                detalle[14], // 12 Moneda Proveedor Clave
                                                                detalle[15], // 13 id Objeto Paquete
                                                                detalle[16], // 14 Tipo de CambioPrevisto
                                                                detalle[0],
                                                              ];

                                                              if (kDebugMode) {
                                                                print(conjunto);
                                                              }
                                                              /*
                                                        late int fecha;
                                                        late int anio;
                                                        if (selectedMonth.isEmpty) {
                                                          fecha = DateTime.now().month;
                                                          anio = DateTime.now().year;
                                                        } else {
                                                          fecha = months.indexOf(selectedMonth) + 1;
                                                          anio = isSelectedYear;
                                                        }
                                                        if (kDebugMode) {
                                                          print(detalle[1]);
                                                        }
                                                        List<String> sugPaquetes = [];
                                                        List<List<String>> suge = [];
                                                        final catPaquetes = await NuevoCategoriaPaquete().categoriapaquete(auth.token, detalle[0]);
                                                        final sugerencias = await ClavePaquete().clavepaquete(auth.token, catPaquetes);
                                                        int count = 0;
                                                        for (var element in sugerencias) {
                                                          if (count >= 10) break;
                                                          sugPaquetes = [];
                                                          sugPaquetes.add(response.toString()); // 0 CategoriaPertenece
                                                          sugPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                                                          sugPaquetes.add(element['Nombre']); // 2 Nombre
                                                          sugPaquetes.add(element['Dias'].toString()); // 3 Dias
                                                          sugPaquetes.add(element['Noches'].toString()); // 4 Noches
                                                          sugPaquetes.add(element['PrecioPublico'].toString()); // 5 PrecioPublico
                                                          sugPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                                                          sugPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                                                          sugPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                                                          //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                                          sugPaquetes.add('destinosResponse.toString()'); //9 Destinos
                                                          sugPaquetes.add(element['Descripcion']); //10 Descripcion
                                                          sugPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                                                          sugPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                                                          sugPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                                                          sugPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                                                          sugPaquetes.add(element['TipoCambioPrevisto'].toString());
                                                          suge.add(List.from(sugPaquetes));
                                                          count++;
                                                        }
                                                        */
                                                              final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);

                                                              Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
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
                                                                    if (detalle[9] != '0.0')
                                                                      Padding(
                                                                        padding: const EdgeInsets.only(right: 5),
                                                                        child: Container(
                                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                                          decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                                          child: Text(
                                                                            '${formatearNumero(detalle[9])}% de descuento',
                                                                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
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
                                                                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                                    : (detalle[7] == 'MXN')
                                                                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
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
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Stack(
                                                            children: [
                                                              ClipRRect(
                                                                borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                                                child: Image.network(
                                                                  '$baseUrl/Trip/Package/${detalle[1]}/Miniatura',
                                                                  height: 129,
                                                                  width: 190,
                                                                  fit: BoxFit.cover,
                                                                  errorBuilder: (context, error, stackTrace) {
                                                                    return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                                                                  },
                                                                  loadingBuilder: (context, child, loadingProgress) {
                                                                    if (loadingProgress == null) return child;
                                                                    return Container(
                                                                      height: 129,
                                                                      width: 190,
                                                                      color: Colors.grey.shade200,
                                                                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Container(
                                                            decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                            child: Padding(
                                                              padding: const EdgeInsets.only(left: 7),
                                                              child: Row(
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(detalle[2], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                            child: Align(
                                                              alignment: Alignment.centerLeft,
                                                              child: Text(
                                                                '${detalle[3]} días',
                                                                style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                                maxLines: 1,
                                                              ),
                                                            ),
                                                          ),
                                                          Spacer(),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.end,
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                                color: Color(0XFFFF8027),
                                                                child: Padding(
                                                                  padding: EdgeInsets.only(left: 7, right: 7),
                                                                  child: const Text(
                                                                    '10% de descuento',
                                                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          Spacer(),
                                                          Padding(
                                                            padding: const EdgeInsets.only(right: 10),
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Text(
                                                                  auth.isUSD
                                                                      ? (detalle[7] == 'MXN')
                                                                            ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                            : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                      : (detalle[7] == 'MXN')
                                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                  style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Spacer(),
                                                        ],
                                                      ),
                                                    ),

                                                    */
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                  contieneElemento
                                                      ? GestureDetector(
                                                          onTap: () async {
                                                            if (_isNavigating) return;
                                                            setState(() => _isNavigating = true);
                                                            try {
                                                              setState(() {
                                                                isLoading = true;
                                                              });
                                                              List<String> catPaquetes = [];
                                                              List<List<String>> unionPaquetes = [];
                                                              print(nombres[index]);
                                                              late int idCategoria;
                                                              try {
                                                                final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, nombres[index]);
                                                                idCategoria = response;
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
                                                                print("Error: $e");
                                                              } finally {
                                                                setState(() {
                                                                  isLoading = false;
                                                                });
                                                              }
                                                              AppsFlyerService.allEvent(
                                                                'search_Categorias',
                                                                {
                                                                  'id_Categoria': 'Categoria: $idCategoria',
                                                                  'Busqueda de Categoria':'Nombre de la Categoria: ${nombres[index]}',
                                                                },
                                                              );
                                                              Navigator.pushNamed(
                                                                (context.mounted) ? context : context,
                                                                '/searchregions',
                                                                arguments: {'continente': nombres[index], 'mes': '', 'numero': 0, 'anio': isSelectedYear, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                                                              );
                                                            } finally {
                                                              if (mounted) {
                                                                setState(() => _isNavigating = false);
                                                              }
                                                            }
                                                          },
                                                          child: Card(
                                                            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius: BorderRadius.circular(12),
                                                              side: BorderSide(color: Color(0xFFFF8027), width: 1),
                                                            ),
                                                            child: Container(
                                                              width: 195,
                                                              height: 205,
                                                              decoration: BoxDecoration(color: Color(0XFFB1DEF8), borderRadius: BorderRadius.circular(12)),
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.center,
                                                                children: [
                                                                  Icon(Icons.add_circle_outline_outlined, color: Color(0xFFFF8027), size: 65),
                                                                  SizedBox(height: 15),
                                                                  Text(
                                                                    'tours mas',
                                                                    style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.w600, fontSize: 15),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                      : Container(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}

class SearchRegions extends StatefulWidget {
  const SearchRegions({super.key});
  @override
  State<SearchRegions> createState() => _SearchRegions();
}

class _SearchRegions extends State<SearchRegions> {
  final ScrollController _controller = ScrollController();
  List<List<String>> unionPaquetes = [];
  String continente = '';
  String mes = '';
  String nombrePaquete = '';
  String tC = '';
  double _sliderValue = 30;
  late int numero;
  late int anio;
  late int idCategoria;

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
  bool isLoading = false;
  bool _isNavigating = false;

  final List<GlobalKey> _cardKeys = [];
  //double _maxCardHeight = 0;

  @override
  void initState() {
    super.initState();
    //WidgetsBinding.instance.addPostFrameCallback((_) => _calcularAlturaMaxima());
    Future.delayed(Duration.zero, () {
      final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
      setState(() {
        continente = arguments['continente'];
        mes = arguments['mes'];
        unionPaquetes = arguments['unionPaquetes'];
        numero = arguments['numero'];
        anio = arguments['anio'];
        tC = arguments['tC'];
        if (unionPaquetes.isNotEmpty && unionPaquetes[0].isNotEmpty && unionPaquetes[0][0].isNotEmpty) {
          idCategoria = int.parse(unionPaquetes[0][0]);
        } else {
          idCategoria = 1;
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
/*
  void _calcularAlturaMaxima() {
    double alturaMax = 0;
    for (var key in _cardKeys) {
      final context = key.currentContext;
      if (context != null) {
        final renderBox = context.findRenderObject() as RenderBox;
        final height = renderBox.size.height;
        if (height > alturaMax) {
          alturaMax = height;
        }
      }
    }

    if (mounted && alturaMax > 0 && alturaMax != _maxCardHeight) {
      setState(() {
        _maxCardHeight = alturaMax;
      });
    }
  }
  */

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0XFFB1DEF8),
          appBar: AppBar(
            title: Padding(
              padding: EdgeInsets.only(left: 15),
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      children: <TextSpan>[
                        TextSpan(
                          text: 'Ofertas $continente',
                          style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.bold, fontSize: 25),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Color(0XFFB1DEF8),
            leading: IconButton(
              icon: Image.asset('assets/images/back.png', width: 25, height: 25),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    children: <Widget>[
                      SizedBox(height: 20),
                      _barraDias(),
                      SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Color(0XFFB1DEF8),
                            borderRadius: BorderRadius.circular(15),
                            //border: Border.all(color: Colors.orange, width: 1.5),
                          ),
                          padding: EdgeInsets.only(top: 10),
                          child: RawScrollbar(
                            thumbVisibility: true,
                            trackVisibility: true,
                            controller: _controller,
                            thumbColor: Colors.orange,
                            trackColor: Colors.white,
                            thickness: 6,
                            radius: Radius.circular(10),
                            child: SingleChildScrollView(
                              controller: _controller,
                              child: Padding(padding: EdgeInsets.only(right: 15), child: _listaPaquetes()),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 50),
                      Text(
                        'Mejores ofertas',
                        style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: 23),
                      ),
                      SizedBox(height: 10),
                      _listaContinentes(),
                    ],
                  ),
                ),
              ],
            ),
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

  Widget _barraDias() {
    return Column(
      children: <Widget>[
        Row(
          children: [
            Text(
              'Duración Maxima de viaje:',
              style: TextStyle(color: Color(0xFF014C82), fontSize: 20, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0),
          child: SizedBox(
            height: 70,
            child: Stack(
              children: [
                SliderTheme(
                  data: SliderThemeData(trackHeight: 8.0, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 15)),
                  child: Slider(
                    min: 1,
                    max: 30,
                    value: _sliderValue,
                    onChanged: (double newValue) {
                      setState(() {
                        _sliderValue = newValue;
                      });
                    },
                    activeColor: Colors.white,
                    inactiveColor: Colors.white,
                    thumbColor: Colors.orange,
                  ),
                ),
                Positioned(
                  left: (_sliderValue / 30) * (MediaQuery.of(context).size.width - 90),
                  top: 51,
                  child: Text(
                    '${_sliderValue.toStringAsFixed(0)} días',
                    style: TextStyle(color: Color(0xFF014C82), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _listaPaquetes() {
    List<List<String>> getFilteredDetails() {
      if (_sliderValue == 30) {
        return unionPaquetes;
      }
      int sliderIntValue = _sliderValue.toInt();
      return unionPaquetes.where((detalle) {
        int days = int.tryParse(detalle[3].split(' ')[0]) ?? 0;
        return days <= sliderIntValue;
      }).toList();
    }

    List<List<String>> filteredDetails = getFilteredDetails();
    _cardKeys.clear();
    _cardKeys.addAll(List.generate(filteredDetails.length, (_) => GlobalKey()));

    return Column(
      children: List.generate((filteredDetails.length / 2).ceil(), (rowIndex) {
        final int index1 = rowIndex * 2;
        final int index2 = index1 + 1;

        final detalle1 = filteredDetails[index1];
        final detalle2 = index2 < filteredDetails.length ? filteredDetails[index2] : null;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            children: [
              Expanded(child: _buildCard(detalle1, index1)),
              SizedBox(width: 10),
              Expanded(child: detalle2 != null ? _buildCard(detalle2, index2) : SizedBox()),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCard(List<String> detalle, int index) {
    final auth = Provider.of<AuthProvider>(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () async {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
              final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
              //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
              String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
              List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
              List<String> unicos = elementos.toSet().toList();
              List<String> conjunto = [
                detalle[2], // 0 Nombre del Paquete
                detalle[3], // 1 Dias
                detalle[4], // 2 Noches
                detalle[5], // 3 PrecioPublico
                detalle[7], // 4 Moneda Clave
                unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                detalle[8], // 6 IdPaquete
                detalle[1], // 7 ClavePaquete
                detalle[6], // 8 Moneda ID_Moneda
                detalle[10], // 9 Descripcion
                detalle[11], // 10 Internacional
                detalle[12], // 11 Moneda Proveedor
                detalle[13], // 12 Moneda Proveedor Clave
                detalle[14], // 13 id Objeto Paquete
                detalle[15], // 14 Tipo de CambioPrevisto
                detalle[0],
              ];
              final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
              Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          },
          child: SizedBox(
            width: 160,
            height: 240,
            child: Container(
              key: _cardKeys[index],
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
                        if (detalle[9] != '0.0')
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                '${formatearNumero(detalle[9])}% de descuento',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                              ),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 5, left: 10, right: 10),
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
                                            : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                        : (detalle[7] == 'MXN')
                                            ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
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
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                          child: Image.network(
                            '$baseUrl/Trip/Package/${detalle[1]}/Miniatura',
                            height: 129,
                            width: 190,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(height: imageHeight, width: double.infinity, alignment: Alignment.center, child: CircularProgressIndicator());
                            },
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(color: Color(0XFFFF8027)),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(detalle[2], style: TextStyle(fontSize: 10.6, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10, top: 2.5),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${detalle[3]} días',
                          style: const TextStyle(fontSize: 9, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                          maxLines: 1,
                        ),
                      ),
                    ),
                    Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                          color: Color(0XFFFF8027),
                          child: Padding(
                            padding: EdgeInsets.only(left: 7, right: 7),
                            child: const Text(
                              '10% de descuento',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            auth.isUSD
                                ? (detalle[7] == 'MXN')
                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                : (detalle[7] == 'MXN')
                                ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                  ],
                ),
              ),
              */
            ),
          ),
        );
      },
    );
  }

  Widget _listaContinentes() {
    final auth = Provider.of<AuthProvider>(context);
    return GridView.builder(
      itemCount: continentes.length,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 155, mainAxisExtent: 100, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () async {
            if (kDebugMode) {
              print(continentes[index][0]);
            }
            unionPaquetes.clear();
            setState(() {
              continente = '';
              isLoading = true; // Se borra primero
            });
            List<String> catPaquetes = [];

            try {
              String continenteNombre = continentes[index][0].toUpperCase();
              if (continenteNombre == 'MEDIO ORIENTE') {
                continenteNombre = continentes[index][0].toUpperCase();
              } else {
                continenteNombre = continentes[index][0].toUpperCase().replaceAll(' ', '');
              }

              final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, continenteNombre);
              idCategoria = response;
              print(response);
              final response2 = await ClavePaquete().clavepaquete(auth.token, response, auth.idRegion);
              for (var element in response2) {
                catPaquetes = [];
                catPaquetes.add(response.toString()); // 0
                catPaquetes.add(element['ClavePaquete'].toString()); // 1
                catPaquetes.add(element['Nombre']); // 2
                catPaquetes.add(element['Dias'].toString()); // 3
                catPaquetes.add(element['Noches'].toString()); // 4
                final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5
                catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6
                catPaquetes.add(element['Moneda']['Clave']); // 7
                catPaquetes.add(element['IdPaquete'].toString()); // 8
                //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9
                catPaquetes.add(element['Descripcion']); //10
                catPaquetes.add(element['Internacional'].toString()); //11
                catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12
                catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13
                catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14
                catPaquetes.add(element['TipoCambioPrevisto'].toString());

                unionPaquetes.add(List.from(catPaquetes));
              }

              setState(() {
                unionPaquetes;
                continente = continentes[index][0];
              });
              AppsFlyerService.allEvent(
                'search_Categorias',
                {
                  'id_Categoria': 'Categoria: $idCategoria',
                  'Busqueda de Categoria':'Nombre de la Categoria: ${continentes[index][0]}',
                },
              );
              MixpanelService.instance.track("Continente seleccionado", properties: {"continente": continentes[index][0], "cantidad_paquetes": unionPaquetes.length});
            } catch (e) {
              print("Error: $e");
            } finally {
              setState(() {
                isLoading = false;
              });
            }
          },
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 4,
            color: Color(0xFF014C82),
            child: Center(
              child: Text(
                nomContinentes[index][0],
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, decoration: TextDecoration.underline, decorationColor: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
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
    _imageFuture = fetchImage(widget.url);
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
  bool get wantKeepAlive => true;
}

class SearchRegionsWeb extends StatefulWidget {
  final List<List<String>> unionPaquetes;
  final String tC;
  const SearchRegionsWeb({super.key, required this.unionPaquetes, required this.tC});
  @override
  State<SearchRegionsWeb> createState() => _SearchRegionsWeb();
}

class _SearchRegionsWeb extends State<SearchRegionsWeb> {
  double _sliderValue = 30;
  bool isLoading = false;
  bool _isNavigating = false;
  bool _showFechasDrawer = false;
  bool _showItinerarioDrawer = false;
  int currentPage = 0;
  final int itemsPerPage = 10;
  List<String> conjunto = [];

  List<List<String>> get filteredPaquetes {
    if (_sliderValue == 30) {
      return widget.unionPaquetes;
    }

    final sliderInt = _sliderValue.toInt();

    return widget.unionPaquetes.where((detalle) {
      final days = int.tryParse(detalle[3].split(' ')[0]) ?? 0;
      return days <= sliderInt;
    }).toList();
  }

  int get totalPages {
    return (filteredPaquetes.length / itemsPerPage).ceil();
  }

  List<List<String>> get currentItems {
    final start = currentPage * itemsPerPage;
    final end = (start + itemsPerPage > filteredPaquetes.length) ? filteredPaquetes.length : start + itemsPerPage;

    return filteredPaquetes.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0XFFF5F5F5),
          appBar: AppBar(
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
          ),
          endDrawer: EndDrawer(tC: widget.tC),
          drawer: EndDrawer(tC: widget.tC),
          body: ListView(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    _barraDias(),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 35),
                      child: _listaPaquetes(),
                    ),
                    if (totalPages > 1) _pagination(),
                    SizedBox(height: 30),
                  ],
                ),
              ),
              FooterWeb(),
            ],
          ),
        ),
        if (_showFechasDrawer || _showItinerarioDrawer)
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _showFechasDrawer = false;
                  _showItinerarioDrawer = false;
                });
              },
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),

        WebFechasDrawer(
          isOpen: _showFechasDrawer,
          width: MediaQuery.of(context).size.width * 0.5,
          onClose: () {
            setState(() {
              _showFechasDrawer = false;
            });
          }, detalles: conjunto,
        ),
        WebItinerarioDrawer(
          isOpen: _showItinerarioDrawer,
          width: MediaQuery.of(context).size.width * 0.5,
          onClose: () {
            setState(() {
              _showItinerarioDrawer = false;
            });
          }, detalles: conjunto,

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

  Widget _barraDias() {
    return Column(
      children: <Widget>[
        Row(
          children: [
            Text(
              'Duración de viaje:',
              style: TextStyle(color: Color(0xFF014C82), fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0),
          child: SizedBox(
            height: 70,
            child: Stack(
              children: [
                SliderTheme(
                  data: SliderThemeData(trackHeight: 8.0, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 15)),
                  child: Slider(
                    min: 1,
                    max: 30,
                    value: _sliderValue,
                    onChanged: (double newValue) {
                      setState(() {
                        _sliderValue = newValue;
                      });
                      if (currentPage >= totalPages) {
                        currentPage = 0;
                      }
                    },
                    activeColor: Color(0XFFB1DEF8),
                    inactiveColor: Color(0XFFB1DEF8),
                    thumbColor: Colors.orange,
                  ),
                ),
                Positioned(
                  left: (_sliderValue / 30) * (MediaQuery.of(context).size.width - 90),
                  top: 51,
                  child: Text(
                    '${_sliderValue.toInt()} días',
                    style: TextStyle(color: Color(0xFF014C82), fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _listaPaquetes() {
    final auth = Provider.of<AuthProvider>(context);
    if (currentItems.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'No hay paquetes disponibles con estos días',
          style: TextStyle(fontSize: 16),
        ),
      );
    }
    return Column(
      children: List.generate(currentItems.length, (index) {
        String ciudades = currentItems[index][16].toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
        List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
        List<String> unicos = elementos.toSet().toList();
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
                      child: PackageImageWeb(
                        url: 'https://service.dooddo.com/api/Trip/Package/${currentItems[index][1]}/Miniatura',
                        width: 750,
                        height: 400,
                      ),
                    ),
                    Positioned(
                      bottom: 30,
                      left: 25,
                      child: Text(
                        currentItems[index][2],
                        style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 35),
                      ),
                    ),
                    if (currentItems[index][9] != '0.0' && currentItems[index][9] != '0')
                      Positioned(
                        top: 30,
                        left: 25,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4),
                          decoration: BoxDecoration(color: Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            '${formatearNumero(currentItems[index][9])}% de descuento',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 17),
                          ),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          currentItems[index][2],
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 30),
                        ),
                        SizedBox(height: 25),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: 'VISITAS: ',
                                style: TextStyle(fontWeight: FontWeight.w900, color: Color(0XFF7A7474)),
                              ),
                              TextSpan(
                                text: unicos.toString().replaceAll('[', '').replaceAll(']', ''),
                                style: TextStyle(fontWeight: FontWeight.normal, color: Color(0XFF7A7474)),
                              ),
                            ],
                          ),
                        ),
                        /*
                        Text(
                          'VISITAS: ${unicos.toString().replaceAll('[', '').replaceAll(']', '')}',
                          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0XFF7A7474)),
                        ),
                        */
                        SizedBox(height: 15),
                        Row(
                          children: <Widget>[
                            Icon(Icons.sunny, color: Color(0XFF7A7474)),
                            SizedBox(width: 10),
                            Text(
                              '${currentItems[index][3]} días',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF7A7474)),
                            ),
                          ],
                        ),
                        Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(
                                'Desde:',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0XFF014C82)),
                              ),
                              Text(
                                auth.isUSD
                                    ? (currentItems[index][7] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format(double.parse(currentItems[index][5]))} ${currentItems[index][7]}'
                                        : '\$${NumberFormat("#,###", "en_US").format(double.parse(currentItems[index][5]) * double.parse(widget.tC))} MXN'
                                    : (currentItems[index][7] == 'MXN')
                                        ? '\$${NumberFormat("#,###", "en_US").format(double.parse(currentItems[index][5]) / double.parse(widget.tC))} USD'
                                        : '\$${NumberFormat("#,###", "en_US").format(double.parse(currentItems[index][5]))} ${currentItems[index][7]}',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 30, color: Color(0XFF014C82)),
                              ),
                            ]),
                            Column(children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0XFFFF8027),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                                ),
                                onPressed: () async{
                                  final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, currentItems[index][1], auth.idRegion);
                                  conjunto = [
                                    currentItems[index][2], // 0 Nombre del Paquete
                                    currentItems[index][3], // 1 Dias
                                    currentItems[index][4], // 2 Noches
                                    currentItems[index][5], // 3 PrecioPublico
                                    currentItems[index][7], // 4 Moneda Clave
                                    unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                    currentItems[index][8], // 6 IdPaquete
                                    currentItems[index][1], // 7 ClavePaquete
                                    currentItems[index][6], // 8 Moneda ID_Moneda
                                    currentItems[index][10], // 9 Descripcion
                                    currentItems[index][11], // 10 Internacional
                                    currentItems[index][12], // 11 Moneda Proveedor
                                    currentItems[index][13], // 12 Moneda Proveedor Clave
                                    currentItems[index][14], // 13 id Objeto Paquete
                                    currentItems[index][15], // 14 Tipo de CambioPrevisto
                                    currentItems[index][0], // 15 Categoria del Paquete
                                    precioMensual.toString(), // 16 Precio Mensual
                                    widget.tC // 17 Tipo de Cambio
                                  ];
                                  setState(() {
                                    _showFechasDrawer = true;
                                  });
                                },
                                child: Text('Ver fechas', style: TextStyle(color: Colors.white, fontSize: 20)),
                              ),
                              SizedBox(height: 20),
                              ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0XFFFF8027),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: EdgeInsets.symmetric(horizontal: 21, vertical: 15),
                                  ),
                                  onPressed: () async{
                                    final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, currentItems[index][1], auth.idRegion);
                                    conjunto = [
                                      currentItems[index][2], // 0 Nombre del Paquete
                                      currentItems[index][3], // 1 Dias
                                      currentItems[index][4], // 2 Noches
                                      currentItems[index][5], // 3 PrecioPublico
                                      currentItems[index][7], // 4 Moneda Clave
                                      unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                      currentItems[index][8], // 6 IdPaquete
                                      currentItems[index][1], // 7 ClavePaquete
                                      currentItems[index][6], // 8 Moneda ID_Moneda
                                      currentItems[index][10], // 9 Descripcion
                                      currentItems[index][11], // 10 Internacional
                                      currentItems[index][12], // 11 Moneda Proveedor
                                      currentItems[index][13], // 12 Moneda Proveedor Clave
                                      currentItems[index][14], // 13 id Objeto Paquete
                                      currentItems[index][15], // 14 Tipo de CambioPrevisto
                                      currentItems[index][0], // 15 Categoria del Paquete
                                      precioMensual.toString(), // 16 Precio Mensual
                                      widget.tC // 17 Tipo de Cambio
                                    ];
                                    setState(() {
                                      _showItinerarioDrawer = true;
                                    });
                                  },
                                  child: Text(
                                    'Ver itinerario',
                                    style: TextStyle(color: Colors.white, fontSize: 20),
                                  )),
                            ]),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _pagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0XFFFF8027)),
          onPressed: currentPage > 0 ? () => setState(() => currentPage--) : null,
        ),
        ...List.generate(totalPages, (index) {
          final isSelected = index == currentPage;
          return InkWell(
            onTap: () => setState(() => currentPage = index),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  //shape: BoxShape.circle,
                  //color: isSelected ? Colors.orange : Colors.transparent,
                  ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isSelected ? Color(0xFFFF8027) : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
        IconButton(
          icon: const Icon(Icons.chevron_right, color: Color(0XFFFF8027)),
          onPressed: currentPage < totalPages - 1 ? () => setState(() => currentPage++) : null,
        ),
      ],
    );
  }

  Widget _buildCard(List<String> detalle, int index) {
    final auth = Provider.of<AuthProvider>(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onTap: () async {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
              final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
              //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
              String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
              List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
              List<String> unicos = elementos.toSet().toList();
              List<String> conjunto = [
                detalle[2], // 0 Nombre del Paquete
                detalle[3], // 1 Dias
                detalle[4], // 2 Noches
                detalle[5], // 3 PrecioPublico
                detalle[7], // 4 Moneda Clave
                unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                detalle[8], // 6 IdPaquete
                detalle[1], // 7 ClavePaquete
                detalle[6], // 8 Moneda ID_Moneda
                detalle[10], // 9 Descripcion
                detalle[11], // 10 Internacional
                detalle[12], // 11 Moneda Proveedor
                detalle[13], // 12 Moneda Proveedor Clave
                detalle[14], // 13 id Objeto Paquete
                detalle[15], // 14 Tipo de CambioPrevisto
                detalle[0],
              ];
              final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
              Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': widget.tC, 'precioMensual': precioMensual});
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          },
          child: SizedBox(
            width: 160,
            height: 240,
            child: Container(
              //key: _cardKeys[index],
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
                        if (detalle[9] == '0.0' || detalle[9] == '0')
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                              child: Text(
                                '${formatearNumero(detalle[9])}% de descuento',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                              ),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 5, left: 10, right: 10),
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
                                  /*
                                  Text(
                                    auth.isUSD
                                        ? (detalle[7] == 'MXN')
                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                        : (detalle[7] == 'MXN')
                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                  ),
                                  */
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
            ),
          ),
        );
      },
    );
  }
}

class PackageImageWeb extends StatefulWidget {
  final String url;
  final double width;
  final double height;

  const PackageImageWeb({
    super.key,
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  State<PackageImageWeb> createState() => _PackageImageWeb();
}

class _PackageImageWeb extends State<PackageImageWeb> with AutomaticKeepAliveClientMixin {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = fetchImage(widget.url);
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
          filterQuality: FilterQuality.high,
          //cacheWidth: 400,
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}

/*
class SearchDays extends StatefulWidget {
  const SearchDays({super.key});
  @override
  State<SearchDays> createState() => _SearchDaysState();
}

class _SearchDaysState extends State<SearchDays> {
  final ScrollController _controller = ScrollController();
  String continente = '';
  String mes = '';
  String nombrePaquete = '';
  double _sliderValue = 30;
  late int numero;
  late int anio;
  List<GlobalKey> _cardKeys = [];
  double _maxCardHeight = 0;

  @override
  void initState() {
    super.initState();
    _cardKeys = List.generate(100, (index) => GlobalKey());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      double maxHeight = 0;
      for (var key in _cardKeys) {
        final context = key.currentContext;
        if (context != null) {
          final box = context.findRenderObject() as RenderBox;
          maxHeight = box.size.height > maxHeight ? box.size.height : maxHeight;
        }
      }

      if (maxHeight != _maxCardHeight) {
        setState(() {
          _maxCardHeight = maxHeight;
        });
      }
    });

    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    continente = arguments['continente'];
    mes = arguments['mes'];
    List<List<String>> unionPaquetes = arguments['unionPaquetes'];
    numero = arguments['numero'];
    anio = arguments['anio'];
    if (kDebugMode) {
      print(anio);
    }

    List<List<String>> getFilteredDetails() {
      if (_sliderValue == 30) {
        return unionPaquetes;
      }
      int sliderIntValue = _sliderValue.toInt();
      return unionPaquetes.where((detalle) {
        int days = int.tryParse(detalle[3].split(' ')[0]) ?? 0;
        return days <= sliderIntValue;
      }).toList();
    }

    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;

    double padone = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    double padtwo = orientation == Orientation.portrait ? screenWidth * 0.02 : screenHeight * 0.06;

    List<List<String>> filteredDetails = getFilteredDetails();

    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        title: Padding(
          padding: EdgeInsets.only(left: 15),
          child: Row(
            children: [
              Text.rich(
                TextSpan(
                  children: <TextSpan>[
                    TextSpan(
                      text: continente,
                      style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.bold, fontSize: 25),
                    ),
                    TextSpan(
                      text: '\nSalidas ',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF014C82)),
                    ),
                    TextSpan(
                      text: mes,
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF014C82)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Color(0XFFB1DEF8),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: <Widget>[
          SizedBox(height: 25),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padone),
            child: Row(
              children: [
                Text(
                  'Duración Maxima de viaje:',
                  style: TextStyle(color: Color(0xFF014C82), fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padtwo),
            child: SizedBox(
              height: 70,
              child: Stack(
                children: [
                  SliderTheme(
                    data: SliderThemeData(trackHeight: 8.0, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 15)),
                    child: Slider(
                      min: 1,
                      max: 30,
                      value: _sliderValue,
                      onChanged: (double newValue) {
                        setState(() {
                          _sliderValue = newValue;
                        });
                      },
                      activeColor: Colors.white,
                      inactiveColor: Colors.white,
                      thumbColor: Colors.orange,
                    ),
                  ),
                  Positioned(
                    left: (_sliderValue / 30) * (MediaQuery.of(context).size.width - 90),
                    top: 51,
                    child: Text(
                      '${_sliderValue.toStringAsFixed(0)} días',
                      style: TextStyle(color: Color(0xFF014C82), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Expanded(
            child: Stack(
              children: [
                Positioned(right: 0, top: 0, bottom: 0, child: Container(width: 8, color: Colors.white)),
                DraggableScrollbar.rrect(
                  controller: _controller,
                  backgroundColor: Colors.orange,
                  heightScrollThumb: 100,
                  child: ListView(
                    controller: _controller,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          double screenWidth = constraints.maxWidth;
                          int crossAxisCount = (screenWidth / 200).floor();
                          crossAxisCount = crossAxisCount > 0 ? crossAxisCount : 1;
                          double spacing = 10;
                          double cardWidth = (screenWidth - (spacing * (crossAxisCount - 1))) / crossAxisCount;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: 15,
                            children: List.generate(filteredDetails.length, (index) {
                              final detalle = filteredDetails[index];
                              return SizedBox(
                                width: cardWidth,
                                child: GestureDetector(
                                  onTap: () async {
                                    final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                    final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                    final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                    String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                    List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                    List<String> unicos = elementos.toSet().toList();
                                    List<String> conjunto = [
                                      detalle[2], // 0 Nombre del Paquete
                                      detalle[3], // 1 Dias
                                      detalle[4], // 2 Noches
                                      detalle[5], // 3 PrecioPublico
                                      detalle[7], // 4 Moneda Clave
                                      unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', ''), // 5 Ciudades,
                                      detalle[8], // 6 IdPaquete
                                      detalle[1], // 7 ClavePaquete
                                      detalle[6], // 8 Moneda ID_Moneda
                                      detalle[10], // 9 Descripcion
                                      detalle[11], // 10 Internacional
                                      detalle[12], // 11 Moneda Proveedor
                                      detalle[13], // 12 Moneda Proveedor Clave
                                      detalle[14], // 13 id Objeto Paquete
                                      detalle[15], // 14 Tipo de CambioPrevisto
                                    ];

                                    print(conjunto);

                                    Navigator.pushNamed(
                                      (context.mounted) ? context : context,
                                      '/select',
                                      arguments: {
                                        'response': response,
                                        'itinerario': response3,
                                        'conjunto': conjunto,
                                        'fecha': numero,
                                        'anio': anio,
                                        //'tC': tC,
                                      },
                                    );
                                  },
                                  child: SizedBox(
                                    key: _cardKeys[index],
                                    height: _maxCardHeight > 0 ? _maxCardHeight : null,
                                    child: Card(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      child: ClipRect(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Stack(
                                              children: [
                                                ClipRRect(
                                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                                  child: Image.network('$baseUrl/Trip/Package/${detalle[1]}/Miniatura', height: 135, width: double.infinity, fit: BoxFit.cover),
                                                ),
                                                Positioned(
                                                  top: 25,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
                                                    color: Color(0XFFFF8027),
                                                    child: Padding(
                                                      padding: EdgeInsets.only(left: 10, right: 10),
                                                      child: const Text(
                                                        '-10% de descuento',
                                                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 7),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 5,
                                                  right: 1,
                                                  child: IconButton(
                                                    onPressed: () {
                                                      auth.isLoggedIn ? null : showDialog(context: context, builder: (context) => const DialogPrueba());
                                                    },
                                                    icon: ClipOval(child: Image.asset('assets/images/heart.png', width: 25, height: 25, fit: BoxFit.cover)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              color: Color(0XFFFF8027),
                                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              child: Text(detalle[2], style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(left: 10, top: 4, right: 10),
                                              child: Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: 'Desde: \$${detalle[5]} ${detalle[7]}',
                                                      style: TextStyle(fontSize: 8.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                    ),
                                                    TextSpan(
                                                      text: ' \$3,750 USD',
                                                      style: TextStyle(fontSize: 8, color: Color(0XFFFF8027)),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(left: 10, top: 4, bottom: 6, right: 10),
                                              child: Row(
                                                children: [
                                                  Icon(Icons.location_on_outlined, color: Color(0xFF014C82), size: 13),
                                                  Expanded(
                                                    child: Text(
                                                      detalle.length > 9 && detalle[9].isNotEmpty
                                                          ? (() {
                                                              String cleaned = detalle[9].replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                              List<String> elementos = cleaned.split(',').map((e) => e.trim()).toList();
                                                              List<String> uniqueElements = elementos.toSet().toList();
                                                              return uniqueElements.length > 3 ? "${uniqueElements.sublist(0, 3).join(', ')} ..." : uniqueElements.join(', ');
                                                            })()
                                                          : 'Berlín, Praga, Budapest, Viena, ...',
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(fontSize: 8.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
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
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 */
