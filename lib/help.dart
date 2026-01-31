import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pdf.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'endDrawer.dart';
import 'popups.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'mixpanel_service.dart';

class MenuAyuda extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> solicitudesList;
  final String tC;
  const MenuAyuda({super.key, required this.datos, required this.solicitudesList, required this.tC});
  @override
  State<MenuAyuda> createState() => _MenuAyuda();
}

class _MenuAyuda extends State<MenuAyuda> {
  bool _isNavigating = false;

  Future<void> _actualizarDatos() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final nuevasSolicitudes = await SolicitudesAyuda().solicitudesayuda(auth.token, widget.datos[6]);

    if (mounted) {
      setState(() {
        widget.solicitudesList.clear();
        widget.solicitudesList.addAll(nuevasSolicitudes);
      });
    }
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
              "Ayuda",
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
              padding: EdgeInsets.only(left: 10, top: 50),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Solicitar reembolso',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async{
                          String siono = '';
                          final invitaciones = await InvitacionesPendientes().invitacionespendientes(auth.token);
                          if (invitaciones.isNotEmpty) {
                            for (var index in invitaciones) {
                              if (index['Meta']['Referencia'].toString() == widget.datos[5].toString()) {
                                siono = index['IdInvitacion'].toString();
                              }
                            }
                          } else {
                            siono = '';
                          }
                          print(siono);
                          Navigator.push(context, MaterialPageRoute(builder: (context) => Rembolso(datos: widget.datos, tC: widget.tC, opcion: siono,)));
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Solicitar factura',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final listasRegimen = await ListaRegimen().listaregimen(auth.token);
                          Navigator.push(
                            (context.mounted) ? context : context,
                            MaterialPageRoute(
                              builder: (context) => Factura(datos: widget.datos, listaRegimen: listasRegimen, tC: widget.tC),
                            ),
                          );
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Solicitar ayuda',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => Ayuda(datos: widget.datos, tC: widget.tC)));
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Preguntas frecuentes',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            final preguntas = await PreguntasFrecuentesA().preguntasfrecuentesa(auth.token);
                            //Navigator.pushNamed((context.mounted) ? context : context, '/helpcenter', arguments: {'preguntas': preguntas});
                            Navigator.push((context.mounted) ? context : context, MaterialPageRoute(builder: (context) => PreguntasFrecuentesH(faqQuestions: preguntas)));
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 45),
                  if(widget.solicitudesList.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Solicitudes (${widget.solicitudesList.length})',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFF014C82),
                          padding: EdgeInsets.symmetric(horizontal: 9, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (_isNavigating) return;
                          setState(() => _isNavigating = true);
                          try {
                            final resultado = await Navigator.pushNamed(context, '/refundsummary', arguments: {'datos': widget.datos, 'listaSolicitudes': widget.solicitudesList, 'encabezado': 'Solicitudes', 'tC': widget.tC});

                            // Si RefundSummary devuelve true, actualizamos las solicitudes
                            if (resultado == true) {
                              await _actualizarDatos(); // función que recarga la API
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _isNavigating = false);
                            }
                          }
                        },
                        child: Row(
                          children: <Widget>[
                            SizedBox(width: 25),
                            Text(
                              'Ir',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(width: 25),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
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
    );
  }
}

class Rembolso extends StatefulWidget {
  final List<String> datos;
  final String tC;
  final String opcion;
  const Rembolso({super.key, required this.datos, required this.tC, required this.opcion});
  @override
  State<Rembolso> createState() => _Rembolso();
}

class _Rembolso extends State<Rembolso> {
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
              "Rembolso",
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
              padding: EdgeInsets.only(left: 10, top: 50),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Depósito erróneo',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final listaDeBancos = await ListaBancos().listabancos(auth.token);
                          Navigator.push(
                            (context.mounted) ? context : context,
                            MaterialPageRoute(
                              builder: (context) => FormularioRembolso(datos: widget.datos, listaBancos: listaDeBancos, opcion: '1', tC: widget.tC),
                            ),
                          );
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Tour no tomado',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final listaDeBancos = await ListaBancos().listabancos(auth.token);
                          Navigator.push(
                            (context.mounted) ? context : context,
                            MaterialPageRoute(
                              builder: (context) => FormularioRembolso(datos: widget.datos, listaBancos: listaDeBancos, opcion: '2', tC: widget.tC),
                            ),
                          );
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if(widget.opcion == '')
                  SizedBox(height: 20),
                  if(widget.opcion == '')
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Cancelación',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Color(0XFF014C82)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                          minimumSize: Size(0, 28),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final listaDeBancos = await ListaBancos().listabancos(auth.token);
                          Navigator.push(
                            (context.mounted) ? context : context,
                            MaterialPageRoute(
                              builder: (context) => FormularioRembolso(datos: widget.datos, listaBancos: listaDeBancos, opcion: '3', tC: widget.tC),
                            ),
                          );
                        },
                        child: Row(
                          children: <Widget>[
                            Text(
                              'Solicitar',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
                          ],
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
    );
  }
}

