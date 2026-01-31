import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'popups.dart';
import 'package:image_picker/image_picker.dart';
import 'package:country_picker/country_picker.dart';
import 'package:provider/provider.dart';
import 'apis_conecction.dart';
import 'auth_provider.dart';
import 'dart:io' as io show File;
import 'package:universal_html/html.dart' as html;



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

class PerfilCliente extends StatefulWidget {
  const PerfilCliente({super.key});

  @override
  State<PerfilCliente> createState() => _PerfilCliente();
}

class _PerfilCliente extends State<PerfilCliente> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeEmailController = TextEditingController();
  final _codePhoneController = TextEditingController();
  dynamic _image;
  Country selectedCountry = Country.parse('MX');
  bool isEditingPhone = false;
  bool isEditingAddPhone = false;
  bool isEditingEmail = false;
  bool isEmailValid = false;
  bool isPhoneValid = false;
  bool isCodeEmailValid = false;
  bool isCodePhoneValid = false;
  bool ocultarTexto = true;
  bool ocultarTextodos = true;
  List<String> lista = [];
  late String correoOriginal;
  String cambioBoton = '';
  String verificado = '';
  bool _isEditingnombre = false;
  bool _isEditingcorreo = false;
  bool _isEditingnumero = false;
  String url = 'https://service.grantour.app/api/user/photo/'; //PROD
  //String url = 'https://dev_service.grantour.app/api/user/photo/'; //DEV
  /*
  Future<void> _pickImage() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
      final response = await CargarImagen().cargarimagen(auth.token, _image!);
      print(response);
    }
  }
  */

  Future<void> _pickImage() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);

    if (obtenerFoto.isEmpty) {
      if (kIsWeb) {
        _pickImageWeb((selectedFile) async {
          setState(() {
            _image = selectedFile;
          });

          try {
            final response = await CargarImagen().cargarimagen(auth.token, selectedFile);
            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);
            print(obtenerFoto);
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
            auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
            print('✅ Imagen subida correctamente: $response');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida correctamente')));
          } catch (e) {
            print('❌ Error al subir imagen: $e');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
          }
        });

        /*
        final uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.click();

        uploadInput.onChange.listen((event) async {
          final html.File? selectedFile = uploadInput.files?.first;

          if (selectedFile != null) {
            setState(() {
              _image = selectedFile;
            });
            try {
              final response = await CargarImagen().cargarimagen(auth.token, selectedFile);
              print('✅ Imagen subida correctamente: $response');
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida correctamente')));
            } catch (e) {
              print('❌ Error al subir imagen: $e');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
            }
          }
        });
        */
         */
      } else {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery);

        if (picked != null) {
          setState(() {
            _image = io.File(picked.path);
          });
          final io.File imageFile = io.File(picked.path);

          try {
            final response = await CargarImagen().cargarimagen(auth.token, imageFile);
            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);
            print(obtenerFoto);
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
            auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
            print('✅ Imagen subida correctamente: $response');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Imagen subida correctamente $response')));
          } catch (e) {
            print('❌ Error al subir imagen: $e');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
          }
        }
      }
    } else {
      if (kIsWeb) {
        _pickImageWeb((selectedFile) async {
          setState(() {
            _image = selectedFile;
          });
          try {
            final response = await ActualizarImagen().actualizarimagen(auth.token, selectedFile);
            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);
            print(obtenerFoto);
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
            /*
            print(id);
            print(ext);
            print(nombre);
            */
            auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
            print('✅ Imagen subida correctamente: $response');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida correctamente')));
          } catch (e) {
            //print('❌ Error al subir imagen: $e');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
          }
        });
        /*
        final uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.click();

        uploadInput.onChange.listen((event) async {
          final html.File? selectedFile = uploadInput.files?.first;

          if (selectedFile != null) {
            setState(() {
              _image = selectedFile;
            });
            try {
              final response = await ActualizarImagen().actualizarimagen(auth.token, selectedFile);
              final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);
              print(obtenerFoto);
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
              print(id);
              print(ext);
              print(nombre);
              auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
              print('✅ Imagen subida correctamente: $response');
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida correctamente')));
            } catch (e) {
              print('❌ Error al subir imagen: $e');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
            }
          }
        });
        */
         */
      } else {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery);

        if (picked != null) {
          setState(() {
            _image = io.File(picked.path);
          });
          final io.File imageFile = io.File(picked.path);

          try {
            final response = await ActualizarImagen().actualizarimagen(auth.token, imageFile);
            final obtenerFoto = await ObtenerFotoPerfil().obtenerfotoperfil(auth.token);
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
            print(ext);
            print(nombre);

            auth.setFotoPerfil(fotoPerfil: nombre, extension: ext, userID: id);
            print('✅ Imagen subida correctamente: $response');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida correctamente')));
          } catch (e) {
            //print('❌ Error al subir imagen: $e');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al subir imagen: $e')));
          }
        }
      }
    }
  }

  void _pickImageWeb(Function(dynamic) onSelected) {
    final uploadInput = html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((event) {
      final html.File? selectedFile = uploadInput.files?.first;
      if (selectedFile != null) {
        onSelected(selectedFile);
      }
    });
  }

  Widget _buildAvatarImage() {
    if (_image == null) {
      return Image.asset('assets/images/avatar.png', width: 100, height: 100);
    }
    if (kIsWeb) {
      if (_image is html.File) {
        return FutureBuilder<String>(
          future: _leerComoDataUrl(_image as html.File),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
              return //ClipOval(child: Image.network(snapshot.data!, fit: BoxFit.cover, width: 100, height: 100));
                  CircleAvatar(radius: 10 / 2, backgroundImage: NetworkImage(snapshot.data!), backgroundColor: Colors.transparent);
            } else {
              return const CircularProgressIndicator();
            }
          },
        );
      } else {
        return const Icon(Icons.person, size: 80);
      }
    } else {
      if (_image is io.File) {
        return ClipOval(child: Image.file(_image as io.File, fit: BoxFit.cover, width: 100, height: 100));
      } else {
        return const Icon(Icons.person, size: 80);
      }
    }
  }

  Future<String> _leerComoDataUrl(html.File file) async {
    final reader = html.FileReader();
    final completer = Completer<String>();
    reader.readAsDataUrl(file);
    reader.onLoadEnd.listen((_) {
      completer.complete(reader.result as String);
    });
    return completer.future;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final Map args = ModalRoute.of(context)!.settings.arguments as Map;
      lista = args['info'];
      _nombreController.text = lista[1];

      if (lista[2] != '') {
        _emailController.text = lista[2];
        correoOriginal = lista[2];
      } else {
        correoOriginal = '';
      }

      if (lista[3] != '') {
        _phoneController.text = lista[3];
      }
      setState(() {});
    });
  }

  bool correoCambio() {
    return _emailController.text != correoOriginal;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Row(
          children: [
            Text(
              'Mi Perfil',
              style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.w700, fontSize: 25),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 20, right: 20, top: 15),
        child: Column(
          children: <Widget>[
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child:
                    (auth.fotoPerfilRS != '')
                        ? Image.network(auth.fotoPerfilRS)
                        : (auth.userID != '')
                        ? ImageFP(url: '$url${auth.userID}/${auth.fotoPerfil}/${auth.extension}',)//Image.network('https://service.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}', fit: BoxFit.cover, width: 100, height: 100)
                        : _buildAvatarImage(),
                  ),
                ),
                if(auth.fotoPerfilRS == '')
                Positioned(
                  bottom: 62.5,
                  right: -8,
                  child: IconButton(onPressed:_pickImage, icon: Image.asset('assets/images/cambiarfoto.png', width: 27, height: 27)),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('No. de Cliente', style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 16)),
            Text(lista[7], style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 30),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  TextField(
                    controller: _nombreController,
                    enabled: _isEditingnombre,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Nombre Completo',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      border: InputBorder.none,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    child: IconButton(
                      icon: _isEditingnombre ? Image.asset('assets/images/guardargreen.png', width: 60, height: 60) : Icon(Icons.edit, color: const Color(0XFF014C82)),
                      onPressed: () async {
                        if (_isEditingnombre) {
                          String firstName = '';
                          String secondName = '';
                          String lastName1 = '';
                          String lastName2 = '';
                          String fullName = _nombreController.text.trim();
                          //print("Nombre completo ingresado: $fullName");

                          Map<String, String> separarNombre(String fullName) {
                            fullName = fullName.trim().replaceAll(RegExp(r'\s+'), ' ');
                            List<String> parts = fullName.split(' ');

                            List<String> preposiciones = [
                              'de', 'del', 'de la', 'de los', 'de las', 'la', 'las', 'los'
                            ];

                            String firstName = '';
                            String secondName = '';
                            String lastName1 = '';
                            String lastName2 = '';

                            // Si no hay nada
                            if (parts.isEmpty) {
                              return {
                                'firstName': '',
                                'secondName': '',
                                'lastName1': '',
                                'lastName2': '',
                              };
                            }

                            // Si solo hay una palabra → es nombre
                            if (parts.length == 1) {
                              return {
                                'firstName': parts[0],
                                'secondName': '',
                                'lastName1': '',
                                'lastName2': '',
                              };
                            }

                            // Probable estructura general:
                            // Nombres ... ApellidoPaterno ApellidoMaterno
                            // Vamos a intentar detectar los apellidos al final

                            // --- Detectamos APELLIDO MATERNO (último apellido) ---
                            String posibleApellido2 = parts.last.toLowerCase();

                            // Sacamos el último elemento, es apellido materno
                            lastName2 = parts.removeLast();

                            // --- Detectamos si el apellido paterno es compuesto ---
                            // Ej: "de la cruz", "del toro", "de los santos"
                            List<String> reversed = parts.reversed.toList();

                            lastName1 = reversed[0]; // El elemento anterior al último

                            // ¿Hay una palabra antes que sea parte del apellido compuesto?
                            if (reversed.length > 1 && preposiciones.contains(reversed[1].toLowerCase())) {
                              lastName1 = '${reversed[1]} $lastName1';
                              parts.removeAt(parts.length - 2);
                            }

                            // Quitamos el apellido paterno ya identificada
                            parts.removeLast();

                            // Lo que queda son los nombres
                            if (parts.isNotEmpty) {
                              firstName = parts[0];

                              if (parts.length > 1) {
                                secondName = parts.sublist(1).join(' ');
                              }
                            }

                            return {
                              'firstName': firstName,
                              'secondName': secondName,
                              'lastName1': lastName1,
                              'lastName2': lastName2,
                            };
                          }
                          final resultado = separarNombre(_nombreController.text);

                          print("Nombre: ${resultado['firstName']}");
                          print("Segundo Nombre: ${resultado['secondName']}");
                          print("Apellido Paterno: ${resultado['lastName1']}");
                          print("Apellido Materno: ${resultado['lastName2']}");
                          firstName = resultado['firstName']!;
                          secondName = resultado['secondName']!;
                          lastName1 = resultado['lastName1']!;
                          lastName2 = resultado['lastName2']!;

                          String phone = _phoneController.text.trim();
                          String email = _emailController.text.trim();
                          final cambio = await ActualizarNombre().actualizarnombre(auth.token, lista[5], int.parse(lista[6]), firstName, secondName, lastName1, lastName2, email, phone);
                          print(cambio);
                          if (cambio is int) {
                          }else{
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar el nombre: $cambio')));
                          }
                        }
                        setState(() {
                          _isEditingnombre = !_isEditingnombre;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Stack(
                alignment: Alignment.centerRight,
                children: [
                  TextField(
                    controller: _emailController,
                    enabled: _isEditingcorreo,
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Correo Electrónico',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      border: InputBorder.none,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    child: IconButton(
                      icon: _isEditingcorreo ? Image.asset('assets/images/validargreen.png', width: 60, height: 60) : Icon(Icons.edit, color: const Color(0XFF014C82)),
                      onPressed: () async {
                        if (_isEditingcorreo) {
                          //showDialog(context: (context.mounted) ? context : context, builder: (context) => VerificarCodigo());
                          final response = await VerificacionEmail().verificacionemail(_emailController.text);
                          //print(response);
                          if (response == 1) {
                            showDialog(
                              context: (context.mounted) ? context : context,
                              barrierDismissible: false,
                              builder: (context) => CodigoVerificacionDialog(listado: [lista[5], lista[6], _emailController.text, _phoneController.text], opcion: '1'),
                            );
                          }
                        }
                        setState(() {
                          _isEditingcorreo = !_isEditingcorreo;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      (_isEditingnumero)
                          ? showCountryPicker(
                              context: context,
                              showPhoneCode: true,
                              favorite: ['MX'],
                              onSelect: (Country country) {
                                setState(() => selectedCountry = country);
                              },
                            )
                          : null;
                    },
                    child: Row(
                      children: [
                        Text(
                          '+${selectedCountry.phoneCode}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: (_isEditingnumero) ? Colors.black : Colors.grey[500]),
                        ),
                        Icon(Icons.arrow_drop_down, color: (_isEditingnumero) ? Colors.black : Colors.grey[500]),
                        VerticalDivider(width: 12, thickness: 1),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        TextField(
                          controller: _phoneController,
                          enabled: _isEditingnumero,
                          style: const TextStyle(fontSize: 16),
                          decoration: InputDecoration(
                            hintText: '-- ---------',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                            border: InputBorder.none,
                          ),
                        ),
                        Positioned(
                          right: 4,
                          child: IconButton(
                            icon: _isEditingnumero ? Image.asset('assets/images/validargreen.png', width: 60, height: 60) : Icon(Icons.edit, color: const Color(0XFF014C82)),
                            onPressed: () async {
                              if (_isEditingnumero) {
                                //showDialog(context: (context.mounted) ? context : context, builder: (context) => VerificarCodigo());
                                final response = await VerificacionCelular().verificacioncelular(auth.token, _phoneController.text);
                                //print(response);
                                if (response == 1) {
                                  showDialog(
                                    context: (context.mounted) ? context : context,
                                    barrierDismissible: false,
                                    builder: (context) => CodigoVerificacionDialog(listado: [lista[5], lista[6], _emailController.text, _phoneController.text], opcion: '2'),
                                  );
                                }
                              }
                              setState(() {
                                _isEditingnumero = !_isEditingnumero;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                    onPressed: () {
                      showDialog(context: context, builder: (context) => PopEliminarPerfil(idCliente: lista[7],));
                    },
                    child: Text(
                      'Eliminar Perfil', style: TextStyle(color: Color(0XFF6C6C6C)),
                    ))
              ],
            ),
            //if (!isEmailValid) buildEditableInput('nombre@correo.com', _emailController),
            //if (isEmailValid) buildCodesEmail(_codeEmailController),
            //SizedBox(height: 40),
            //buildAddNumber('_ _ _ _ _ _ _ _ _ _', _phoneController),
            //if (!isPhoneValid) buildNumber('_ _ _ _ _ _ _ _ _ _', _phoneController),
            //if (isPhoneValid) buildCodesPhone(_codePhoneController),
            /*
        SizedBox(height: 70),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Código de descuento',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Color(0XFF014C82)),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Se abonarán a tu viaje \$50 usd por cada pasajero que utilice tu código al contratar y pagar su primera mensualidad.',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.only(left: 30, right: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 4)],
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'GRANT5DESCU',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0XFF014C82)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0XFFFF8027),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () {},
                                child: Text(
                                  'Copiar',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Center(child: Text('Compartir')),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.facebook, color: Color(0XFF014C82), size: 30),
                      ),
                      SizedBox(width: 1),
                      IconButton(onPressed: () {}, icon: Image.asset('assets/images/instagramb.png', width: 30, height: 30)),
                    ],
                  ),
                ],
              ),
            ),
            */
          ],
        ),
      ),
    );
  }

  Widget buildEditableInput(String value, TextEditingController controller, {Widget? leading}) {
    return Column(
      children: <Widget>[
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: isEditingEmail,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: value,
                  prefixIcon: leading != null ? Padding(padding: EdgeInsets.all(12), child: leading) : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFFF8027),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                setState(() {
                  isEditingEmail = !isEditingEmail;
                });
                if (correoCambio()) {
                  if (kDebugMode) {
                    //print('El correo ha cambiado!');
                    //print(_emailController.text.trim());
                  }
                  String email = _emailController.text.trim();
                  final response = await VerificacionEmail().verificacionemail(email);
                  if (response == 1) {
                    setState(() {
                      if (!isEditingEmail) {
                        isEmailValid = !isEmailValid;
                      }
                    });
                  }
                } else {
                  if (kDebugMode) {
                    //print('El correo no ha cambiado.');
                  }
                }
              },
              child: Text((!isEditingEmail) ? 'Editar' : 'Verificar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        SizedBox(height: 10),
        if (isCodeEmailValid)
          Text(
            'Tu correo ha sido verificado',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        if (!isCodeEmailValid && ocultarTexto == false)
          Text(
            'Tu correo no se ha logrado verificar',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  Widget buildCodesEmail(TextEditingController controller, {Widget? leading}) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    //print(auth.token);
    bool isValidCode = _codeEmailController.text.length == 4;
    return Column(
      children: <Widget>[
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (_) => setState(() {}),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: '_ _ _ _',
                  prefixIcon: leading != null ? Padding(padding: EdgeInsets.all(12), child: leading) : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFFF8027),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: isValidCode
                  ? () async {
                      String email = _emailController.text.trim();
                      String code = _codeEmailController.text.trim();
                      String celular = _phoneController.text.trim();
                      final response = await VerificacionCodigoE().verificacioncodigoe(email, code);
                      if (kDebugMode) {
                        print(response);
                      }
                      if (response == true) {
                        final response2 = await ActualizarEmail().actualizaremail(auth.token, lista[5], int.parse(lista[6]), email, celular);
                        if (kDebugMode) {
                          print(response2);
                        }
                        if (response2 == 1) {
                          setState(() {
                            isEmailValid = !isEmailValid;
                            isCodeEmailValid = true;
                          });
                        } else {
                          setState(() {
                            isCodeEmailValid = !isCodeEmailValid;
                            ocultarTexto = false;
                          });
                        }
                      } else {
                        setState(() {
                          isCodeEmailValid = false;
                          ocultarTexto = false;
                        });
                      }
                    }
                  : null,
              child: Text('Validar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        SizedBox(height: 10),
        if (ocultarTexto == true)
          Text(
            'Enviamos un código a tu correo',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        if (!isCodeEmailValid && isValidCode && ocultarTexto == false)
          Text(
            'El código es incorrecto',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  /*
  //bool isValidCode = false;
  Widget buildAddNumber(String value, TextEditingController controller) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Row(
              children: <Widget>[
                InkWell(
                  onTap: () {
                    if (isEditingAddPhone) {
                      showCountryPicker(
                        context: context,
                        showPhoneCode: true,
                        favorite: ['MX'],
                        onSelect: (Country country) {
                          setState(() => selectedCountry = country);
                        },
                      );
                    }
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
                    controller: controller,
                    keyboardType: TextInputType.phone,
                    enabled: isEditingAddPhone,
                    onChanged: (value) {
                      setState(() {
                        isValidCode = value.length == 10;
                      });
                    },
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: value,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0XFFFF8027),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed:
              (!isEditingAddPhone || isValidCode)
                  ? () {
                    setState(() {
                      isEditingAddPhone = !isEditingAddPhone;
                    });
                    String phone = _phoneController.text.trim();
                  }
                  : null,
          child: Text((!isEditingAddPhone) ? 'Añadir' : 'Verificar', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
   */
  bool isValidCode = false;
  Widget buildNumber(String value, TextEditingController controller) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Column(
      children: <Widget>[
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Row(
                  children: <Widget>[
                    InkWell(
                      onTap: () {
                        if (isEditingPhone || isEditingAddPhone) {
                          showCountryPicker(
                            context: context,
                            showPhoneCode: true,
                            favorite: ['MX'],
                            onSelect: (Country country) {
                              setState(() => selectedCountry = country);
                            },
                          );
                        }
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
                        controller: controller,
                        keyboardType: TextInputType.phone,
                        enabled: (cambioBoton.contains('Editar')) ? isEditingPhone : isEditingAddPhone,
                        onChanged: (value) {
                          setState(() {
                            isValidCode = value.length == 10;
                          });
                        },
                        decoration: InputDecoration(border: InputBorder.none, hintText: value, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8),
            if (lista[3] == '')

              /// este debe ser false
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: (!isEditingAddPhone || isValidCode)
                    ? () async {
                        cambioBoton = '';
                        setState(() {
                          cambioBoton = 'Añadir';
                          isEditingAddPhone = !isEditingAddPhone;
                        });
                        if (isValidCode) {
                          String phone = _phoneController.text.trim();
                          //print(phone);
                          final response = await VerificacionCelular().verificacioncelular(auth.token, phone);
                          //print(response);
                          if (response == 1) {
                            setState(() {
                              if (!isEditingAddPhone) {
                                isPhoneValid = !isPhoneValid;
                              }
                            });
                          }
                        }
                      }
                    : null,
                child: Text((!isEditingAddPhone) ? 'Añadir' : 'Verificar', style: TextStyle(color: Colors.white)),
              ),
            if (lista[3] != '')
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0XFFFF8027),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: (!isEditingPhone || isValidCode)
                    ? () async {
                        cambioBoton = '';
                        setState(() {
                          cambioBoton = 'Editar';
                          isEditingPhone = !isEditingPhone;
                        });
                        if (isValidCode) {
                          String phone = _phoneController.text.trim();
                          //print(phone);
                          final response = await VerificacionCelular().verificacioncelular(auth.token, phone);
                          //print(response);
                          if (response == 1) {
                            setState(() {
                              if (!isEditingPhone) {
                                isPhoneValid = !isPhoneValid;
                              }
                            });
                          }
                        }
                      }
                    : null,
                child: Text((_phoneController.text.isNotEmpty) ? 'Editar' : 'Verificar', style: TextStyle(color: Colors.white)),
              ),
          ],
        ),
        SizedBox(height: 10),
        if (verificado == 'true')
          Text(
            'Tu número de teléfono ha sido verificado',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        if (verificado == 'false')
          Text(
            'Tu número de teléfono no se ha logrado verificar',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  Widget buildCodesPhone(TextEditingController controller, {Widget? leading}) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    bool isValidCode = _codePhoneController.text.length == 4;
    return Column(
      children: <Widget>[
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: (_) => setState(() {}),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: '_ _ _ _',
                  prefixIcon: leading != null ? Padding(padding: EdgeInsets.all(12), child: leading) : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0XFFFF8027),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: isValidCode
                  ? () async {
                      verificado = '';
                      String email = _emailController.text.trim();
                      String code = _codePhoneController.text.trim();
                      String celular = _phoneController.text.trim();
                      //print(code);
                      //print(celular);

                      final response = await VerificacionCodigoC().verificacioncodigoc(auth.token, celular, code);
                      //print(response);

                      if (response == true) {
                        final response2 = await ActualizarCelular().actualizarcelular(auth.token, lista[5], int.parse(lista[6]), email, celular);
                        //print(response2);
                        if (response2 == 1) {
                          setState(() {
                            isPhoneValid = !isPhoneValid;
                            isCodePhoneValid = true;
                            verificado = 'true';
                          });
                        } else {
                          setState(() {
                            isPhoneValid = !isPhoneValid;
                            isCodePhoneValid = false;
                            ocultarTextodos = false;
                            verificado = 'false';
                          });
                        }
                      } else {
                        setState(() {
                          isCodePhoneValid = false;
                          ocultarTextodos = false;
                          verificado = 'false';
                        });
                      }
                    }
                  : null,
              child: Text('Validar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        SizedBox(height: 10),
        if (ocultarTextodos == true)
          Text(
            'Enviamos un código a tu número de teléfono',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
        if (!isCodePhoneValid && isValidCode && ocultarTextodos == false)
          Text(
            'El código es incorrecto',
            style: TextStyle(color: Color(0XFF014C82), fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
