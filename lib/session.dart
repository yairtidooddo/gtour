import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'package:lottie/lottie.dart';

import 'main.dart';
//import 'package:firebase_messaging/firebase_messaging.dart';
//import 'package:google_sign_in/google_sign_in.dart';

class IniciarSesion extends StatefulWidget {
  const IniciarSesion({super.key});
  @override
  State<IniciarSesion> createState() => _IniciarSesion();
}

String token = '';
String error = '';

class _IniciarSesion extends State<IniciarSesion> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isButtonEnabled = false;
  User? usuario;
  bool _isNavigating = false;
  String? name;
  String? apellidos;
  String? email;
  String? apellidoPaterno;
  String? apellidoMaterno;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateFields);
    _passwordController.addListener(_validateFields);
  }

  void _validateFields() {
    setState(() {
      _isButtonEnabled = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty;
    });
  }

  Future<void> signInWithGoogleMobile(BuildContext context) async {
    if (_isSigningIn) return;
    _isSigningIn = true;
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile']);

      try {
        await googleSignIn.signOut();
        await googleSignIn.disconnect();
      } catch (_) {}
      await FirebaseAuth.instance.signOut();

      final GoogleSignInAccount? googleUser =
      await googleSignIn.signIn().timeout(const Duration(seconds: 15));

      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      if (!mounted) return;
      setState(() {
        usuario = userCredential.user;
        name = userCredential.additionalUserInfo?.profile?['given_name'];
        apellidos = userCredential.additionalUserInfo?.profile?['family_name'];
        email = userCredential.user?.email;
      });

      await llamarApisPostLogin(usuario);

      AppsFlyerService.allEvent(
        'login',
        {
          'method': 'google',
        },
      );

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google: $e, $st')));
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: const Text('No se pudo iniciar sesión con Google. Inténtalo de nuevo. '),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      _isSigningIn = false;
    }
  }

  Future<void> signInWithGoogleWeb() async {

    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      final credential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      if (!mounted) return;

      setState(() {
        usuario = credential.user;
        name =credential.additionalUserInfo?.profile?['given_name'];
        apellidos = credential.additionalUserInfo?.profile?['family_name'];
        email = credential.user?.email;
      });
      //print(usuario);
      //print(usuario?.email);
      await llamarApisPostLogin(usuario);

      if (context.mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (e) {
      print("❌ Error al iniciar sesión: $e");
    }
  }

  Future<void> llamarApisPostLogin(User? user) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (user == null) return;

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
      error = '';
      token = '';
    });
    String tokens = '';
    final registro = await RegistroGoogle().registrogoogle(name!, apellidoPaterno!, apellidoMaterno!, email!);
    if (registro.containsKey('Token')) {
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      //print(datosPerfil);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        List<String> viajeData = [];
        List<List<String>> viajesActivos = [];
        List<String> impagoData = [];
        List<List<String>> viajesImpago = [];
        List<String> finalizadosData = [];
        List<List<String>> viajesFinalizados = [];
        //Viajes Activos
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Viajes Invitados
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Invitaciones a Viajes
        for (var invitacion in invitaciones) {
          if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
            viajeData = [];
            viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
            viajesActivos.add(viajeData);
          }
        }
        //Viajes Impago
        for (var viaje in response3['Impagos'] ?? []) {
          impagoData = [];
          impagoData.add(viaje['paquete']['Nombre']); //index 0
          viajesImpago.add(viajeData);
        }
        //Viajes Finalizados
        for (var viaje in response3['Finalizados'] ?? []) {
          finalizadosData = [];
          finalizadosData.add(viaje['paquete']['Nombre']); //index 0
          viajesFinalizados.add(viajeData);
        }
        final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
        //print(obtenerFoto);
        final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

        String userFotoSocial = data['UserFotoSocial'] ?? '';
        String id = data['UserId'] ?? '';
        String nombreCompleto = data['NombreFoto'] ?? '';
        String nombre = '';
        String ext = '';
        String urlFinal = '';

        if (userFotoSocial.isNotEmpty) {
          urlFinal = userFotoSocial;
        } else if (nombreCompleto.isNotEmpty) {
          if (nombreCompleto.contains('.')) {
            final partes = nombreCompleto.split('.');
            nombre = partes.first;
            ext = partes.last;
          } else {
            nombre = nombreCompleto;
          }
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

        List<List<String>> billetera = [];
        final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
        if (tarjetasGuardadas['status'] == 200) {
          final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
          //print(obtenerTarjetas);
          billetera = obtenerTarjetas;
        } else if (tarjetasGuardadas['status'] == 400) {
          billetera = [];
        }
        bool validado = false;
        final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        if (phoneNumber[3] != '') {
          validado = true;
        } else {
          validado = false;
        }
        //print(invitaciones);
        //print(billetera);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
        auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
        auth.setBilletera(billetera.length);
        auth.setViajesVencidos(viajesImpago.length);
        auth.setViajesFinzalizados(viajesFinalizados.length);
        auth.setPhoneNumber(validado);
        auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
      }
    } else if (registro.containsKey('Message')) {
      //print('YA SE REGISTRO UNA CUENTA');
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      //print(datosPerfil);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        List<String> viajeData = [];
        List<List<String>> viajesActivos = [];
        List<String> impagoData = [];
        List<List<String>> viajesImpago = [];
        List<String> finalizadosData = [];
        List<List<String>> viajesFinalizados = [];
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        //Viajes Activos
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Viajes Invitados
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Invitaciones a Viajes
        for (var invitacion in invitaciones) {
          if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
            viajeData = [];
            viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
            viajesActivos.add(viajeData);
          }
        }
        //Viajes Impago
        for (var viaje in response3['Impagos'] ?? []) {
          impagoData = [];
          impagoData.add(viaje['paquete']['Nombre']); //index 0
          viajesImpago.add(viajeData);
        }
        //Viajes Finalizados
        for (var viaje in response3['Finalizados'] ?? []) {
          finalizadosData = [];
          finalizadosData.add(viaje['paquete']['Nombre']); //index 0
          viajesFinalizados.add(viajeData);
        }
        final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
        //print(obtenerFoto);
        final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

        String userFotoSocial = data['UserFotoSocial'] ?? '';
        String id = data['UserId'] ?? '';
        String nombreCompleto = data['NombreFoto'] ?? '';
        String nombre = '';
        String ext = '';
        String urlFinal = '';

        if (userFotoSocial.isNotEmpty) {
          urlFinal = userFotoSocial;
        } else if (nombreCompleto.isNotEmpty) {
          if (nombreCompleto.contains('.')) {
            final partes = nombreCompleto.split('.');
            nombre = partes.first;
            ext = partes.last;
          } else {
            nombre = nombreCompleto;
          }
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

        List<List<String>> billetera = [];
        final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
        if (tarjetasGuardadas['status'] == 200) {
          final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
          //print(obtenerTarjetas);
          billetera = obtenerTarjetas;
        } else if (tarjetasGuardadas['status'] == 400) {
          billetera = [];
        }
        bool validado = false;
        final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        if (phoneNumber[3] != '') {
          validado = true;
        } else {
          validado = false;
        }
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
        auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
        auth.setBilletera(billetera.length);
        auth.setViajesVencidos(viajesImpago.length);
        auth.setViajesFinzalizados(viajesFinalizados.length);
        auth.setPhoneNumber(validado);
        auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google: ${datosPerfil['Message']}')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google')));
      print('Error del API');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        leading: IconButton(
          icon: Image.asset('assets/images/backw.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Image.asset('assets/images/Hola.gif')),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Bienvenido a tu cuenta',
                  style: TextStyle(fontSize: 16, color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 50),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                  ),
                  child: TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      hintText: "Correo electrónico",
                      border: InputBorder.none,
                      suffixIcon: (error != '') ? Icon(Icons.close, color: Colors.red) : null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                  ),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: !_isPasswordVisible,
                    decoration: InputDecoration(
                      hintText: "Contraseña",
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      suffixIcon: IconButton(
                        icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                (error != '')
                    ? Text(
                        'Correo o contraseña incorrectos. Intenta nuevamente.',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w700, fontSize: 12),
                      )
                    : SizedBox(height: 1),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => RestablecerContrasena()), // Navegar a la pantalla de compras
                        );
                      },
                      child: Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w400),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Color(0XFFF5F5F5),
                      backgroundColor: Color(0XFF014C82),
                      //minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 6,
                    ),
                    onPressed: _isButtonEnabled
                        ? () async {
                            if (_isNavigating) return;
                            setState(() => _isNavigating = true);
                            String tokens = '';
                            setState(() {
                              error = '';
                              tokens = '';
                            });
                            try {
                              String email = _emailController.text.trim();
                              String password = _passwordController.text.trim();
                              final response = await LoginApi().login(email, password, auth.deviceToken);
                              if (response.containsKey('Token')) {
                                setState(() {
                                  tokens = response['Token'];
                                });
                                final response2 = await InformacionUsuario().informacionusuario(tokens);
                                final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
                                final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
                                List<String> viajeData = [];
                                List<List<String>> viajesActivos = [];
                                List<String> impagoData = [];
                                List<List<String>> viajesImpago = [];
                                List<String> finalizadosData = [];
                                List<List<String>> viajesFinalizados = [];
                                //Viajes Activos
                                for (var viaje in response3['Viajes'] ?? []) {
                                  viajeData = [];
                                  viajeData.add(viaje['paquete']['Nombre']); //index 0
                                  viajesActivos.add(viajeData);
                                }
                                //Viajes Invitados
                                for (var viaje in response3['ViajesInvitados'] ?? []) {
                                  viajeData = [];
                                  viajeData.add(viaje['paquete']['Nombre']); //index 0
                                  viajesActivos.add(viajeData);
                                }
                                //Viajes Impago
                                for (var viaje in response3['Impagos'] ?? []) {
                                  impagoData = [];
                                  impagoData.add(viaje['paquete']['Nombre']); //index 0
                                  viajesImpago.add(viajeData);
                                }
                                //Viajes Finalizados
                                for (var viaje in response3['Finalizados'] ?? []) {
                                  finalizadosData = [];
                                  finalizadosData.add(viaje['paquete']['Nombre']); //index 0
                                  viajesFinalizados.add(viajeData);
                                }

                                for (var invitacion in invitaciones) {
                                  viajeData = [];
                                  viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                                  viajesActivos.add(viajeData);
                                }
                                final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
                                //print(obtenerFoto);
                                final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

                                String id = data['UserId'] ?? '';
                                String nombreCompleto = data['NombreFoto'] ?? '';
                                String nombre = '';
                                String ext = '';

                                if (nombreCompleto.contains('.')) {
                                  final partes = nombreCompleto.split('.');
                                  nombre = partes.first;
                                  ext = partes.last;
                                } else {
                                  nombre = nombreCompleto;
                                }
                                //print(id);
                                //print(ext);
                                //print(nombre);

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

                                List<List<String>> billetera = [];
                                final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
                                if (tarjetasGuardadas['status'] == 200) {
                                  final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
                                  //print(obtenerTarjetas);
                                  billetera = obtenerTarjetas;
                                } else if (tarjetasGuardadas['status'] == 400) {
                                  billetera = [];
                                }
                                bool validado = false;
                                final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
                                if (phoneNumber[3] != '') {
                                  validado = true;
                                } else {
                                  validado = false;
                                }
                                //print(invitaciones);
                                //print(billetera);
                                auth.setInvitacionesPendientes(invitacionesList);
                                auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
                                auth.setBilletera(billetera.length);
                                auth.setViajesVencidos(viajesImpago.length);
                                auth.setViajesFinzalizados(viajesFinalizados.length);
                                auth.setPhoneNumber(validado);
                                auth.login(token: tokens, usuario: response2, viajesActivos: viajesActivos, email: email, invitaciones: invitacionesList);
                                AppsFlyerService.allEvent(
                                  'complete_registration',
                                  {
                                    'method': 'formulario',
                                  },
                                );
                                Navigator.pop(context);
                                Navigator.pop(context);
                              } else if (response.containsKey('Message')) {
                                setState(() {
                                  error = response['Message'];
                                  _emailController.clear();
                                  _passwordController.clear();
                                  //print(error);
                                });
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _isNavigating = false);
                              }
                            }
                          }
                        : null,
                    child: Text('Iniciar sesión', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600)),
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  children: const [
                    Expanded(child: Divider(color: Colors.white70, thickness: 2)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('o', style: TextStyle(color: Colors.black, fontSize: 20)),
                    ),
                    Expanded(child: Divider(color: Colors.white70, thickness: 2)),
                  ],
                ),
                SizedBox(height: 20),
                Center(
                  child: Text(
                    'Iniciar sesión con:',
                    style: TextStyle(fontSize: 17, color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 34, vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                      ),
                      icon: Image.asset('assets/images/google.png', width: 25, height: 25),
                      label: Text(
                        'Google',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onPressed: () {
                        kIsWeb ? signInWithGoogleWeb() : signInWithGoogleMobile(context);
                      }),
                ),
                SizedBox(height: 30),
                if (!kIsWeb && Platform.isIOS)
                  Center(
                    child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 34, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                        ),
                        //icon: Image.asset('assets/images/google.png', width: 25, height: 25),
                        icon: Icon(Icons.apple, size: 30, color: Colors.black),
                        label: Text(
                          'Apple',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: () async {
                          String tokens = '';
                          final credential = await SignInWithApple.getAppleIDCredential(
                            scopes: [
                              AppleIDAuthorizationScopes.email,
                              AppleIDAuthorizationScopes.fullName,
                            ],
                          );
                          print(credential);
                          String? email = credential.email;
                          final apple = await LoginApple().loginapple(email!, '', auth.deviceToken);
                          if (apple.containsKey('Token')) {
                            setState(() {
                              tokens = apple['Token'];
                            });
                            final response2 = await InformacionUsuario().informacionusuario(tokens);
                            final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
                            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
                            List<String> viajeData = [];
                            List<List<String>> viajesActivos = [];
                            List<String> impagoData = [];
                            List<List<String>> viajesImpago = [];
                            List<String> finalizadosData = [];
                            List<List<String>> viajesFinalizados = [];
                            //Viajes Activos
                            for (var viaje in response3['Viajes'] ?? []) {
                              viajeData = [];
                              viajeData.add(viaje['paquete']['Nombre']); //index 0
                              viajesActivos.add(viajeData);
                            }
                            //Viajes Invitados
                            for (var viaje in response3['ViajesInvitados'] ?? []) {
                              viajeData = [];
                              viajeData.add(viaje['paquete']['Nombre']); //index 0
                              viajesActivos.add(viajeData);
                            }
                            //Invitaciones a Viajes
                            for (var invitacion in invitaciones) {
                              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                                viajeData = [];
                                viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                                viajesActivos.add(viajeData);
                              }
                            }
                            //Viajes Impago
                            for (var viaje in response3['Impagos'] ?? []) {
                              impagoData = [];
                              impagoData.add(viaje['paquete']['Nombre']); //index 0
                              viajesImpago.add(viajeData);
                            }
                            //Viajes Finalizados
                            for (var viaje in response3['Finalizados'] ?? []) {
                              finalizadosData = [];
                              finalizadosData.add(viaje['paquete']['Nombre']); //index 0
                              viajesFinalizados.add(viajeData);
                            }
                            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
                            //print(obtenerFoto);
                            final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

                            String id = data['UserId'] ?? '';
                            String nombreCompleto = data['NombreFoto'] ?? '';
                            String nombre = '';
                            String ext = '';

                            if (nombreCompleto.contains('.')) {
                              final partes = nombreCompleto.split('.');
                              nombre = partes.first;
                              ext = partes.last;
                            } else {
                              nombre = nombreCompleto;
                            }
                            //print(id);
                            //print(ext);
                            //print(nombre);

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

                            List<List<String>> billetera = [];
                            final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
                            if (tarjetasGuardadas['status'] == 200) {
                              final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
                              //print(obtenerTarjetas);
                              billetera = obtenerTarjetas;
                            } else if (tarjetasGuardadas['status'] == 400) {
                              billetera = [];
                            }
                            bool validado = false;
                            final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
                            if (phoneNumber[3] != '') {
                              validado = true;
                            } else {
                              validado = false;
                            }
                            //print(invitaciones);
                            //print(billetera);
                            auth.setInvitacionesPendientes(invitacionesList);
                            auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
                            auth.setBilletera(billetera.length);
                            auth.setViajesVencidos(viajesImpago.length);
                            auth.setViajesFinzalizados(viajesFinalizados.length);
                            auth.setPhoneNumber(validado);
                            auth.login(token: tokens, usuario: response2, viajesActivos: viajesActivos, email: email, invitaciones: invitacionesList);
                            Navigator.pop(context);
                            Navigator.pop(context);
                          } else if (apple.containsKey('Message')) {
                            setState(() {
                              error = apple['Message'];
                              //print(error);
                            });
                          }
                        }),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RestablecerContrasena extends StatefulWidget {
  const RestablecerContrasena({super.key});
  @override
  State<RestablecerContrasena> createState() => _RestablecerContrasena();
}

