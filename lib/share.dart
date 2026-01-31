import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'endDrawer.dart';
import 'mixpanel_service.dart';
import 'popups.dart';
import 'package:flutter/foundation.dart';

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

class Compartir extends StatefulWidget {
  final String permisos;
  final List<String> datos;
  final List<String> datosInvitaciones;
  final List<List<String>> personasList;
  const Compartir({super.key, required this.datos, required this.personasList, required this.datosInvitaciones, required this.permisos});
  @override
  State<Compartir> createState() => _Compartir();
}

class _Compartir extends State<Compartir> {
  String tC = '';
  bool expanded = false;
  String userID = '';
  String photo = '';
  String extension = '';
  List<bool> expandedList = [];
  bool isLoading = false;
  String url = 'https://service.grantour.app/api/user/photo/'; // PROD
  //String url = 'https://dev_service.grantour.app/api/user/photo/'; // DEV

  @override
  void initState() {
    super.initState();
    expandedList = List.generate(widget.personasList.length, (_) => false);
    tipoDeCambio();
  }

  Future<void> tipoDeCambio() async {
    String token =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
    final response = await TipodeCambio().tipodecambio(token);
    //print(response);
    setState(() {
      tC = response;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    //print(widget.datosInvitaciones);
    String fotoSinPunto = '';
    String extensinConPunto = '';
    String nombreFoto = widget.datosInvitaciones[3];
    if (nombreFoto.contains('.')) {
      final partes = nombreFoto.split('.');
      fotoSinPunto = partes.first;
      extensinConPunto = partes.last;
    } else {
      fotoSinPunto = nombreFoto;
    }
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
              "Compartir",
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

                  ],
                ),
              ),
            ),
          ),
        ],
      )
      :Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 25),
        child: SingleChildScrollView(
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
                padding: EdgeInsets.only(left: 10, right: 10, top: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          'Personas en tu reserva',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 20),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.transparent,
                              child: ClipOval(
                                child: SizedBox(
                                  width: (40 / 2) * 2.5,
                                  height: (40 / 2) * 2.5,
                                  child: auth.email == widget.datosInvitaciones[1]
                                      ? ((auth.fotoPerfilRS != '')
                                          ? Image.network(auth.fotoPerfilRS)
                                          : (auth.fotoPerfil != '')
                                              ? ImageFP(url: '$url${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                                              : Image.asset('assets/images/avatarg.png'))
                                      : ((widget.datosInvitaciones[3] != '')
                                          ? widget.datosInvitaciones[3].startsWith('https')
                                              ? Image.network(widget.datosInvitaciones[3])
                                              : ImageFP(url: '$url${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                                          : Image.asset('assets/images/avatarg.png')),
                                  /*
                              backgroundImage:
                                  auth.email == widget.datosInvitaciones[1]
                                      ? ( (auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS)  : (auth.fotoPerfil != '') ? NetworkImage('$url${auth.userID}/${auth.fotoPerfil}/${auth.extension}') : AssetImage('assets/images/avatar.png'))
                                      : ( (widget.datosInvitaciones[3] != '') ? ( NetworkImage( widget.datosInvitaciones[3].startsWith('https') ? widget.datosInvitaciones[3]  : '$url${widget.datosInvitaciones[2]}/$fotoSinPunto/$extensinConPunto')) : AssetImage('assets/images/avatar.png')),
                            */
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                SizedBox(
                                  width: 150,
                                  child: Text(
                                    widget.datosInvitaciones[0],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                //Text(widget.datosInvitaciones[0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                SizedBox(height: 3),
                                Text(widget.datosInvitaciones[1], style: TextStyle(fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Color(0xFFEFEAE4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Color(0xFF7A7474), width: 1.5),
                          ),
                          child: Text('Administrador', style: TextStyle(color: Color(0xFF7A7474), fontSize: 12)),
                        ),
                      ],
                    ),
                    if (widget.personasList.isEmpty)
                      Column(
                        children: <Widget>[
                          SizedBox(height: 25),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'Aún no has invitado a ninguna persona a administrar este viaje.',
                              style: TextStyle(color: Color(0xFF7A7474), fontWeight: FontWeight.w600, fontSize: 18),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Divider(color: Color(0xFFFF8027), thickness: 1, height: 20),
                    ),
                    if (widget.personasList.isNotEmpty)
                      Column(
                        children: List.generate(widget.personasList.length, (index) {
                          userID = widget.personasList[index][2];
                          String nombreCompleto = widget.personasList[index][3];
                          if (nombreCompleto.contains('.')) {
                            final partes = nombreCompleto.split('.');
                            photo = partes.first;
                            extension = partes.last;
                          } else {
                            photo = nombreCompleto;
                          }
                          return Column(
                            children: <Widget>[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: <Widget>[
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: Colors.transparent,
                              child: ClipOval(
                                  child: SizedBox(
                                      width: (40 / 2) * 2.5,
                                      height: (40 / 2) * 2.5,
                                      child:auth.email == widget.personasList[index][1]
                                          ? ((auth.fotoPerfilRS != '')
                                          ? Image.network(auth.fotoPerfilRS)
                                          : (auth.fotoPerfil != '')
                                          ? ImageFP(url: '$url${auth.userID}/${auth.fotoPerfil}/${auth.extension}')
                                          : Image.asset('assets/images/avatarg.png'))
                                          : ((widget.personasList[index][3] != '')
                                          ? widget.personasList[index][3].startsWith('https')
                                          ? Image.network(widget.personasList[index][3])
                                          : ImageFP(url: '$url${widget.datosInvitaciones[2]}/${widget.datosInvitaciones[3]}/${widget.datosInvitaciones[4]}')
                                          : Image.asset('assets/images/avatarg.png')),
                                  )),
                                      /*
                                      backgroundImage: auth.isLoggedIn
                                            ? ((widget.personasList[index][3] != '')
                                                ? NetworkImage(widget.personasList[index][3].startsWith('http')
                                                    ? widget.personasList[index][3]
                                                    : '$url$userID/$photo/$extension') //NetworkImage('$url${widget.datosInvitaciones[2]}/${widget.datosInvitaciones[3]}/${widget.datosInvitaciones[4]}')
                                                : AssetImage('assets/images/avatarg.png'))
                                            : AssetImage('assets/images/avatarg.png'),
                                        */

                                      ),
                                      /*
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundImage: auth.isLoggedIn
                                            ? ((auth.fotoPerfilRS != '')
                                                ? NetworkImage(auth.fotoPerfilRS)
                                                : (userID != '')
                                                    ? NetworkImage('https://dev_service.grantour.app/api/user/photo/$userID/$photo/$extension')
                                                    : AssetImage('assets/images/avatarg.png'))
                                            : AssetImage('assets/images/avatarg.png'),
                                        backgroundColor: Colors.transparent,
                                      ),
                                      */
                                      SizedBox(width: 10),
                                      (widget.permisos == '')
                                          ? Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                SizedBox(
                                                  width: 150,
                                                  child: Text(
                                                    widget.personasList[index][0],
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  ),
                                                ),
                                                //Text(widget.personasList[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                SizedBox(height: 3),
                                                SizedBox(
                                                  width: 150,
                                                  child: Text(
                                                    widget.personasList[index][1],
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 11.5),
                                                  ),
                                                )
                                                //Text(widget.personasList[index][1], style: TextStyle(fontSize: 11.5)),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                SizedBox(
                                                  width: 200,
                                                  child: Text(
                                                    widget.personasList[index][0],
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                                  ),
                                                ),
                                                //Text(widget.personasList[index][0], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                SizedBox(height: 3),
                                                SizedBox(
                                                  width: 200,
                                                  child: Text(
                                                    widget.personasList[index][1],
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 13),
                                                  ),
                                                )
                                                //Text(widget.personasList[index][1], style: TextStyle(fontSize: 11.5)),
                                              ],
                                            ),
                                    ],
                                  ),
                                  (widget.permisos == '')
                                      ? AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 250),
                                          child: expandedList[index]
                                              ? Row(
                                                  key: ValueKey("opciones_$index"),
                                                  children: [
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Color(0XFF7A7474),
                                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                                      ),
                                                      onPressed: () {
                                                        setState(() => expandedList[index] = false);
                                                      },
                                                      child: const Text("Cancelar", style: TextStyle(color: Colors.white, fontSize: 11)),
                                                    ),
                                                    SizedBox(width: 5),
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Color(0XFF7A7474),
                                                        padding: const EdgeInsets.symmetric(horizontal: 15),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                                      ),
                                                      onPressed: () async {
                                                        setState(() => expanded = false);
                                                        //print(widget.personasList[index]);
                                                        final result = await showDialog(
                                                          context: context,
                                                          builder: (context) => PopUpEliminar(persona: widget.personasList[index]),
                                                        );
                                                        if (result != null && result is List<String>) {
                                                          //print(result);
                                                          setState(() {
                                                            widget.personasList.removeAt(index);
                                                            expandedList.removeAt(index);
                                                          });
                                                        }

                                                        /*
                                                  final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => PopUpEliminar(persona: widget.personasList[index][0])));
                                                  if (result != null && result is List<String>) {
                                                    print(result);
                                                    setState(() {
                                                      widget.personasList.remove(result);
                                                    });
                                                  }
                                                  */
                                                      },
                                                      child: const Text("Eliminar\ninvitado", style: TextStyle(color: Colors.white, fontSize: 10)),
                                                    ),
                                                  ],
                                                )
                                              : TextButton.icon(
                                                  key: ValueKey("editar_$index"),
                                                  onPressed: () {
                                                    setState(() => expandedList[index] = true);
                                                  },
                                                  icon: const Icon(Icons.settings, size: 16, color: Colors.black54),
                                                  label: const Text("Editar", style: TextStyle(color: Colors.black54)),
                                                ),
                                        )
                                      : Container(),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10, bottom: 10),
                                child: Divider(color: Color(0xFFFF8027), thickness: 1, height: 20),
                              ),
                            ],
                          );
                        }),
                      ),
                    Row(
                      children: <Widget>[
                        Text(
                          'Invitar',
                          style: TextStyle(fontSize: 20, color: Color(0XFF014C82), fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.help_outline_rounded, color: Color(0XFFFF8027), size: 20),
                        ),
                      ],
                    ),
                    SizedBox(height: 50),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => ReglasCompartir(datos: widget.datos)));
                          if (result != null && result is List<String>) {
                            //print(result);
                            setState(() {
                              widget.personasList.add(result);
                              expandedList.add(false);
                            });
                          }
                        },
                        child: const Text("Agregar invitado", style: TextStyle(color: Colors.white, fontSize: 16)),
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
  }
}