class FormularioRembolso extends StatefulWidget {
  final List<String> datos;
  final String opcion;
  final String tC;
  final List<List<String>> listaBancos;
  const FormularioRembolso({super.key, required this.datos, required this.opcion, required this.listaBancos, required this.tC});
  @override
  State<FormularioRembolso> createState() => _FormularioRembolso();
}

class _FormularioRembolso extends State<FormularioRembolso> {
  bool _isNavigating = false;
  bool isLoading = false;
  String? seleccionada;
  String? extension;
  Uint8List? archivoBytes;
  String? archivoBase64;
  final TextEditingController cuentaClave = TextEditingController();
  final TextEditingController nombres = TextEditingController();
  final TextEditingController apellidos = TextEditingController();
  final TextEditingController rfc = TextEditingController();
  final TextEditingController motivo = TextEditingController();

  Future<void> _seleccionarArchivo() async {
    final resultado = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);

    if (resultado != null && resultado.files.single.path != null) {
      final archivo = File(resultado.files.single.path!);
      final nombreArchivo = resultado.files.single.name;

      extension = nombreArchivo.split('.').last.toLowerCase();

      archivoBytes = await archivo.readAsBytes();
      archivoBase64 = base64Encode(archivoBytes!);

      print('Archivo seleccionado: ${archivo.path}');
      print('Bytes (longitud): ${archivoBytes!.length}');
      if (archivoBase64 != null) {
        print('Base64 (primeros 80 chars): ${archivoBase64!.substring(0, 80)}...');
      }
    } else {
      print('❌ No se seleccionó ningún archivo');
    }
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
            if (widget.opcion == '1')
              Text(
                "Depósito erróneo",
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
              ),
            if (widget.opcion == '2')
              Text(
                "Tour no tomado",
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
              ),
            if (widget.opcion == '3')
              Text(
                "Cancelación",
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 15),
        child: SingleChildScrollView(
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
              SizedBox(height: 20),
              Stack(
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Color(0XFFFF8027), width: 1.5),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.report, color: Colors.red, size: 30),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: 'Toma en cuenta que ',
                                      //style: TextStyle(),
                                    ),
                                    TextSpan(
                                      text: 'solo puede reembolsar a quien abrió la cuenta en Grantour.',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Cuenta clave', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: cuentaClave,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: '002 2089 456789 32',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (widget.opcion != '2') SizedBox(height: 20),
                      if (widget.opcion != '2') Text('Institución financiera', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      if (widget.opcion != '2') SizedBox(height: 5),
                      if (widget.opcion != '2')
                        DropdownButtonFormField<String>(
                          hint: const Text('Ej. BBVA'),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.black, width: 1.5),
                            ),
                          ),
                          value: seleccionada,
                          items: widget.listaBancos.map((List<String> banco) {
                            return DropdownMenuItem<String>(
                              value: banco[0], // id del banco
                              child: Text(banco[1]), // nombre que se muestra
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              seleccionada = newValue; // guarda el id del banco
                            });
                            print('ID del banco seleccionado: $seleccionada');
                          },
                        ),
                      SizedBox(height: 20),
                      Text('Nombres(s)', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: nombres,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {setState(() {nombreDeLaTarjeta = value;});},
                          decoration: InputDecoration(
                            hintText: 'Alfredo',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Apellidos', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: apellidos,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'González González',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('RFC', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: rfc,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'AEAT8912262G3',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Motivo de reembolso', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: motivo,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'Un ejemplo...',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Adjuntar estado de cuenta', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 7),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFEFEAE4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.upload_file_sharp, color: Color(0XFF1F363D), size: 25),
                            Text(
                              'Adjuntar archivo (PDF, JPG, PNG)',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF1F363D), fontSize: 17),
                            ),
                            Icon(Icons.add_circle_outlined, color: Color(0XFFFF8027), size: 25),
                          ],
                        ),
                        onPressed: _seleccionarArchivo,
                      ),
                      SizedBox(height: 30),
                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0XFFFF8027),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 70, vertical: 15),
                          ),
                          child: Text(
                            'Continuar',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          onPressed:
                              (cuentaClave.text.isNotEmpty &&
                                  nombres.text.isNotEmpty &&
                                  apellidos.text.isNotEmpty &&
                                  rfc.text.isNotEmpty &&
                                  motivo.text.isNotEmpty &&
                                  archivoBase64 != null &&
                                  extension != null &&
                                  seleccionada != null)
                              ? () async {
                                  if (_isNavigating) return;
                                  setState(() {
                                    _isNavigating = true;
                                    isLoading = true;
                                  });
                                  try {
                                    int opcioness;
                                    int seleccionados;
                                    if (widget.opcion == '1') {
                                      opcioness = 3;
                                    } else if (widget.opcion == '2') {
                                      opcioness = 2;
                                    } else {
                                      opcioness = 1;
                                    }

                                    if (seleccionada == null) {
                                      seleccionados = 1;
                                    } else {
                                      seleccionados = int.parse(seleccionada!);
                                    }

                                    final rembolso = await RembolsoApi().rembolsoapi(
                                      auth.token,
                                      opcioness,
                                      seleccionados,
                                      widget.datos[5],
                                      int.parse(cuentaClave.text.replaceAll(' ', '').trim()),
                                      nombres.text.trim(),
                                      apellidos.text.trim(),
                                      rfc.text.trim(),
                                      motivo.text.trim(),
                                      archivoBase64!,
                                      extension!,
                                    );
                                    print(rembolso);
                                    if (rembolso is int) {
                                      final solicitud = await SolicitudesAyudaVarios().solicitudesayudavarios(auth.token, widget.datos[5], opcioness);
                                      print(solicitud);
                                      Navigator.pushNamed((context.mounted) ? context : context, '/refundsummary', arguments: {'datos': widget.datos, 'listaSolicitudes': solicitud, 'encabezado': 'Resumen'});
                                    } else if (rembolso.containsKey('Message')) {
                                      ScaffoldMessenger.of((context.mounted) ? context : context).showSnackBar(SnackBar(content: Text('Error: Ya existe una solicitud de devolución en proceso')));
                                      final listaSolicitudes = await SolicitudesAyuda().solicitudesayuda(auth.token, widget.datos[5]);
                                      print(listaSolicitudes);
                                      Navigator.pushNamed((context.mounted) ? context : context, '/refundsummary', arguments: {'datos': widget.datos, 'listaSolicitudes': listaSolicitudes, 'encabezado': 'Solicitudes'});
                                    } else if (rembolso.containsKey('Error al traer la Info')) {
                                      ScaffoldMessenger.of((context.mounted) ? context : context).showSnackBar(SnackBar(content: Text('Error $rembolso')));
                                    }
                                    print(cuentaClave.text.replaceAll(' ', '').trim());
                                    print(seleccionada);
                                    print(nombres.text.trim());
                                    print(apellidos.text);
                                    print(rfc.text);
                                    print(motivo.text);
                                    print(archivoBase64);
                                    print(extension);
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isNavigating = false;
                                        isLoading = false;
                                      });
                                    }
                                  }
                                }
                              : null,
                        ),
                      ),
                    ],
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.white,
                      width: MediaQuery.of(context).size.width,
                      child: Image.asset('assets/images/solicitud.gif', height: 850, fit: BoxFit.cover),
                    ),
                ],
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class Factura extends StatefulWidget {
  final List<String> datos;
  final List<List<String>> listaRegimen;
  final String tC;
  const Factura({super.key, required this.datos, required this.listaRegimen, required this.tC});
  @override
  State<Factura> createState() => _Factura();
}

