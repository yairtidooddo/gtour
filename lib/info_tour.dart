import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'apis_conecction.dart';
import 'changes.dart';
import 'checkin.dart';
import 'endDrawer.dart';
import 'help.dart';
import 'popups.dart';
import 'main.dart';
import 'mixpanel_service.dart';
import 'pdf.dart';
import 'share.dart';
import 'auth_provider.dart';
import 'countdown_provider.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class DetalleViaje extends StatefulWidget {
  const DetalleViaje({super.key});
  @override
  State<DetalleViaje> createState() => _DetalleViajeState();
}

class _DetalleViajeState extends State<DetalleViaje> {
  String formatTwoDigits(int n) => n.toString().padLeft(2, '0');
  String lugaresDisponibles = '';
  final List<double> circleSizes = [13, 18, 24, 28];
  int currentStep = 0;
  List<List<String>> viajesList = [];
  String tC = '';
  List<List<String>> viajesPerdidos = [];
  List<List<String>> favoritos = [];
  List<List<String>> listaPagoss = [];
  String idPaquete = '';
  int categoriaPaquete = 0;
  bool _isNavigating = false;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final countdownProvider = Provider.of<CountdownTimerProvider>(context);
    final timeRemaining = countdownProvider.timeRemaining;
    final hours = formatTwoDigits(timeRemaining.inHours);
    final minutes = formatTwoDigits(timeRemaining.inMinutes.remainder(60));
    final seconds = formatTwoDigits(timeRemaining.inSeconds.remainder(60));
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    final auth = Provider.of<AuthProvider>(context);

