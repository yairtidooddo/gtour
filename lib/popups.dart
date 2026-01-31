//Aqui van todos los Pop-ups y dialogs que se ocupan en la APP:
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:country_picker/country_picker.dart' as picker;
import 'dart:ui';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:http/http.dart' as http;
import 'package:maps_launcher/maps_launcher.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'main.dart';
import 'paymentes.dart';
import 'reservation.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart' show NumberFormat, DateFormat;
import 'package:flutter/services.dart';

//POOP UP VERFICAR TELEFONO
class TelefonoDialog extends StatefulWidget {
  const TelefonoDialog({super.key});
  @override
  State<TelefonoDialog> createState() => _TelefonoDialog();
}

class _TelefonoDialog extends State<TelefonoDialog> {
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _codeFocus = FocusNode();
  picker.Country selectedCountry = picker.Country.parse('MX');
  bool isCodeValid = false;
  bool isPhoneValid = false;
  bool ocultarTexto = true;
  int _secondsRemaining = 90;
  bool _isResendEnabled = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _codeController.dispose();
    _phoneFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    bool isValidPhone = _phoneController.text.length == 10;
    bool isValidCode = _codeController.text.length == 4;
    return GestureDetector(
      // Cerrar teclado al tocar fuera
      onTap: () => FocusScope.of(context).unfocus(),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: kIsWeb

        ? Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '¡Bienvenido!',
                  style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 35, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 50),
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Para ',
                        style: TextStyle(color: Color(0XFFF5F5F5)),
                      ),
                      TextSpan(
                        text: 'ofrecerte una mejor experiencia ',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: 'y asegurarnos de que recibas recordatorios, avisos de depósitos, actualizaciones y el seguimiento de tus viajes, ',
                        style: TextStyle(color: Color(0XFFF5F5F5)),
                      ),
                      TextSpan(
                        text: 'necesitamos validar tu número de teléfono.',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          picker.showCountryPicker(
                            context: context,
                            showPhoneCode: true,
                            favorite: ['MX'],
                            onSelect: (picker.Country country) {
                              setState(() => selectedCountry = country);
                            },
                          );
                        },
                        child: Row(
                          children: [
                            Text('+${selectedCountry.phoneCode}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Icon(Icons.arrow_drop_down),
                            VerticalDivider(width: 12, thickness: 1),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: '_ _ _ _ _ _ _ _ _ _',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            suffixIcon: IconButton(
                              onPressed: isValidPhone
                                  ? () async {
                                String telefono = _phoneController.text.trim();
                                final response = await VerificacionCelular().verificacioncelular(auth.token, telefono);
                                print(response);
                                if (response == 1) {
                                  setState(() {
                                    isPhoneValid = true;
                                    _startTimer();
                                  });
                                }
                              }
                                  : null,
                              icon: Image.asset(isValidPhone ? (isPhoneValid ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                        ),
                      ),
                      /*
                  IconButton(
                    onPressed: isValid ? () {} : null,
                    icon: Image.asset('assets/images/sendgrey.png', width: 80),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  */
                    ],
                  ),
                ),
                SizedBox(height: 10),
                if (isPhoneValid && !_isResendEnabled)
                  Text(
                    'Se podrá solicitar un código nuevo en: $_secondsRemaining seg.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700),
                  ),
                if (isPhoneValid && _isResendEnabled)
                  Text(
                    'Verifica qué el numero sea correcto, de no ser así modifícalo y da clic aquí abajo para reenviar.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                  ),
                if (isPhoneValid && !_isResendEnabled) SizedBox(height: 10),
                if (isPhoneValid)
                  TextButton(
                    onPressed: _isResendEnabled
                        ? () async {
                      _startTimer();
                      String telefono = _phoneController.text.trim();
                      final response = await VerificacionCelular().verificacioncelular(auth.token, telefono);
                      print(response);
                      if (response == 1) {
                        setState(() {
                          isPhoneValid = true;
                          _startTimer();
                        });
                      }
                    }
                        : null,
                    child: Text(
                      'Reenviar código',
                      style: TextStyle(color: _isResendEnabled ? Color(0XFF014C82) : Colors.grey, fontWeight: FontWeight.w700),
                    ),
                  ),
                SizedBox(height: 10),
                Text(
                  'Ingresa el código:',
                  style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700, fontSize: 18),
                ),
                SizedBox(height: 15),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
                  ),
                  child: TextField(
                    controller: _codeController,
                    readOnly: !isPhoneValid,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: isValidCode
                            ? () async {
                          String code = _codeController.text.trim();
                          String telefono = _phoneController.text.trim();
                          final response = await VerificacionCodigoC().verificacioncodigoc(auth.token, telefono, code);
                          print(response);
                          if (response == true) {
                            setState(() {
                              isCodeValid = true;
                              auth.setPhoneNumber(true);
                            });
                            Navigator.pop(context);
                          } else {
                            setState(() {
                              isCodeValid = false;
                              ocultarTexto = false;
                              _codeController.clear();
                              _phoneController.clear();
                            });
                          }
                        }
                            : null,
                        icon: Image.asset(isValidCode ? (isCodeValid ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      hintText: "_ _ _ _",
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 10),
                if (ocultarTexto == false)
                  Text(
                    'El código ingresado es incorrecto, inténtalo nuevamente',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600),
                  ),
                Spacer(),
              ],
            ),
          ),
        )

        :Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '¡Bienvenido!',
                  style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 35, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 50),
                Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: 'Para ',
                        style: TextStyle(color: Color(0XFFF5F5F5)),
                      ),
                      TextSpan(
                        text: 'ofrecerte una mejor experiencia ',
                        style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w800),
                      ),
                      TextSpan(
                        text: 'y asegurarnos de que recibas recordatorios, avisos de depósitos, actualizaciones y el seguimiento de tus viajes, ',
                        style: TextStyle(color: Color(0XFFF5F5F5)),
                      ),
                      TextSpan(
                        text: 'necesitamos validar tu número de teléfono.',
                        style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.only(left: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          picker.showCountryPicker(
                            context: context,
                            showPhoneCode: true,
                            favorite: ['MX'],
                            onSelect: (picker.Country country) {
                              setState(() => selectedCountry = country);
                            },
                          );
                        },
                        child: Row(
                          children: [
                            Text('+${selectedCountry.phoneCode}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Icon(Icons.arrow_drop_down),
                            VerticalDivider(width: 12, thickness: 1),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: '_ _ _ _ _ _ _ _ _ _',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            suffixIcon: IconButton(
                              onPressed: isValidPhone
                                  ? () async {
                                      String telefono = _phoneController.text.trim();
                                      final response = await VerificacionCelular().verificacioncelular(auth.token, telefono);
                                      print(response);
                                      if (response == 1) {
                                        setState(() {
                                          isPhoneValid = true;
                                          _startTimer();
                                        });
                                      }
                                    }
                                  : null,
                              icon: Image.asset(isValidPhone ? (isPhoneValid ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                        ),
                      ),
                      /*
                  IconButton(
                    onPressed: isValid ? () {} : null,
                    icon: Image.asset('assets/images/sendgrey.png', width: 80),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  */
                    ],
                  ),
                ),
                SizedBox(height: 10),
                if (isPhoneValid && !_isResendEnabled)
                  Text(
                    'Se podrá solicitar un código nuevo en: $_secondsRemaining seg.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700),
                  ),
                if (isPhoneValid && _isResendEnabled)
                  Text(
                    'Verifica qué el numero sea correcto, de no ser así modifícalo y da clic aquí abajo para reenviar.',
                    style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w500),
                  ),
                if (isPhoneValid && !_isResendEnabled) SizedBox(height: 10),
                if (isPhoneValid)
                  TextButton(
                    onPressed: _isResendEnabled
                        ? () async {
                            _startTimer();
                            String telefono = _phoneController.text.trim();
                            final response = await VerificacionCelular().verificacioncelular(auth.token, telefono);
                            print(response);
                            if (response == 1) {
                              setState(() {
                                isPhoneValid = true;
                                _startTimer();
                              });
                            }
                          }
                        : null,
                    child: Text(
                      'Reenviar código',
                      style: TextStyle(color: _isResendEnabled ? Color(0XFF014C82) : Colors.grey, fontWeight: FontWeight.w700),
                    ),
                  ),
                SizedBox(height: 10),
                Text(
                  'Ingresa el código:',
                  style: TextStyle(color: Color(0XFFF5F5F5), fontWeight: FontWeight.w700, fontSize: 18),
                ),
                SizedBox(height: 15),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 7, offset: Offset(0, 5))],
                  ),
                  child: TextField(
                    controller: _codeController,
                    readOnly: !isPhoneValid,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: isValidCode
                            ? () async {
                                String code = _codeController.text.trim();
                                String telefono = _phoneController.text.trim();
                                final response = await VerificacionCodigoC().verificacioncodigoc(auth.token, telefono, code);
                                print(response);
                                if (response == true) {
                                  setState(() {
                                    isCodeValid = true;
                                    auth.setPhoneNumber(true);
                                  });
                                  Navigator.pop(context);
                                } else {
                                  setState(() {
                                    isCodeValid = false;
                                    ocultarTexto = false;
                                    _codeController.clear();
                                    _phoneController.clear();
                                  });
                                }
                              }
                            : null,
                        icon: Image.asset(isValidCode ? (isCodeValid ? 'assets/images/checkg.png' : 'assets/images/sendg.png') : 'assets/images/sendgrey.png', width: 80),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      hintText: "_ _ _ _",
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 10),
                if (ocultarTexto == false)
                  Text(
                    'El código ingresado es incorrecto, inténtalo nuevamente',
                    style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w600),
                  ),
                Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// POP UP DE FAVORITOS:
class DialogPrueba extends StatelessWidget {
  const DialogPrueba({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 35, width: 35))],
                  ),
                  SizedBox(height: 40),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: <Widget>[
                        Text(
                          '¡¡Upss!!',
                          style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 36, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 60),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Para crear una ',
                                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: '\nlista de favoritos ',
                                style: TextStyle(color: Color(0XFF014C82), fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                text: 'necesitas tener una cuenta.',
                                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 55),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                    child: Column(
                      children: <Widget>[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: const Color(0xFFF5822F),
                            backgroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            shadowColor: Colors.black26,
                            elevation: 7,
                          ),
                          onPressed: () {
                            Navigator.pushNamed((context.mounted) ? context : context, '/registerer');
                          },
                          child: const Text('Crear cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                        SizedBox(height: 10),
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

// POP UP DE VIAJES VACIOS
class ViajesVaciosDialog extends StatefulWidget {
  const ViajesVaciosDialog({super.key});
  @override
  State<ViajesVaciosDialog> createState() => _ViajesVaciosDialog();
}

class _ViajesVaciosDialog extends State<ViajesVaciosDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 35, width: 35))],
            ),
            SizedBox(height: 50),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: <Widget>[
                  Text(
                    'No tienes viajes activos.',
                    style: TextStyle(color: Color(0XFFFFFFFF), fontSize: 25, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 70),
                  Text(
                    'Explora destinos y planifica tu próxima experiencia cuando estés listo.',
                    style: TextStyle(color: Color(0XFFFFFFFF), fontSize: 20, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

//POP UP DE CAMBIO DE PESOS A DOLARES
class CambioDePesosADolares extends StatelessWidget {
  const CambioDePesosADolares({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(color: Colors.transparent),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 40, width: 40))],
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Todos los precios se han actualizado a dólares.',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 60),
                        Text(
                          'Recuerda que tu paquete estará en USD y que siempre podrás pagar en MXN al tipo de cambio del día en cada una de tus aportaciones.',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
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
}

//POP UP DE SALIR DE LA FECHA
class DialogSalir extends StatelessWidget {
  const DialogSalir({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 35, width: 35))],
                  ),
                  SizedBox(height: 40),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Espera, no te vayas...',
                          style: TextStyle(color: Color(0XFFF5F5F5), fontSize: 26, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 60),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Antes selecciona una fecha para poder ver los detalles de vuelo.',
                                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 75),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: <Widget>[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Color(0XFF014C82),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            shadowColor: Colors.black26,
                            elevation: 7,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text('Regresar a calendario', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: <Widget>[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Color(0XFF014C82),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            shadowColor: Colors.black26,
                            elevation: 7,
                          ),
                          onPressed: () {
                            AppsFlyerService.allEvent(
                              'remove_to_cart',
                              {
                                'motivo':'Click Boton Salir de todas maneras',
                              },
                            );
                            Navigator.pop(context);
                            Navigator.pop(context);
                            Navigator.pop(context);
                            fechaSalida = null;
                            pasajeros = '';
                            metodoPago = null;

                          },
                          child: const Text('Salir de todas maneras', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                        SizedBox(height: 10),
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

// POP UP PLAN MENSUAL
class PlanMensualPop extends StatelessWidget {
  final String titulo;
  final String contenido;
  final List<String> notasPagos;
  const PlanMensualPop({super.key, required this.titulo, required this.contenido, required this.notasPagos});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), child: Container()),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0xFFFF8C2E), width: 4),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/cancelar.png', height: 35, width: 35))],
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Text.rich(
                      TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: '• ',
                            style: TextStyle(color: Colors.orange, fontSize: 30, fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: titulo,
                            style: TextStyle(color: Color(0XFF014C82), fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(contenido, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                  SizedBox(height: 20),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Recomendado para:', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                        SizedBox(height: 20),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: '• ',
                                style: TextStyle(color: Colors.orange, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              TextSpan(
                                text: notasPagos[0],
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: '• ',
                                style: TextStyle(color: Colors.orange, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              TextSpan(
                                text: notasPagos[1],
                                style: TextStyle(fontWeight: FontWeight.w500),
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
        ],
      ),
    );
  }
}

class CambioPlanPop extends StatelessWidget {
  const CambioPlanPop({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Nota: ',
                          style: TextStyle(color: Color(0XFF014C82), fontSize: 26, fontWeight: FontWeight.w800),
                        ),
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: 'Las fechas límites de tu plan de pagos han cambiado para asegurar los nuevos lugares.',
                                style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 25),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              'Entendido',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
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
        ],
      ),
    );
  }
}

//Pop UP ELIMINAR
class PopUpEliminar extends StatelessWidget {
  final List<String> persona;
  const PopUpEliminar({
    super.key,
    required this.persona,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /*
                  Row(
                    children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/cancelar.png', height: 35, width: 35))],
                  ),
                  */
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '¿Seguro que quieres eliminar a ${persona[0]}?',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10),
                        Text('Perderá todos los permisos dados.', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  SizedBox(height: 40),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Cancelar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0XFFFF8027)))),
                        /*
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            shadowColor: Colors.black26,
                            elevation: 7,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('Cancelar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                        */
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Color(0XFFFF8027),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final eliminar = await EliminarInvitacion().eliminarinvitacion(auth.token, int.parse(persona[4]));
                            print(eliminar);
                            if (eliminar == 1) {
                              Navigator.pop(context, persona);
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          child: Text('Eliminar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
}

//POP UP AGREGAR VIAJE
class PopUpAgregar extends StatelessWidget {
  final String correo;
  final String referencia;
  const PopUpAgregar({super.key, required this.correo, required this.referencia});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text.rich(
                          TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: '¿Autorizas que ',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                              ),
                              TextSpan(
                                text: correo,
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              TextSpan(
                                text: ' pueda administrar tu viaje?',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 5),
                            foregroundColor: Color(0XFF014C82),
                            backgroundColor: Color(0XFFEFEAE4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            shadowColor: Colors.black26,
                            elevation: 7,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          child: Text('No', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 5),
                            foregroundColor: Colors.white,
                            backgroundColor: Color(0XFFFF8027),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final invitacion = await Invitacion().invitacion(auth.token, referencia, correo);
                            print(invitacion);
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (context) => PopUpEnviarInvitacion(correo: correo, referencia: referencia),
                            );
                          },
                          child: Text('Si', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
}

//POP UP Invitacion Enviada
class PopUpEnviarInvitacion extends StatelessWidget {
  final String correo;
  final String referencia;
  const PopUpEnviarInvitacion({super.key, required this.correo, required this.referencia});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'Invitación enviada',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(width: 20),
                            Icon(Icons.check_circle, color: Colors.green, size: 30),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          foregroundColor: Colors.white,
                          backgroundColor: Color(0XFFFF8027),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          shadowColor: Colors.black26,
                          elevation: 7,
                        ),
                        onPressed: () async {
                          //final persona = ['Invitado', correo];
                          List<String> invitadoss = [];
                          final persona = await ListaInvitaciones().listainvitaciones(auth.token, referencia);
                          for (var index in persona) {
                            //print(index['Cuenta']['eMail']);
                            invitadoss.add('Invitado');
                            invitadoss.add(index['Cuenta']['eMail']);
                            invitadoss.add('');
                            invitadoss.add('');
                            invitadoss.add(index['IdMetaInvitado'].toString());
                          }
                          print(invitadoss);
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context, invitadoss);
                        },
                        child: Text('Cerrar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ),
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

//POP UP PAGO EXITOSO
class PopUpPagoExitoso extends StatelessWidget {
  final int idPaquete;
  final List<String> datos;
  const PopUpPagoExitoso({super.key, required this.idPaquete, required this.datos});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'Pago Exitoso',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(width: 20),
                            Icon(Icons.check_circle, color: Colors.green, size: 30),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          foregroundColor: Colors.white,
                          backgroundColor: Color(0XFFFF8027),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          shadowColor: Colors.black26,
                          elevation: 7,
                        ),
                        onPressed: () async {
                          List<List<String>> planpagoList = [];
                          List<String> datosPaquete = [];
                          List<String> infoPlan = [];
                          String sumas = '';
                          String metas = '';
                          try {
                            final response = await IdViaje().idpaquete(auth.token, idPaquete);
                            datosPaquete.add(response['paquete']['Nombre']); //0
                            datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                            datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                            datosPaquete.add(response['Suma'].toString()); //3
                            datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                            datosPaquete.add(response['Avance'].toString()); //5
                            datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                            datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                            sumas = response['Suma'].toString();
                            metas = response['paquete']['Monto_Paquete'].toString();

                            final response2 = await PlanPagos().planpagos(auth.token, idPaquete);
                            for (var plan in response2) {
                              infoPlan = [];
                              infoPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                              infoPlan.add(plan['NumeroPagos'].toString()); //1
                              infoPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                              infoPlan.add(plan['FecLimitePago'].toString()); //3
                              infoPlan.add(plan['MontoFaltante'].toString()); //4
                              infoPlan.add(plan['MontoTotal'].toString()); //5
                              infoPlan.add(plan['TipoCambio'].toString()); //6
                              infoPlan.add(plan['moneda']['Clave'].toString()); //7
                              infoPlan.add(plan['EsPagado'].toString()); //8
                              infoPlan.add(plan['HabilitaBoton'].toString()); //9
                              infoPlan.add(plan['IdPlanPagos'].toString()); //10ƒ
                              planpagoList.add(List.from(infoPlan));
                            }
                          } catch (e) {
                            rethrow;
                          }
                          print(planpagoList);
                          print(datosPaquete);

                          List<List<String>> billetera = [];
                          final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                          if (tarjetasGuardadas['status'] == 200) {
                            final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                            print(obtenerTarjetas);
                            billetera = obtenerTarjetas;
                          } else if (tarjetasGuardadas['status'] == 400) {
                            billetera = [];
                          }
                          auth.setisPayment(true);
                          auth.setValores(suma: sumas, meta: metas);
                          auth.setBilletera(billetera.length);
                          Navigator.pushNamedAndRemoveUntil(context, '/payments', ModalRoute.withName('/infotour'), arguments: {'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': idPaquete, 'datos': datos});
                        },
                        child: Text('Ir a Mi viaje', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ),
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

class PopUpPagoErroneo extends StatelessWidget {
  final int idPaquete;
  final List<String> datos;
  const PopUpPagoErroneo({super.key, required this.idPaquete, required this.datos});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Pago Erroneo, favor de revisar si existen fondos',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          foregroundColor: Colors.white,
                          backgroundColor: Color(0XFFFF8027),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          shadowColor: Colors.black26,
                          elevation: 7,
                        ),
                        onPressed: () async {
                          List<List<String>> planpagoList = [];
                          List<String> datosPaquete = [];
                          List<String> infoPlan = [];
                          String sumas = '';
                          String metas = '';
                          try {
                            final response = await IdViaje().idpaquete(auth.token, idPaquete);
                            datosPaquete.add(response['paquete']['Nombre']); //0
                            datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                            datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                            datosPaquete.add(response['Suma'].toString()); //3
                            datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                            datosPaquete.add(response['Avance'].toString()); //5
                            datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                            datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7
                            sumas = response['Suma'].toString();
                            metas = response['paquete']['Monto_Paquete'].toString();

                            final response2 = await PlanPagos().planpagos(auth.token, idPaquete);
                            for (var plan in response2) {
                              infoPlan = [];
                              infoPlan.add(plan['CatTipoPago']['IdCatTipoPago'].toString()); //0
                              infoPlan.add(plan['NumeroPagos'].toString()); //1
                              infoPlan.add(plan['CatTipoPago']['Nombre'].toString()); //2
                              infoPlan.add(plan['FecLimitePago'].toString()); //3
                              infoPlan.add(plan['MontoFaltante'].toString()); //4
                              infoPlan.add(plan['MontoTotal'].toString()); //5
                              infoPlan.add(plan['TipoCambio'].toString()); //6
                              infoPlan.add(plan['moneda']['Clave'].toString()); //7
                              infoPlan.add(plan['EsPagado'].toString()); //8
                              infoPlan.add(plan['HabilitaBoton'].toString()); //9
                              infoPlan.add(plan['IdPlanPagos'].toString()); //10ƒ
                              planpagoList.add(List.from(infoPlan));
                            }
                          } catch (e) {
                            rethrow;
                          }
                          print(planpagoList);
                          print(datosPaquete);

                          List<List<String>> billetera = [];
                          final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                          if (tarjetasGuardadas['status'] == 200) {
                            final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
                            print(obtenerTarjetas);
                            billetera = obtenerTarjetas;
                          } else if (tarjetasGuardadas['status'] == 400) {
                            billetera = [];
                          }
                          auth.setisPayment(false);
                          auth.setValores(suma: sumas, meta: metas);
                          auth.setBilletera(billetera.length);
                          Navigator.pushNamedAndRemoveUntil(context, '/payments', ModalRoute.withName('/infotour'), arguments: {'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': idPaquete, 'datos': datos});
                        },
                        child: Text('Ir a Mi viaje', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ),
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

//POP UP Tickets
class PopUpDatosTickets extends StatelessWidget {
  final String titulo;
  final List<dynamic> informacion;
  final String opcionPantalla;
  const PopUpDatosTickets({super.key, required this.titulo, required this.informacion, required this.opcionPantalla});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 45, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        if (opcionPantalla == '1')
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                titulo,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                              ),
                              SizedBox(height: 20),
                              Text('adicional', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                              Text(informacion[0], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        if (opcionPantalla == '2')
                          Column(
                            children: <Widget>[
                              Text(
                                titulo,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                              ),
                              SizedBox(height: 20),
                              Text(DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(informacion[0])), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        if (opcionPantalla == '3')
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                titulo,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                              ),
                              SizedBox(height: 20),
                              Text(
                                informacion[1],
                                style: TextStyle(fontSize: 20),
                              ),
                              Text(
                                '${informacion[5]} días',
                                style: TextStyle(fontSize: 20),
                              ),
                              Text(
                                DateFormat("d MMMM 'de' y", 'es_ES').format(DateTime.parse(informacion[2])),
                                style: TextStyle(fontSize: 20),
                              ),
                            ],
                          ),
                        SizedBox(height: 30),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                            ),
                            child: Text(
                              'Entendido',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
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
        ],
      ),
    );
  }
}