class _RestablecerContrasena extends State<RestablecerContrasena> {
  String access = '';
  String denied = '';
  final _emailController = TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateFields);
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
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        leading: IconButton(
          icon: Image.asset('assets/images/backw.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: <Widget>[
            Text(
              'RECUPERA \nTU CONTRASEÑA',
              style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 25, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          children: <Widget>[
            Spacer(),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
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
            SizedBox(height: 10),
            Text(
              'Ingresa el correo electrónico y te enviaremos un enlace para restablecer la contraseña.',
              style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 10),
            (denied != '')
                ? Text(
                    'No encontramos una cuenta asociada a este correo.',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w500, fontSize: 13),
                  )
                : SizedBox(height: 1),
            SizedBox(height: 50),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Color(0XFFF5F5F5),
                backgroundColor: (access != '') ? Color(0XFF57AD5A) : Color(0XFF014C82),
                //minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                shadowColor: Colors.black26,
                elevation: 6,
              ),
              onPressed: _isButtonEnabled
                  ? () async {
                      setState(() {
                        _isButtonEnabled = false;
                        access = '';
                        denied = '';
                      });

                      String email = _emailController.text.trim();
                      //String password = 'Temporal2021';

                      //final response = await LoginApi().login(email, password);
                      final response = await RecuperarContrasena().recuperarcontrasena(auth.token, email);
                      //print(response);
                      setState(() {
                        access = response;
                        _isButtonEnabled = (access != '');
                      });

                      //Navigator.pushNamed((context.mounted) ? context : context, '/recover');
                    }
                  : null,
              /*
              () {
                Navigator.pushNamed((context.mounted) ? context : context, '/recover');
              },
              */
              child: Text((access != '') ? 'Enlace enviado' : 'Enviar enlace', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
            Spacer(),
            Spacer(),
          ],
        ),
      ),
    );
  }
}

