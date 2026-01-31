import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:openpay_bbva/openpay_bbva.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'mixpanel_service.dart';
import 'auth_provider.dart';
import 'endDrawer.dart';
import 'popups.dart';
import 'apis_conecction.dart';

class Pagos extends StatefulWidget {
  const Pagos({super.key});
  @override
  State<Pagos> createState() => _Pagos();
}

class _Pagos extends State<Pagos> {
  List<String> infoList = [];
  List<List<String>> planpagoList = [];
  late int idPaquete;
  List<String> datos = [];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    infoList = arguments['datosPaquete'];
    planpagoList = arguments['planpagoList'];
    idPaquete = arguments['idPaquete'];
    datos = arguments['datos'];
    print(infoList);
    //print(planpagoList);
    print(datos);
    print(auth.suma);
    print(double.parse(auth.meta));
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
              "Abonar",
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
                MixpanelService.instance.track("Menu Deslizable Ayuda", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: datos[4]),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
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
                      Text(
                        datos[0],
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      SizedBox(height: 15),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: SizedBox(
                          height: 10,
                          child: LinearProgressIndicator(value: min(double.parse(auth.suma) / double.parse(infoList[4]), 1.0), backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation<Color>(Color(0XFFFF8027))),
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('\$${NumberFormat("#,###", "en_US").format(double.parse(infoList[3]))} USD'),
                          Text("\$${NumberFormat("#,###", "en_US").format(double.parse(infoList[4]))} USD"),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 35),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Tipo de Cambio: ',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(
                    text: '\$${datos[4]}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            SizedBox(height: 35),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: planpagoList.length,
                      itemBuilder: (context, index) {
                        DateTime fecha = DateTime.parse(planpagoList[index][3]);
                        String fechaFormateada = DateFormat("dd MMM yyyy", 'es_ES').format(fecha);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          planpagoList[index][0] == '2'
                                              ? Container(
                                                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                                                  decoration: BoxDecoration(
                                                    color: Color(0XFF57AD5A).withValues(alpha: 0.2),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: Color(0XFF57AD5A), width: 1),
                                                  ),
                                                  child: Text(
                                                    "Este Pago se difiririo a ${planpagoList[index][1]} meses",
                                                    style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 11),
                                                  ),
                                                )
                                              : Container(),
                                          if (planpagoList[index][0] == '2') SizedBox(height: 10),
                                          Text(
                                            '${index + 1} de ${planpagoList.length}',
                                            style: TextStyle(color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontWeight: FontWeight.bold, fontSize: 14),
                                          ),
                                          SizedBox(height: 3.5),
                                          Text(
                                            fechaFormateada,
                                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474)),
                                          ),
                                          Row(
                                            children: <Widget>[
                                              Text(
                                                "\$${NumberFormat("#,###", "en_US").format(double.parse(planpagoList[index][5]).ceilToDouble())} ${datos[6]}",
                                                style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                              ),
                                              /*
                                              auth.isUSD
                                                  ? (datos[6] == 'Pesos')
                                                      ? (planpagoList[index][0] == '2')
                                                          ? Text(
                                                              "\$${NumberFormat("#,###", "en_US").format(double.parse(planpagoList[index][5]).ceilToDouble())} MXN",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                          : Text(
                                                              "\$${NumberFormat("#,###", "en_US").format(double.parse(planpagoList[index][5]).ceilToDouble())} MXN",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                      : (planpagoList[index][0] == '2')
                                                          ? Text(
                                                              "\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) * double.parse(datos[4])).ceilToDouble())} MXN",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                          : Text(
                                                              "\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) * double.parse(datos[4])).ceilToDouble())} MXN",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                  : (datos[6] == 'Pesos')
                                                      ? (planpagoList[index][0] == '2')
                                                          ? Text(
                                                              "\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) / double.parse(datos[4])).ceilToDouble())} USD",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                          : Text(
                                                              "\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) / double.parse(datos[4])).ceilToDouble())} USD",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                      : (planpagoList[index][0] == '2')
                                                          ? Text(
                                                              "\$${NumberFormat("#,###", "en_US").format(double.parse(planpagoList[index][5]).ceilToDouble())} USD",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            )
                                                          : Text(
                                                              "\$${NumberFormat("#,###", "en_US").format(double.parse(planpagoList[index][5]).ceilToDouble())} USD",
                                                              style: TextStyle(fontWeight: FontWeight.w800, color: (planpagoList[index][9] == 'true') ? Colors.black : Color(0XFF7A7474), fontSize: (planpagoList[index][9] == 'true') ? 18 : 14),
                                                            ),
                                              */
                                              SizedBox(width: 10),
                                              (datos[6] == 'Pesos')
                                                  ? (planpagoList[index][0] == '2')
                                                      ? Text("(\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) / double.parse(planpagoList[index][6])).ceilToDouble())} USD)", style: TextStyle(fontSize: 14))
                                                      : Text("(\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) / double.parse(planpagoList[index][6])).ceilToDouble())} USD)", style: TextStyle(fontSize: 14))
                                                  : (planpagoList[index][0] == '2')
                                                      ? Text("(\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) * double.parse(planpagoList[index][6])).ceilToDouble())} MXN)", style: TextStyle(fontSize: 14))
                                                      : Text("(\$${NumberFormat("#,###", "en_US").format((double.parse(planpagoList[index][5]) * double.parse(planpagoList[index][6])).ceilToDouble())} MXN)", style: TextStyle(fontSize: 14))
                                            ],
                                          ),
                                        ],
                                      ),
                                      (planpagoList[index][8] == 'false')
                                          ? ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: Color(0XFFFF8027), foregroundColor: Colors.white, padding: EdgeInsets.symmetric(horizontal: 30)),
                                              onPressed: (planpagoList[index][9] == 'true')
                                                  ? () async {
                                                      List<String> infoPayments = [planpagoList[index][10], infoList[7], planpagoList[index][5], planpagoList[index][0], planpagoList[index][1]];
                                                      print('Esto es infoPayments $infoPayments');
                                                      if (planpagoList[index][0] == '2') {
                                                        final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                                                        print(obtenerTarjetas);
                                                        showDialog(
                                                          context: context,
                                                          builder: (context) => PopPagoTarjeta(infoPayments: infoPayments, idPaquete: idPaquete, tipoCambio: datos[4], datos: datos, datosTajetas: obtenerTarjetas),
                                                        );
                                                      } else {
                                                        final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                                                        print(tarjetasGuardadas);
                                                        if (tarjetasGuardadas['status'] == 200) {
                                                          final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                                                          print(obtenerTarjetas);
                                                          Navigator.pushNamed(context, '/formpaymentscard', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': datos[4], 'datos': datos, 'datosTajetas': obtenerTarjetas});
                                                          //Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': datos[4], 'datos': datos});
                                                        } else if (tarjetasGuardadas['status'] == 400) {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => AgregarTajeta(infoPayments: infoPayments, idPaquete: idPaquete, tipoCambio: datos[4], datos: datos),
                                                            ),
                                                          );
                                                        } else {
                                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tarjetasGuardadas['message'] ?? 'Ocurrió un error inesperado')));
                                                        }
                                                        //Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': datos[4], 'datos': datos});
                                                      }
                                                    }
                                                  : null,
                                              child: Text("Pagar", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                            )
                                          : Padding(
                                              padding: EdgeInsets.only(right: 40),
                                              child: Icon(Icons.check_circle_sharp, color: Colors.green, size: 35),
                                            ),
                                    ],
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 15),
                                    child: Divider(color: Color(0xFF014C82), thickness: 2),
                                  ),
                                ],
                              ),
                            ),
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