//Agregar Extra
class PExtras extends StatelessWidget {
  final List<String> lista;
  const PExtras({super.key, required this.lista});
  @override
  Widget build(BuildContext context) {
    print(lista);
    double precioUnitario = double.parse(lista[3]) * int.parse(lista[1]);
    //double precioUnitarioMXN = precioUnitario * double.parse(lista[7]);
    //double precioUnitarioUSD = precioUnitario / double.parse(lista[7]);
    double totaldeTotal = precioUnitario + double.parse(lista[4]);
    //double totaldeTotalMXN = precioUnitarioMXN + (double.parse(lista[4]) * double.parse(lista[7]));
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            TextSpan(
                              text: 'Agregar ${lista[0]} ',
                              style: TextStyle(color: Color(0XFF014C82), fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: '(${lista[1]} personas)',
                              style: TextStyle(color: Color(0XFF014C82), fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('Se agregará a tu referencia (${lista[2]})', style: TextStyle(fontWeight: FontWeight.w500)),
                      SizedBox(height: 20),
                      Text('Detalle de costos', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('Precio unitario:', style: TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                              '\$${NumberFormat("#,###", "en_Es").format(precioUnitario)} USD',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('Comisión de servicio:', style: TextStyle(fontWeight: FontWeight.w500)),
                          Text(
                            '\$${NumberFormat("#,###", "en_Es").format(lista[4])} USD',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            '\$${NumberFormat("#,###", "en_Es").format(totaldeTotal)} USD',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Text('¿Deseas agregar este extra a tu viaje?', style: TextStyle(fontWeight: FontWeight.w500)),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          TextButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: EdgeInsets.symmetric(horizontal: 15),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Cancelar', style: TextStyle(color: Color(0XFF7A7474))),
                          ),
                          SizedBox(width: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0XFFFF8027),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: EdgeInsets.symmetric(horizontal: 15),
                            ),
                            onPressed: () async {
                              final agregar = await AgregarExtras().agregarextras(auth.token, int.parse(lista[8]), int.parse(lista[9]), int.parse(lista[5]));
                              print(agregar);
                              Navigator.pop((context.mounted) ? context : context);
                            },
                            child: Text('Confirmar', style: TextStyle(color: Colors.white)),
                          ),
                        ],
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
  }
}

//POP UP CHECK IN
class CheckInPop extends StatelessWidget {
  const CheckInPop({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Container(color: Colors.white.withOpacity(0)),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 30),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Empieza a capturar la información de los pasajeros.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(height: 20),
                        Text('No te preocupes si algunos o ningún pasajero cuenta con pasaporte, puedes hacer check-in con tu INE o escribir tus datos. ', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
                        SizedBox(height: 30),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: const Color(0xFFF5822F),
                            backgroundColor: Color(0XFFFF8027),
                            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Entendido',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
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
}

class PopUpDatosErroneos extends StatelessWidget {
  const PopUpDatosErroneos({super.key});

  @override
  Widget build(BuildContext context) {
    //final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hubo un error en Escanear tus Datos, Intentalo de nuevo Por Favor',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                    child: Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                          foregroundColor: Colors.white,
                          backgroundColor: Color(0XFFFF8027),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          shadowColor: Colors.black26,
                          elevation: 7,
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: Text('Cerrar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      ),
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

class CodigoVerificacionDialog extends StatefulWidget {
  final List<String> listado;
  final String opcion;
  const CodigoVerificacionDialog({super.key, required this.listado, required this.opcion});

  @override
  _CodigoVerificacionDialogState createState() => _CodigoVerificacionDialogState();
}

class _CodigoVerificacionDialogState extends State<CodigoVerificacionDialog> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final FocusNode _focusNode = FocusNode();
  bool _isCodeValid = false;
  bool cambioColor = false;
  bool cambioLetras = false;

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value, int index) {
    if (value.length == 1 && index < 3) {
      FocusScope.of(context).nextFocus();
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).previousFocus();
    }
  }

  String get codigoIngresado => _controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFFF8027), width: 2),
      ),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                  child: Image.asset('assets/images/cancelar.png', height: 35, width: 35),
                ),
              ),
            ),
            const SizedBox(height: 15),
            if (widget.opcion == '2' && cambioLetras == false)
              Text(
                "Ingresa el código que se envió\na tu número de teléfono.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
              ),
            if (widget.opcion == '1' && cambioLetras == false)
              Text(
                "Ingresa el código que se envió\na tu correo electrónico.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
              ),
            if (cambioLetras == true)
              Text(
                "El código ingresado es\nincorrecto.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
              ),
            SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                return SizedBox(
                  width: 55,
                  height: 65,
                  child: TextField(
                    controller: _controllers[index],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    keyboardType: TextInputType.number,
                    inputFormatters: [LengthLimitingTextInputFormatter(1)],
                    decoration: BoxDecorationInput(cambioColor, _isCodeValid),
                    onChanged: (value) => _onChanged(value, index),
                  ),
                );
              }),
            ),
            const SizedBox(height: 25),
            GestureDetector(
              onTap: () {},
              child: const Text(
                "Reenviar código",
                style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.w600, decoration: TextDecoration.underline, fontSize: 15),
              ),
            ),
            const SizedBox(height: 20),

            // Botón verificar
            ElevatedButton(
              onPressed: () async {
                if (widget.opcion == '1') {
                  final codigoEmail = await VerificacionCodigoE().verificacioncodigoe(widget.listado[2], codigoIngresado);
                  print(codigoEmail);
                  if (codigoEmail == true) {
                    setState(() {
                      cambioLetras = true;
                      cambioColor = true;
                    });
                    final actualizarEmail = await ActualizarEmail().actualizaremail(auth.token, widget.listado[0], int.parse(widget.listado[1]), widget.listado[2], widget.listado[3]);
                    print(actualizarEmail);
                    if (actualizarEmail == 1) {
                      setState(() {
                        _isCodeValid = false;
                        cambioLetras = false;
                      });
                      Navigator.pop((context.mounted) ? context : context);
                      showDialog(
                        context: (context.mounted) ? context : context,
                        barrierColor: Colors.transparent,
                        builder: (context) => VerificarCodigo(opcion: widget.opcion),
                      );
                    } else {
                      setState(() {
                        _isCodeValid = true;
                        cambioLetras = true;
                      });
                    }
                  } else {
                    setState(() {
                      _isCodeValid = true;
                      cambioLetras = true;
                      cambioColor = true;
                    });
                  }
                } else {
                  final codigoCelular = await VerificacionCodigoC().verificacioncodigoc(auth.token, widget.listado[3], codigoIngresado);
                  print(codigoCelular);
                  if (codigoCelular == true) {
                    setState(() {
                      cambioLetras = true;
                      cambioColor = true;
                    });
                    final actualizarCelular = await ActualizarCelular().actualizarcelular(auth.token, widget.listado[0], int.parse(widget.listado[1]), widget.listado[2], widget.listado[3]);
                    print(actualizarCelular);
                    if (actualizarCelular == 1) {
                      setState(() {
                        _isCodeValid = false;
                        cambioLetras = false;
                      });
                      Navigator.pop((context.mounted) ? context : context);
                      showDialog(
                        context: (context.mounted) ? context : context,
                        barrierColor: Colors.transparent,
                        builder: (context) => VerificarCodigo(opcion: widget.opcion),
                      );
                    } else {
                      setState(() {
                        _isCodeValid = true;
                        cambioLetras = true;
                      });
                    }
                  } else {
                    setState(() {
                      _isCodeValid = true;
                      cambioLetras = true;
                      cambioColor = true;
                    });
                  }
                }
                debugPrint("Código ingresado: $codigoIngresado");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: (codigoIngresado.isEmpty) ? Color(0xFF706E6E) : Color(0xFFFF8027),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text(
                "Verificar",
                style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration BoxDecorationInput(bool cambioColor, bool isCodeValid) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.zero,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: (cambioColor == false)
              ? Color(0xFFFF8027)
              : (isCodeValid == false)
                  ? Color(0xFF57AD5A)
                  : Color(0xFFDB2A2A),
          width: 2,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: (cambioColor == false)
              ? Color(0xFFFF8027)
              : (isCodeValid == false)
                  ? Color(0xFF57AD5A)
                  : Color(0xFFDB2A2A),
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: (cambioColor == false)
              ? Color(0xFFFF8027)
              : (isCodeValid == false)
                  ? Color(0xFF57AD5A)
                  : Color(0xFFDB2A2A),
          width: 2,
        ),
      ),
    );
  }
}