class RecuperarContrasenaForm extends StatefulWidget {
  final String? doke;
  const RecuperarContrasenaForm({super.key, this.doke});
  @override
  State<RecuperarContrasenaForm> createState() => _RecuperarContrasenaForm();
}

class _RecuperarContrasenaForm extends State<RecuperarContrasenaForm> {
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _passwordsMatch = true;
  bool _mostrarMensaje = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePasswordsMatch);
    _confirmpasswordController.addListener(_validatePasswordsMatch);
  }

  void _validatePasswordsMatch() {
    setState(() {
      _passwordsMatch = _passwordController.text == _confirmpasswordController.text;
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmpasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //print(widget.doke);
    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        automaticallyImplyLeading: false,
        title: Row(
          children: <Widget>[
            Text(
              'RESTABLECE TU CONTRASEÑA',
              style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          SizedBox(height: 50),
          Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: _buildPasswordField(_passwordController, "Contraseña", true)),
          SizedBox(height: 30),
          Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: _buildPasswordField(_confirmpasswordController, "Confirmar Contraseña", false)),
          SizedBox(height: 40),
          if (_mostrarMensaje == true)
            Text(
              'No se puedo cambiar de contraseña, Intenta con otra contraseña',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          if (_mostrarMensaje == true) SizedBox(height: 40),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Color(0XFFF5F5F5),
              backgroundColor: _passwordsMatch ? Color(0XFF014C82) : Colors.grey,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              shadowColor: Colors.black26,
              elevation: 6,
            ),
            onPressed: _passwordsMatch && _passwordController.text.isNotEmpty && _confirmpasswordController.text.isNotEmpty
                ? () async {
                    String password = _confirmpasswordController.text;
                    //print(password);
                    final response = await MandarContrasena().mandarcontrasena(widget.doke!, password);

                    //print(response);
                    if (response == '1') {
                      setState(() {
                        _mostrarMensaje = false;
                      });
                      Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                    } else {
                      setState(() {
                        _mostrarMensaje = true;
                      });
                    }
                  }
                : null,
            child: const Text('Restablecer Contraseña', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String hintText, bool isMainPassword) {
    bool isVisible = isMainPassword ? _isPasswordVisible : _isConfirmPasswordVisible;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: TextField(
        controller: controller,
        obscureText: !isVisible,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          suffixIcon: IconButton(
            icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                if (isMainPassword) {
                  _isPasswordVisible = !_isPasswordVisible;
                } else {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                }
              });
            },
          ),
        ),
      ),
    );
  }
}

class OpcionesRegistro extends StatefulWidget {
  const OpcionesRegistro({super.key});
  @override
  State<OpcionesRegistro> createState() => _OpcionesRegistro();
}

class _OpcionesRegistro extends State<OpcionesRegistro> {
  User? usuario;
  String? name;
  String? apellidos;
  String? apellidoPaterno;
  String? apellidoMaterno;
  String? email;
  String tC = '';
  bool _isSigningIn = false;