class _Factura extends State<Factura> {
  bool _isNavigating = false;
  bool isLoading = false;
  String? extension;
  Uint8List? archivoBytes;
  String? archivoBase64;
  String? seleccionada;
  String? _seleccion;
  final TextEditingController nombres = TextEditingController();
  final TextEditingController apellidos = TextEditingController();
  final TextEditingController rfc = TextEditingController();
  final TextEditingController razonSocial = TextEditingController();
  final TextEditingController codigoPostal = TextEditingController();

  Future<void> _seleccionarArchivo() async {
    final resultado = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);

    if (resultado != null && resultado.files.single.path != null) {
      final archivo = File(resultado.files.single.path!);
      final nombreArchivo = resultado.files.single.name;

      extension = nombreArchivo.split('.').last.toLowerCase();

      archivoBytes = await archivo.readAsBytes();
      archivoBase64 = base64Encode(archivoBytes!);

      print('Archivo seleccionado: ${archivo.path}');
      print('Bytes (longitud): ${archivoBytes!.length}');
      if (archivoBase64 != null) {
        print('Base64 (primeros 80 chars): ${archivoBase64!.substring(0, 80)}...');
      }
    } else {
      print('❌ No se seleccionó ningún archivo');
    }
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
              "Facturas",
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: SingleChildScrollView(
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
              SizedBox(height: 20),
              Stack(
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Nombres(s)', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: nombres,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {setState(() {nombreDeLaTarjeta = value;});},
                          decoration: InputDecoration(
                            hintText: 'Alfredo',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Apellidos', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: apellidos,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'González González',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('RFC', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: rfc,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'AEAT8912262G3',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black),
                            ),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  'Persona moral',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: (_seleccion == 'moral') ? Colors.black : Color(0XFF7A7474)),
                                ),
                                Checkbox(
                                  activeColor: Color(0XFFFF8027),
                                  value: _seleccion == 'moral',
                                  side: BorderSide(color: Colors.orange, width: 2),
                                  onChanged: (bool? value) {
                                    setState(() {
                                      _seleccion = value! ? 'moral' : null;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.black),
                            ),
                            child: Row(
                              children: <Widget>[
                                Text(
                                  'Persona física',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: (_seleccion == 'fisica') ? Colors.black : Color(0XFF7A7474)),
                                ),
                                Checkbox(
                                  activeColor: Color(0XFFFF8027),
                                  value: _seleccion == 'fisica',
                                  side: BorderSide(color: Colors.orange, width: 2),
                                  onChanged: (bool? value) {
                                    setState(() {
                                      _seleccion = value! ? 'fisica' : null;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Text('Régimen fiscal', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        hint: const Text('Régimen de Incorporación Fiscal (RIF)'),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        value: seleccionada,
                        items: widget.listaRegimen.map((List<String> regimen) {
                          return DropdownMenuItem<String>(
                            value: regimen[0],
                            child: Text(regimen[1], softWrap: true, overflow: TextOverflow.visible),
                          );
                        }).toList(),
                        selectedItemBuilder: (BuildContext context) {
                          return widget.listaRegimen.map((List<String> regimen) {
                            return Text(regimen[1], overflow: TextOverflow.ellipsis, maxLines: 1);
                          }).toList();
                        },
                        onChanged: (String? newValue) {
                          setState(() {
                            seleccionada = newValue;
                          });
                          print('ID del régimen seleccionado: $seleccionada');
                        },
                      ),
                      SizedBox(height: 20),
                      Text('Razón o denominación social', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: razonSocial,
                          enableSuggestions: false,
                          autocorrect: false,
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: 'Empresa S.A.',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Código postal del domicilio fiscal', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black),
                        ),
                        child: TextField(
                          controller: codigoPostal,
                          keyboardType: TextInputType.number,
                          enableSuggestions: false,
                          autocorrect: false,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                          //onChanged: (value) {},
                          decoration: InputDecoration(
                            hintText: '01600',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Adjuntar Comprobante de Situación Fiscal', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
                      Text('(No más de 2 meses)', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      SizedBox(height: 5),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFEFEAE4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(Icons.upload_file_sharp, color: Color(0XFF1F363D), size: 25),
                                SizedBox(width: 10),
                                Text(
                                  'Adjuntar PDF',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                              ],
                            ),
                            Icon(Icons.add_circle_outlined, color: Color(0XFFFF8027), size: 25),
                          ],
                        ),
                        onPressed: _seleccionarArchivo,
                      ),
                      SizedBox(height: 30),
                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0XFFFF8027),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: EdgeInsets.symmetric(horizontal: 70, vertical: 15),
                          ),
                          child: Text(
                            'Continuar',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          onPressed:
                              (nombres.text.isNotEmpty &&
                                  apellidos.text.isNotEmpty &&
                                  rfc.text.isNotEmpty &&
                                  seleccionada != null &&
                                  razonSocial.text.isNotEmpty &&
                                  codigoPostal.text.isNotEmpty &&
                                  archivoBase64 != null &&
                                  extension != null &&
                                  _seleccion != null)
                              ? () async {
                                  if (_isNavigating) return;
                                  setState(() {
                                    _isNavigating = true;
                                    isLoading = true;
                                  });
                                  try {
                                    bool morall = false;
                                    bool fisica = false;
                                    if (_seleccion == 'moral') {
                                      morall = true;
                                      fisica = false;
                                    } else if (_seleccion == 'fisica') {
                                      fisica = true;
                                      morall = false;
                                    }
                                    print(auth.token);
                                    print(widget.datos[5]);
                                    print(nombres.text.trim());
                                    print(apellidos.text.trim());
                                    print(rfc.text.trim());
                                    print(razonSocial.text.trim());
                                    print(codigoPostal.text.trim());
                                    print(seleccionada);
                                    print(morall);
                                    print(fisica);
                                    print(archivoBase64);
                                    print(extension);
                                    final facturacion = await FacturaApi().facturaapi(
                                      auth.token,
                                      widget.datos[5],
                                      nombres.text.trim(),
                                      apellidos.text.trim(),
                                      rfc.text.trim(),
                                      razonSocial.text.trim(),
                                      codigoPostal.text.trim(),
                                      int.parse(seleccionada!),
                                      fisica,
                                      morall,
                                      archivoBase64!,
                                      extension!,
                                    );
                                    print(facturacion);
                                    if (facturacion is int) {
                                      final solicitud = await SolicitudesFacturacion().solicitudesfacturacion(auth.token, widget.datos[5]);
                                      print(solicitud);
                                      Navigator.pushNamed((context.mounted) ? context : context, '/refundsummary', arguments: {'datos': widget.datos, 'listaSolicitudes': solicitud, 'encabezado': 'Resumen'});
                                    } else if (facturacion.containsKey('Message')) {
                                      ScaffoldMessenger.of((context.mounted) ? context : context).showSnackBar(SnackBar(content: Text('Error: Ya existe una solicitud de devolución en proceso')));
                                      final listaSolicitudes = await SolicitudesAyuda().solicitudesayuda(auth.token, widget.datos[5]);
                                      print(listaSolicitudes);
                                      Navigator.pushNamed((context.mounted) ? context : context, '/refundsummary', arguments: {'datos': widget.datos, 'listaSolicitudes': listaSolicitudes, 'encabezado': 'Solicitudes'});
                                    } else if (facturacion.containsKey('Error al traer la Info')) {
                                      ScaffoldMessenger.of((context.mounted) ? context : context).showSnackBar(SnackBar(content: Text('Error $facturacion')));
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isNavigating = false;
                                        isLoading = false;
                                      });
                                    }
                                  }
                                }
                              : null,
                        ),
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.white,
                      width: MediaQuery.of(context).size.width,
                      child: Image.asset('assets/images/solicitud.gif', height: 850, fit: BoxFit.cover),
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

class Ayuda extends StatefulWidget {
  final List<String> datos;
  final String tC;
  const Ayuda({super.key, required this.datos, required this.tC});
  @override
  State<Ayuda> createState() => _Ayuda();
}

class _Ayuda extends State<Ayuda> {
  final TextEditingController asunto = TextEditingController();
  final TextEditingController mensaje = TextEditingController();
  bool habilitarBoton = false;

  @override
  void initState() {
    super.initState();

    // Escuchar cambios en los TextFields
    asunto.addListener(_validarFormulario);
    mensaje.addListener(_validarFormulario);
  }

  void _validarFormulario() {
    final activo = asunto.text.isNotEmpty && mensaje.text.isNotEmpty;

    if (activo != habilitarBoton) {
      setState(() {
        habilitarBoton = activo;
      });
    }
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
              "Solicitar ayuda",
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Asunto:'),
            SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0XFF014C82)),
              ),
              child: TextField(
                controller: asunto,
                enableSuggestions: false,
                autocorrect: false,
                maxLength: 45,
                decoration: InputDecoration(
                  counterText: "",
                  hintText: '45 caracteres',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 40),
            Text('Mensaje:'),
            SizedBox(height: 5),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0XFF014C82)),
              ),
              child: TextField(
                controller: mensaje,
                enableSuggestions: false,
                autocorrect: false,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.done,
                onEditingComplete: () => FocusScope.of(context).unfocus(),
                maxLines: null,
                minLines: 10,
                maxLength: 600,
                decoration: InputDecoration(
                  counterText: "",
                  hintText: 'Escribe entre 120 y 600 caracteres',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  padding: EdgeInsets.symmetric(horizontal: 85, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed:
                habilitarBoton
                    ? () async {
                        final correo = await SolicitarAyudaCorreo().solicitarayudacorreo(auth.token, int.parse(widget.datos[7]) ,asunto.text.trim(), mensaje.text.trim());
                        print(correo);
                        if (correo is int) {
                          Navigator.pop(context);
                        } else if (correo.containsKey('Message')) {
                          ScaffoldMessenger(child: SnackBar(content: Text('Error $correo')));
                        } else if (correo.containsKey('Error al traer la Info')) {
                          ScaffoldMessenger(child: SnackBar(content: Text('Error $correo')));
                        }
                      }
                    : null,
                child: Text(
                  'Enviar',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PreguntasFrecuentesH extends StatefulWidget {
  final List<List<String>> faqQuestions;
  const PreguntasFrecuentesH({super.key, required this.faqQuestions});
  @override
  State<PreguntasFrecuentesH> createState() => _PreguntasFrecuentesH();
}

class _PreguntasFrecuentesH extends State<PreguntasFrecuentesH> {
  int? expandedIndex;
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
        itemCount: widget.faqQuestions.length,
        itemBuilder: (context, index) {
          final isExpanded = expandedIndex == index;

          return Container(
            //margin: EdgeInsets.symmetric(vertical: 1),
            decoration: BoxDecoration(
              color: Colors.white,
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
                      color: isExpanded ? Color(0xFFFF8027) : Colors.white,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(isExpanded ? 10 : 10), bottomRight: Radius.circular(isExpanded ? 10 : 10)),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.faqQuestions[index][0],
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
                      color: Colors.white,
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                    ),
                    child: Text(
                      widget.faqQuestions[index][1],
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

class Resumen extends StatefulWidget {
  const Resumen({super.key});
  @override
  State<Resumen> createState() => _Resumen();
}

class _Resumen extends State<Resumen> {
  List<String> datos = [];
  List<List<String>> listaSolicitudes = [];
  String encabezado = '';
  String tC = '';

  @override
  Widget build(BuildContext context) {
    final Map arguments = ModalRoute.of(context)!.settings.arguments as Map;
    datos = arguments['datos'];
    listaSolicitudes = arguments['listaSolicitudes'];
    encabezado = arguments['encabezado'];
    tC = arguments['tC'];
    //print(listaSolicitudes);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Image.asset('assets/images/back.png', width: 25, height: 25),
          onPressed: () {
            if (encabezado == 'Solicitudes') {
              Navigator.pop(context);
            } else {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context, true);
            }
            //Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => MenuAyuda(datos: datos, solicitudesList: listaSolicitudes)), (Route<dynamic> route) => false,);
          },
        ),
        title: Row(
          children: [
            Text(
              encabezado,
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
      endDrawer: EndDrawerAV(tC: tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: SingleChildScrollView(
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
                          datos[0],
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0XFF014C82)),
                        ),
                        SizedBox(height: 10),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(text: 'Fecha de Salida: '),

                              TextSpan(
                                text: DateFormat("d 'de' MMMM 'de' y", 'es_ES').format(DateTime.parse(datos[1])),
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
                                text: '${datos[2]} pasajeros',
                                //text: 'pasajeros',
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
              ...List.generate(listaSolicitudes.length, (index) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          (listaSolicitudes[index][13] == 'Factura')
                              ? Text(
                                  'Solicitud de Factura',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                                )
                              : Text(
                                  'Solicitud de Reembolso:',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0XFF014C82)),
                                ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: (listaSolicitudes[index][4] == 'En Proceso')
                                  ? Color(0XFFF5A832).withOpacity(0.15)
                                  : (listaSolicitudes[index][4] == 'Aprobada')
                                  ? Color(0XFF57AD5A).withOpacity(0.15)
                                  : Color(0XFFDB2A2A).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: (listaSolicitudes[index][4] == 'En Proceso')
                                    ? Color(0XFFF5A832)
                                    : (listaSolicitudes[index][4] == 'Aprobada')
                                    ? Color(0XFF57AD5A)
                                    : Color(0XFFDB2A2A),
                                width: 1.5,
                              ),
                            ),
                            child: (listaSolicitudes[index][4] == 'En Proceso')
                                ? Text(
                                    'En Proceso',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: (Color(0XFFF5A832))),
                                  )
                                : (listaSolicitudes[index][4] == 'Aprobada')
                                ? Text(
                                    'Aprobado',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0XFF57AD5A)),
                                  )
                                : Text(
                                    'Rechazado',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0XFFDB2A2A)),
                                  ),
                          ),
                        ],
                      ),
                      if (listaSolicitudes[index][13] == 'Factura')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(28, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AprobadoOCancelado(datos: datos, listadoSolicitudes: listaSolicitudes[index], encabezado: encabezado, tC: tC),
                                  ),
                                );
                              },
                              child: (listaSolicitudes[index][4] == 'Aprobada')
                                  ? Text(
                                      ' Descargar',
                                      style: TextStyle(fontWeight: FontWeight.w500, color: Color(0XFFFF8027), fontSize: 12),
                                    )
                                  : Text(
                                      'Ver detalle',
                                      style: TextStyle(fontWeight: FontWeight.w500, color: Color(0XFFFF8027), fontSize: 12),
                                    ),
                            ),
                          ],
                        ),
                      if (listaSolicitudes[index][13] != 'Factura')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(listaSolicitudes[index][2], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5)),
                            TextButton(
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size(28, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AprobadoOCancelado(datos: datos, listadoSolicitudes: listaSolicitudes[index], encabezado: encabezado, tC: tC),
                                  ),
                                );
                                /*
                              showDialog(
                                context: (context.mounted) ? context : context,
                                builder: (context) => ResumenRembolsoFactura(datos: datos, listadoSolicitudes: listaSolicitudes[index]),
                              );
                              */
                              },
                              child: (listaSolicitudes[index][4] == 'Aprobada')
                                  ? Text(
                                      ' Descargar',
                                      style: TextStyle(fontWeight: FontWeight.w500, color: Color(0XFFFF8027), fontSize: 12),
                                    )
                                  : Text(
                                      'Ver detalle',
                                      style: TextStyle(fontWeight: FontWeight.w500, color: Color(0XFFFF8027), fontSize: 12),
                                    ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class AprobadoOCancelado extends StatefulWidget {
  final List<String> datos;
  final List<String> listadoSolicitudes;
  final String encabezado;
  final String tC;
  const AprobadoOCancelado({super.key, required this.datos, required this.listadoSolicitudes, required this.encabezado, required this.tC});
  @override
  State<StatefulWidget> createState() => _AprobadoOCancelado();
}

class _AprobadoOCancelado extends State<AprobadoOCancelado> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    //print(widget.listadoSolicitudes);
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
              widget.encabezado,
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
                    ? ((auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : (auth.userID != '') ? NetworkImage('https://dev_service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') :AssetImage('assets/images/avatar.png'))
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
      endDrawer: EndDrawerAV(tC: widget.tC),
      body: Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: SingleChildScrollView(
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
                                //text: 'pasajeros',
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
              if (widget.listadoSolicitudes[4] == 'En Proceso')
                if (widget.listadoSolicitudes[13] == 'Factura')
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 60),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Color(0XFFFF8027), width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          Text(
                            'Solicitud de Factura',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 23, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 15),
                          Text(
                            '${widget.listadoSolicitudes[6]} ${widget.listadoSolicitudes[7]}',
                            style: TextStyle(color: Colors.black, fontSize: 19, fontWeight: FontWeight.w400),
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'RFC: ',
                                style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                widget.listadoSolicitudes[8],
                                style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          (widget.listadoSolicitudes[11] == 'true')
                              ? Text(
                                  'Persona física',
                                  style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                                )
                              : Text(
                                  'Persona moral',
                                  style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                          SizedBox(height: 5),
                          Row(
                            children: <Widget>[
                              Text(
                                'Régimen fiscal: ',
                                style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w400),
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  widget.listadoSolicitudes[2],
                                  style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            children: <Widget>[
                              Text(
                                'Razón o denominación social: ',
                                style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w400),
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  widget.listadoSolicitudes[9],
                                  style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Código postal del domicilio fiscal: ',
                                style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w400),
                              ),
                              SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  widget.listadoSolicitudes[10],
                                  style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 50),
                          Center(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0XFFFF8027),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 15),
                              ),
                              child: Text(
                                'Cerrar',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                          SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
              if (widget.listadoSolicitudes[4] == 'En Proceso')
                if (widget.listadoSolicitudes[13] != 'Factura')
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 60),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Color(0XFFFF8027), width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          Text(
                            'Solicitud de Reembolso:',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 23, fontWeight: FontWeight.bold),
                          ),
                          Text(widget.listadoSolicitudes[2], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 21)),
                          SizedBox(height: 40),
                          Text(
                            'Detalle del reembolso',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 23, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${widget.listadoSolicitudes[9]} ${widget.listadoSolicitudes[10]}',
                            style: TextStyle(color: Colors.black, fontSize: 19, fontWeight: FontWeight.w400),
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Cuenta: ',
                                style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                widget.listadoSolicitudes[8],
                                style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Institución financiera: ',
                                style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                widget.listadoSolicitudes[6],
                                style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'RFC: ',
                                style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                widget.listadoSolicitudes[11],
                                style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          SizedBox(height: 50),
                          Center(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0XFFFF8027),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 15),
                              ),
                              child: Text(
                                'Cerrar',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                          SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
              if (widget.listadoSolicitudes[4] == 'Rechazada')
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 60),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Color(0XFFFF8027), width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 20),
                        Row(
                          children: <Widget>[
                            Icon(Icons.report, color: Colors.red, size: 30),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: <TextSpan>[
                                    TextSpan(text: 'No pudimos realizar el proceso.\nIntenta nuevamente o contacta al siguiente número ', style: TextStyle(fontSize: 17)),
                                    TextSpan(
                                      text: '55 0000 0000 ',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    TextSpan(text: 'para asistencia.', style: TextStyle(fontSize: 17)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 50),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 15),
                            ),
                            child: Text(
                              'Cerrar',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        SizedBox(height: 35),
                      ],
                    ),
                  ),
                ),
              if (widget.listadoSolicitudes[4] == 'Aprobada')
                if (widget.listadoSolicitudes[13] == 'Factura')
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 30),
                    child: Container(
                      //padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        //border: Border.all(color: Color(0XFFFF8027), width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Descarga tu factura:',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFEFEAE4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Icon(Icons.folder_zip, color: Color(0XFF014C82), size: 28),
                                    SizedBox(width: 10),
                                    Text(
                                      'Descargar XML',
                                      style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Icon(Icons.cloud_download_sharp, color: Color(0XFFFF8027), size: 28),
                              ],
                            ),
                            onPressed: () async {
                              try {
                                final pdfData = await DescargarFactura().descargarfactura(auth.token, int.parse(widget.listadoSolicitudes[0]));
                                if (pdfData.isEmpty) {
                                  print('No se recibieron datos PDF.');
                                  return;
                                }
                                print('PDF recibido, tamaño: ${pdfData.length} bytes');

                                //Navigator.push(context, MaterialPageRoute(builder: (context) => ShowPdfPage(pdfData: pdfData)));
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al descargar el PDF: $e')));
                              }
                            },
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFEFEAE4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Icon(Icons.file_present, color: Color(0XFF014C82), size: 28),
                                    SizedBox(width: 10),
                                    Text(
                                      'Descargar PDF',
                                      style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Icon(Icons.cloud_download_sharp, color: Color(0XFFFF8027), size: 28),
                              ],
                            ),
                            onPressed: () async {
                              try {
                                final pdfData = await DescargarFactura().descargarfactura(auth.token, int.parse(widget.listadoSolicitudes[0]));
                                if (pdfData.isEmpty) {
                                  print('No se recibieron datos PDF.');
                                  return;
                                }
                                print('PDF recibido, tamaño: ${pdfData.length} bytes');

                                //Navigator.push(context, MaterialPageRoute(builder: (context) => ShowPdfPage(pdfData: pdfData)));
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al descargar el PDF: $e')));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              if (widget.listadoSolicitudes[4] == 'Aprobada')
                if (widget.listadoSolicitudes[13] != 'Factura')
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 30),
                    child: Container(
                      //padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        //border: Border.all(color: Color(0XFFFF8027), width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Descarga tu ficha:',
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFEFEAE4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Image.asset('assets/images/card.png', width: 25, height: 25),
                                Text(
                                  'Descargar ficha de depósito',
                                  style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                                Icon(Icons.cloud_download_sharp, color: Color(0XFFFF8027), size: 28),
                              ],
                            ),
                            onPressed: () {

                            },
                          ),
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
