import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6IkFsdmFybyIsIkFQYXRlcm5vIjoiVGwiLCJVc2VyTmFtZSI6ImFsdmFyb0B0bC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6ImFsdmFyb0B0bC5jb20iLCJVc2VySWQiOiI0NzM2Y2FhOS04YjQ5LTQ5YjctYTE5Mi1jZWI3NjY3YmY0NjIiLCJuYmYiOjE3NDk3NjAyMzUsImV4cCI6MjA2NTMzNjIzNSwiaWF0IjoxNzQ5NzYwMjM1LCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.cztJdqsY1mjKN8VWsOejX0huY0vHpzrneiBssbe1MVg';
  String _usuario = 'Invitado';
  List<List<String>> _viajesActivos = [];
  bool _isUSD = true;
  bool _isFavorito = false;
  bool _isPhoneNumber = false;
  int _idRegion = 1;
  String _fotoPerfil = '';
  String _fotoPerfilRS = '';
  String _extension = '';
  String _userID = '';
  String _email = '';
  String _deviceToken = '';
  List<dynamic> _invitacionesPendientes = [];
  List<List<String>> _listaInvitados = [];
  int _billetera = 0;
  int _viajesVencidos = 0;
  int _viajesFinalizados = 0;
  String _suma = '';
  String _meta = '';
  int _favoritos = 0;
  bool _isPayment = false;


  bool get isLoggedIn => _isLoggedIn;
  String get token => _token;
  String get usuario => _usuario;
  bool get isUSD => _isUSD;
  List<List<String>> get viajesActivos => _viajesActivos;
  bool get isFavorito => _isFavorito;
  bool get isPhoneNumber => _isPhoneNumber;
  int get idRegion => _idRegion;
  String get fotoPerfil => _fotoPerfil;
  String get fotoPerfilRS => _fotoPerfilRS;
  String get extension => _extension;
  String get userID => _userID;
  String get email => _email;
  String get deviceToken => _deviceToken;
  List<dynamic> get invitacionesPendientes => _invitacionesPendientes;
  List<List<String>> get listaInvitados => _listaInvitados;
  int get billetera => _billetera;
  int get viajesVencidos => _viajesVencidos;
  int get viajesFinalizados => _viajesFinalizados;
  String get suma => _suma;
  String get meta => _meta;
  int get favoritos => _favoritos;
  bool get isPayment => _isPayment;


  void login({required String token, required String usuario, required List<List<String>> viajesActivos, required String email, required List<List<String>> invitaciones }) async{
    _isLoggedIn = true;
    _token = token;
    _usuario = usuario;
    _viajesActivos = viajesActivos;
    _email = email;
    _invitacionesPendientes = invitaciones;
    String viajesJson = jsonEncode(viajesActivos);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('token', token);
    await prefs.setString('usuario', usuario);
    await prefs.setString('email', email);
    await prefs.setString('viajesActivos', viajesJson);
    notifyListeners();
  }

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    final bool logged = prefs.getBool('isLoggedIn') ?? false;

    if (logged) {
      _isLoggedIn = true;
      _token = prefs.getString('token') ?? '';
      _usuario = prefs.getString('usuario') ?? '';
      _email = prefs.getString('email') ?? '';
      _billetera = prefs.getInt('billetera') ?? 0;
      _viajesFinalizados = prefs.getInt('viajesFinalizados') ?? 0;
      _viajesVencidos = prefs.getInt('viajesVencidos') ?? 0;
      _favoritos = prefs.getInt('favoritos') ?? 0;
      _isPhoneNumber = prefs.getBool('isPhoneNumber') ?? false;
      _extension = prefs.getString('extension') ?? '';
      _fotoPerfil = prefs.getString('fotoPerfil') ?? '';
      _userID = prefs.getString('userID') ?? '';
      _fotoPerfilRS = prefs.getString('fotoPerfilRS') ?? '';
      String? viajesJson = prefs.getString('viajesActivos');

      if (viajesJson != null) {
        List<dynamic> decoded = jsonDecode(viajesJson);
        _viajesActivos = decoded
            .map<List<String>>((item) => List<String>.from(item))
            .toList();
      } else {
        _viajesActivos = [];
      }


    }

    notifyListeners();
  }

  void logout() async{
    _isLoggedIn = false;
    _token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6IkFsdmFybyIsIkFQYXRlcm5vIjoiVGwiLCJVc2VyTmFtZSI6ImFsdmFyb0B0bC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6ImFsdmFyb0B0bC5jb20iLCJVc2VySWQiOiI0NzM2Y2FhOS04YjQ5LTQ5YjctYTE5Mi1jZWI3NjY3YmY0NjIiLCJuYmYiOjE3NDk3NjAyMzUsImV4cCI6MjA2NTMzNjIzNSwiaWF0IjoxNzQ5NzYwMjM1LCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.cztJdqsY1mjKN8VWsOejX0huY0vHpzrneiBssbe1MVg';
    _usuario = 'invitado';
    _viajesActivos = [];
    _email = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  void setUSD(bool value) {
    _isUSD = value;
    notifyListeners();
  }

  void setFavorito(bool value) {
    _isFavorito = value;
    notifyListeners();
  }

  void setPhoneNumber(bool value) async{
    _isPhoneNumber = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPhoneNumber', isPhoneNumber);
    notifyListeners();
  }

  void setIdRegion(int value) {
    _idRegion = value;
    notifyListeners();
  }

  void deleteIdRegion(int value) {
    _idRegion = 1;
    notifyListeners();
  }

  void setViajesActivos(List<List<String>> value) async{
    _viajesActivos = value;
    String viajesJson = jsonEncode(viajesActivos);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('viajesActivos', viajesJson);
    notifyListeners();
  }
  void setViajesVencidos(int value) async{
    _viajesVencidos = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('viajesVencidos', viajesVencidos);
    notifyListeners();
  }
  void setViajesFinzalizados(int value)async {
    _viajesFinalizados = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('viajesFinalizados', viajesFinalizados);
    notifyListeners();
  }

  void setFotoPerfil({required String fotoPerfil, required String extension, required String userID}) async{
    _fotoPerfil = fotoPerfil;
    _extension = extension;
    _userID = userID;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fotoPerfil', fotoPerfil);
    await prefs.setString('extension', extension);
    await prefs.setString('userID', userID);
    notifyListeners();
  }

  void setFotoPerfilRS({required String fotoPerfilRS}) async{
    _fotoPerfilRS = fotoPerfilRS;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fotoPerfilRS', fotoPerfilRS);
    notifyListeners();
  }

  void setInvitacionesPendientes(List<dynamic> value){
    _invitacionesPendientes = value;
    notifyListeners();
  }

  void setListaInvitados(List<List<String>> value){
    _listaInvitados = value;
    notifyListeners();
  }

  void setDeviceToken(String value){
    _deviceToken = value;
    notifyListeners();
  }
  void setBilletera(int value) async{
    _billetera = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('billetera', billetera);
    notifyListeners();
  }
  void deleteBilletera(){
    _billetera = 0;
    notifyListeners();
  }
  void setValores({required String suma, required String meta}){
    _suma = suma;
    _meta = meta;
    notifyListeners();
  }

  void setFavoritos(int value)async{
    _favoritos = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('favoritos', favoritos);
    notifyListeners();
  }

  void setisPayment(bool value) async{
    _isPayment = value;
    notifyListeners();
  }
}