  Future<void> signInWithApple(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final tipoCambio = await TipodeCambio().tipodecambio(auth.token);
    tC = tipoCambio;
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      print(credential);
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
      List<String> viajeData = [];
      List<String> dataViajes = [];
      List<List<String>> viajesActivos = [];
      List<List<String>> invitacionesList = [];
      List<String> invitacionesDatass = [];
      List<List<String>> viajesList = [];

      //final registro = await RegistroApple().registroapple('yair', 'Gonzalez', 'Hernandez', 'yairprueba@yopmail.com');
      final registro = await RegistroApple().registroapple(credential.givenName.toString(), apellidoPaterno, apellidoMaterno, credential.email.toString());
      if (registro.containsKey('Token')) {
        print('Tokens');
        final datosPerfil = await LoginApple().loginapple(credential.email.toString(), '', auth.deviceToken);
        setState(() {
          tokens = datosPerfil['Token'];
        });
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
        final res = await InfoCompleta().info(auth.token);
        final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
        String cliente = numCliente[7];
        for (var viaje in res['Viajes'] ?? []) {
          dataViajes = [];
          dataViajes.add(viaje['paquete']['Nombre']); //index 0
          dataViajes.add(viaje['paquete']['Fecha_Viaje']); //index 1
          dataViajes.add(viaje['Movimiento']['Referencia']); //index 2
          //dataViajes.add(viaje['Avance'].toString()); //index 3
          dataViajes.add(viaje['Suma'].toString()); //index 3
          dataViajes.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
          dataViajes.add(viaje['Moneda']['Clave']); //index 5
          dataViajes.add('Ver paquete'); //index 6
          dataViajes.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
          dataViajes.add(viaje['paquete']['ClavePaquete']); //8
          dataViajes.add('1'); //9
          dataViajes.add(cliente);
          viajesList.add(dataViajes);
        }
        for (var viaje in res['ViajesInvitados'] ?? []) {
          dataViajes = [];
          dataViajes.add(viaje['paquete']['Nombre']); //index 0
          dataViajes.add(viaje['paquete']['Fecha_Viaje']); //index 1
          dataViajes.add(viaje['Movimiento']['Referencia']); //index 2
          //viajeData.add(viaje['Avance'].toString()); //index 3
          dataViajes.add(viaje['Suma'].toString()); //index 3
          dataViajes.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
          dataViajes.add(viaje['Moneda']['Clave']); //index 5
          dataViajes.add('Ver paquete'); //index 6
          dataViajes.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
          dataViajes.add(viaje['paquete']['ClavePaquete']); //8
          dataViajes.add('1'); //9
          dataViajes.add(cliente);
          viajesList.add(dataViajes);
        }
        for (var invitacion in invitaciones) {
          dataViajes = [];
          String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
          dataViajes.add(invitacion['IdInvitacion'].toString()); //index 0
          dataViajes.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); //index 1
          dataViajes.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); //index 2
          dataViajes.add(invitacion['Meta']['Id_Meta'].toString()); //index 3
          dataViajes.add(invitacion['Meta']['Referencia'].toString()); //index 4
          dataViajes.add(invitacion['Meta']['Monto_Pagado'].toString()); //index 5
          dataViajes.add(invitacion['Meta']['Monto_A_Pagar'].toString()); //index 6
          dataViajes.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); //index 7
          dataViajes.add(invitacion['Meta']['montoExtra'].toString());
          dataViajes.add('2'); //9
          dataViajes.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
          dataViajes.add(nombre.toString()); //11
          viajesList.add(dataViajes);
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
        auth.setInvitacionesPendientes(invitacionesList);
        auth.login(token: tokens, usuario: '${credential.givenName} ${credential.familyName}', viajesActivos: viajesActivos, email: credential.email.toString(), invitaciones: invitacionesList);
      } else if (registro.containsKey('Message')) {
        print('Ya existe');
        final datosPerfil = await LoginApple().loginapple(credential.email.toString(), '', auth.deviceToken);
        print(datosPerfil);
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final response2 = await InformacionUsuario().informacionusuario(tokens);
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        List<String> viajeData = [];
        List<List<String>> viajesActivos = [];
        List<String> impagoData = [];
        List<List<String>> viajesImpago = [];
        List<String> finalizadosData = [];
        List<List<String>> viajesFinalizados = [];
        //Viajes Activos
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Viajes Invitados
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Invitaciones a Viajes
        for (var invitacion in invitaciones) {
          if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
            viajeData = [];
            viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
            viajesActivos.add(viajeData);
          }
        }
        //Viajes Impago
        for (var viaje in response3['Impagos'] ?? []) {
          impagoData = [];
          impagoData.add(viaje['paquete']['Nombre']); //index 0
          viajesImpago.add(viajeData);
        }
        //Viajes Finalizados
        for (var viaje in response3['Finalizados'] ?? []) {
          finalizadosData = [];
          finalizadosData.add(viaje['paquete']['Nombre']); //index 0
          viajesFinalizados.add(viajeData);
        }
        final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
        //print(obtenerFoto);
        final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

        String userFotoSocial = data['UserFotoSocial'] ?? '';
        String id = data['UserId'] ?? '';
        String nombreCompleto = data['NombreFoto'] ?? '';
        String nombre = '';
        String ext = '';
        String urlFinal = '';

        if (userFotoSocial.isNotEmpty) {
          urlFinal = userFotoSocial;
        } else if (nombreCompleto.isNotEmpty) {
          if (nombreCompleto.contains('.')) {
            final partes = nombreCompleto.split('.');
            nombre = partes.first;
            ext = partes.last;
          } else {
            nombre = nombreCompleto;
          }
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

        final res = await InfoCompleta().info(auth.token);
        final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
        String cliente = numCliente[7];
        for (var viaje in res['Viajes'] ?? []) {
          dataViajes = [];
          dataViajes.add(viaje['paquete']['Nombre']); //index 0
          dataViajes.add(viaje['paquete']['Fecha_Viaje']); //index 1
          dataViajes.add(viaje['Movimiento']['Referencia']); //index 2
          //dataViajes.add(viaje['Avance'].toString()); //index 3
          dataViajes.add(viaje['Suma'].toString()); //index 3
          dataViajes.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
          dataViajes.add(viaje['Moneda']['Clave']); //index 5
          dataViajes.add('Ver paquete'); //index 6
          dataViajes.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
          dataViajes.add(viaje['paquete']['ClavePaquete']); //8
          dataViajes.add('1'); //9
          dataViajes.add(cliente);
          viajesList.add(dataViajes);
        }
        for (var viaje in res['ViajesInvitados'] ?? []) {
          dataViajes = [];
          dataViajes.add(viaje['paquete']['Nombre']); //index 0
          dataViajes.add(viaje['paquete']['Fecha_Viaje']); //index 1
          dataViajes.add(viaje['Movimiento']['Referencia']); //index 2
          //viajeData.add(viaje['Avance'].toString()); //index 3
          dataViajes.add(viaje['Suma'].toString()); //index 3
          dataViajes.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
          dataViajes.add(viaje['Moneda']['Clave']); //index 5
          dataViajes.add('Ver paquete'); //index 6
          dataViajes.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
          dataViajes.add(viaje['paquete']['ClavePaquete']); //8
          dataViajes.add('1'); //9
          dataViajes.add(cliente);
          viajesList.add(dataViajes);
        }
        for (var invitacion in invitaciones) {
          dataViajes = [];
          String nombre = '${invitacion['Meta']['Cuenta']['Nombre']} ${invitacion['Meta']['Cuenta']['Apellido_Paterno']} ${invitacion['Meta']['Cuenta']['Apellido_Materno']}';
          dataViajes.add(invitacion['IdInvitacion'].toString()); //index 0
          dataViajes.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); //index 1
          dataViajes.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); //index 2
          dataViajes.add(invitacion['Meta']['Id_Meta'].toString()); //index 3
          dataViajes.add(invitacion['Meta']['Referencia'].toString()); //index 4
          dataViajes.add(invitacion['Meta']['Monto_Pagado'].toString()); //index 5
          dataViajes.add(invitacion['Meta']['Monto_A_Pagar'].toString()); //index 6
          dataViajes.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); //index 7
          dataViajes.add(invitacion['Meta']['montoExtra'].toString());
          dataViajes.add('2'); //9
          dataViajes.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
          dataViajes.add(nombre.toString()); //11
          viajesList.add(dataViajes);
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
        bool validado = false;
        final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        if (phoneNumber[3] != '') {
          validado = true;
        } else {
          validado = false;
        }
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
        auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
        auth.setBilletera(billetera.length);
        auth.setViajesVencidos(viajesImpago.length);
        auth.setViajesFinzalizados(viajesFinalizados.length);
        auth.setPhoneNumber(validado);
        auth.login(token: tokens, usuario: response2, viajesActivos: viajesActivos, email: credential.email.toString(), invitaciones: invitacionesList);
      }
      String pantalla = 'Mis Viajes / Mis invitaciones';
      if (context.mounted) {
        //Navigator.pop(context);
        //Navigator.pop(context);
        Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': tC});
      }
    } catch (e, st) {
      print('❌ Error al iniciar sesión con Apple: $e');
      print(st);
    }
  }

  Future<void> signInWithGoogleMobile(BuildContext context) async {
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

      AppsFlyerService.allEvent(
        'complete_registration',
        {
          'method': 'google',
        },
      );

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
  }

  Future<void> signInWithGoogleWeb() async {
    try {
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');

      final credential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      if (!mounted) return;

      setState(() {
        usuario = credential.user;
      });
      //print(usuario);
      //print(usuario?.email);
      // await llamarApisPostLogin(usuario);

      //if (mounted) Navigator.pop(context);
      //if (mounted) Navigator.pop(context);
    } catch (e) {
      print("❌ Error al iniciar sesión: $e");
    }
  }

  Future<void> llamarApisPostLogin(User? user) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (user == null) return;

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
      error = '';
      token = '';
    });
    String tokens = '';
    //List<String> viajeData = [];
    //List<List<String>> viajesActivos = [];
    //List<List<String>> invitacionesList = [];
    //List<String> invitacionesDatass = [];

    final registro = await RegistroGoogle().registrogoogle(name!, apellidoPaterno!, apellidoMaterno!, email!);
    if (registro.containsKey('Token')) {
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      //print(datosPerfil);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        List<String> viajeData = [];
        List<List<String>> viajesActivos = [];
        List<String> impagoData = [];
        List<List<String>> viajesImpago = [];
        List<String> finalizadosData = [];
        List<List<String>> viajesFinalizados = [];
        //Viajes Activos
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Viajes Invitados
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Invitaciones a Viajes
        for (var invitacion in invitaciones) {
          if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
            viajeData = [];
            viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
            viajesActivos.add(viajeData);
          }
        }
        //Viajes Impago
        for (var viaje in response3['Impagos'] ?? []) {
          impagoData = [];
          impagoData.add(viaje['paquete']['Nombre']); //index 0
          viajesImpago.add(viajeData);
        }
        //Viajes Finalizados
        for (var viaje in response3['Finalizados'] ?? []) {
          finalizadosData = [];
          finalizadosData.add(viaje['paquete']['Nombre']); //index 0
          viajesFinalizados.add(viajeData);
        }
        final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
        //print(obtenerFoto);
        final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

        String userFotoSocial = data['UserFotoSocial'] ?? '';
        String id = data['UserId'] ?? '';
        String nombreCompleto = data['NombreFoto'] ?? '';
        String nombre = '';
        String ext = '';
        String urlFinal = '';

        if (userFotoSocial.isNotEmpty) {
          urlFinal = userFotoSocial;
        } else if (nombreCompleto.isNotEmpty) {
          if (nombreCompleto.contains('.')) {
            final partes = nombreCompleto.split('.');
            nombre = partes.first;
            ext = partes.last;
          } else {
            nombre = nombreCompleto;
          }
        }
        //print(id);
        //print(ext);
        //print(nombre);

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

        List<List<String>> billetera = [];
        final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
        if (tarjetasGuardadas['status'] == 200) {
          final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
          //print(obtenerTarjetas);
          billetera = obtenerTarjetas;
        } else if (tarjetasGuardadas['status'] == 400) {
          billetera = [];
        }
        bool validado = false;
        final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        if (phoneNumber[3] != '') {
          validado = true;
        } else {
          validado = false;
        }
        //print(invitaciones);
        //print(billetera);
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
        auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
        auth.setBilletera(billetera.length);
        auth.setViajesVencidos(viajesImpago.length);
        auth.setViajesFinzalizados(viajesFinalizados.length);
        auth.setPhoneNumber(validado);
        auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
      }
    } else if (registro.containsKey('Message')) {
      //print('YA SE REGISTRO UNA CUENTA');
      final datosPerfil = await LoginGoogle().logingoogle(email!, user.photoURL.toString(), auth.deviceToken);
      //print(datosPerfil);
      if (datosPerfil.containsKey('Token')) {
        setState(() {
          tokens = datosPerfil['Token'];
        });
        List<String> viajeData = [];
        List<List<String>> viajesActivos = [];
        List<String> impagoData = [];
        List<List<String>> viajesImpago = [];
        List<String> finalizadosData = [];
        List<List<String>> viajesFinalizados = [];
        final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
        final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
        //Viajes Activos
        for (var viaje in response3['Viajes'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Viajes Invitados
        for (var viaje in response3['ViajesInvitados'] ?? []) {
          viajeData = [];
          viajeData.add(viaje['paquete']['Nombre']); //index 0
          viajesActivos.add(viajeData);
        }
        //Invitaciones a Viajes
        for (var invitacion in invitaciones) {
          if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
            viajeData = [];
            viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
            viajesActivos.add(viajeData);
          }
        }

        //Viajes Impago
        for (var viaje in response3['Impagos'] ?? []) {
          impagoData = [];
          impagoData.add(viaje['paquete']['Nombre']); //index 0
          viajesImpago.add(viajeData);
        }
        //Viajes Finalizados
        for (var viaje in response3['Finalizados'] ?? []) {
          finalizadosData = [];
          finalizadosData.add(viaje['paquete']['Nombre']); //index 0
          viajesFinalizados.add(viajeData);
        }

        final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(tokens);
        //print(obtenerFoto);
        final data = (obtenerFoto is Map<String, dynamic>) ? obtenerFoto : {};

        String userFotoSocial = data['UserFotoSocial'] ?? '';
        String id = data['UserId'] ?? '';
        String nombreCompleto = data['NombreFoto'] ?? '';
        String nombre = '';
        String ext = '';
        String urlFinal = '';

        if (userFotoSocial.isNotEmpty) {
          urlFinal = userFotoSocial;
        } else if (nombreCompleto.isNotEmpty) {
          if (nombreCompleto.contains('.')) {
            final partes = nombreCompleto.split('.');
            nombre = partes.first;
            ext = partes.last;
          } else {
            nombre = nombreCompleto;
          }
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

        List<List<String>> billetera = [];
        final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(tokens);
        if (tarjetasGuardadas['status'] == 200) {
          final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(tokens);
          //print(obtenerTarjetas);
          billetera = obtenerTarjetas;
        } else if (tarjetasGuardadas['status'] == 400) {
          billetera = [];
        }
        bool validado = false;
        final phoneNumber = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
        if (phoneNumber[3] != '') {
          validado = true;
        } else {
          validado = false;
        }
        auth.setInvitacionesPendientes(invitacionesList);
        auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
        auth.setFotoPerfilRS(fotoPerfilRS: urlFinal);
        auth.setBilletera(billetera.length);
        auth.setViajesVencidos(viajesImpago.length);
        auth.setViajesFinzalizados(viajesFinalizados.length);
        auth.setPhoneNumber(validado);
        auth.login(token: tokens, usuario: '$name $apellidos', viajesActivos: viajesActivos, email: email!, invitaciones: invitacionesList);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google: ${datosPerfil['Message']}')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al iniciar sesión con Google')));
      print('Error del API');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        leading: IconButton(
          icon: Image.asset('assets/images/backw.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: <Widget>[
            Text(
              'CREA TU CUENTA',
              style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 25, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: Center(
        child: Column(
          children: <Widget>[
            Spacer(),
            Text(
              'Registrarse con:',
              style: TextStyle(fontSize: 17, color: Color(0XFFF5F5F5), fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 20),
            /*
            Padding(padding: EdgeInsets.symmetric(horizontal: 90),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  String opcionPantall = 'inicio';
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => FormularioRegistro(opcionPantalla: opcionPantall)),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mail_outline_sharp, color: Color(0XFF014C82), size: 25),
                    SizedBox(width: 10),
                    Text('Correo electrónico', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),),
                  ],
                ),
              ),
            ),
            */
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.black,
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                ),
                icon: Icon(Icons.mail_outline_sharp, color: Color(0XFF014C82), size: 25),
                label: Text(
                  'Correo electrónico',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onPressed: () {
                  String opcionPantall = 'inicio';
                  Navigator.push(context, MaterialPageRoute(builder: (context) => FormularioRegistro(opcionPantalla: opcionPantall)));
                },
              ),
            ),
            SizedBox(height: 30),
            Row(
              children: const [
                Expanded(child: Divider(color: Colors.white70, thickness: 2)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('o', style: TextStyle(color: Colors.black, fontSize: 20)),
                ),
                Expanded(child: Divider(color: Colors.white70, thickness: 2)),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Con:',
              style: TextStyle(fontSize: 17, color: Color(0XFFF5F5F5), fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 10),
            /*
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 90),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/google.png', width: 25, height: 25),
                    SizedBox(width: 20),
                    Text('Google', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            ),
            */
            Center(
              child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 64, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  icon: Image.asset('assets/images/google.png', width: 25, height: 25),
                  label: Text(
                    'Google',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  onPressed: () {
                    kIsWeb ? signInWithGoogleWeb() : signInWithGoogleMobile(context);
                  }),
            ),
            SizedBox(height: 30),
            if (Platform.isIOS)
              Center(
                child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 64, vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                    ),
                    icon: Icon(Icons.apple, color: Colors.black, size: 30),
                    label: Text(
                      'Apple',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onPressed: () {
                      signInWithApple(context);
                    }),
              ),
            Spacer(),
          ],
        ),
      ),
    );
  }
}

class FormularioRegistro extends StatefulWidget {
  final String opcionPantalla;
  const FormularioRegistro({super.key, required this.opcionPantalla});

  @override
  State<FormularioRegistro> createState() => _FormularioRegistro();
}

class _FormularioRegistro extends State<FormularioRegistro> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _emailValid = false;
  bool _emailConfirmed = false;
  bool _codeValid = false;
  bool _codeConfirmed = false;
  int _secondsRemaining = 90;
  bool _isResendEnabled = false;
  Timer? _timer;
  bool _ocultarTexto = true;
  bool _codigoValido = true;
  bool _passwordsMatch = true;
  String errorDeCorreo = '';
  String tC = '';

  Future<void> tipoDeCambios() async {
    final response = await TipodeCambio().tipodecambio(token);
    tC = response;
  }

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
    _emailController.addListener(_validateEmail);
    _codeController.addListener(_validateCode);
    _passwordController.addListener(_validatePasswordsMatch);
    _confirmpasswordController.addListener(_validatePasswordsMatch);

    Timer(Duration(seconds: 20), () {
      setState(() {
        _ocultarTexto = false;
      });
    });
  }

  void _validateCode() {
    final code = _codeController.text;
    final isValid = RegExp(r'^\d{4}$').hasMatch(code);
    setState(() {
      _codeValid = isValid;
    });
  }

  void _validateEmail() {
    final email = _emailController.text;
    final isValid = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
    setState(() {
      _emailValid = isValid;
    });
  }

  void _startTimer() {
    _secondsRemaining = 90;
    _isResendEnabled = false;
    _timer?.cancel();

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        setState(() {
          _isResendEnabled = true;
        });
        _timer?.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _validatePasswordsMatch() {
    setState(() {
      _passwordsMatch = _passwordController.text == _confirmpasswordController.text;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmpasswordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    String opcionPantalla = widget.opcionPantalla;

    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        leading: IconButton(
          icon: Image.asset('assets/images/backw.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'CREA TU CUENTA',
          style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 25, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
              ),
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    onPressed: _emailValid
                        ? () async {
                            String email = _emailController.text.trim();
                            final response = await VerificacionEmail().verificacionemail(email);
                            if (!mounted) return;
                            //print(response);
                            if (response == 1) {
                              setState(() {
                                _emailConfirmed = true;
                                _startTimer();
                              });
                            } else if (response.containsKey('Message')) {
                              setState(() {
                                _emailConfirmed = false;
                                errorDeCorreo = response['Message'];
                                _emailController.clear();
                              });
                              //print(errorDeCorreo);
                            }
                          }
                        : null,
                    icon: Image.asset(_emailValid ? (_emailConfirmed ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                  hintText: "Correo electrónico",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            SizedBox(height: 10),
            (!_emailValid && _emailController.text.isNotEmpty)
                ? Text(
                    'Ingresa un correo electrónico válido.',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600),
                  )
                : (_emailConfirmed && _emailController.text.isNotEmpty)
                    ? (_ocultarTexto)
                        ? Text(
                            'Enviamos un código a tu correo.',
                            style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                          )
                        : (!_isResendEnabled && (!_codeConfirmed))
                            ? Text(
                                'Se podrá solicitar un código nuevo en:  $_secondsRemaining seg.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700),
                              )
                            : Container()
                    :
                    //if(!_isResendEnabled && _emailConfirmed)
                    (!_codeConfirmed && errorDeCorreo.contains('¡La cuenta'))
                        ? Text(
                            errorDeCorreo,
                            style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                          )
                        : (_isResendEnabled && !_codeConfirmed)
                            ? Text(
                                'Verifica qué el correo sea correcto, de no ser así modifícalo y da clic aquí abajo para reenviar.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                              )
                            : Text(
                                'Se enviará un código de verificación a este correo.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                              ),

            if (_emailConfirmed && (!_codeConfirmed))
              TextButton(
                onPressed: _isResendEnabled
                    ? () {
                        _startTimer();
                      }
                    : null,
                child: Text(
                  'Reenviar código',
                  style: TextStyle(color: _isResendEnabled ? Color(0XFF014C82) : Colors.grey, fontWeight: FontWeight.w700),
                ),
              ),
            SizedBox(height: 15),
            (_emailConfirmed == true)
                ? (!_codeConfirmed)
                    ? Text(
                        'Ingresa el código que enviamos a tu correo:',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600, fontSize: 16),
                      )
                    : Container()
                : (!_codeConfirmed)
                    ? Text(
                        'Ingresa el código',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600, fontSize: 16),
                      )
                    : Container(),
            SizedBox(height: 10),
            (!_codeConfirmed)
                ? Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
                    ),
                    child: TextField(
                      controller: _codeController,
                      readOnly: !_emailConfirmed,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          onPressed: _codeValid
                              ? () async {
                                  String email = _emailController.text.trim();
                                  String code = _codeController.text.trim();
                                  final response = await VerificacionCodigoE().verificacioncodigoe(email, code);
                                  //print(response);
                                  if (response == true) {
                                    setState(() {
                                      _codeConfirmed = true;
                                    });
                                  } else {
                                    setState(() {
                                      _codigoValido = false;
                                    });
                                  }
                                }
                              : null,
                          icon: Image.asset(_codeValid ? (_codeConfirmed ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        hintText: "_ _ _ _",
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Container(),
            if (!_codigoValido) SizedBox(height: 10),
            if (!_codigoValido)
              Text(
                'El código ingresado es incorrecto, inténtalo nuevamente.',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w400),
              ),
            //if (_codeConfirmed) SizedBox(height: 10),
            //if (_codeConfirmed)Gif(autostart: Autostart.once, image: AssetImage('assets/images/checkanimado.gif'), width: 120, height: 120),
            if (_codeConfirmed) SizedBox(height: 20),
            //if (_codeConfirmed)Text('Correo validado correctamente, favor de llenar los demás campos.', style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w800, fontSize: 16),),
            if (_codeConfirmed)
              Row(
                children: [
                  Text(
                    'Validado correctamente.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w800, fontSize: 20),
                  ),
                  SizedBox(width: 10),
                  Lottie.asset('assets/images/checkv.json', repeat: false, width: 50, height: 50),
                  //Gif(autostart: Autostart.once, image: AssetImage('assets/images/checkanimado.gif'), width: 50, height: 50),
                ],
              ),
            if (_codeConfirmed) SizedBox(height: 30),
            if (_codeConfirmed) _buildInputField(_nameController, "Nombre completo"),
            if (_codeConfirmed) SizedBox(height: 20),
            if (_codeConfirmed) _buildPasswordField(_passwordController, "Contraseña", true),
            if (_codeConfirmed) SizedBox(height: 20),
            if (_codeConfirmed) _buildPasswordField(_confirmpasswordController, "Contraseña", false),
            SizedBox(height: 10),
            if (!_passwordsMatch)
              Text(
                'Las contraseñas no coinciden, inténtalo nuevamente.',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w400),
              ),
            SizedBox(height: 60),
            if (_codeConfirmed)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Color(0XFFF5F5F5),
                  backgroundColor: _passwordsMatch ? Color(0XFF014C82) : Colors.grey,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  shadowColor: Colors.black26,
                  elevation: 6,
                ),
                onPressed: _passwordsMatch && _passwordController.text.isNotEmpty && _confirmpasswordController.text.isNotEmpty
                    ? () async {
                        String tokens = '';
                        String usuarios = '';
                        String fullName = _nameController.text.trim();
                        //print("Nombre completo ingresado: $fullName");

                        List<String> parts = fullName.split(RegExp(r'\s+'));
                        final apellidoCompuestoPalabras = ['de', 'del', 'de la', 'la', 'las', 'los'];

                        String firstName = '';
                        String lastName1 = '';
                        String lastName2 = '';

                        if (parts.length == 1) {
                          firstName = parts[0];
                        } else if (parts.length == 2) {
                          firstName = parts[0];
                          lastName1 = parts[1];
                        } else if (parts.length == 3) {
                          firstName = '${parts[0]} ${parts[1]}';
                          lastName1 = parts[2];
                        } else if (parts.length >= 4) {
                          lastName2 = parts.removeLast();
                          List<String> reversed = parts.reversed.toList();
                          lastName1 = reversed[0];

                          if (reversed.length > 1 && apellidoCompuestoPalabras.contains(reversed[1].toLowerCase())) {
                            lastName1 = '${reversed[1]} $lastName1';
                            parts.removeLast();
                          }
                          parts.removeLast();
                          firstName = parts.join(' ');
                        }
                        //print('Esto es el nombre $firstName');
                        //print('Este es el apellido P $lastName1');
                        //print('Este es el apellido M $lastName2');

                        String email = _emailController.text.trim();
                        String password = (_confirmpasswordController.text.trim());
                        String nombre = firstName;
                        String apellidoP = lastName1;
                        String apellidoM = lastName2;
                        usuarios = '$firstName $lastName1';
                        final response = await CrearCuenta().crearcuenta(nombre, apellidoP, apellidoM, email, password);
                        //print(response);
                        //print(usuarios);
                        if (response.containsKey('Token')) {
                          tokens = response['Token'];
                          if (opcionPantalla == 'inicio') {
                            final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
                            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
                            List<String> viajeData = [];
                            List<List<String>> viajesActivos = [];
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
                            //Invitaciones a Viajes
                            for (var invitacion in invitaciones) {
                              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                                viajeData = [];
                                viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                                viajesActivos.add(viajeData);
                              }
                            }
                            //print(viajesActivos);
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
                            auth.setInvitacionesPendientes(invitacionesList);
                            auth.login(token: tokens, usuario: usuarios, viajesActivos: viajesActivos, email: email, invitaciones: invitacionesList);
                            Navigator.pop((context.mounted) ? context : context);
                            Navigator.pop((context.mounted) ? context : context);
                            Navigator.pop((context.mounted) ? context : context);
                          } else if (opcionPantalla == 'crear') {
                            final response3 = await ObtenerViajesSesion().obtenerviajessesion(tokens);
                            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
                            List<String> viajeData = [];
                            List<List<String>> viajesActivos = [];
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
                            //Invitaciones a Viajes
                            for (var invitacion in invitaciones) {
                              if(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString() == '1'){
                                viajeData = [];
                                viajeData.add(invitacion['IdInvitacion'].toString()); //index 0
                                viajesActivos.add(viajeData);
                              }
                            }
                            String pantalla = 'Mis Viajes / Mis invitaciones';
                            List<List<String>> viajesList = [];
                            List<String> viajeDatass = [];
                            final numCliente = await InformacionPantallaPerfil().informacionpantallaperfil(auth.token);
                            String cliente = numCliente[7];

                            final res = await InfoCompleta().info(auth.token);
                            for (var viaje in res['Viajes'] ?? []) {
                              viajeDatass = [];
                              viajeDatass.add(viaje['paquete']['Nombre']); //index 0
                              viajeDatass.add(viaje['paquete']['Fecha_Viaje']); //index 1
                              viajeDatass.add(viaje['Movimiento']['Referencia']); //index 2
                              //viajeData.add(viaje['Avance'].toString()); //index 3
                              viajeDatass.add(viaje['Suma'].toString()); //index 3
                              viajeDatass.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
                              viajeDatass.add(viaje['Moneda']['Clave']); //index 5
                              viajeDatass.add('Ver paquete'); //index 6
                              viajeDatass.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
                              viajeData.add(viaje['paquete']['ClavePaquete']); //8
                              viajeData.add('1'); //9
                              viajeData.add(cliente); //10
                              viajesList.add(viajeDatass);
                            }
                            for (var viaje in response3['ViajesInvitados'] ?? []) {
                              viajeDatass = [];
                              viajeDatass.add(viaje['paquete']['Nombre']); //index 0
                              viajeDatass.add(viaje['paquete']['Fecha_Viaje']); //index 1
                              viajeDatass.add(viaje['Movimiento']['Referencia']); //index 2
                              //viajeData.add(viaje['Avance'].toString()); //index 3
                              viajeDatass.add(viaje['Suma'].toString()); //index 3
                              viajeDatass.add(viaje['paquete']['Monto_Paquete'].toString()); //index 4
                              viajeDatass.add(viaje['Moneda']['Clave']); //index 5
                              viajeDatass.add('Ver paquete'); //index 6
                              viajeDatass.add(viaje['paquete']['Id_Paquete'].toString()); //index 7
                              viajeData.add(viaje['paquete']['ClavePaquete']); //8
                              viajeData.add('1'); //9
                              viajeData.add(cliente); //10
                              viajesList.add(viajeDatass);
                            }
                            for (var invitacion in invitaciones) {
                              viajeDatass = [];
                              viajeDatass.add(invitacion['IdInvitacion'].toString()); //index 0
                              viajeDatass.add(invitacion['CatEstatusInvitacion']['IdCatEstatusInvitacion'].toString()); // index 1
                              viajeDatass.add(invitacion['CatEstatusInvitacion']['Descripcion'].toString()); // index 2
                              viajeDatass.add(invitacion['Meta']['Id_Meta'].toString()); // index 3
                              viajeDatass.add(invitacion['Meta']['Referencia'].toString()); // index 4
                              viajeDatass.add(invitacion['Meta']['Monto_Pagado'].toString()); // index 5
                              viajeDatass.add(invitacion['Meta']['Monto_A_Pagar'].toString()); // index 6
                              viajeDatass.add(invitacion['Meta']['Monto_Total_Pagado'].toString()); // index 7
                              viajeDatass.add(invitacion['Meta']['montoExtra'].toString()); // index 8
                              viajeDatass.add('2'); //9
                              viajeData.add(invitacion['Meta']['Paquete']['Nombre'].toString()); //10
                              viajeData.add(nombre.toString()); //11
                              viajesList.add(viajeDatass);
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
                              viajeData.add(nombre.toString()); //11
                              invitacionesList.add(List.from(invitacionesDatass));
                            }
                            //print(invitaciones);
                            //Navigator.popUntil(context, ModalRoute.withName('/menudes'));
                            auth.setInvitacionesPendientes(invitacionesList);
                            auth.login(token: tokens, usuario: usuarios, viajesActivos: viajesActivos, email: email, invitaciones: invitacionesList);
                            //Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear'});
                            AppsFlyerService.allEvent(
                              'complete_registration',
                              {
                                'method': 'formulario',
                              },
                            );
                            Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': tC});
                          }
                        } else if (response.containsKey('Message')) {}
                      }
                    : null,
                child: const Text('Crear cuenta', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w600)),
              ),
            //const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hintText) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(hintText: hintText, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String hintText, bool isMainPassword) {
    bool isVisible = isMainPassword ? _isPasswordVisible : _isConfirmPasswordVisible;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: TextField(
        controller: controller,
        obscureText: !isVisible,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          suffixIcon: IconButton(
            icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                if (isMainPassword) {
                  _isPasswordVisible = !_isPasswordVisible;
                } else {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                }
              });
            },
          ),
        ),
      ),
    );
  }
}