    viajesList = arguments['infoPaquete'];
    lugaresDisponibles = arguments['lugares'];
    listaPagoss = arguments['pagoss'];
    idPaquete = arguments['idPaquete'];
    categoriaPaquete = arguments['categoriass'];
    tC = arguments['tC'];
    currentStep = int.parse(viajesList[0][2]);
    //print(viajesList);
    return Scaffold(
      backgroundColor: Colors.white,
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
              backgroundColor: Colors.white,
              title: Row(
                children: <Widget>[
                  Text(
                    'Mi Viaje',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                  ),
                ],
              ),
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: ImagenPerfil(radius: 40 / 2),
                    /*
    CircleAvatar(
                radius: 50 / 2,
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
      endDrawer: EndDrawerAV(tC: tC),
      body: kIsWeb
          ? Row(
              children: <Widget>[
                Flexible(
                  child: Container(
                    color: Color(0XFFF5F5F5),
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 30, top: 20, right: 20),
                      child: Column(
                        children: <Widget>[
                          Text('MI VIAJE', style: TextStyle(color:Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w900),),
                          Spacer(),
                          Text(viajesList[0][0], style: TextStyle(color:Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w900)),
                          SizedBox(height: 30),
                          _etapasViaje(),
                          Spacer(),
                          Container(
                            color: Colors.white,
                            padding: EdgeInsets.only(left: 20, bottom: 5, right: 20, top: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                (listaPagoss.isEmpty && !auth.isPayment) ? _contador(hours, minutes, seconds) : Container(),
                                SizedBox(height: 8),
                                Text("Tu meta", style: TextStyle(fontWeight: FontWeight.w500)),
                                SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: SizedBox(
                                    height: 10,
                                    child: LinearProgressIndicator(value: min(double.parse(auth.suma) / double.parse(viajesList[0][5]), 1.0), backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027))),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [Text('\$${NumberFormat("#,###", "en_US").format(double.parse(auth.suma))} USD'), Text("\$${NumberFormat("#,###", "en_Es").format(double.parse(viajesList[0][5]))} USD")],
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          List<String> datosPaquete = [];
                                          List<String> datosPlan = [];
                                          List<List<String>> planpagoList = [];
                                          final response = await IdViaje().idpaquete(auth.token, int.parse(viajesList[0][9]));
                                          datosPaquete.add(response['paquete']['Nombre']); //0
                                          datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                                          datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                                          datosPaquete.add(response['Suma'].toString()); //3
                                          datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                                          datosPaquete.add(response['Avance'].toString()); //5
                                          datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                                          datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                                          //iddViajee =

                                          try {
                                            final response = await PlanPagosG().planpagos(auth.token, int.parse(viajesList[0][9]));
                                            for (var plan in response) {
                                              datosPlan = [];
                                              datosPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                                              datosPlan.add(plan['NumeroPagos'].toString()); //1
                                              datosPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                                              datosPlan.add(plan['FecLimitePago'].toString()); //3
                                              datosPlan.add(plan['MontoFaltante'].toString()); //4
                                              datosPlan.add(plan['MontoTotal'].toString()); //5
                                              datosPlan.add(plan['TipoCambio'].toString()); //6
                                              datosPlan.add(plan['moneda']['Clave'].toString()); //7
                                              datosPlan.add(plan['EsPagado'].toString()); //8
                                              datosPlan.add(plan['HabilitaBoton'].toString()); //9
                                              datosPlan.add(plan['IdPlanPagos'].toString()); //10

                                              planpagoList.add(List.from(datosPlan));
                                            }
                                          } catch (e) {
                                            print('Error al mandar los datos: $e');
                                          }
                                          //print(viajesList[0][9]);
                                          //print('Esto es planpagoList : $planpagoList');
                                          //value: min(double.parse(viajesList[0][4]) / double.parse(viajesList[0][5]), 1.0),
                                          auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
                                          List<String> datos = [
                                            (viajesList[0][0]),
                                            (viajesList[0][1]),
                                            (viajesList[0][11]),
                                            (viajesList[0][10]),
                                            (tC),
                                            (viajesList[0][6]),
                                            (viajesList[0][7]),
                                            (viajesList[0][9]),
                                            (viajesList[0][4]),
                                            (viajesList[0][5]),
                                          ];
                                          final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                          print('Esto es la Categoria: $Cat');
                                          final valor = categoriaPaquete.toString();
                                          final categoria = Cat.firstWhere((item) => item[0].toString().trim() == valor, orElse: () => <String>[]);

                                          String categoriaNombre = '';
                                          if (categoria.isNotEmpty) {
                                            categoriaNombre = categoria[1];
                                            print('Categoría: $categoriaNombre');
                                          }
                                          OneSignal.User.addTags({"checkout_success2": "true", "categoria": categoriaNombre});
                                          Navigator.pushNamed(context, '/payments', arguments: {'datos': datos, 'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': int.parse(viajesList[0][9])});
                                          /*
                                    if (_isNavigating) return;
                                    setState(() => _isNavigating = true);
                                    try {
                                      if (auth.isPhoneNumber == false) {
                                        showDialog(context: context, builder: (context) => TelefonoDialog());
                                      } else {
                                        print(viajesList[0][10]);
                                        List<String> datosPaquete = [];
                                        List<String> datosPlan = [];
                                        List<List<String>> planpagoList = [];
                                        final response = await IdViaje().idpaquete(auth.token, int.parse(viajesList[0][9]));
                                        datosPaquete.add(response['paquete']['Nombre']); //0
                                        datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                                        datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                                        datosPaquete.add(response['Suma'].toString()); //3
                                        datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                                        datosPaquete.add(response['Avance'].toString()); //5
                                        datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                                        datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                                        //iddViajee =

                                        try {
                                          final response = await PlanPagosG().planpagos(auth.token, int.parse(viajesList[0][9]));
                                          for (var plan in response) {
                                            datosPlan = [];
                                            datosPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                                            datosPlan.add(plan['NumeroPagos'].toString()); //1
                                            datosPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                                            datosPlan.add(plan['FecLimitePago'].toString()); //3
                                            datosPlan.add(plan['MontoFaltante'].toString()); //4
                                            datosPlan.add(plan['MontoTotal'].toString()); //5
                                            datosPlan.add(plan['TipoCambio'].toString()); //6
                                            datosPlan.add(plan['moneda']['Clave'].toString()); //7
                                            datosPlan.add(plan['EsPagado'].toString()); //8
                                            datosPlan.add(plan['HabilitaBoton'].toString()); //9
                                            datosPlan.add(plan['IdPlanPagos'].toString()); //10

                                            planpagoList.add(List.from(datosPlan));
                                          }
                                        } catch (e) {
                                          print('Error al mandar los datos: $e');
                                        }
                                        //print(viajesList[0][9]);
                                        //print(datosPaquete);
                                        //value: min(double.parse(viajesList[0][4]) / double.parse(viajesList[0][5]), 1.0),
                                        auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
                                        List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (tC), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9]), (viajesList[0][4]), (viajesList[0][5])];

                                        AppsFlyerService.allEvent(
                                          'checkout_success2',
                                          {
                                            'nombre_Paquete':datosPaquete[0],
                                            'clave_Paquete':viajesList[0][10],
                                            'fecha_de_Salida': datosPaquete[1],
                                            'precio': datosPaquete[4],
                                            'personas':viajesList[0][11]
                                          },
                                        );

                                        final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                        print('Esto es la Categoria: $Cat');
                                        final valor = categoriaPaquete.toString();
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
                                          "checkout_success2": "true",
                                          "categoria": categoriaNombre,
                                        });
                                        Navigator.pushNamed(context, '/payments', arguments: {'datos': datos, 'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': int.parse(viajesList[0][9])});
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isNavigating = false);
                                      }
                                    }
                                    */
                                        },
                                        icon: Image.asset('assets/images/card.png', height: 20, width: 20),
                                        label: const Text("Abonar a mi viaje", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFB1DEF8),
                                          foregroundColor: Color(0XFF014C82),
                                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    color: Color(0XB3FFFFFF),
                    child: Center(child: _menuViaje()),
                  ),
                ),
              ],
            )
          : SafeArea(
              child: Column(
                children: <Widget>[
                  (listaPagoss.isEmpty && !auth.isPayment) ? _contador(hours, minutes, seconds) : Container(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          Text(
                            viajesList[0][0],
                            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          ),
                          //const SizedBox(height: 24),
                          _etapasViaje(),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 1),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Tu meta", style: TextStyle(fontWeight: FontWeight.w500)),
                                SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: SizedBox(
                                    height: 10,
                                    child: LinearProgressIndicator(value: min(double.parse(auth.suma) / double.parse(viajesList[0][5]), 1.0), backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027))),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [Text('\$${NumberFormat("#,###", "en_US").format(double.parse(auth.suma))} USD'), Text("\$${NumberFormat("#,###", "en_Es").format(double.parse(viajesList[0][5]))} USD")],
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          List<String> datosPaquete = [];
                                          List<String> datosPlan = [];
                                          List<List<String>> planpagoList = [];
                                          final response = await IdViaje().idpaquete(auth.token, int.parse(viajesList[0][9]));
                                          datosPaquete.add(response['paquete']['Nombre']); //0
                                          datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                                          datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                                          datosPaquete.add(response['Suma'].toString()); //3
                                          datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                                          datosPaquete.add(response['Avance'].toString()); //5
                                          datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                                          datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                                          //iddViajee =

                                          try {
                                            final response = await PlanPagosG().planpagos(auth.token, int.parse(viajesList[0][9]));
                                            for (var plan in response) {
                                              datosPlan = [];
                                              datosPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                                              datosPlan.add(plan['NumeroPagos'].toString()); //1
                                              datosPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                                              datosPlan.add(plan['FecLimitePago'].toString()); //3
                                              datosPlan.add(plan['MontoFaltante'].toString()); //4
                                              datosPlan.add(plan['MontoTotal'].toString()); //5
                                              datosPlan.add(plan['TipoCambio'].toString()); //6
                                              datosPlan.add(plan['moneda']['Clave'].toString()); //7
                                              datosPlan.add(plan['EsPagado'].toString()); //8
                                              datosPlan.add(plan['HabilitaBoton'].toString()); //9
                                              datosPlan.add(plan['IdPlanPagos'].toString()); //10

                                              planpagoList.add(List.from(datosPlan));
                                            }
                                          } catch (e) {
                                            print('Error al mandar los datos: $e');
                                          }
                                          //print(viajesList[0][9]);
                                          //print('Esto es planpagoList : $planpagoList');
                                          //value: min(double.parse(viajesList[0][4]) / double.parse(viajesList[0][5]), 1.0),
                                          auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
                                          List<String> datos = [
                                            (viajesList[0][0]),
                                            (viajesList[0][1]),
                                            (viajesList[0][11]),
                                            (viajesList[0][10]),
                                            (tC),
                                            (viajesList[0][6]),
                                            (viajesList[0][7]),
                                            (viajesList[0][9]),
                                            (viajesList[0][4]),
                                            (viajesList[0][5]),
                                          ];
                                          final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                          print('Esto es la Categoria: $Cat');
                                          final valor = categoriaPaquete.toString();
                                          final categoria = Cat.firstWhere((item) => item[0].toString().trim() == valor, orElse: () => <String>[]);

                                          String categoriaNombre = '';
                                          if (categoria.isNotEmpty) {
                                            categoriaNombre = categoria[1];
                                            print('Categoría: $categoriaNombre');
                                          }
                                          OneSignal.User.addTags({"checkout_success2": "true", "categoria": categoriaNombre});
                                          Navigator.pushNamed(context, '/payments', arguments: {'datos': datos, 'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': int.parse(viajesList[0][9])});
                                          /*
                                    if (_isNavigating) return;
                                    setState(() => _isNavigating = true);
                                    try {
                                      if (auth.isPhoneNumber == false) {
                                        showDialog(context: context, builder: (context) => TelefonoDialog());
                                      } else {
                                        print(viajesList[0][10]);
                                        List<String> datosPaquete = [];
                                        List<String> datosPlan = [];
                                        List<List<String>> planpagoList = [];
                                        final response = await IdViaje().idpaquete(auth.token, int.parse(viajesList[0][9]));
                                        datosPaquete.add(response['paquete']['Nombre']); //0
                                        datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                                        datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                                        datosPaquete.add(response['Suma'].toString()); //3
                                        datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                                        datosPaquete.add(response['Avance'].toString()); //5
                                        datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                                        datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                                        //iddViajee =

                                        try {
                                          final response = await PlanPagosG().planpagos(auth.token, int.parse(viajesList[0][9]));
                                          for (var plan in response) {
                                            datosPlan = [];
                                            datosPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                                            datosPlan.add(plan['NumeroPagos'].toString()); //1
                                            datosPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                                            datosPlan.add(plan['FecLimitePago'].toString()); //3
                                            datosPlan.add(plan['MontoFaltante'].toString()); //4
                                            datosPlan.add(plan['MontoTotal'].toString()); //5
                                            datosPlan.add(plan['TipoCambio'].toString()); //6
                                            datosPlan.add(plan['moneda']['Clave'].toString()); //7
                                            datosPlan.add(plan['EsPagado'].toString()); //8
                                            datosPlan.add(plan['HabilitaBoton'].toString()); //9
                                            datosPlan.add(plan['IdPlanPagos'].toString()); //10

                                            planpagoList.add(List.from(datosPlan));
                                          }
                                        } catch (e) {
                                          print('Error al mandar los datos: $e');
                                        }
                                        //print(viajesList[0][9]);
                                        //print(datosPaquete);
                                        //value: min(double.parse(viajesList[0][4]) / double.parse(viajesList[0][5]), 1.0),
                                        auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
                                        List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (tC), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9]), (viajesList[0][4]), (viajesList[0][5])];

                                        AppsFlyerService.allEvent(
                                          'checkout_success2',
                                          {
                                            'nombre_Paquete':datosPaquete[0],
                                            'clave_Paquete':viajesList[0][10],
                                            'fecha_de_Salida': datosPaquete[1],
                                            'precio': datosPaquete[4],
                                            'personas':viajesList[0][11]
                                          },
                                        );

                                        final Cat = await CategoriaPaquete().categoriapaquete(auth.token);
                                        print('Esto es la Categoria: $Cat');
                                        final valor = categoriaPaquete.toString();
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
                                          "checkout_success2": "true",
                                          "categoria": categoriaNombre,
                                        });
                                        Navigator.pushNamed(context, '/payments', arguments: {'datos': datos, 'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': int.parse(viajesList[0][9])});
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isNavigating = false);
                                      }
                                    }
                                    */
                                        },
                                        icon: Image.asset('assets/images/card.png', height: 20, width: 20),
                                        label: const Text("Abonar a mi viaje", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Color(0XFFB1DEF8),
                                          foregroundColor: Color(0XFF014C82),
                                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _menuViaje(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _contador(String hours, String minutes, String seconds) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: kIsWeb ? const Color(0X62FF8027) : const Color(0XFFFF8027)),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
        child: kIsWeb
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text(
                    "Tiempo límite para reservar",
                    style: TextStyle(color: Color(0XFF060606), fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _TimerItem(value: hours, label: "HORAS"),
                      const SizedBox(width: 10),
                      _TimerItem(value: minutes, label: "MINUTOS"),
                      const SizedBox(width: 10),
                      _TimerItem(value: seconds, label: "SEGUNDOS"),
                    ],
                  ),
                ],
              )
            : Row(
                children: <Widget>[
                  const Text(
                    "Tiempo límite \npara reservar",
                    style: TextStyle(color: Color(0XFF060606), fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _TimerItem(value: hours, label: "HORAS"),
                      const SizedBox(width: 10),
                      _TimerItem(value: minutes, label: "MINUTOS"),
                      const SizedBox(width: 10),
                      _TimerItem(value: seconds, label: "SEGUNDOS"),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _etapasViaje() {
    DateTime fecha = DateTime.parse(viajesList[0][1]);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 14, right: 7),
            child: Row(
              children: List.generate(circleSizes.length * 2 - 1, (index) {
                if (index.isEven) {
                  int circleIndex = index ~/ 2;
                  bool isFilled = currentStep > circleIndex + 1;

                  return Container(
                    width: circleSizes[circleIndex],
                    height: circleSizes[circleIndex],
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blue.shade900, width: 2),
                      color: isFilled ? Color(0XFFFF8027) : Colors.white,
                    ),
                  );
                } else {
                  return Expanded(child: Container(height: 2, color: Colors.orange));
                }
              }),
            ),
          ),
          SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Reservar"), Text("Cierre de \ngrupo"), Text("Entrega de \ntickets"), Text("Viaje")]),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("-", style: TextStyle(color: Color(0XFF014C82))),
              Text("-", style: TextStyle(color: Color(0XFF014C82))),
              Text("-", style: TextStyle(color: Color(0XFF014C82))),
              Text(DateFormat('dd MMM yyyy', 'es_ES').format(fecha), style: TextStyle(color: Color(0XFF014C82), fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuViaje() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final opciones = [
      {
        'iconPath': 'assets/images/coins.png',
        'label': 'Movimientos',
        'onTap': (BuildContext context) async {
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datosPaquete = [];
              print(viajesList);
              final listaPagos = await ListaMovimientos().listamovimientos(auth.token, int.parse(viajesList[0][6]));
              final tipoCambio = await TipodeCambio().tipodecambio(token);
              final response = await IdViaje().idpaquete(auth.token, int.parse(viajesList[0][9]));
              datosPaquete.add(response['paquete']['Nombre']); //0
              datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
              datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
              datosPaquete.add(response['Suma'].toString()); //3
              datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
              datosPaquete.add(response['Avance'].toString()); //5
              datosPaquete.add(response['Moneda']['Clave'].toString()); //6
              datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
              auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
              print(listaPagos);
              Navigator.pushNamed(context, '/movements', arguments: {'pagosList': listaPagos, 'datosPaquete': datosPaquete, 'tipoCambio': tipoCambio});
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
        },
      },
      {
        'iconPath': 'assets/images/calendara.png',
        'label': 'Detalles de viaje',
        'onTap': (BuildContext context) async {
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];

              final response = await DetallePaquete().detallepaquete(auth.token, int.parse(idPaquete));
              final listExtras = await ExtrasContratados().extrascontratados(auth.token, int.parse(viajesList[0][9]));
              print(listExtras);
              print(datos);
              String incluye = response['Incluye'];
              String noIncluye = response['NoIncluye'];
              Navigator.push(
                (context.mounted) ? context : context,
                MaterialPageRoute(
                  builder: (context) => DetallesViaje(incluye: incluye, noIncluye: noIncluye, datos: datos, extras: listExtras, tipoCambio: tC),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
        },
      },
      {
        'iconPath': 'assets/images/group.png',
        'label': 'Compartir',
        'onTap': (BuildContext context) async {
          if (_isNavigating) return;
          setState(() => _isNavigating = true);
          try {
            List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7])];
            List<String> invitados = [];
            List<List<String>> listaDeInvitados = [];
            List<String> invitacionesDatass = [];
            String siono = '';
            final listaInvitados = await ListaInvitaciones().listainvitaciones(auth.token, viajesList[0][6]);
            final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
            if (invitaciones.isNotEmpty) {
              for (var index in invitaciones) {
                if (index['Meta']['Referencia'].toString() == viajesList[0][6].toString()) {
                  invitacionesDatass.add('${index['Meta']['Cuenta']['Nombre']} ${index['Meta']['Cuenta']['Apellido_Paterno']} ${index['Meta']['Cuenta']['Apellido_Materno']}'); // 0
                  invitacionesDatass.add(index['Meta']['Cuenta']['eMail']); // 1
                  invitacionesDatass.add(index['Meta']['Cuenta']['Id_AspNetUser']); // 2
                  final foto = await MostrarFotoPerfil().mostrarfotoperfil(auth.token, index['Meta']['Cuenta']['Id_AspNetUser']);
                  invitacionesDatass.add(foto); // 3
                  invitacionesDatass.add(index['IdInvitacion'].toString()); // 4
                  siono = index['IdInvitacion'].toString();
                }
              }
            } else {
              invitacionesDatass.add(auth.usuario);
              invitacionesDatass.add(auth.email);
              invitacionesDatass.add(auth.userID);
              (auth.fotoPerfilRS != '') ? invitacionesDatass.add(auth.fotoPerfilRS) : invitacionesDatass.add(auth.fotoPerfil);
              invitacionesDatass.add(auth.extension);
              siono = '';
            }
            //print(listaInvitados);
            for (var index in listaInvitados) {
              invitados = [];
              if (index['Cuenta']["Nombre"] == null) {
                invitados.add("Invitado");
                invitados.add(index['Cuenta']['eMail']);
                invitados.add('');
                invitados.add('');
                invitados.add(index['IdMetaInvitado'].toString());
              } else {
                invitados.add('${index['Cuenta']["Nombre"]} ${index['Cuenta']["Apellido_Paterno"]} ${index['Cuenta']["Apellido_Materno"]}'); //0
                invitados.add(index['Cuenta']['eMail']); //1
                invitados.add(index['Cuenta']['Id_AspNetUser']); //2
                if (index['Cuenta']['eMail'] == auth.email) {
                  auth.fotoPerfilRS != '' ? invitados.add(auth.fotoPerfilRS) : invitados.add('${auth.fotoPerfil}.${auth.extension}'); //3
                } else {
                  final foto = await MostrarFotoPerfil().mostrarfotoperfil(auth.token, index['Cuenta']['Id_AspNetUser']);
                  invitados.add(foto); //3
                }
                //invitados.add(index['UsuarioDetalle']['NombreFoto'] ?? '');
                invitados.add(index['IdMetaInvitado'].toString()); //4
              }
              listaDeInvitados.add(List.from(invitados));
            }
            //print(listaDeInvitados);
            //print(invitacionesDatass);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Compartir(datos: datos, personasList: listaDeInvitados, datosInvitaciones: invitacionesDatass, permisos: siono),
              ),
            );
          } finally {
            if (mounted) {
              setState(() => _isNavigating = false);
            }
          }
          /*
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7])];
              List<String> invitados = [];
              List<List<String>> listaDeInvitados = [];
              List<String> invitacionesDatass = [];
              String siono = '';
              final listaInvitados = await ListaInvitaciones().listainvitaciones(auth.token, viajesList[0][6]);
              final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
              if (invitaciones.isNotEmpty) {
                for (var index in invitaciones) {
                  if (index['Meta']['Referencia'].toString() == viajesList[0][6].toString()) {
                    invitacionesDatass.add('${index['Meta']['Cuenta']['Nombre']} ${index['Meta']['Cuenta']['Apellido_Paterno']} ${index['Meta']['Cuenta']['Apellido_Materno']}'); // 0
                    invitacionesDatass.add(index['Meta']['Cuenta']['eMail']); // 1
                    invitacionesDatass.add(index['Meta']['Cuenta']['Id_AspNetUser']); // 2
                    final foto = await MostrarFotoPerfil().mostrarfotoperfil(auth.token, index['Meta']['Cuenta']['Id_AspNetUser']);
                    invitacionesDatass.add(foto); // 3
                    invitacionesDatass.add(index['IdInvitacion'].toString()); // 4
                    siono = index['IdInvitacion'].toString();
                  }
                }
              } else {
                invitacionesDatass.add(auth.usuario);
                invitacionesDatass.add(auth.email);
                invitacionesDatass.add(auth.userID);
                (auth.fotoPerfilRS != '') ? invitacionesDatass.add(auth.fotoPerfilRS) : invitacionesDatass.add(auth.fotoPerfil);
                invitacionesDatass.add(auth.extension);
                siono = '';
              }
              //print(listaInvitados);
              for (var index in listaInvitados) {
                invitados = [];
                if (index['Cuenta']["Nombre"] == null) {
                  invitados.add("Invitado");
                  invitados.add(index['Cuenta']['eMail']);
                  invitados.add('');
                  invitados.add('');
                  invitados.add(index['IdMetaInvitado'].toString());
                } else {
                  invitados.add('${index['Cuenta']["Nombre"]} ${index['Cuenta']["Apellido_Paterno"]} ${index['Cuenta']["Apellido_Materno"]}'); //0
                  invitados.add(index['Cuenta']['eMail']); //1
                  invitados.add(index['Cuenta']['Id_AspNetUser']); //2
                  if (index['Cuenta']['eMail'] == auth.email) {
                    auth.fotoPerfilRS != '' ? invitados.add(auth.fotoPerfilRS) : invitados.add('${auth.fotoPerfil}.${auth.extension}'); //3
                  } else {
                    final foto = await MostrarFotoPerfil().mostrarfotoperfil(auth.token, index['Cuenta']['Id_AspNetUser']);
                    invitados.add(foto); //3
                  }
                  //invitados.add(index['UsuarioDetalle']['NombreFoto'] ?? '');
                  invitados.add(index['IdMetaInvitado'].toString()); //4
                }
                listaDeInvitados.add(List.from(invitados));
              }
              //print(listaDeInvitados);
              //print(invitacionesDatass);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Compartir(datos: datos, personasList: listaDeInvitados, datosInvitaciones: invitacionesDatass, permisos: siono),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
          */
        },
      },
      {
        'iconPath': 'assets/images/mas.png',
        'label': 'Check in',
        'onTap': (BuildContext context) async {
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            //List<String> datosCheck = [];
            //List<List<String>> checkinList = [];
            //String nombreCompleto = '';

            /*
            for (var check in checkin) {
              if (check['EsCheckIn'] == false) {
                datosCheck = [];
                datosCheck.add(check['TipoPasajero']['IdCatTipoPasajero'].toString()); //0
                datosCheck.add(check['TipoPasajero']['Descripcion'].toString()); //1
                datosCheck.add(check['EsCheckIn'].toString()); //2
                checkinList.add(List.from(datosCheck));
              } else {
                datosCheck = [];
                nombreCompleto = '${checkin['Pasajero']['Nombre']} ${checkin['Pasajero']['ApellidoPaterno']} ${checkin['Pasajero']['ApellidoMaterno']}';
                datosCheck.add(checkin['TipoPasajero']['Descripcion']); //0
                datosCheck.add(nombreCompleto); //1
                datosCheck.add(checkin['Pasajero']['CheckIn'].toString()); //2
                datosCheck.add(checkin['Pasajero']['FecNacimientoFormat']); //3
                datosCheck.add(checkin['Pasajero']['Internacional'].toString()); //4
                datosCheck.add(checkin['Pasajero']['TienePasaporte'].toString()); //5
                datosCheck.add(checkin['Pasajero']['PasaporteVencido'].toString()); //6
                datosCheck.add(checkin['Pasajero']['documento']['catDocumento']['Descripcion']); //7
                datosCheck.add(checkin['Pasajero']['documento']['NumeroPasaporte']); //8
                datosCheck.add(checkin['Pasajero']['documento']['FecVencimientoFormato']); //9
                checkinList.add(List.from(datosCheck));
              }
            }
            */
            //print(viajesList);
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9]), (viajesList[0][12])];
              final checkin = await CheckinPasajeros().checkinpasajeros(token, int.parse(viajesList[0][9]));
              print(checkin);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Checkin(datos: datos, pasajeros: checkin, idPaquete: idPaquete, tC: tC),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
        },
      },
      {
        'iconPath': 'assets/images/cupon.png',
        'label': 'Wallet',
        'onTap': (BuildContext context) async {
          if (_isNavigating) return;
          setState(() => _isNavigating = true);
          try {
            List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
            print(datos);
            List<String> walletDatos = [];
            List<List<String>> walletList = [];
            final wallet = await WalletDatos().wadocinfo(auth.token, int.parse(viajesList[0][9]));
            for (var index in wallet) {
              walletDatos = [];
              walletDatos.add(index['idCatDocumentoPaquete'].toString());
              walletDatos.add(index['Nombre']);
              walletDatos.add(index['catDocumento']['idCatDocumento'].toString());
              walletList.add(List.from(walletDatos));
            }
            print(wallet);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Wallet(datos: datos, wallet: walletList, tC: tC),
              ),
            );
          } finally {
            if (mounted) {
              setState(() => _isNavigating = false);
            }
          }

          /*
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
              print(datos);
              List<String> walletDatos = [];
              List<List<String>> walletList = [];
              final wallet = await WalletDatos().wadocinfo(auth.token, int.parse(viajesList[0][9]));
              for (var index in wallet) {
                walletDatos = [];
                walletDatos.add(index['idCatDocumentoPaquete'].toString());
                walletDatos.add(index['Nombre']);
                walletDatos.add(index['catDocumento']['idCatDocumento'].toString());
                walletList.add(List.from(walletDatos));
              }
              print(wallet);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Wallet(datos: datos, wallet: walletList, tC: tC),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
          */
        },
      },
      {
        'iconPath': 'assets/images/changea.png',
        'label': 'Cambios',
        'onTap': (BuildContext context) {
          if (_isNavigating) return;
          setState(() => _isNavigating = true);
          try {
            List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9]), (viajesList[0][2]), (tC)];
            print(datos);
            print(viajesList);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Cambios(datos: datos, categoria: categoriaPaquete, idPaquete: idPaquete),
              ),
            );
          } finally {
            if (mounted) {
              setState(() => _isNavigating = false);
            }
          }

          /*
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9]), (viajesList[0][2])];
              print(datos);
              print(viajesList);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Cambios(datos: datos, categoria: categoriaPaquete, idPaquete: idPaquete),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
          */
        },
      },
      {
        'iconPath': 'assets/images/items.png',
        'label': 'Extras',
        'onTap': (BuildContext context) async {

          if (_isNavigating) return;
          setState(() => _isNavigating = true);
          try {
            List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
            List<List<String>> adicionales = [];
            final extras = await ListaExtrasE().listaextras(auth.token);
            adicionales = extras;
            List<List<String>> listaDeExtras = [];
            final listExtras = await ListaExtras().listaextras(auth.token);
            for (var index in listExtras) {
              final extras = await ExtrasViajeE().extrasviaje(auth.token, int.parse(viajesList[0][10]), int.parse(index[0]));
              if (extras.isNotEmpty) {
                listaDeExtras.addAll(extras);
              }
            }
            print(listaDeExtras);
            Navigator.push(
              (context.mounted) ? context : context,
              MaterialPageRoute(
                builder: (context) => Items(datos: datos, extras: adicionales, datosExtras: listaDeExtras, tipoCambio: tC),
              ),
            );
          } finally {
            if (mounted) {
              setState(() => _isNavigating = false);
            }
          }
          /*
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
              List<List<String>> adicionales = [];
              final extras = await ListaExtrasE().listaextras(auth.token);
              adicionales = extras;
              List<List<String>> listaDeExtras = [];
              final listExtras = await ListaExtras().listaextras(auth.token);
              for (var index in listExtras) {
                final extras = await ExtrasViajeE().extrasviaje(auth.token, int.parse(viajesList[0][10]), int.parse(index[0]));
                if (extras.isNotEmpty) {
                  listaDeExtras.addAll(extras);
                }
              }
              print(listaDeExtras);
              Navigator.push(
                (context.mounted) ? context : context,
                MaterialPageRoute(
                  builder: (context) => Items(datos: datos, extras: adicionales, datosExtras: listaDeExtras, tipoCambio: tC),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
          */
        },
      },
      {
        'iconPath': 'assets/images/whatsapp.png',
        'label': 'Ayuda',
        'onTap': (BuildContext context) async {
          /*
          List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
          print(datos);
          final listaSolicitudes = await SolicitudesAyuda().solicitudesayuda(auth.token, viajesList[0][6]);
          print(listaSolicitudes);
          Navigator.push(
            (context.mounted) ? context : context,
            MaterialPageRoute(
              builder: (context) => MenuAyuda(datos: datos, solicitudesList: listaSolicitudes, tC: tC),
            ),
          );
          */
          if (auth.isPhoneNumber == false) {
            showDialog(context: context, builder: (context) => TelefonoDialog());
          } else {
            if (_isNavigating) return;
            setState(() => _isNavigating = true);
            try {
              List<String> datos = [(viajesList[0][0]), (viajesList[0][1]), (viajesList[0][11]), (viajesList[0][10]), (viajesList[0][5]), (viajesList[0][6]), (viajesList[0][7]), (viajesList[0][9])];
              print(datos);
              final listaSolicitudes = await SolicitudesAyuda().solicitudesayuda(auth.token, viajesList[0][6]);
              print(listaSolicitudes);
              Navigator.push(
                (context.mounted) ? context : context,
                MaterialPageRoute(
                  builder: (context) => MenuAyuda(datos: datos, solicitudesList: listaSolicitudes, tC: tC),
                ),
              );
            } finally {
              if (mounted) {
                setState(() => _isNavigating = false);
              }
            }
          }
        },
      },
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 30),
      child: kIsWeb
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Spacer(),
                const Text('Administra tu viaje', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: opciones.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 15, mainAxisSpacing: 60, childAspectRatio: 2.1),
                  itemBuilder: (context, index) {
                    final op = opciones[index];
                    return GestureDetector(
                      onTap: () => (op['onTap'] as Function)(context),
                      child: Container(
                        color: const Color(0XFFF5F5F5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            //IconButton(onPressed: () => (op['onTap'] as Function)(context), icon: Image.asset(op['iconPath'] as String, width: 50, height: 50)),
                            Image.asset(op['iconPath'] as String, width: 55, height: 55),
                            const SizedBox(height: 6),
                            Text(op['label'] as String, style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Spacer(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Administra tu viaje', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                const SizedBox(height: 30),
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: opciones.map((op) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(onPressed: () => (op['onTap'] as Function)(context), icon: Image.asset(op['iconPath'] as String, width: 25, height: 25), splashRadius: 28),
                        const SizedBox(height: 6),
                        Text(op['label'] as String, style: const TextStyle(fontSize: 12)),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}

class _TimerItem extends StatelessWidget {
  final String label;
  final String value;

  const _TimerItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: kIsWeb ? Color(0XFF014C82) : Color(0XFF060606), fontSize: 11, fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          style: const TextStyle(color: kIsWeb ? Color(0XFFFF8027) : Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

//INICIA BOTON DE MOVIMIENTOS
class ImageFP extends StatelessWidget {
  final String url;

  const ImageFP({super.key, required this.url});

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

class Movimientos extends StatefulWidget {
  const Movimientos({super.key});
  @override
  State<Movimientos> createState() => _Movimientos();
}

class _Movimientos extends State<Movimientos> {
  List<List<String>> pagosList = [];
  List<String> datosPaquete = [];
  String tipoCambio = '';
  bool isLoading = false;
  String url = 'https://service.grantour.app/api/user/photo/'; //PROD
  //String url = 'https://dev_service.grantour.app/api/user/photo/'; //DEV

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    final auth = Provider.of<AuthProvider>(context);
    pagosList = arguments['pagosList'];
    datosPaquete = arguments['datosPaquete'];
    tipoCambio = arguments['tipoCambio'];
    //print(datosPaquete);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: kIsWeb
          ? AppBar(
              title: HeaderWeb(
                tipoCambio: tipoCambio,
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
                    "Movimientos",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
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
                      MixpanelService.instance.track("Menu Deslizable Movimientos", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
            ),
      endDrawer: EndDrawerAV(tC: tipoCambio),
      body: kIsWeb
          ? Row(
              children: <Widget>[
                Flexible(
                  child: Container(
                    color: Color(0XFFF5F5F5),
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 30, top: 30, right: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MOVIMIENTOS',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30, color: Color(0XFF014C82)),
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
                              width: double.infinity,
                              child: Card(
                                color: Color(0XFFB1DEF8),
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        datosPaquete[0],
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]))} ${datosPaquete[6]}",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
                                      ),
                                      SizedBox(height: 15),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(15),
                                        child: SizedBox(
                                          height: 10,
                                          child: LinearProgressIndicator(
                                            value: min(double.parse(auth.suma) / double.parse(auth.meta), 1.0),
                                            backgroundColor: Colors.grey[300],
                                            valueColor: AlwaysStoppedAnimation<Color>((datosPaquete[2] == "true") ? Color(0XFFFF8027) : Color(0XFFDB2A2A)),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[3]))}  ${datosPaquete[6]}',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0X73363D99)),
                                          ),
                                          Text(
                                            "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]))} ${datosPaquete[6]}",
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0X73363D99)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text.rich(
                            TextSpan(
                              children: <TextSpan>[
                                TextSpan(text: 'Tipo de cambio: ', style: TextStyle(fontSize: 16)),
                                TextSpan(
                                  text: '\$$tipoCambio',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Spacer(),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
                              width: double.infinity,
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        'Con la app, tu viaje es más simple.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23, color: Color(0XFF014C82)),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Administra pagos, fechas y reserva desde un solo lugar.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 30, top: 30, right: 20),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.only(left: 10, right: 20, top: 20),
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Movimientos",
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 30),
                                        decoration: BoxDecoration(color: datosPaquete[2] == "true" ? Colors.green[200] : Color(0X8AD61414), borderRadius: BorderRadius.circular(8)),
                                        child: Text(datosPaquete[2] == "true" ? "Pagos al corriente" : "Con Atraso", style: TextStyle(color: Colors.white, fontSize: 11)),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: pagosList.length,
                                      itemBuilder: (context, index) {
                                        String nombreCompleto = pagosList[index][5];
                                        String nombre = '';
                                        String ext = '';
                                        if (nombreCompleto.contains('.')) {
                                          final partes = nombreCompleto.split('.');
                                          nombre = partes.first;
                                          ext = partes.last;
                                        } else {
                                          nombre = nombreCompleto;
                                        }
                                        String fechaFormateada = DateFormat("dd MMM yyyy", 'es_ES').format(DateTime.parse(pagosList[index][0]));
                                        print(fechaFormateada);
                                        double conversion = double.parse(pagosList[index][1]) / double.parse(pagosList[index][2]);
                                        String conversionFormateada = conversion.toStringAsFixed(2);
                                        return Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Row(
                                                  children: <Widget>[
                                                    CircleAvatar(
                                                      radius: 40 / 2,
                                                      backgroundColor: Colors.transparent,
                                                      child: ClipOval(
                                                        child: SizedBox(
                                                          width: (40 / 2) * 2.5,
                                                          height: (40 / 2) * 2.5,
                                                          child: pagosList[index][5] != ''
                                                              ? (pagosList[index][5].startsWith('http')
                                                                    ? Image.network(pagosList[index][5])
                                                                    : ImageFP(url: '$url${pagosList[index][3]}/$nombre/$ext')) //NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                                                              : Image.asset('assets/images/avatar.png'),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: <Widget>[
                                                        SizedBox(
                                                          width: 150,
                                                          child: Text(
                                                            pagosList[index][4],
                                                            maxLines: 2,
                                                            overflow: TextOverflow.ellipsis,
                                                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                                          ),
                                                        ),
                                                        SizedBox(height: 3),
                                                        Text('Abonó'),
                                                        Text(fechaFormateada),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: <Widget>[
                                                    Text("\$${pagosList[index][1]} MXN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                                    Text("\$$conversionFormateada USD", style: TextStyle()),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Divider(color: Color(0xFFFF8027), thickness: 1, height: 20),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  SizedBox(height: 20),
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
                              datosPaquete[0],
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                            ),
                            SizedBox(height: 15),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: SizedBox(
                                height: 10,
                                child: LinearProgressIndicator(
                                  value: min(double.parse(auth.suma) / double.parse(auth.meta), 1.0),
                                  backgroundColor: Colors.grey[300],
                                  valueColor: AlwaysStoppedAnimation<Color>((datosPaquete[2] == "true") ? Color(0XFFFF8027) : Color(0XFFDB2A2A)),
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[3]))}  ${datosPaquete[6]}',
                                  /*
                            auth.isUSD
                                ? (datosPaquete[6] == 'Pesos')
                                    ? '\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[3]))}  MXN'
                                    : '\$${NumberFormat("#,###", "en_US").format((double.parse(datosPaquete[3]) * double.parse(tipoCambio)))} MXN'
                                : (datosPaquete[6] == 'Pesos')
                                    ? '\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[3]) / double.parse(tipoCambio))} USD'
                                    : '\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[3]))} USD',
                                    */
                                ),
                                Text('de'),
                                Text(
                                  "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]))} ${datosPaquete[6]}",
                                  /*
                            auth.isUSD
                                ? (datosPaquete[6] == 'Pesos')
                                    ? "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]))} MXN"
                                    : "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]) * double.parse(tipoCambio))} MXN"
                                : (datosPaquete[6] == 'Pesos')
                                    ? "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]) / double.parse(tipoCambio))} USD"
                                    : "\$${NumberFormat("#,###", "en_US").format(double.parse(datosPaquete[4]))} USD", */
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.only(left: 20, right: 20, top: 20),
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Movimientos", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: datosPaquete[2] == "true" ? Colors.green[200] : Colors.red[200], borderRadius: BorderRadius.circular(8)),
                                child: Text(
                                  datosPaquete[2] == "true" ? "Pagos al corriente" : "Con Atraso",
                                  style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          Expanded(
                            child: ListView.builder(
                              itemCount: pagosList.length,
                              itemBuilder: (context, index) {
                                String nombreCompleto = pagosList[index][5];
                                String nombre = '';
                                String ext = '';
                                if (nombreCompleto.contains('.')) {
                                  final partes = nombreCompleto.split('.');
                                  nombre = partes.first;
                                  ext = partes.last;
                                } else {
                                  nombre = nombreCompleto;
                                }
                                String fechaFormateada = DateFormat("dd MMM yyyy", 'es_ES').format(DateTime.parse(pagosList[index][0]));
                                print(fechaFormateada);
                                double conversion = double.parse(pagosList[index][1]) / double.parse(pagosList[index][2]);
                                String conversionFormateada = conversion.toStringAsFixed(2);
                                return Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: <Widget>[
                                            CircleAvatar(
                                              radius: 40 / 2,
                                              backgroundColor: Colors.transparent,
                                              child: ClipOval(
                                                child: SizedBox(
                                                  width: (40 / 2) * 2.5,
                                                  height: (40 / 2) * 2.5,
                                                  child: pagosList[index][5] != ''
                                                      ? (pagosList[index][5].startsWith('http')
                                                            ? Image.network(pagosList[index][5])
                                                            : ImageFP(url: '$url${pagosList[index][3]}/$nombre/$ext')) //NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                                                      : Image.asset('assets/images/avatar.png'),
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 12),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                SizedBox(
                                                  width: 150,
                                                  child: Text(
                                                    pagosList[index][4],
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                                  ),
                                                ),
                                                SizedBox(height: 3),
                                                Text('Abonó'),
                                                Text(fechaFormateada),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: <Widget>[
                                            Text("\$${pagosList[index][1]} MXN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                            Text("\$$conversionFormateada USD", style: TextStyle()),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Divider(color: Color(0xFFFF8027), thickness: 1, height: 20),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
// TERMINA BOTON DE MOVIMIENTOS

//INCIA BOTON DE DETALLES DE VIAJE
class DetallesViaje extends StatefulWidget {
  final String incluye;
  final String noIncluye;
  final List<String> datos;
  final List<List<String>> extras;
  final String tipoCambio;
  const DetallesViaje({super.key, required this.incluye, required this.noIncluye, required this.datos, required this.extras, required this.tipoCambio});

  @override
  State<DetallesViaje> createState() => _DetallesViaje();
}

class _DetallesViaje extends State<DetallesViaje> with SingleTickerProviderStateMixin {
  bool isLoading = false;
  int? expandedIndex;
  List<List<String>> detallesList = [
    ['Incluye'],
    ['No Incluye'],
    ['Extras'],
  ];
  List<InlineSpan> agregarPalomas(String texto) {
    texto = texto.replaceAll('<ul>', '').replaceAll('</ul>', '').replaceAll('</li>', '').replaceAll('<ul >', '').replaceAll('</ul >', '').replaceAll('</li >', '');

    List<String> lineas = texto.split('<li>');

    return lineas
        .where((linea) => linea.trim().isNotEmpty)
        .map(
          (linea) => WidgetSpan(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check, color: Colors.green, size: 20),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      linea.trim(),
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList();
  }

  List<InlineSpan> agregarTaches(String texto) {
    texto = texto.replaceAll('<ul>', '').replaceAll('</ul>', '').replaceAll('</li>', '').replaceAll('<ul >', '').replaceAll('</ul >', '').replaceAll('</li >', '');

    List<String> lineas = texto.split('<li>');

    return lineas
        .where((linea) => linea.trim().isNotEmpty)
        .map(
          (linea) => WidgetSpan(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.close, color: Colors.red, size: 18),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      linea.trim(),
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: kIsWeb
          ? AppBar(
              title: HeaderWeb(
                tipoCambio: widget.tipoCambio,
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
                    "Detalles de viaje",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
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
                      MixpanelService.instance.track("Menu Deslizable Info Viaje", properties: {});
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                ),
              ],
            ),
      endDrawer: EndDrawerAV(tC: widget.tipoCambio),
      body: kIsWeb
          ? Row(
              children: <Widget>[
                Flexible(
                  child: Container(
                    color: Color(0XFFF5F5F5),
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 30, top: 30, right: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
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
                                      SizedBox(height: 10),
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
                          ),
                          Spacer(),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
                              width: double.infinity,
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        'Con la app, tu viaje es más simple.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23, color: Color(0XFF014C82)),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Administra pagos, fechas y reserva desde un solo lugar.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 20, top: 30, right: 30),
                      child: Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                              itemCount: detallesList.length,
                              itemBuilder: (context, index) {
                                final isExpanded = expandedIndex == index;
                                return Container(
                                  margin: EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    border: isExpanded ? null : Border.all(color: Color(0xFFFF8027), width: 1.5),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: <Widget>[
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
                                          padding: EdgeInsets.symmetric(vertical: 4, horizontal: 15),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Expanded(
                                                child: Text(
                                                  detallesList[index][0],
                                                  style: TextStyle(color: isExpanded ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 15),
                                                ),
                                              ),
                                              Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: isExpanded ? Colors.white : Colors.black, size: 30),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (isExpanded)
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              if (detallesList[index][0] == 'Incluye')
                                                RichText(
                                                  text: TextSpan(style: DefaultTextStyle.of(context).style, children: agregarPalomas(widget.incluye)),
                                                ),
                                              if (detallesList[index][0] == 'No Incluye')
                                                RichText(
                                                  text: TextSpan(style: DefaultTextStyle.of(context).style, children: agregarTaches(widget.noIncluye)),
                                                ),
                                              if (detallesList[index][0] == 'Extras' && widget.extras.isNotEmpty)
                                                //if (widget.extras.isNotEmpty)
                                                ListView.builder(
                                                  shrinkWrap: true,
                                                  physics: NeverScrollableScrollPhysics(),
                                                  itemCount: widget.extras.length,
                                                  itemBuilder: (context, index) {
                                                    return Container(
                                                      color: Colors.white,
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                          Text(widget.extras[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                                          SizedBox(height: 10),
                                                          Text(widget.extras[index][1]),
                                                          SizedBox(height: 20),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Text(
                                                                '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} USD c/u',
                                                                /*
                                                    auth.isUSD
                                                        ? (widget.datos[6] == 'Pesos')
                                                            ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} MXN c/u'
                                                            : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]) * double.parse(widget.tipoCambio))} MXN c/u'
                                                        : (widget.datos[6] == 'Pesos')
                                                            ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]) / double.parse(widget.tipoCambio))} USD c/u'
                                                            : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} USD c/u'
                                                     */
                                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                                                              ),
                                                              TextButton(
                                                                onPressed: () async {
                                                                  final eliminar = await EliminarExtras().eliminarextras(auth.token, int.parse(widget.datos[7]), int.parse(widget.extras[index][3]));
                                                                  if (kDebugMode) {
                                                                    print(eliminar);
                                                                  }
                                                                  setState(() {
                                                                    widget.extras.removeAt(index);
                                                                  });
                                                                },
                                                                child: Row(
                                                                  children: <Widget>[
                                                                    Text("Eliminar", style: TextStyle(color: Colors.red)),
                                                                    Icon(Icons.delete, size: 25, color: Colors.red),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(height: 20),
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                ),
                                              if (detallesList[index][0] == 'Extras' && widget.extras.isEmpty) SizedBox(height: 20),
                                              if (detallesList[index][0] == 'Extras' && widget.extras.isEmpty) Text("Por el momento no has agregado adicionales.", style: TextStyle(fontSize: 15)),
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
            )
          : Padding(
              padding: EdgeInsets.only(left: 20, right: 20),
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
                  Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      itemCount: detallesList.length,
                      itemBuilder: (context, index) {
                        final isExpanded = expandedIndex == index;
                        return Container(
                          margin: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: isExpanded ? null : Border.all(color: Color(0xFFFF8027), width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: <Widget>[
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
                                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 15),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          detallesList[index][0],
                                          style: TextStyle(color: isExpanded ? Colors.white : Colors.black, fontWeight: FontWeight.w600, fontSize: 15),
                                        ),
                                      ),
                                      Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: isExpanded ? Colors.white : Colors.black, size: 30),
                                    ],
                                  ),
                                ),
                              ),
                              if (isExpanded)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      if (detallesList[index][0] == 'Incluye')
                                        RichText(
                                          text: TextSpan(style: DefaultTextStyle.of(context).style, children: agregarPalomas(widget.incluye)),
                                        ),
                                      if (detallesList[index][0] == 'No Incluye')
                                        RichText(
                                          text: TextSpan(style: DefaultTextStyle.of(context).style, children: agregarTaches(widget.noIncluye)),
                                        ),
                                      if (detallesList[index][0] == 'Extras' && widget.extras.isNotEmpty)
                                        //if (widget.extras.isNotEmpty)
                                        ListView.builder(
                                          shrinkWrap: true,
                                          physics: NeverScrollableScrollPhysics(),
                                          itemCount: widget.extras.length,
                                          itemBuilder: (context, index) {
                                            return Container(
                                              color: Colors.white,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Text(widget.extras[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                                  SizedBox(height: 10),
                                                  Text(widget.extras[index][1]),
                                                  SizedBox(height: 20),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} USD c/u',
                                                        /*
                                                    auth.isUSD
                                                        ? (widget.datos[6] == 'Pesos')
                                                            ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} MXN c/u'
                                                            : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]) * double.parse(widget.tipoCambio))} MXN c/u'
                                                        : (widget.datos[6] == 'Pesos')
                                                            ? '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]) / double.parse(widget.tipoCambio))} USD c/u'
                                                            : '\$${NumberFormat("#,###", "en_Es").format(double.parse(widget.extras[index][2]))} USD c/u'
                                                     */
                                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                                                      ),
                                                      TextButton(
                                                        onPressed: () async {
                                                          final eliminar = await EliminarExtras().eliminarextras(auth.token, int.parse(widget.datos[7]), int.parse(widget.extras[index][3]));
                                                          if (kDebugMode) {
                                                            print(eliminar);
                                                          }
                                                          setState(() {
                                                            widget.extras.removeAt(index);
                                                          });
                                                        },
                                                        child: Row(
                                                          children: <Widget>[
                                                            Text("Eliminar", style: TextStyle(color: Colors.red)),
                                                            Icon(Icons.delete, size: 25, color: Colors.red),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 20),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      if (detallesList[index][0] == 'Extras' && widget.extras.isEmpty) SizedBox(height: 20),
                                      if (detallesList[index][0] == 'Extras' && widget.extras.isEmpty) Text("Por el momento no has agregado adicionales.", style: TextStyle(fontSize: 15)),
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
    );
  }
}
// TERMINA BOTON DE DETALLES DE VIAJE

//INICIA BOTON DE WALLET
class Wallet extends StatefulWidget {
  final List<String> datos;
  final List<dynamic> wallet;
  final String tC;
  const Wallet({super.key, required this.datos, required this.wallet, required this.tC});

  @override
  State<Wallet> createState() => _Wallet();
}

class _Wallet extends State<Wallet> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    List<String> walletDatos = ['Boletos de avión', 'Pólizas de seguro', 'Cupones terrestres'];
    return Scaffold(
      backgroundColor: Colors.white,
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
                    "Wallet",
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
            ),
      endDrawer: EndDrawerAV(tC: ''),
      body: kIsWeb
          ? Row(
              children: <Widget>[
                Flexible(
                  child: Container(
                    color: Color(0XFFF5F5F5),
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 30, top: 30, right: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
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
                                      SizedBox(height: 10),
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
                          ),
                          Spacer(),
                          Padding(
                            padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                            child: SizedBox(
                              width: double.infinity,
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(15),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        'Con la app, tu viaje es más simple.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23, color: Color(0XFF014C82)),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Administra pagos, fechas y reserva desde un solo lugar.',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    color: Colors.white,
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(left: 20, top: 30, right: 30),
                      child: Column(
                        children: [
                          if (widget.wallet.isEmpty)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Nota:',
                                    style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.bold, fontSize: 20),
                                  ),
                                  SizedBox(height: 20),
                                  Text.rich(
                                    TextSpan(
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: 'Los ',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                        TextSpan(
                                          text: 'documentos de tu viaje ',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(
                                          text: 'se habilitarán entre ',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                        TextSpan(
                                          text: '10 y 5 días antes de tu fecha de salida.',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(
                                          text: '\nAl momento de realizar la ',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                        TextSpan(
                                          text: 'liquidación ',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(
                                          text: 'podrás visualizarlos, y te enviaremos una ',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                        TextSpan(
                                          text: 'notificación ',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(
                                          text: 'cuando estén disponibles.',
                                          style: TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 30),
                                  Expanded(
                                    child: ListView.builder(
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: walletDatos.length,
                                      itemBuilder: (context, index) {
                                        return Column(
                                          children: [
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.white,
                                                elevation: 4,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                              ),
                                              onPressed: null,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: <Widget>[
                                                      Icon(Icons.folder_shared_sharp, size: 25, color: Color(0XFF7A7474)),
                                                      SizedBox(width: 12),
                                                      Text(walletDatos[index], style: TextStyle(color: Color(0XFF7A7474))),
                                                    ],
                                                  ),
                                                  Icon(Icons.cloud_download_sharp, color: Color(0XFF7A7474), size: 28),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (widget.wallet.isNotEmpty)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('Descarga tus documentos de viaje', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                  SizedBox(height: 30),
                                  Expanded(
                                    child: ListView.builder(
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: widget.wallet.length,
                                      itemBuilder: (context, index) {
                                        return Column(
                                          children: [
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Color(0XFFF5F5F5),
                                                elevation: 4,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                              ),
                                              onPressed: () async {
                                                try {
                                                  final pdfData = await WalletDescarga().wadocdown(token, int.parse(widget.wallet[index][0]));
                                                  if (pdfData.isEmpty) {
                                                    print('No se recibieron datos PDF.');
                                                    return;
                                                  }
                                                  //print();
                                                  print('PDF recibido, tamaño: ${pdfData.length} bytes');

                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) => ShowPdfPage(pdfData: pdfData, nombreDoc: widget.wallet[index][1]),
                                                    ),
                                                  );
                                                } catch (e) {
                                                  print('Error al mandar los datos: $e');
                                                }
                                              },
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: <Widget>[
                                                      Icon(Icons.folder_shared_sharp, size: 25, color: Color(0XFF014C82)),
                                                      SizedBox(width: 12),
                                                      Text(widget.wallet[index][1], style: TextStyle(color: Colors.black)),
                                                    ],
                                                  ),
                                                  Icon(Icons.cloud_download_sharp, color: Color(0XFFFF8027), size: 28),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                          ],
                                        );
                                      },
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
            )
          : Padding(
              padding: EdgeInsets.only(left: 20, right: 20),
              child: Column(
                children: [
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
                  SizedBox(height: 30),
                  if (widget.wallet.isEmpty)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Nota:',
                            style: TextStyle(color: Color(0xFFFF8027), fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                          SizedBox(height: 20),
                          Text.rich(
                            TextSpan(
                              children: <TextSpan>[
                                TextSpan(
                                  text: 'Los ',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: 'documentos de tu viaje ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: 'se habilitarán entre ',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: '10 y 5 días antes de tu fecha de salida.',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: '\nAl momento de realizar la ',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: 'liquidación ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: 'podrás visualizarlos, y te enviaremos una ',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: 'notificación ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: 'cuando estén disponibles.',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 30),
                          Expanded(
                            child: ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: walletDatos.length,
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                      ),
                                      onPressed: null,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: <Widget>[
                                              Icon(Icons.folder_shared_sharp, size: 25, color: Color(0XFF7A7474)),
                                              SizedBox(width: 12),
                                              Text(walletDatos[index], style: TextStyle(color: Color(0XFF7A7474))),
                                            ],
                                          ),
                                          Icon(Icons.cloud_download_sharp, color: Color(0XFF7A7474), size: 28),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (widget.wallet.isNotEmpty)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Descarga tus documentos de viaje', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          SizedBox(height: 30),
                          Expanded(
                            child: ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: widget.wallet.length,
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0XFFF5F5F5),
                                        elevation: 4,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                      ),
                                      onPressed: () async {
                                        try {
                                          final pdfData = await WalletDescarga().wadocdown(token, int.parse(widget.wallet[index][0]));
                                          if (pdfData.isEmpty) {
                                            print('No se recibieron datos PDF.');
                                            return;
                                          }
                                          //print();
                                          print('PDF recibido, tamaño: ${pdfData.length} bytes');

                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => ShowPdfPage(pdfData: pdfData, nombreDoc: widget.wallet[index][1]),
                                            ),
                                          );
                                        } catch (e) {
                                          print('Error al mandar los datos: $e');
                                        }
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: <Widget>[
                                              Icon(Icons.folder_shared_sharp, size: 25, color: Color(0XFF014C82)),
                                              SizedBox(width: 12),
                                              Text(widget.wallet[index][1], style: TextStyle(color: Colors.black)),
                                            ],
                                          ),
                                          Icon(Icons.cloud_download_sharp, color: Color(0XFFFF8027), size: 28),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                  ],
                                );
                              },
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
//TERMINA BOTON DE WALLET

//INICIA BOTON DE ITEMS
class Items extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> extras;
  final List<List<String>> datosExtras;
  final String tipoCambio;
  const Items({super.key, required this.datos, required this.extras, required this.datosExtras, required this.tipoCambio});
  @override
  State<Items> createState() => _Items();
}

class _Items extends State<Items> {
  int? expandedIndex;
  List<String> listaPopUp = [];
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    print(widget.datos);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: kIsWeb
      ?AppBar(
        title: HeaderWeb(
          tipoCambio: widget.tipoCambio,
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
      :AppBar(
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
              "Extras",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
      ),
      body: kIsWeb
      ? Row(
        children: <Widget>[
          Flexible(
            child: Container(
              color: Color(0XFFF5F5F5),
              child: Padding(
                padding: EdgeInsetsGeometry.only(left: 30, top: 30, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                      child: SizedBox(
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
                                SizedBox(height: 10),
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
                    ),
                    Spacer(),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                      child: SizedBox(
                        width: double.infinity,
                        child: Card(
                          color: Colors.white,
                          child: Padding(
                            padding: EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  'Con la app, tu viaje es más simple.',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23, color: Color(0XFF014C82)),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Administra pagos, fechas y reserva desde un solo lugar.',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Spacer(),
                  ],
                ),
              ),
            ),
          ),
          Flexible(
            child: Container(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsetsGeometry.only(left: 20, top: 30, right: 30),
                child: Column(
                  children: [

                  ],
                ),
              ),
            ),
          ),
        ],
      )
      : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 20, right: 20),
            child: SizedBox(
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
          ),
          SizedBox(height: 40),
          Padding(
            padding: EdgeInsets.only(left: 15, right: 20),
            child: Text('Agregar extras a tu viaje', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          ),
          SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              // Filtramos solo los extras que tengan datos en datosExtras
              itemCount: widget.extras.where((extra) => widget.datosExtras.any((dato) => dato[0] == extra[0])).length,
              itemBuilder: (context, index) {
                // Lista filtrada
                final extrasFiltrados = widget.extras.where((extra) => widget.datosExtras.any((dato) => dato[0] == extra[0])).toList();

                final isExpanded = expandedIndex == index;
                final extra = extrasFiltrados[index];

                return Container(
                  margin: EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: isExpanded ? null : Border.all(color: Color(0XFFFF8027), width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: <Widget>[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            expandedIndex = isExpanded ? null : index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isExpanded ? Color(0XFFFF8027) : Colors.white,
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(isExpanded ? 10 : 10), bottomRight: Radius.circular(isExpanded ? 10 : 10)),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  extra[1],
                                  style: TextStyle(color: isExpanded ? Colors.white : Color(0XFF014C82), fontWeight: FontWeight.w600, fontSize: 15),
                                ),
                              ),
                              Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.add_circle, color: isExpanded ? Colors.white : Color(0XFFFF8027), size: isExpanded ? 30 : 25),
                            ],
                          ),
                        ),
                      ),
                      if (isExpanded)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: widget.datosExtras.where((d) => d[0] == extra[0]).length,
                                itemBuilder: (context, idx) {
                                  final datosFiltrados = widget.datosExtras.where((d) => d[0] == extra[0]).toList();
                                  final item = datosFiltrados[idx];
                                  return Container(
                                    color: Colors.white,
                                    child: Column(
                                      children: [
                                        Text(item[2], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                        SizedBox(height: 10),
                                        Text(item[3]),
                                        SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('\$${NumberFormat("#,###", "en_US").format(double.parse(item[1]))} c/u', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Color(0XFFFF8027),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                padding: EdgeInsets.symmetric(horizontal: 15),
                                              ),
                                              child: Text(
                                                'Adquirir',
                                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                                              ),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => PExtras(lista: [item[2], widget.datos[2], widget.datos[5], item[1], item[6], item[5], widget.datos[6], widget.tipoCambio, widget.datos[7], item[4]]),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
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
    );
  }
}

//TERMINA BOTON DE ITEMS
//INICIA PANTALLA DE AGREGAR ITEMS
class AgregarItems extends StatefulWidget {
  final List<List<String>> items;
  const AgregarItems({super.key, required this.items});
  @override
  State<AgregarItems> createState() => _AgregarItems();
}

class _AgregarItems extends State<AgregarItems> {
  @override
  Widget build(BuildContext context) {
    final String imageUrl = "https://cdn.pixabay.com/photo/2018/05/18/15/30/web-design-3411373_1280.jpg";
    List<List<String>> items = widget.items;
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              "Items",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
            ),
          ],
        ),
      ),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Column(
            children: <Widget>[
              Card(
                //padding: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                color: Colors.white,
                child: Column(
                  children: <Widget>[
                    Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) {
                          return child;
                        }
                        return Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.error);
                      },
                    ),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(items[index][0]), Icon(Icons.star)]),
                    SizedBox(height: 10),
                    Text(items[index][1]),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${items[index][2]} ${items[index][3]}'),
                        Row(
                          children: [
                            TextButton(onPressed: () {}, child: Text('Ver más')),
                            TextButton(
                              onPressed: () {},
                              child: Row(children: [Text('Agregar'), SizedBox(width: 8), Icon(Icons.add_circle_outline_outlined)]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