class VerificarCodigo extends StatelessWidget {
  final String opcion;
  const VerificarCodigo({super.key, required this.opcion});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(color: Colors.transparent.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '¡Listo!',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  if (opcion == '1')
                    Text(
                      'Tu correo electrónico se\n verificó correctamente.',
                      style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  if (opcion == '2')
                    Text(
                      'Tu número de teléfono se\n verificó correctamente.',
                      style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                  SizedBox(height: 50),
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0XFFFF8027),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                      ),
                      child: Text(
                        'Entendido',
                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResumenRembolsoFactura extends StatelessWidget {
  final List<String> datos;
  final List<String> listadoSolicitudes;
  const ResumenRembolsoFactura({super.key, required this.datos, required this.listadoSolicitudes});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(color: Colors.transparent.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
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
                  Text(listadoSolicitudes[2], style: TextStyle(fontWeight: FontWeight.w600, fontSize: 21)),
                  SizedBox(height: 40),
                  Text(
                    'Detalle del reembolso',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${listadoSolicitudes[9]} ${listadoSolicitudes[10]}',
                    style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400),
                  ),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Cuenta: ',
                        style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w400),
                      ),
                      Text(
                        listadoSolicitudes[8],
                        style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Institución financiera: ',
                        style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w400),
                      ),
                      Text(
                        listadoSolicitudes[6],
                        style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'RFC: ',
                        style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w400),
                      ),
                      Text(
                        listadoSolicitudes[11],
                        style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold),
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
                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PopPagoTarjeta extends StatelessWidget {
  //arguments: {'infoPayments': widget.infoPayments, 'idPaquete': widget.idPaquete, 'tipoCambio': widget.datos[4], 'datos': widget.datos
  final List<String> infoPayments;
  final int idPaquete;
  final String tipoCambio;
  final List<String> datos;
  final List<List<String>> datosTajetas;
  const PopPagoTarjeta({super.key, required this.infoPayments, required this.idPaquete, required this.tipoCambio, required this.datos, required this.datosTajetas});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Nota:',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(text: 'Por disposición oficial, ', style: TextStyle(fontSize: 18)),
                  TextSpan(
                    text: 'los bancos suelen bloquear pagos con tarjetas físicas o digitales cuando los montos superan los \$15,000 pesos.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              //textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(text: 'Para evitar inconvenientes, te recomendamos ', style: TextStyle(fontSize: 18)),
                  TextSpan(
                    text: 'comunicarte con tu banco antes de realizar tu pago ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: 'e indicar que efectuarás un cargo por el monto correspondiente a nombre de Aceleradora de Viajes.', style: TextStyle(fontSize: 18)),
                ],
              ),
            ),
            SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text('Entendido', style: TextStyle(color: Colors.white, fontSize: 18)),
                onPressed: () async {
                  final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
                  print(tarjetasGuardadas);
                  if (tarjetasGuardadas['status'] == 200) {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/formpaymentscard', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos, 'datosTajetas': datosTajetas});
                    //Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos});
                  } else if (tarjetasGuardadas['status'] == 400) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgregarTajeta(infoPayments: infoPayments, idPaquete: idPaquete, tipoCambio: datos[4], datos: datos),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tarjetasGuardadas['message'] ?? 'Ocurrió un error inesperado')));
                  }

                  //Navigator.pushNamed(context, '/formpayments', arguments: {'infoPayments': infoPayments, 'idPaquete': idPaquete, 'tipoCambio': tipoCambio, 'datos': datos});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PopEliminarTarjeta extends StatelessWidget {
  final String idTarjeta;
  final VoidCallback onEliminar;
  const PopEliminarTarjeta({super.key, required this.idTarjeta, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Eliminar',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('¿Estás seguro de que deseas eliminar esta tarjeta?', style: TextStyle(fontSize: 16)),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancelar', style: TextStyle(color: Color(0XFF014C82), fontSize: 18)),
                ),
                SizedBox(width: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFFF8027),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text('Eliminar', style: TextStyle(color: Colors.white, fontSize: 16)),
                  onPressed: () async {
                    final eliminarTarjeta = await EliminarTarjetas().eliminartajetas(auth.token, idTarjeta);
                    print(eliminarTarjeta);
                    onEliminar();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PopCheckInPendientes extends StatelessWidget {
  const PopCheckInPendientes({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              '¡Espera!',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 25),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Aún ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: 'hay viajeros pendientes ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: 'de realizar su check-in.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text('¿Seguro que deseas salir?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400)),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Completar check-in',
                    style: TextStyle(color: Color(0XFFFF8027), fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFFF8027),
                    padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text('Salir', style: TextStyle(color: Colors.white, fontSize: 16)),
                  onPressed: () async {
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
    );
  }
}

class PopCheckInDatosPendientes extends StatelessWidget {
  const PopCheckInDatosPendientes({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '¡Nota:',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 25, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('Hemos recibido tu información.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            SizedBox(height: 25),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Recuerda',
                    style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: ' actualizarla o modificarla',
                    style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: ' al menos',
                    style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: ' 60 días antes de tu viaje.',
                    style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              textAlign: TextAlign.justify,
            ),
            SizedBox(height: 35),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  'Entendido',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PopCheckInVigenciaPasaporte extends StatelessWidget {
  const PopCheckInVigenciaPasaporte({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Revisa la vigencia de tu pasaporte.',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            Text.rich(
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Para viajes internacionales tu pasaporte debe estar vigente al ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: 'menos 6 meses ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: 'antes de tu regreso.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              textAlign: TextAlign.justify,
            ),
            SizedBox(height: 20),
            Text('Ejemplo:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.calendar_month, size: 40, color: Color(0XFF014C82)),
                    SizedBox(width: 10),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Fecha de regreso:', style: TextStyle(fontSize: 17)),
                        Text('1 diciembre 2027', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Row(
                  children: <Widget>[
                    Image.asset('assets/images/passport.png', height: 40),
                    SizedBox(width: 20),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Vigencia mínima:', style: TextStyle(fontSize: 17)),
                        Text('1 junio 2027', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 35),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  'Entendido',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PopCheckInCompleto extends StatelessWidget {
  const PopCheckInCompleto({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              '¡Listo!',
              style: TextStyle(color: Color(0XFF014C82), fontSize: 25, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text('El check-in de todos los viajeros fue exitoso.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            SizedBox(height: 30),
            Text('Ten en cuenta que los cambios posteriores tendrán un costo adicional.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            SizedBox(height: 35),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  'Entendido',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PopEliminarPerfil extends StatelessWidget {
  final String idCliente;
  const PopEliminarPerfil({super.key, required this.idCliente});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              'Eliminar cuenta',
              style: TextStyle(color: Color(0XFFFF8027), fontSize: 25, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40),
            Text('Si eliminas tu cuenta, todos tus datos se borrarán de forma definitiva.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
            SizedBox(height: 35),
            Text('¿Confirmas que deseas continuar?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0XFF014C82)), textAlign: TextAlign.center),
            SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Cancelar',
                    style: TextStyle(color: Color(0XFFFF8027), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 40),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0XFFFF8027),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(
                    'Confirmar',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () async {
                    final elimiar = await EliminarCuenta().eliminarcuenta(auth.token, int.parse(idCliente));
                    if (elimiar == 1) {
                      auth.logout();
                      auth.deleteBilletera();
                      Navigator.pop(context);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ocurrió un error inesperado $elimiar')));
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PopUpRechazarCambios extends StatelessWidget {
  final String idViaje;
  final List<String> datosPagos;
  const PopUpRechazarCambios({super.key, required this.idViaje, required this.datosPagos});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withOpacity(0)),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0XFFFF8027), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Falta confirmar\ntu reserva',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                    textAlign: TextAlign.start,
                  ),
                  SizedBox(height: 20),
                  Text('Haz el pago correspondiente para poder editar o modificar tu viaje.', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  SizedBox(height: 40),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: Text('Cancelar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0XFF014C82)))),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Color(0XFFFF8027),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            List<String> datosPaquete = [];
                            List<String> datosPlan = [];
                            List<List<String>> planpagoList = [];
                            final response = await IdViaje().idpaquete(auth.token, int.parse(idViaje));
                            final responses = await PlanPagosG().planpagos(auth.token, int.parse(idViaje));

                            datosPaquete.add(response['paquete']['Nombre']); //0
                            datosPaquete.add(response['paquete']['Fecha_Viaje']); //1
                            datosPaquete.add(response['paquete']['AlCorriente'].toString()); //2
                            datosPaquete.add(response['Suma'].toString()); //3
                            datosPaquete.add(response['paquete']['Monto_Paquete'].toString()); //4
                            datosPaquete.add(response['Avance'].toString()); //5
                            datosPaquete.add(response['Moneda']['Clave'].toString()); //6
                            datosPaquete.add(response['Movimiento']['Referencia'].toString()); //7

                            for (var plan in responses) {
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
                            auth.setValores(suma: response['Suma'].toString(), meta: response['paquete']['Monto_Paquete'].toString());
                            Navigator.pushNamed(context, '/payments', arguments: {'datos': datosPagos, 'datosPaquete': datosPaquete, 'planpagoList': planpagoList, 'idPaquete': int.parse(idViaje)});
                          },
                          child: Text('Realizar pago', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
}

//AQUI VAN LOS DIALOGS:
// DIALOG PARA INICIAR SESION O CREAR CUENTA
class PDialog extends StatelessWidget {
  const PDialog({super.key});
  @override
  Widget build(BuildContext context) {
    return kIsWeb
      ? Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 40, width: 40))],
            ),
            Spacer(),
            Image.asset('assets/images/gtw.png', height: 90),
            SizedBox(height: 60),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: <Widget>[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: const Color(0xFFF5822F),
                      backgroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 6,
                    ),
                    onPressed: () {
                      Navigator.pushNamed((context.mounted) ? context : context, '/session');
                    },
                    child: Text('Iniciar sesión', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: const Color(0xFFF5822F),
                      backgroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 7,
                    ),
                    onPressed: () {
                      Navigator.pushNamed((context.mounted) ? context : context, '/registerer');
                    },
                    child: Text('Crear cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    )
      :Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 30, width: 30))],
            ),
            Spacer(),
            Image.asset('assets/images/gtw.png', height: 70),
            SizedBox(height: 40),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: <Widget>[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: const Color(0xFFF5822F),
                      backgroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 6,
                    ),
                    onPressed: () {
                      Navigator.pushNamed((context.mounted) ? context : context, '/session');
                    },
                    child: Text('Iniciar sesión', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: const Color(0xFFF5822F),
                      backgroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 7,
                    ),
                    onPressed: () {
                      Navigator.pushNamed((context.mounted) ? context : context, '/registerer');
                    },
                    child: Text('Crear cuenta', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }
}

class DetallesHotelDialog extends StatefulWidget {
  final List<String> datos;
  final List<Uint8List> imagenes;
  const DetallesHotelDialog({super.key, required this.datos, required this.imagenes});
  @override
  State<DetallesHotelDialog> createState() => _DetallesHotelDialog();
}

class _DetallesHotelDialog extends State<DetallesHotelDialog> {
  Uint8List? mapaBytes;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarMapa();
  }

  Future<void> cargarMapa() async {
    final coordenadas = widget.datos[1];
    final partes = coordenadas.split(',');

    final double latitud = double.parse(partes[0]);
    final double longitud = double.parse(partes[1]);

    const zoom = 16;
    const accessToken = 'pk.eyJ1IjoieWF5b2d0IiwiYSI6ImNtY2x6Y3Z2NjBoancya3Ewdzc1enYwNG8ifQ.PzjuygJRVwfMQkJ7yOnyTw';
    final mapaUrl = 'https://api.mapbox.com/styles/v1/mapbox/streets-v11/static/$longitud,$latitud,$zoom/600x400?access_token=$accessToken';

    try {
      final response = await http.get(Uri.parse(mapaUrl));
      if (response.statusCode == 200) {
        setState(() {
          mapaBytes = response.bodyBytes;
          cargando = false;
        });
      } else {
        debugPrint('Error Mapbox: ${response.statusCode}');
        setState(() {
          cargando = false;
        });
      }
    } catch (e) {
      debugPrint('Excepción al cargar mapa: $e');
      setState(() {
        cargando = false;
      });
    }
  }

  void mostrarCarrusel(BuildContext context) {
    PageController pageController = PageController();
    int currentPage = 0;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: pageController,
                    itemCount: widget.imagenes.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Center(
                        child: InteractiveViewer(child: Image.memory(widget.imagenes[index], fit: BoxFit.contain)),
                      );
                    },
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white, size: 30),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  // Flecha izquierda
                  if (currentPage > 0)
                    Positioned(
                      left: 10,
                      top: MediaQuery.of(context).size.height / 2 - 30,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () {
                          if (currentPage > 0) {
                            pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
                          }
                        },
                      ),
                    ),
                  // Flecha derecha
                  if (currentPage < widget.imagenes.length - 1)
                    Positioned(
                      right: 10,
                      top: MediaQuery.of(context).size.height / 2 - 30,
                      child: IconButton(
                        icon: Icon(Icons.arrow_forward_ios, color: Colors.white),
                        onPressed: () {
                          if (currentPage < widget.imagenes.length - 1) {
                            pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
                          }
                        },
                      ),
                    ),
                  // Dots
                  Positioned(
                    bottom: 30,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AnimatedSmoothIndicator(
                        activeIndex: currentPage,
                        count: widget.imagenes.length,
                        effect: ScrollingDotsEffect(activeDotColor: Colors.white, dotColor: Colors.white54, dotHeight: 8, dotWidth: 8),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/cancelar.png', height: 30, width: 30))],
            ),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GestureDetector(
                    onTap: () => mostrarCarrusel(context),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 200,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Image.memory(widget.imagenes[0], height: double.infinity, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              flex: 1,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image.memory(widget.imagenes.length > 1 ? widget.imagenes[1] : widget.imagenes[0], fit: BoxFit.cover, width: double.infinity),
                                  ),
                                  const SizedBox(height: 4),
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Image.memory(widget.imagenes.length > 2 ? widget.imagenes[2] : widget.imagenes[0], fit: BoxFit.cover, width: double.infinity, height: double.infinity),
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
                                                Text('${widget.imagenes.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                                              ],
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
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    widget.datos[0],
                    style: TextStyle(color: Color(0XFF000000), fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Explora la zona',
                    style: TextStyle(color: Color(0XFF000000), fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    // Puedes ajustar el ancho si quieres
                    // width: 250,
                    height: 250,
                    child: GestureDetector(
                      onTap: () {},
                      child: Card(
                        elevation: 4,
                        color: Color(0XFFEFEAE4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                              child: mapaBytes != null ? Image.memory(mapaBytes!, height: 140, fit: BoxFit.cover) : SizedBox(height: 140, child: Center(child: Text('Error al cargar el mapa'))),
                            ),
                            // Espacio entre imagen y texto
                            SizedBox(height: 8),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(widget.datos[3], style: TextStyle(fontSize: 13.5)),
                            ),
                            SizedBox(height: 8),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero, // Quita el espacio interno
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap, // reduce el área táctil
                                  minimumSize: Size.zero, // elimina el tamaño mínimo
                                  visualDensity: VisualDensity.compact, // más compacto
                                  //splashFactory: NoSplash.splashFactory, // sin splash
                                ),
                                onPressed: () async {
                                  MapsLauncher.launchQuery(widget.datos[1]);
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text('Ver el mapa', style: TextStyle(color: Color(0XFF014C82))),
                                    SizedBox(width: 4),
                                    Icon(Icons.arrow_forward_ios, size: 16, color: Color(0XFF014C82)),
                                  ],
                                ),
                              ),
                            ),
                            //SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

//
class CargarDetallesHotel extends StatefulWidget {
  final List<String> datos;
  final int idHotel;
  const CargarDetallesHotel({super.key, required this.datos, required this.idHotel});
  @override
  State<CargarDetallesHotel> createState() => _CargarDetallesHotel();
}

class _CargarDetallesHotel extends State<CargarDetallesHotel> {
  bool isLoading = false;
  List<Uint8List> todosImagenes = [];

  @override
  void initState() {
    super.initState();
    cargarImagenes();
  }

  Future<void> cargarImagenes() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    setState(() {
      isLoading = true;
    });

    try {
      final idImagenes = await IdImagenesHotel().idimageneshotel(auth.token, widget.idHotel);

      for (var index in idImagenes) {
        Uint8List imagenBytes = await ImagenesHotel().imageneshotel(auth.token, index);
        if (kDebugMode) {
          print('Imagen cargada: ${imagenBytes.length} bytes');
        }
        todosImagenes.add(imagenBytes);
      }
      if (mounted) {
        setState(() {
          this.todosImagenes = todosImagenes;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        Future.microtask(() {
          if (mounted) {
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (context) => DetallesHotelDialog(datos: widget.datos, imagenes: todosImagenes),
            );
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0XFFFF8027), width: 1.5),
        ),
        child: Column(children: [Center(child: Lottie.asset('assets/images/hospedaje.json', height: 600))]),
      ),
    );
  }
}
//

class DTerminosYAviso extends StatelessWidget {
  final dynamic tyA;
  const DTerminosYAviso({super.key, this.tyA});
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5822F), borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [GestureDetector(onTap: () => Navigator.of(context).pop(), child: Image.asset('assets/images/tachew.png', height: 30, width: 30))],
            ),
            SizedBox(
              height: 500,
              child: SingleChildScrollView(
                child: Html(
                  data: tyA['DocumentoHtml'],
                  style: {
                    "body": Style(color: Colors.white, fontSize: FontSize.medium),
                    "h1": Style(color: Colors.white),
                    "h2": Style(color: Colors.white),
                    "p": Style(color: Colors.white),
                    "ul": Style(color: Colors.white),
                    "li": Style(color: Colors.white),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CerrarSesionDialog extends StatefulWidget {
  const CerrarSesionDialog({super.key});

  @override
  State<CerrarSesionDialog> createState() => _CerrarSesionDialogState();
}

class _CerrarSesionDialogState extends State<CerrarSesionDialog> {
  String? _botonSeleccionado;
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return kIsWeb
      ?Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('¿Seguro que deseas cerrar sesión?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 50),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: <Widget>[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: _botonSeleccionado == 'si' ? Colors.white : Colors.black,
                      backgroundColor: _botonSeleccionado == 'si' ? Colors.orange : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 6,
                    ),
                    onPressed: () async {
                      if (_isNavigating) return;
                      setState(() => _isNavigating = true);
                      try {
                        final response = await LogoutApi().logout(auth.token);
                        print(response);
                        auth.logout();
                        auth.deleteBilletera();
                        setState(() {
                          _botonSeleccionado = 'si';
                        });
                        Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                      } finally {
                        if (mounted) {
                          setState(() => _isNavigating = false);
                        }
                      }
                    },
                    child: const Text('Si', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: _botonSeleccionado == 'no' ? Colors.white : Colors.black,
                      backgroundColor: _botonSeleccionado == 'no' ? Colors.orange : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 7,
                    ),
                    onPressed: () {
                      setState(() {
                        _botonSeleccionado = 'no';
                      });
                      Navigator.pop(context);
                    },
                    child: Text('No', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
      :Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('¿Seguro que deseas cerrar sesión?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 50),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: <Widget>[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: _botonSeleccionado == 'si' ? Colors.white : Colors.black,
                      backgroundColor: _botonSeleccionado == 'si' ? Colors.orange : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 6,
                    ),
                    onPressed: () async {
                      if (_isNavigating) return;
                      setState(() => _isNavigating = true);
                      try {
                        final response = await LogoutApi().logout(auth.token);
                        print(response);
                        auth.logout();
                        auth.deleteBilletera();
                        setState(() {
                          _botonSeleccionado = 'si';
                        });
                        Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
                      } finally {
                        if (mounted) {
                          setState(() => _isNavigating = false);
                        }
                      }
                    },
                    child: const Text('Si', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: _botonSeleccionado == 'no' ? Colors.white : Colors.black,
                      backgroundColor: _botonSeleccionado == 'no' ? Colors.orange : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      shadowColor: Colors.black26,
                      elevation: 7,
                    ),
                    onPressed: () {
                      setState(() {
                        _botonSeleccionado = 'no';
                      });
                      Navigator.pop(context);
                    },
                    child: Text('No', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