class ReglasCompartir extends StatefulWidget {
  final List<String> datos;
  const ReglasCompartir({super.key, required this.datos});
  @override
  State<ReglasCompartir> createState() => _ReglasCompartir();
}

class _ReglasCompartir extends State<ReglasCompartir> {
  String tC = '';
  List<String> pueden = [
    'Realizar pagos.',
    'Hacer check-in.',
    'Ver detalles del viaje.',
    'Contratar servicios extras.',
    'Agregar otros invitados.',
    'Solicitar cambios.',
    'Descargar elementos en la wallet.',
  ];
  List<String> noPueden = ['Cancelar el viaje.', 'Eliminar invitados.'];

  @override
  void initState() {
    super.initState();
    tipoDeCambio();
  }

  Future<void> tipoDeCambio() async {
    String token =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
    final response = await TipodeCambio().tipodecambio(token);
    //print(response);
    setState(() {
      tC = response;
    });
  }

  @override
  Widget build(BuildContext context) {
    //print(widget.datos);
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
              "Compartir",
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
        child: SingleChildScrollView(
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
                padding: EdgeInsets.only(left: 10, right: 10, top: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          'Las personas invitadas:',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 22),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Pueden:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
                        SizedBox(height: 10),
                        ...List.generate(
                          pueden.length,
                          (index) => Row(
                            children: [
                              Icon(Icons.check, color: Colors.green, size: 25),
                              SizedBox(width: 5),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: pueden[index],
                                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Text('No pueden:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
                        SizedBox(height: 10),
                        ...List.generate(
                          noPueden.length,
                          (index) => Row(
                            children: [
                              Icon(Icons.close, color: Colors.red, size: 25),
                              SizedBox(width: 5),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: noPueden[index],
                                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 50),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => Invitar(datos: widget.datos)));
                        },
                        child: const Text("Agregar invitado", style: TextStyle(color: Colors.white, fontSize: 16)),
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
  }
}

class Invitar extends StatefulWidget {
  final List<String> datos;
  const Invitar({super.key, required this.datos});
  @override
  State<Invitar> createState() => _Invitar();
}

class _Invitar extends State<Invitar> {
  String tC = '';
  String access = '';
  String denied = '';
  final _emailController = TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    tipoDeCambio();
    _emailController.addListener(_validateFields);
  }

  Future<void> tipoDeCambio() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final response = await TipodeCambio().tipodecambio(auth.token);
    //print(response);
    setState(() {
      tC = response;
    });
  }

  void _validateFields() {
    setState(() {
      _isButtonEnabled = _emailController.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //print(widget.datos);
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
              "Compartir",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82), fontSize: 25),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: ImagenPerfil(radius: 45 / 2),
              /* CircleAvatar(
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
        child: SingleChildScrollView(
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
                padding: EdgeInsets.only(left: 10, right: 10, top: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          'Invitar',
                          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0XFF014C82), fontSize: 22),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('Escribe el correo electrónico del invitado/invitada que quieres agregar:', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20)),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0XFFFFFFFF),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
                      ),
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: access == '',
                        decoration: InputDecoration(
                          suffixIcon: (denied != '') ? Icon(Icons.close, color: Colors.red) : null,
                          hintText: "Correo electrónico",
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                      ),
                    ),
                    SizedBox(height: 50),
                    Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0XFFFF8027),
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _isButtonEnabled
                            ? () {
                                setState(() {
                                  _isButtonEnabled = false;
                                  access = '';
                                  denied = '';
                                });
                                String email = _emailController.text.trim();
                                //print(widget.datos[5]);
                                showDialog(
                                  context: context,
                                  builder: (context) => PopUpAgregar(correo: email, referencia: widget.datos[5]),
                                );
                              }
                            : null,
                        child: Text("Validar correo", style: TextStyle(color: Colors.white, fontSize: 16)),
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
  }
}