class FormularioRegistroCoti extends StatefulWidget {
  final List<dynamic> datosCoti;
  final List<Map<String, dynamic>> suplementos;
  final List<Map<String, dynamic>> formatoPago;
  final List<dynamic> necesarios;
  const FormularioRegistroCoti({super.key, required this.datosCoti, required this.suplementos, required this.formatoPago, required this.necesarios});

  @override
  State<FormularioRegistroCoti> createState() => _FormularioRegistroCoti();
}

class _FormularioRegistroCoti extends State<FormularioRegistroCoti> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _emailValid = false;
  bool _emailConfirmed = false;
  bool _codeValid = false;
  bool _codeConfirmed = false;
  int _secondsRemaining = 90;
  bool _isResendEnabled = false;
  Timer? _timer;
  bool _ocultarTexto = true;
  bool _codigoValido = true;
  bool _passwordsMatch = true;
  String errorDeCorreo = '';
  bool _isNavigating = false;
  String tC = '';

  String errorApi1 = '';
  String errorApi2 = '';
  String errorApi3 = '';
  String errorApi4 = '';
  String errorApi5 = '';

  String token =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
  Future<void> tipoDeCambios() async {
    final response = await TipodeCambio().tipodecambio(token);
    tC = response;
  }

  @override
  void initState() {
    super.initState();
    tipoDeCambios();
    _emailController.addListener(_validateEmail);
    _codeController.addListener(_validateCode);
    _passwordController.addListener(_validatePasswordsMatch);
    _confirmpasswordController.addListener(_validatePasswordsMatch);

    Timer(Duration(seconds: 20), () {
      setState(() {
        _ocultarTexto = false;
      });
    });
  }

  void _validateCode() {
    final code = _codeController.text;
    final isValid = RegExp(r'^\d{4}$').hasMatch(code);
    setState(() {
      _codeValid = isValid;
    });
  }

  void _validateEmail() {
    final email = _emailController.text;
    final isValid = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
    setState(() {
      _emailValid = isValid;
    });
  }

  void _startTimer() {
    _secondsRemaining = 90;
    _isResendEnabled = false;
    _timer?.cancel();

    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        setState(() {
          _isResendEnabled = true;
        });
        _timer?.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _validatePasswordsMatch() {
    setState(() {
      _passwordsMatch = _passwordController.text == _confirmpasswordController.text;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmpasswordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Color(0XFFFF8027),
      appBar: AppBar(
        backgroundColor: Color(0XFFFF8027),
        leading: IconButton(
          icon: Image.asset('assets/images/backw.png', width: 25, height: 25),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'CREA TU CUENTA',
          style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 25, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
              ),
              child: TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    onPressed: _emailValid
                        ? () async {
                            String email = _emailController.text.trim();
                            final response = await VerificacionEmail().verificacionemail(email);
                            //print(response);
                            if (response == 1) {
                              setState(() {
                                _emailConfirmed = true;
                                _startTimer();
                              });
                            } else if (response.containsKey('Message')) {
                              setState(() {
                                _emailConfirmed = false;
                                errorDeCorreo = response['Message'];
                              });
                              //print(errorDeCorreo);
                            }
                          }
                        : null,
                    icon: Image.asset(_emailValid ? (_emailConfirmed ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                  hintText: "Correo electrónico",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            SizedBox(height: 10),
            (!_emailValid && _emailController.text.isNotEmpty)
                ? Text(
                    'Ingresa un correo electrónico válido.',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600),
                  )
                : (_emailConfirmed && _emailController.text.isNotEmpty)
                    ? (_ocultarTexto)
                        ? Text(
                            'Enviamos un código a tu correo.',
                            style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                          )
                        : (!_isResendEnabled && (!_codeConfirmed))
                            ? Text(
                                'Se podrá solicitar un código nuevo en:  $_secondsRemaining seg.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700),
                              )
                            : Container()
                    :
                    //if(!_isResendEnabled && _emailConfirmed)
                    (!_codeConfirmed && errorDeCorreo.contains('¡La cuenta'))
                        ? Text(
                            errorDeCorreo,
                            style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                          )
                        : (_isResendEnabled && !_codeConfirmed)
                            ? Text(
                                'Verifica qué el correo sea correcto, de no ser así modifícalo y da clic aquí abajo para reenviar.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                              )
                            : Text(
                                'Se enviará un código de verificación a este correo.',
                                style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                              ),

            if (_emailConfirmed && (!_codeConfirmed))
              TextButton(
                onPressed: _isResendEnabled
                    ? () {
                        _startTimer();
                      }
                    : null,
                child: Text(
                  'Reenviar código',
                  style: TextStyle(color: _isResendEnabled ? Color(0XFF014C82) : Colors.grey, fontWeight: FontWeight.w700),
                ),
              ),
            SizedBox(height: 20),
            (_emailConfirmed == true)
                ? (!_codeConfirmed)
                    ? Text(
                        'Ingresa el código que enviamos a tu correo:',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600, fontSize: 16),
                      )
                    : Container()
                : (!_codeConfirmed)
                    ? (errorDeCorreo.contains('¡La cuenta'))
                        ? Container()
                        : Text(
                            'Ingresa el código',
                            style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w600, fontSize: 16),
                          )
                    : Container(),
            SizedBox(height: 20),
            (errorDeCorreo.contains('¡La cuenta'))
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Column(
                      children: <Widget>[
                        Divider(thickness: 4, color: Colors.white),
                        SizedBox(height: 40),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.black,
                              backgroundColor: Color(0XFFF5F5F5),
                              padding: EdgeInsets.symmetric(horizontal: 55, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              shadowColor: Colors.black,
                              elevation: 6,
                            ),
                            onPressed: () {
                              Navigator.pushNamed((context.mounted) ? context : context, '/session');
                            },
                            child: Text('Iniciar sesión', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        SizedBox(height: 5),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => RestablecerContrasena()), // Navegar a la pantalla de compras
                            );
                          },
                          child: Text(
                            'Recuperar contraseña',
                            style: TextStyle(color: Color(0XFF014C82), decoration: TextDecoration.underline, decorationColor: Color(0XFF014C82)),
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(),
            (!_codeConfirmed)
                ? (errorDeCorreo.contains('¡La cuenta'))
                    ? Container()
                    : Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
                        ),
                        child: TextField(
                          controller: _codeController,
                          readOnly: !_emailConfirmed,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            suffixIcon: IconButton(
                              onPressed: _codeValid
                                  ? () async {
                                      String email = _emailController.text.trim();
                                      String code = _codeController.text.trim();
                                      final response = await VerificacionCodigoE().verificacioncodigoe(email, code);
                                      //print(response);
                                      if (response == true) {
                                        setState(() {
                                          _codeConfirmed = true;
                                        });
                                      } else {
                                        setState(() {
                                          _codigoValido = false;
                                        });
                                      }
                                    }
                                  : null,
                              icon: Image.asset(_codeValid ? (_codeConfirmed ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            hintText: "_ _ _ _",
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                : Container(),
            if (!_codigoValido) SizedBox(height: 10),
            if (!_codigoValido)
              Text(
                'El código ingresado es incorrecto, inténtalo nuevamente.',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w400),
              ),
            if (_codeConfirmed)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Validado correctamente.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  Lottie.asset('assets/images/checkv.json', repeat: false, width: 40, height: 40),
                  /*
                  SizedBox(width: 10),
                  Gif(autostart: Autostart.once, image: AssetImage('assets/images/checkanimado.gif'), width: 40, height: 40),
                  */
                ],
              ),
            if (_codeConfirmed) SizedBox(height: 20),
            if (_codeConfirmed) _buildInputField(_nameController, "Nombre completo"),
            if (_codeConfirmed) SizedBox(height: 20),
            if (_codeConfirmed) _buildPasswordField(_passwordController, "Contraseña", true),
            if (_codeConfirmed) SizedBox(height: 20),
            if (_codeConfirmed) _buildPasswordField(_confirmpasswordController, "Contraseña", false),
            SizedBox(height: 10),
            if (!_passwordsMatch)
              Text(
                'Las contraseñas no coinciden, inténtalo nuevamente.',
                style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w400),
              ),
            SizedBox(height: 60),
            if (_codeConfirmed)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Color(0XFFF5F5F5),
                  backgroundColor: _passwordsMatch ? Color(0XFF014C82) : Colors.grey,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  shadowColor: Colors.black26,
                  elevation: 6,
                ),
                onPressed: _passwordsMatch && _confirmpasswordController.text.isNotEmpty
                    ? () async {
                        if (_isNavigating) return;
                        setState(() => _isNavigating = true);
                        try {
                          String tokens = '';
                          String usuarios = '';
                          String fullName = _nameController.text.trim();
                          //print("Nombre completo ingresado: $fullName");

                          List<String> parts = fullName.split(RegExp(r'\s+'));
                          final apellidoCompuestoPalabras = ['de', 'del', 'de la', 'la', 'las', 'los'];

                          String firstName = '';
                          String lastName1 = '';
                          String lastName2 = '';

                          if (parts.length == 1) {
                            firstName = parts[0];
                          } else if (parts.length == 2) {
                            firstName = parts[0];
                            lastName1 = parts[1];
                          } else if (parts.length == 3) {
                            firstName = parts[0];
                            lastName1 = parts[1];
                            lastName2 = parts[2];
                          } else if (parts.length >= 4) {
                            lastName2 = parts.removeLast();
                            List<String> reversed = parts.reversed.toList();
                            lastName1 = reversed[0];

                            if (reversed.length > 1 && apellidoCompuestoPalabras.contains(reversed[1].toLowerCase())) {
                              lastName1 = '${reversed[1]} $lastName1';
                              parts.removeLast();
                            }
                            parts.removeLast();
                            firstName = parts.join(' ');
                          }
                          //print('Esto es el nombre $firstName');
                          //print('Este es el apellido P $lastName1');
                          //print('Este es el apellido M $lastName2');

                          String email = _emailController.text.trim();
                          String password = (_confirmpasswordController.text.trim());
                          String nombre = firstName;
                          String apellidoP = lastName1;
                          String apellidoM = lastName2;
                          usuarios = '$firstName $lastName1';
                          //print('Esto es datosCoti ${widget.datosCoti}');
                          //print(widget.necesarios);
                          //print(widget.suplementos);
                          //print(widget.formatoPago);
                          //print('Esto es necesarios ${widget.necesarios}');

                          //tokens = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6IllhaXIiLCJBUGF0ZXJubyI6IkdvbnphbGV6IiwiVXNlck5hbWUiOiJlbHlheW8xMjNAeW9wbWFpbC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6ImVseWF5bzEyM0B5b3BtYWlsLmNvbSIsIlVzZXJJZCI6ImY4ZGJkOTRhLWUwMGYtNDM1YS1hYTkzLWYzNzliM2Q0ZWQ2OCIsIm5iZiI6MTc1MTMwMDYxNSwiZXhwIjoyMDY2ODc2NjE1LCJpYXQiOjE3NTEzMDA2MTUsImlzcyI6IkRvb2Rkby5BZG1pbiIsImF1ZCI6IkRvb2Rkby5BZG1pbi5BcGkifQ.x4kT-pPvsKn9hwBXIjlvAq8abCNczKCgrHA-l_L1-Ak';
                          List<List<String>> viajesList = [];
                          List<String> viajeData = [];

                          final response = await CrearCuenta().crearcuenta(nombre, apellidoP, apellidoM, email, password);
                          //print(response);
                          //print(usuarios);
                          if (response.containsKey('Token')) {
                            tokens = response['Token'];
                            final cliente = await InformacionPantallaPerfil().informacionpantallaperfil(tokens);
                            if (cliente is Map && cliente.containsKey('Message')) {
                              setState(() {
                                errorApi2 = cliente['Message'];
                              });
                            } else {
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
                              //print('Esto es response2 $response2');

                              if (response2 is Map && response2.containsKey('Message')) {
                                setState(() {
                                  errorApi3 = response2['Message'];
                                });
                              } else {
                                final response3 = await DatosContratacion().datosContratacion(tokens, response2);
                                //print('Esto es response3 $response3');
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
                                    viajeData.add(nombre.toString()); //11
                                    viajesList.add(List.from(viajeData));
                                  }
                                } else if (response3.containsKey('Message')) {
                                  setState(() {
                                    errorApi4 = response3['Message'];
                                  });
                                }
                              }
                            }
                            List<List<String>> invitacionesList = [];
                            List<String> invitacionesDatass = [];
                            final invitaciones = await InvitacionesPendientes().invitacionespendientes(tokens);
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
                              viajeData.add(nombre.toString()); //11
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
                            auth.login(token: tokens, usuario: usuarios, viajesActivos: viajesActivos, email: email, invitaciones: invitacionesList);
                            String pantalla = 'Mis Viajes / Mis invitaciones';
                            //Navigator.pushNamed(context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear'});
                            AppsFlyerService.allEvent(
                              'complete_registration',
                              {
                                'method': 'formulario',
                              },
                            );
                            Navigator.pushNamed((context.mounted) ? context : context, '/sharedscreen', arguments: {'pantalla': pantalla, 'datosPantalla': viajesList, 'opcion': 'crear', 'tipoCambio': tC});
                          } else if (response.containsKey('Message')) {
                            setState(() {
                              errorApi1 = response['Message'];
                            });
                            //print(errorApi1);
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _isNavigating = false);
                          }
                        }
                      }
                    : null,
                child: const Text('Crear cuenta', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w600)),
              ),
            if (errorApi1.isNotEmpty) Text('Este es el error del API1: $errorApi1'),
            if (errorApi2.isNotEmpty) Text('Este es el error del API2: $errorApi2'),
            if (errorApi3.isNotEmpty) Text('Este es el error del API3: $errorApi3'),
            if (errorApi4.isNotEmpty) Text('Este es el error del API4: $errorApi4'),
            //const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hintText) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(hintText: hintText, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String hintText, bool isMainPassword) {
    bool isVisible = isMainPassword ? _isPasswordVisible : _isConfirmPasswordVisible;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: TextField(
        controller: controller,
        obscureText: !isVisible,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          suffixIcon: IconButton(
            icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                if (isMainPassword) {
                  _isPasswordVisible = !_isPasswordVisible;
                } else {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                }
              });
            },
          ),
        ),
      ),
    );
  }
}