class AgregarTajeta extends StatefulWidget {
  final List<String> infoPayments;
  final List<String> datos;
  final int idPaquete;
  final String tipoCambio;
  const AgregarTajeta({super.key, required this.infoPayments, required this.datos, required this.idPaquete, required this.tipoCambio});

  @override
  State<AgregarTajeta> createState() => _AgregarTajeta();
}

class _AgregarTajeta extends State<AgregarTajeta> {
  @override
  Widget build(BuildContext context) {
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
              "Abonar",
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
                MixpanelService.instance.track("Menu Deslizable Ayuda", properties: {});
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      endDrawer: EndDrawerAV(tC: widget.tipoCambio),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15),
        child: Center(
          child: Column(
            children: <Widget>[
              Spacer(),
              Text('No tienes tarjetas guardadas:', style: TextStyle(color: Color(0XFF014C82), fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Agregar tarjeta', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () {
                  Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': widget.infoPayments, 'idPaquete': widget.idPaquete, 'tipoCambio': widget.datos[4], 'datos': widget.datos});
                },
              ),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class FormularioPago extends StatefulWidget {
  const FormularioPago({super.key});

  @override
  State<FormularioPago> createState() => _FormularioPago();
}

class _FormularioPago extends State<FormularioPago> {
  final TextEditingController nombreTarjeta = TextEditingController();
  final TextEditingController numeroTarjeta = TextEditingController();
  final TextEditingController vigenciaTarjeta = TextEditingController();
  final TextEditingController cvvTarjeta = TextEditingController();
  final TextEditingController montoAbonar = TextEditingController();
  List<String> infoPayments = [];
  List<String> datos = [];
  int idPaquete = 0;
  String? tipoTarjeta;
  String nombreDeLaTarjeta = '';
  String digitosDeLaTarjeta = '';
  String vigenciaDeLaTarjeta = '';
  String cVV = '';
  String tipoCambio = '';
  bool _isNavigating = false;
  double monto = 0.0;
  double ancho = 0.0;
  double largo = 0.0;

  bool isValidCardNumber(String cardNumber) {
    return cardNumber.length >= 15 && cardNumber.length <= 16;
  }

  bool isValidMonth(String month) {
    if (month.length != 2) return false;
    int? mes = int.tryParse(month);
    return mes != null && mes >= 1 && mes <= 12;
  }

  bool isValidYear(String year) {
    if (year.length != 2) return false;
    int? anio = int.tryParse(year);
    return anio != null && anio >= 25;
  }

  bool isValidCVV(String cvv) {
    return cvv.length >= 3 && cvv.length <= 4;
  }

  String? validateInputs() {
    String cardNumber = numeroTarjeta.text.trim();
    String month = vigenciaTarjeta.text.trim();
    String cvv = cvvTarjeta.text.trim();

    if (cardNumber.isEmpty) {
      return "Número de tarjeta es obligatorio.";
    }

    if (month.isEmpty) {
      return "Mes de expiración es obligatorio.";
    }

    if (cvv.isEmpty) {
      return "CVV es obligatorio.";
    }

    if (!isValidCVV(cvv)) {
      return "El CVV debe ser mayor a 2 dígitos.";
    }

    return null;
  }

  void detectarTarjeta(String numero) {
    if (numero.startsWith('4')) {
      tipoTarjeta = "Visa";
    } else if (RegExp(r'^(5[1-5])').hasMatch(numero) || RegExp(r'^(222[1-9]|22[3-9]\d|2[3-6]\d{2}|27[01]\d|2720)').hasMatch(numero)) {
      tipoTarjeta = "Mastercard";
    } else if (numero.startsWith('34') || numero.startsWith('37')) {
      tipoTarjeta = "American Express";
    } else {
      tipoTarjeta = null; // desconocida
    }
  }

  String formatearTarjeta(String numero) {
    numero = numero.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < numero.length; i++) {
      buffer.write(numero[i]);
      if ((i + 1) % 4 == 0 && i != numero.length - 1) {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  final openpay = OpenpayBBVA(merchantId: "muaqlej12jfekscdterk", publicApiKey: "pk_99fb81e531f448dfb7cfee31196df8ac", productionMode: true, country: Country.MX); //Produccion
  //final openpay = OpenpayBBVA(merchantId: "mhb0x8rl6kujusoacjzg", publicApiKey: "pk_1abbee5fc340425e8d51fd2c57f61561", productionMode: false, country: Country.MX); //Pruebas
  //final openpay = OpenpayBBVA(merchantId: "mhb0x8rl6kujusoacjzg", publicApiKey: "pk_1abbee5fc340425e8d51fd2c57f61561", productionMode: false, country: Country.MX);
  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    final auth = Provider.of<AuthProvider>(context);
    ancho = MediaQuery.of(context).size.width;
    largo = MediaQuery.of(context).size.height;
    infoPayments = arguments['infoPayments'];
    idPaquete = arguments['idPaquete'];
    tipoCambio = arguments['tipoCambio'];
    datos = arguments['datos'];
    monto = (double.parse(infoPayments[2]) * double.parse(tipoCambio)).ceilToDouble();
    return Scaffold(
      //backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Image.asset('assets/images/back.png', width: 30, height: 30),
                        ),
                        SizedBox(width: 5),
                        Text(
                          "Abonar",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25, color: Color(0XFF014C82)),
                        ),
                      ],
                    ),
                    Stack(
                      children: <Widget>[
                        Center(child: Image.asset('assets/images/tarjeta_pago.png', width: 350)),
                        Positioned(
                          left: ancho * 0.14,
                          bottom: largo * 0.087,
                          child: Text(
                            //'4111 1111 1111 1111',
                            digitosDeLaTarjeta,
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                          ),
                        ),
                        Positioned(
                          right: 145,
                          bottom: 48,
                          child: Text(
                            //'10 / 35',
                            vigenciaDeLaTarjeta,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                          ),
                        ),
                        Positioned(
                          left: 63,
                          bottom: 20,
                          //child: Text('Oswaldo Yair Gonzalez Hernandez', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0XFF014C82))),
                          child: Text(
                            nombreDeLaTarjeta,
                            style: TextStyle(fontSize: 13.3, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                          ),
                        ),
                        Positioned(
                          right: 72,
                          top: 30,
                          child: (tipoTarjeta == 'Visa')
                              ? Image.asset('assets/images/visa.png', height: 22)
                              : (tipoTarjeta == 'Mastercard')
                                  ? Image.asset('assets/images/mastercard.png', height: 28)
                                  : (tipoTarjeta == 'American Express')
                                      ? Image.asset('assets/images/american.png', height: 30)
                                      : Container(),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text('Nombre en la tarjeta'),
                                      SizedBox(height: 10),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Color(0XFF014C82)),
                                        ),
                                        child: TextField(
                                          controller: nombreTarjeta,
                                          enableSuggestions: false,
                                          autocorrect: false,
                                          onChanged: (value) {
                                            setState(() {
                                              nombreDeLaTarjeta = value;
                                            });
                                          },
                                          decoration: InputDecoration(hintText: 'Nombre', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                        ),
                                      ),
                                      SizedBox(height: 25),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text('Número en la Tarjeta'),
                                          (tipoTarjeta == 'Visa')
                                              ? Image.asset('assets/images/visa_azul.png', height: 22)
                                              : (tipoTarjeta == 'Mastercard')
                                                  ? Image.asset('assets/images/mastercard.png', height: 28)
                                                  : (tipoTarjeta == 'American Express')
                                                      ? Image.asset('assets/images/american.png', height: 30)
                                                      : Container(),
                                        ],
                                      ),
                                      SizedBox(height: 10),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Color(0XFF014C82)),
                                        ),
                                        child: TextField(
                                          controller: numeroTarjeta,
                                          keyboardType: TextInputType.number,
                                          enableSuggestions: false,
                                          autocorrect: false,
                                          inputFormatters: [FilteringTextInputFormatter.digitsOnly, (tipoTarjeta == 'American Express') ? LengthLimitingTextInputFormatter(15) : LengthLimitingTextInputFormatter(16)],
                                          onChanged: (value) {
                                            setState(() {
                                              detectarTarjeta(value);
                                              digitosDeLaTarjeta = formatearTarjeta(value);
                                              int maxDigits;

                                              if (tipoTarjeta == 'American Express') {
                                                maxDigits = 15;
                                              } else {
                                                maxDigits = 16; // Visa, MasterCard, etc.
                                              }
                                              if (value.length == maxDigits) {
                                                FocusScope.of(context).unfocus();
                                              }
                                            });
                                          },
                                          decoration: InputDecoration(hintText: '0000 0000 0000 0000', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                        ),
                                      ),
                                      SizedBox(height: 25),
                                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[Text('Fecha de vigencia'), Text('Código de seguridad')]),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 150,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: TextField(
                                              controller: vigenciaTarjeta,
                                              keyboardType: TextInputType.number,
                                              textAlign: TextAlign.center,
                                              enableSuggestions: false,
                                              autocorrect: false,
                                              inputFormatters: [FilteringTextInputFormatter.digitsOnly, ExpirationDateFormatter()],
                                              onChanged: (value) {
                                                setState(() {
                                                  vigenciaDeLaTarjeta = value;
                                                });
                                              },
                                              decoration: InputDecoration(hintText: "MM/AA", contentPadding: EdgeInsets.symmetric(horizontal: 15), border: InputBorder.none),
                                            ),
                                          ),
                                          Container(
                                            width: 150,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: TextField(
                                              controller: cvvTarjeta,
                                              obscureText: true,
                                              obscuringCharacter: '•',
                                              textAlign: TextAlign.center,
                                              enableSuggestions: false,
                                              autocorrect: false,
                                              keyboardType: TextInputType.number,
                                              textInputAction: TextInputAction.done,
                                              onEditingComplete: () => FocusScope.of(context).unfocus(),
                                              inputFormatters: [FilteringTextInputFormatter.digitsOnly, (tipoTarjeta == 'Visa' || tipoTarjeta == 'Mastercard') ? LengthLimitingTextInputFormatter(3) : LengthLimitingTextInputFormatter(4)],
                                              onChanged: (value) {
                                                final limite = (tipoTarjeta == 'Visa' || tipoTarjeta == 'Mastercard') ? 3 : 4;
                                                if (value.length == limite) {
                                                  FocusScope.of(context).unfocus();
                                                }
                                                setState(() {
                                                  cVV = value;
                                                });
                                              },
                                              decoration: InputDecoration(hintText: 'CVV', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 25),
                                      Text('Abonar'),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Container(
                                            width: 150,
                                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                            decoration: BoxDecoration(
                                              color: Color(0XFF014C82),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: Text(
                                              (datos[6] == 'Pesos') ? '\$${NumberFormat("#,###", "en_US").format(double.parse(infoPayments[2]).ceilToDouble())} MXN' : '\$${NumberFormat("#,###", "en_US").format(monto)} MXN',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                            //'\$${infoPayments[2]} MXN',textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              foregroundColor: Color(0XFFF5F5F5),
                                              backgroundColor: Color(0XFFFF8027),
                                              padding: EdgeInsets.symmetric(horizontal: 55, vertical: 11),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            onPressed: (nombreDeLaTarjeta.isNotEmpty && digitosDeLaTarjeta.isNotEmpty && vigenciaDeLaTarjeta.isNotEmpty && cVV.isNotEmpty)
                                                ? () async {
                                                    //print(object);
                                                    if (_isNavigating) return;
                                                    setState(() => _isNavigating = true);
                                                    try {
                                                      print('Este es el Tokenaso = ${auth.token}');
                                                      print('Este es el Tokenaso = ${auth.token}');
                                                      print('vigenciaTarjeta ${vigenciaTarjeta.text}');
                                                      List<String> partes = vigenciaTarjeta.text.split("/");
                                                      String mes = partes[0];
                                                      String anio = partes[1];
                                                      print("Mes: $mes");
                                                      print("Día: $anio");

                                                      String? errorMessage = validateInputs();
                                                      List<String> datosText = [
                                                        nombreTarjeta.text.trim(),
                                                        numeroTarjeta.text.trim(),
                                                        anio.toString(),
                                                        mes.toString(),
                                                        cvvTarjeta.text.trim(),
                                                        (datos[6] == 'Pesos') ? (double.parse(infoPayments[2]).ceilToDouble()).toString() : monto.toString(),
                                                      ];
                                                      //List<String> datosText = [nombreTarjeta.text.trim(), numeroTarjeta.text.trim(),   vigenciaTarjeta.text.trim(), cvvTarjeta.text.trim(), montoAbonar.text.trim()];
                                                      if (errorMessage == null) {
                                                        print(infoPayments);
                                                        String idCliente = '';
                                                        final response2 = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                                        idCliente = response2[7];
                                                        if (kIsWeb) {
                                                          Navigator.pushNamed(
                                                            context,
                                                            '/openpayllenadoweb',
                                                            arguments: {'datosText': datosText, 'infoPayments': infoPayments, 'idCliente': idCliente, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos},
                                                          );
                                                        } else {
                                                          String deviceID = await openpay.getDeviceID() ?? 'Error getting the device session id';
                                                          String tokenOpenPay = await openpay.getCardToken(
                                                            CardInformation(holderName: datosText[0], cardNumber: datosText[1], expirationYear: datosText[2], expirationMonth: datosText[3], cvv2: datosText[4]),
                                                          );
                                                          print('Esto es device: $deviceID');
                                                          print(tokenOpenPay);
                                                          final agregarTarjeta = await AgregarTarjetas().agregartajetas(auth.token, tokenOpenPay, deviceID);
                                                          print('Esto es el Resultado de Agrergar la Tarjeta $agregarTarjeta');
                                                          Navigator.pushNamed(
                                                            context,
                                                            '/openpayllenado',
                                                            arguments: {'datosText': datosText, 'infoPayments': infoPayments, 'idCliente': idCliente, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos, 'tokenTarjetaGuardada': ''},
                                                          );
                                                        }
                                                      } else {
                                                        print(errorMessage);
                                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
                                                      }
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() => _isNavigating = false);
                                                      }
                                                    }
                                                  }
                                                : null,
                                            child: Text('Pagar', style: TextStyle(fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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
      ),
    );
  }
}

class FormularioPagoTarjetasGuardadas extends StatefulWidget {
  const FormularioPagoTarjetasGuardadas({super.key});

  @override
  State<FormularioPagoTarjetasGuardadas> createState() => _FormularioPagoTarjetasGuardadas();
}

class _FormularioPagoTarjetasGuardadas extends State<FormularioPagoTarjetasGuardadas> {
  final TextEditingController nombreTarjeta = TextEditingController();
  final TextEditingController numeroTarjeta = TextEditingController();
  final TextEditingController vigenciaTarjeta = TextEditingController();
  final TextEditingController cvvTarjeta = TextEditingController();
  final TextEditingController montoAbonar = TextEditingController();
  List<String> infoPayments = [];
  List<String> datos = [];
  List<List<String>> datosTajetas = [];
  int idPaquete = 0;
  String? tipoTarjeta;
  String nombreDeLaTarjeta = '';
  String digitosDeLaTarjeta = '';
  String vigenciaDeLaTarjeta = '';
  String cVV = '';
  String tipoCambio = '';
  bool _isNavigating = false;
  double monto = 0.0;
  int _currentPage = 0;
  double ancho = 0.0;
  double largo = 0.0;
  String tonkenTarjeta = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && datosTajetas.isNotEmpty) {
        final primera = datosTajetas[0];

        setState(() {
          nombreDeLaTarjeta = primera[0];
          digitosDeLaTarjeta = "**** **** **** ${primera[1].substring(primera[1].length - 4)}";
          vigenciaDeLaTarjeta = '${primera[4]}/${primera[3]}';
          tipoTarjeta = primera[5];
          tonkenTarjeta = primera[0];

          nombreTarjeta.text = primera[2];
          numeroTarjeta.text = ocultarNumeroTarjeta(primera[1]);
          vigenciaTarjeta.text = '${primera[4]}/${primera[3]}';
        });
      }
    });
  }

  void detectarTarjeta(String numero) {
    if (numero.startsWith('4')) {
      tipoTarjeta = "Visa";
    } else if (RegExp(r'^(5[1-5])').hasMatch(numero) || RegExp(r'^(222[1-9]|22[3-9]\d|2[3-6]\d{2}|27[01]\d|2720)').hasMatch(numero)) {
      tipoTarjeta = "Mastercard";
    } else if (numero.startsWith('34') || numero.startsWith('37')) {
      tipoTarjeta = "American Express";
    } else {
      tipoTarjeta = null; // desconocida
    }
  }

  String ocultarNumeroTarjeta(String numero) {
    numero = numero.replaceAll(' ', '');
    if (numero.length <= 4) return numero;
    String ocultos = '*' * (numero.length - 4);
    String visibles = numero.substring(numero.length - 4);
    String combinado = ocultos + visibles;
    final buffer = StringBuffer();
    for (int i = 0; i < combinado.length; i++) {
      buffer.write(combinado[i]);
      if ((i + 1) % 4 == 0 && i != combinado.length - 1) buffer.write(' ');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    final auth = Provider.of<AuthProvider>(context);
    ancho = MediaQuery.of(context).size.width;
    largo = MediaQuery.of(context).size.height;
    infoPayments = arguments['infoPayments'];
    idPaquete = arguments['idPaquete'];
    tipoCambio = arguments['tipoCambio'];
    datos = arguments['datos'];
    datosTajetas = arguments['datosTajetas'];
    monto = (double.parse(infoPayments[2]) * double.parse(tipoCambio)).ceilToDouble();

    return Scaffold(
      //backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Image.asset('assets/images/back.png', width: 30, height: 30),
                        ),
                        SizedBox(width: 5),
                        Text(
                          "Abonar",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25, color: Color(0XFF014C82)),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 220,
                      child: PageView.builder(
                        itemCount: datosTajetas.length,
                        controller: PageController(viewportFraction: 0.9),
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                            nombreDeLaTarjeta = datosTajetas[index][0];
                            digitosDeLaTarjeta = "**** **** **** ${datosTajetas[index][1].substring(datosTajetas[index][1].length - 4)}";
                            vigenciaDeLaTarjeta = '${datosTajetas[index][4]}${datosTajetas[index][3]}';
                            tipoTarjeta = datosTajetas[index][5];
                            tonkenTarjeta = datosTajetas[index][0];
                            nombreTarjeta.text = datosTajetas[index][2];
                            numeroTarjeta.text = ocultarNumeroTarjeta(datosTajetas[index][1]);
                            vigenciaTarjeta.text = '${datosTajetas[index][4]}/${datosTajetas[index][3]}';
                          });
                        },
                        itemBuilder: (context, index) {
                          final tarjeta = datosTajetas[index];
                          final tipo = tarjeta[5];
                          final ultimos4 = tarjeta[1].substring(tarjeta[1].length - 4);
                          return Stack(
                            children: <Widget>[
                              Center(child: Image.asset('assets/images/tarjeta_pago.png', width: 350)),
                              Positioned(
                                left: ancho * 0.14,
                                bottom: largo * 0.08,
                                child: Text(
                                  '**** **** **** $ultimos4',
                                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                                ),
                              ),
                              Positioned(
                                right: ancho * 0.27,
                                bottom: largo * 0.055,
                                child: Text(
                                  '${tarjeta[4]} / ${tarjeta[3]}',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                                ),
                              ),
                              Positioned(
                                left: ancho * 0.1,
                                bottom: largo * 0.022,
                                child: Text(
                                  tarjeta[2],
                                  style: const TextStyle(fontSize: 13.3, fontWeight: FontWeight.w600, color: Color(0XFF014C82)),
                                ),
                              ),
                              Positioned(
                                right: 60,
                                top: 30,
                                child: (tipo == 'visa')
                                    ? Image.asset('assets/images/visa.png', height: 22)
                                    : (tipo == 'mastercard')
                                        ? Image.asset('assets/images/mastercard.png', height: 28)
                                        : (tipo == 'american_express')
                                            ? Image.asset('assets/images/american.png', height: 30)
                                            : Container(),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        datosTajetas.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 12 : 8,
                          height: _currentPage == index ? 12 : 8,
                          decoration: BoxDecoration(color: _currentPage == index ? const Color(0xFFFF8027) : const Color(0xFFFF8027).withOpacity(0.3), shape: BoxShape.circle),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': datos[4], 'datos': datos});
                      },
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                        Icon(
                          Icons.add_circle_outline_sharp,
                          color: Color(0XFFFF8027),
                          size: 25,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Agregar tarjeta',
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 18),
                        )
                      ]),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text('Nombre en la tarjeta'),
                                      SizedBox(height: 10),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Color(0XFF014C82)),
                                        ),
                                        child: TextField(
                                          controller: nombreTarjeta,
                                          enabled: false,
                                          style: const TextStyle(color: Colors.black),
                                          decoration: InputDecoration(hintText: 'Nombre', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                        ),
                                      ),
                                      SizedBox(height: 25),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text('Número en la Tarjeta'),
                                          (tipoTarjeta == 'visa')
                                              ? Image.asset('assets/images/visa_azul.png', height: 22)
                                              : (tipoTarjeta == 'mastercard')
                                                  ? Image.asset('assets/images/mastercard.png', height: 28)
                                                  : (tipoTarjeta == 'american_express')
                                                      ? Image.asset('assets/images/american.png', height: 30)
                                                      : Container(),
                                        ],
                                      ),
                                      SizedBox(height: 10),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Color(0XFF014C82)),
                                        ),
                                        child: TextField(
                                          controller: numeroTarjeta,
                                          keyboardType: TextInputType.number,
                                          enabled: false,
                                          style: const TextStyle(color: Colors.black),
                                          decoration: InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                        ),
                                      ),
                                      SizedBox(height: 25),
                                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[Text('Fecha de vigencia'), Text('Código de seguridad')]),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 150,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: TextField(
                                              controller: vigenciaTarjeta,
                                              enabled: false,
                                              style: const TextStyle(color: Colors.black),
                                              decoration: InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 15), border: InputBorder.none),
                                            ),
                                          ),
                                          Container(
                                            width: 150,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: TextField(
                                              controller: cvvTarjeta,
                                              obscureText: true,
                                              obscuringCharacter: '•',
                                              textAlign: TextAlign.center,
                                              enableSuggestions: false,
                                              autocorrect: false,
                                              keyboardType: TextInputType.number,
                                              inputFormatters: [FilteringTextInputFormatter.digitsOnly, (tipoTarjeta == 'visa' || tipoTarjeta == 'mastercard') ? LengthLimitingTextInputFormatter(3) : LengthLimitingTextInputFormatter(4)],
                                              onChanged: (value) {
                                                setState(() {
                                                  cVV = value;
                                                });
                                                final limite = (tipoTarjeta == 'visa' || tipoTarjeta == 'mastercard') ? 3 : 4;
                                                if (value.length == limite) {
                                                  FocusScope.of(context).unfocus();
                                                }
                                              },
                                              decoration: InputDecoration(hintText: 'CVV', contentPadding: EdgeInsets.symmetric(horizontal: 16), border: InputBorder.none),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 20),
                                      Text('Abonar'),
                                      SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Container(
                                            width: 150,
                                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                            decoration: BoxDecoration(
                                              color: Color(0XFF014C82),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Color(0XFF014C82)),
                                            ),
                                            child: Text(
                                              (datos[6] == 'Pesos') ? '\$${NumberFormat("#,###", "en_US").format(double.parse(infoPayments[2]).ceilToDouble())} MXN' : '\$${NumberFormat("#,###", "en_US").format(monto)} MXN',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                            ),
                                            //'\$${infoPayments[2]} MXN',textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              foregroundColor: Color(0XFFF5F5F5),
                                              backgroundColor: Color(0XFFFF8027),
                                              padding: EdgeInsets.symmetric(horizontal: 55, vertical: 11),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                            onPressed: (nombreDeLaTarjeta.isNotEmpty && digitosDeLaTarjeta.isNotEmpty && vigenciaDeLaTarjeta.isNotEmpty && cVV.isNotEmpty)
                                                ? () async {
                                                    if (_isNavigating) return;
                                                    setState(() => _isNavigating = true);
                                                    try {
                                                      print('Este es el Tokenaso = ${auth.token}');
                                                      List<String> datosText = [
                                                        '',
                                                        '',
                                                        '',
                                                        '',
                                                        cvvTarjeta.text.trim(),
                                                        (datos[6] == 'Pesos') ? (double.parse(infoPayments[2]).ceilToDouble()).toString() : monto.toString(),
                                                      ];
                                                      print(infoPayments);
                                                      String idCliente = '';
                                                      final response2 = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                                                      idCliente = response2[7];
                                                      if (kIsWeb) {
                                                        Navigator.pushNamed(
                                                          context,
                                                          '/openpayllenadoweb',
                                                          arguments: {'datosText': datosText, 'infoPayments': infoPayments, 'idCliente': idCliente, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos},
                                                        );
                                                      } else {
                                                        print(digitosDeLaTarjeta);
                                                        Navigator.pushNamed(
                                                          context,
                                                          '/openpayllenado',
                                                          arguments: {
                                                            'datosText': datosText,
                                                            'infoPayments': infoPayments,
                                                            'idCliente': idCliente,
                                                            'idPaquete': idPaquete,
                                                            'tipoCambio': tipoCambio,
                                                            'datos': datos,
                                                            'tokenTarjetaGuardada': tonkenTarjeta,
                                                          },
                                                        );
                                                      }
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() => _isNavigating = false);
                                                      }
                                                    }
                                                  }
                                                : null,
                                            child: Text('Pagar', style: TextStyle(fontWeight: FontWeight.bold)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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
      ),
    );
  }
}

class ExpirationDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;

    text = text.replaceAll(RegExp(r'[^0-9]'), '');

    // Máximo 4 dígitos (MMYY)
    if (text.length > 4) {
      text = text.substring(0, 4);
    }

    // Insertar "/" después de 2 dígitos (MM/YY)
    if (text.length > 2) {
      text = '${text.substring(0, 2)}/${text.substring(2)}';
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
