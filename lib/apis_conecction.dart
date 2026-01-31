import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' as io show File;
import 'custom_http_client.dart';
import 'file_reader.dart';
import 'dart:async';

final String baseUrl = "https://dev_service.grantour.app/api"; // DESARROLLO
//final String baseUrl = "https://service.grantour.app/api"; // PRODUCCION

List<dynamic> json = [];
Map<String, dynamic> json2 = {};
List<String> datos = [];
List<List<String>> respuestas = [];
Map<String, dynamic> respuesta = {};
var element;

class CategoriaPaquete {
  Future<List<dynamic>> categoriapaquete(String token) async {
    final url = Uri.parse('$baseUrl/Category/find');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['IdCategoriaPaquete'].toString());
        datos.add(element['Nombre']);
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ObtenerRegion {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  int categoria = 0;
  var element;
  Future<dynamic> obtenerregion(String token, String pais) async {
    final url = Uri.parse('$baseUrl/Catalog/Region');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (var element in json) {
        if (element['Descripcion'].toString() == pais) {
          categoria = element['IdCatRegion'];
        }
      }
      return categoria;
      //return json;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class NuevoCategoriaPaquete {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  int categoria = 0;
  Future<int> categoriapaquete(String token, String continente) async {
    final url = Uri.parse('$baseUrl/Category/find');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        if (element['Nombre'] == continente) {
          categoria = element['IdCategoriaPaquete'];
        }
      }
      return categoria;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ClavePaquete {
  Future<List<dynamic>> clavepaquete(String token, int categoria, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      /*
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for(element in json){
        datos = [];
        datos.add(element['ClavePaquete'].toString());// 0 ClavePaquete
        datos.add(element['Nombre']); //1 Nombre
        datos.add(element['Dias'].toString()); //2 Dias
        datos.add(element['Noches'].toString()); //3 Noches
        datos.add(element['PrecioPublico'].toString()); //4 PrecioPublico
        datos.add(element['Moneda']['id_moneda'].toString()); //5 Moneda id_moneda
        datos.add(element['Moneda']['Clave']); //6 Moneda Clave
        datos.add(element['IdPaquete'].toString()); // 7 idPaquete

        respuestas.add(List.from(datos));
      }
      */
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosParaCambioPaquete {
  List<dynamic> json = [];
  List<String> datos = [];
  var element;
  Future<dynamic> datosparacambiopaquete(String token, int categoria, String clavePaquete, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
        if (element['ClavePaquete'].toString() == clavePaquete) {
          datos = [];
          datos.add(element['Dias'].toString()); //3 Dias
          datos.add(precioPublico.toString()); //5 PrecioPublico
        }
      }
      return datos;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ClavePaqueteFiltro {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  double montos = 0.0;
  int diass = 0;
  Future<dynamic> clavepaquetefiltro(String token, int categoria, String clavePaquete, String idCliente, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});

    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);

      final ppublic = await PrecioPublico().preciopublico(token, clavePaquete);

      montos = ppublic['PrecioPublico'];

      for (var index in json) {
        if (index['ClavePaquete'].toString() == clavePaquete) {
          diass = index['Dias'];
        }
      }
      int count = 0;
      for (element in json) {
        final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
        if (precioPublico['PrecioPublico'] >= montos && element['Dias'] >= diass && element['ClavePaquete'].toString() != clavePaquete) {
          if (count >= 10) break;
          datos = [];
          datos.add(categoria.toString()); // 0 ClavePaquete
          datos.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
          datos.add(element['Nombre']); //2 Nombre
          datos.add(element['Dias'].toString()); //3 Dias
          datos.add(element['Noches'].toString()); //4 Noches

          datos.add(precioPublico['PrecioPublico'].toString()); //5 PrecioPublico

          datos.add(element['Moneda']['id_moneda'].toString()); //6 Moneda id_moneda
          datos.add(element['Moneda']['Clave']); //7 Moneda Clave
          datos.add(element['IdPaquete'].toString()); // 8 idPaquete
          datos.add(element['Descripcion'].toString()); // 9 Descripcion
          datos.add(element['Internacional'].toString()); // 10 Internacional
          datos.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 11 Moneda Provedor id_moneda
          datos.add(element['MonedaPagoProveedor']['Clave'].toString()); // 12 Moneda Proveedor Clave
          datos.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 13 ID Objeto
          datos.add(element['TipoCambioPrevisto'].toString()); // 14 Cambio
          datos.add(idCliente); // 15 idCliente
          datos.add(precioPublico['PorcentajeDescuento'].toString()); // 16 IdPaquete
          respuestas.add(List.from(datos));
          count++;
        }
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ClaveActualizarFavoritos {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  double montos = 0.0;
  Future<dynamic> clavepaquetefiltro(String token, int categoria, String clavePaquete, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});

    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);

      final precioPublico = await PrecioPublico().preciopublico(token, clavePaquete);

      montos = precioPublico['PrecioPublico'];

      for (element in json) {
        if (element['ClavePaquete'].toString() == clavePaquete) {
          final destinos = await Destinos().destinos(token, element['IdPaquete']);
          String ciudades = destinos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
          List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
          List<String> unicos = elementos.toSet().toList();
          datos = [];
          datos.add(element['Nombre']); // 0 Nombre
          datos.add(element['Dias'].toString()); //1 Dias
          datos.add(element['Noches'].toString()); //2 Noches
          datos.add(montos.toString()); //3 PrecioPublico
          datos.add(element['Moneda']['Clave']); // 4 Moneda Clave
          datos.add(unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim()); // 5 Ciudades
          datos.add(element['IdPaquete'].toString()); // 6 idPaquete
          datos.add(element['ClavePaquete'].toString()); // 7 ClavePaquete
          datos.add(element['Moneda']['id_moneda'].toString()); //8 Moneda id_moneda
          datos.add(element['Descripcion'].toString()); // 9 Descripcion
          datos.add(element['Internacional'].toString()); // 10 Internacional
          datos.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 11 Moneda Provedor id_moneda
          datos.add(element['MonedaPagoProveedor']['Clave'].toString()); // 12 Moneda Proveedor Clave
          datos.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 13 ID Objeto
          datos.add(element['TipoCambioPrevisto'].toString()); // 14 Tipo CambioPrevisto
          datos.add(categoria.toString()); // 15 ClavePaquete

          //respuestas.add(List.from(datos));
        }
      }
      return datos;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

/*
class ClavePaqueteFiltro {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<dynamic> clavepaquetefiltro(String token, int categoria, String dias, String monto, String idCliente) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/1');

    final response = await http.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);


      for(element in json) {
        final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
        if (double.parse(precioPublico) >= double.parse(monto)) {
          datos = [];
          datos.add(categoria.toString()); // 0 ClavePaquete
          datos.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
          datos.add(element['Nombre']); //2 Nombre
          datos.add(element['Dias'].toString()); //3 Dias
          datos.add(element['Noches'].toString()); //4 Noches

          datos.add(precioPublico.toString()); //5 PrecioPublico

          datos.add(element['Moneda']['id_moneda'].toString()); //6 Moneda id_moneda
          datos.add(element['Moneda']['Clave']); //7 Moneda Clave
          datos.add(element['IdPaquete'].toString()); // 8 idPaquete
          datos.add(element['Descripcion'].toString()); // 9 Descripcion
          datos.add(element['Internacional'].toString()); // 10 Internacional
          datos.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 11 Moneda Provedor id_moneda
          datos.add(element['MonedaPagoProveedor']['Clave'].toString()); // 12 Moneda Proveedor Clave
          datos.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 13 ID Objeto
          datos.add(element['TipoCambioPrevisto'].toString()); // 14 Cambio
          datos.add(idCliente); // 15 idCliente
          respuestas.add(List.from(datos));
        }
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

*/

class TipoViajeTop {
  Future<List<dynamic>> tipoviajetop(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/TipoViaje');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class TopCategorias {
  Future<List<dynamic>> topcategorias(String token, int idTipoPaquete, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/TipoPaquete/$idTipoPaquete/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DetallePaquete {
  Map<String, dynamic> json2 = {};
  Map<String, dynamic> respuesta = {};
  Future<Map<String, dynamic>> detallepaquete(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/PackageDetail/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2.clear();
      respuesta.clear();
      json2 = jsonDecode(response.body);
      if (json2.containsKey('Incluye') && json2['Incluye'] is String) {
        respuesta['Incluye'] = json2['Incluye'];
      }

      if (json2.containsKey('NoIncluye') && json2['NoIncluye'] is String) {
        respuesta['NoIncluye'] = json2['NoIncluye'];
      }
      json2 = jsonDecode(response.body);
      if (json2.containsKey('Itinerario') && json2['Itinerario'] is String) {
        respuesta['Itinerario'] = json2['Itinerario'];
      }
      return respuesta;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ItinerarioPaquete {
  Map<String, dynamic> json2 = {};
  Map<String, dynamic> respuesta = {};
  Future<Map<String, dynamic>> itinerariopaquete(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/PackageDetail/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2.clear();
      json2 = jsonDecode(response.body);
      if (json2.containsKey('Itinerario') && json2['Itinerario'] is String) {
        respuesta['Itinerario'] = json2['Itinerario'];
      }
      return respuesta;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class IncluyePaquete {
  Map<String, dynamic> json2 = {};
  Map<String, dynamic> respuesta = {};
  Future<Map<String, dynamic>> incluyepaquete(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/PackageDetail/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2.clear();
      json2 = jsonDecode(response.body);
      if (json2.containsKey('Incluye') && json2['Incluye'] is String) {
        respuesta['Incluye'] = json2['Incluye'];
      }
      return respuesta;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class Destinos {
  Future<List<dynamic>> destinos(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Package/Destination/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Nombre'].trim());
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DestinosCompletos {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<List<String>>> destinoscompletos(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Package/Destination/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Pais']['Nombre'].trim());
        datos.add(element['Nombre'].trim());
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FiltroDias {
  Future<List<dynamic>> filtrodias(String token, int idCategoria, int anio, int mes) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/fechaSalida/$idCategoria/$anio/$mes');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class Calendario {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<List<String>>> calendario(String token, String idClavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TravelDate/Disponibilidad/$idClavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        //DateTime fecha = DateTime.parse(element['FechaSalida']);
        //String fechaFormateada = DateFormat('d MMM', 'es_ES').format(fecha);
        //datos.add(fechaFormateada);
        datos.add(element['FechaSalida']); // 0 FechaSalida
        datos.add(element['IdObjeto'].toString()); //1 IdObjeto
        datos.add(element['Disponibilidad'].toString()); //2 Disponibilidad Lugares
        datos.add(element['IncluyeVuelo'].toString()); //3 IncluyeVuelo
        datos.add(element['Personas'].toString()); //4 Lugares
        datos.add(element['Precio'].toString()); //5 Precio
        datos.add(element['TotalDisponibilidad'].toString()); //6 Total de Lugares por Paquete
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CalendarioInfoViaje {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<List<String>>> calendarioinfo(String token, String idClavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TravelDate/Disponibilidad/$idClavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['FechaSalida']); // 0 FechaSalida
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CalendarioCoti {
  Future<List<List<String>>> calendario(String token, String idClavePaquete, String fecha) async {
    final url = Uri.parse('$baseUrl/Package/TravelDate/Disponibilidad/$idClavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      //print('Respuesta desde el API: $fecha');
      for (element in json) {
        String fechaSalida = element['FechaSalida'];
        if (fechaSalida.startsWith(fecha)) {
          datos = [];
          datos.add(fechaSalida); // 0 FechaSalida
          datos.add(element['IdObjeto'].toString()); // 1 IdObjeto
          datos.add(element['Disponibilidad'].toString()); // 2 Disponibilidad Lugares
          datos.add(element['IncluyeVuelo'].toString()); // 3 IncluyeVuelo
          datos.add(element['Personas'].toString()); // 4 Lugares
          datos.add(element['Precio'].toString()); // 5 Precio
          datos.add(element['TotalDisponibilidad'].toString()); //6 Total de Lugares por Paquete
          respuestas.add(List.from(datos));
        }
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FechaPaquete {
  List<dynamic> json = [];
  String datos = '';
  var element;
  Future<String> fechapaquete(String token, String idClavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TravelDate/Disponibilidad/$idClavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      json = jsonDecode(response.body);
      int count = 0;
      for (element in json) {
        if (count == 1) break;
        datos = element['FechaSalida']; // 0 FechaSalida
        count++;
      }
      return datos;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class TipodeHabitaciones {
  Future<List<dynamic>> tipodehabitaciones(String token, clavePaquete, numeroPersonas) async {
    final url = Uri.parse('$baseUrl/Cotizacion/Hotel/Room/$clavePaquete/$numeroPersonas');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class TipodeHabitacionesPrueba {
  List<dynamic> json = [];
  Map<String, dynamic> json2 = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> respuesta = {};
  var element;
  Future<List<List<String>>> tipodehabitaciones(String token, clavePaquete, numeroPersonas) async {
    final url = Uri.parse('$baseUrl/Cotizacion/Hotel/Room/$clavePaquete/$numeroPersonas');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      final responses2 = await CostoHabitacion().costohabitacion(token, clavePaquete);
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        var acomodos = element['lHabitacionAcomodo'];
        if (acomodos != null && acomodos is List && acomodos.isNotEmpty) {
          for (var hab in acomodos) {
            List<String> descripciones = [];
            String idTipoHabitacion = hab['IdTipoHabiacion'].toString();
            descripciones.add(hab['Descripcion']);
            descripciones.add(idTipoHabitacion);
            descripciones.add(hab['Cantidad'].toString());
            var match = responses2.firstWhere((r) => r[1].toString() == idTipoHabitacion, orElse: () => ['', '', '0.0', '0.0']);
            if (match != null) {
              descripciones.add(match[2].toString());
            } else {
              descripciones.add("0.0");
            }
            respuestas.add(List.from(descripciones));
          }
        }
      }
      //return jsonDecode(response.body);
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CostoHabitacion {
  Future<List<dynamic>> costohabitacion(String token, clavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TipoPlaza/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Descripcion']); // 0 Nombre de la Habitacion
        datos.add(element['IdTipoPlaza'].toString()); //1 Cantidad por cada Habitacion
        datos.add(element['Precio'].toString()); //2 Precio
        datos.add(element['Suplemento'].toString()); // 3 Suplemento
        datos.add(element['IdObjeto'].toString()); // 4 IdObjeto
        datos.add(element['IdExtraPaqueteProveedor'].toString()); // 5 IdExtraPaquete
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CostoHabitacionMenores {
  Future<List<dynamic>> costohabitacionmenores(String token, clavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TipoPlaza/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Descripcion']); // 0 Nombre de la Habitacion
        datos.add(element['IdTipoPlaza'].toString()); //1 Cantidad por cada Habitacion
        datos.add(element['Precio'].toString()); //2 Precio
        datos.add(element['Suplemento'].toString()); // 3 Suplemento
        datos.add(element['IdObjeto'].toString()); // 4 IdObjeto
        datos.add(element['IdExtraPaqueteProveedor'].toString()); // 5 IdExtraPaquete
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CostoHabitacionInfantes {
  Future<List<dynamic>> costohabitacioninfantes(String token, clavePaquete) async {
    final url = Uri.parse('$baseUrl/Package/TipoPlaza/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Descripcion']); // 0 Nombre de la Habitacion
        datos.add(element['IdTipoPlaza'].toString()); //1 Cantidad por cada Habitacion
        datos.add(element['Precio'].toString()); //2 Precio
        datos.add(element['Suplemento'].toString()); // 3 Suplemento
        datos.add(element['IdObjeto'].toString()); // 4 IdObjeto
        datos.add(element['IdExtraPaqueteProveedor'].toString()); // 5 IdExtraPaquete
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FormasPago {
  Future<List<List<String>>> formaspago(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/PaymentType');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['IdCatTipoPago'].toString()); // 0 IdFormaPago
        datos.add(element['Nombre']); //1 Descripcion
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FormaAhorro {
  List<dynamic> json = [];
  Map<String, dynamic> json2 = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> respuesta = {};
  var element;
  Future<List<List<String>>> formaahorro(String token, String clavePaquete, double montoPaquete, String fechaSalida) async {
    final url = Uri.parse('$baseUrl/Cotizacion/MonthlyPayments');
    final body = jsonEncode({"ClavePaquete": clavePaquete, "MontoPaquete": montoPaquete, "FechaSalida": fechaSalida});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['FechaCorte'].toString()); // 0 IdFormaPago
        datos.add(element['NumeroPago'].toString()); //1 Descripcion
        datos.add(element['MontoMensualidad'].toString());
        datos.add(element['NombreMes'].toString());
        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FormaCredito {
  List<dynamic> json = [];
  Map<String, dynamic> json2 = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> respuesta = {};
  var element;
  Future<List<List<String>>> formacredito(String token, String clavePaquete, double montoPaquete, int idBanco, String fechaSalida) async {
    final url = Uri.parse('$baseUrl/Cotizacion/CreditCard');
    final body = jsonEncode({"ClavePaquete": clavePaquete, "IdBanco": idBanco, "MontoPaquete": montoPaquete, "FechaSalida": fechaSalida});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Mensualidad']['Cantidad'].toString()); // 0 IdFormaPago
        datos.add(element['PrecioFinal'].toString()); //1 Precio Final
        datos.add(element['IdBancoMensualidad'].toString()); //2
        datos.add(element['Mensualidad']['IdMensualidad'].toString()); //3
        datos.add(element['TasaGeneral'].toString()); // 4 Tasa Generak
        datos.add(element['SobreTasa'].toString()); // 5 SobreTasa
        datos.add(element['FechaPago'].toString()); // 6 FechaPago
        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ObtenerCIE {
  Future<int> obtenercie(String token, String fechaSalida) async {
    final url = Uri.parse('$baseUrl/Cotizacion/MonthlyPayments/Number/Hibrid/$fechaSalida');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class FormaHibrida {
  List<dynamic> json = [];
  Map<String, dynamic> json2 = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> respuesta = {};
  var element;
  Future<List<List<String>>> formahibrida(String token, String clavePaquete, double montoPaquete, String fechaSalida, int idBanco, int pagoCIE) async {
    final url = Uri.parse('$baseUrl/Cotizacion/Hibrid');
    final body = jsonEncode({"ClavePaquete": clavePaquete, "MontoPaquete": montoPaquete, "FechaSalida": fechaSalida, "IdBanco": idBanco, "PorCIE": 50, "PorTC": 50, "NumPagoCIE": pagoCIE});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        var acomodos = element['lPlanPago'];
        if (acomodos != null && acomodos is List && acomodos.isNotEmpty) {
          for (var pago in acomodos) {
            DateTime fecha = DateTime.parse(pago['FechaLimitePago']);
            String fechaLimite = DateFormat('dd MMM yyyy', 'es_ES').format(fecha);
            datos = [];
            datos.add(element['NumMenTC'].toString());
            datos.add(pago['CatTipoPago']['IdCatTipoPago'].toString());
            datos.add(pago['Monto'].toString());
            datos.add(fechaLimite);
            datos.add(element['IdBancoMensualidad'].toString());
            datos.add(pago['Pagado'].toString());
            respuestas.add(List.from(datos));
          }
        }
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class LoginApi {
  Future<Map<String, dynamic>> login(String username, String password, String deviceToken) async {
    final url = Uri.parse('$baseUrl/Login');
    final body = jsonEncode({'UserName': username, 'Password': password, 'DeviceToken': deviceToken});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class ObtenerViajesImpago {
  Map<String, dynamic> json = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  int conteo = 0;
  Future<dynamic> obtenerviajesimpago(String token) async {
    final url = Uri.parse('$baseUrl/Trip/All');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json = jsonDecode(response.body);
      for (element in json['Impagos'] ?? []) {
        datos = [];
        datos.add(element['paquete']['Nombre']); //index 0
        datos.add(element['paquete']['Fecha_Viaje']); //index 1
        datos.add(element['Movimiento']['Referencia']); //index 2
        //datos.add(element['Avance'].toString()); //index 3
        datos.add(element['Suma'].toString()); //index 3
        datos.add(element['paquete']['Monto_Paquete'].toString()); //index 4
        datos.add(element['Moneda']['Clave']); //index 5
        datos.add('Ver disponibilidad nuevamente'); //index 6
        datos.add(element['paquete']['Id_Paquete'].toString()); //index 7
        datos.add(element['paquete']['ClavePaquete']); //8
        datos.add('1'); //9
        respuestas.add(datos);
      }
      //return jsonDecode(response.body);
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ObtenerViajesFinalizados {
  Map<String, dynamic> json = {};
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  int conteo = 0;
  Future<dynamic> obtenerviajesfinalizados(String token) async {
    final url = Uri.parse('$baseUrl/Trip/All');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json = jsonDecode(response.body);
      for (element in json['Finalizados'] ?? []) {
        datos = [];
        datos.add(element['paquete']['Nombre']); //index 0
        datos.add(element['paquete']['Fecha_Viaje']); //index 1
        datos.add(element['Movimiento']['Referencia']); //index 2
        datos.add(element['paquete']['Numero_Personas'].toString()); //index 3
        datos.add(element['paquete']['Id_Paquete'].toString()); //index 4
        datos.add(element['paquete']['ClavePaquete']); //5
        /*
        //datos.add(element['Avance'].toString()); //index 3
        datos.add(element['Suma'].toString()); //index 3
        datos.add(element['paquete']['Monto_Paquete'].toString()); //index 4
        datos.add(element['Moneda']['Clave']); //index 5
        datos.add('Ver disponibilidad nuevamente'); //index 6
        datos.add('1'); //9
        */
        respuestas.add(datos);
      }
      //return jsonDecode(response.body);
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class LogoutApi {
  Future<dynamic> logout(String token) async {
    final url = Uri.parse('$baseUrl/Login/LogOut');
    final client = await CustomHttpClient.createClient();
    final response = await client.delete(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class LoginGoogle {
  Future<dynamic> logingoogle(String username, String imagen, String deviceToken) async {
    final url = Uri.parse('$baseUrl/Login/Social');
    final body = jsonEncode({'Usuario': username, 'TipoLogin': 3, 'UrlImagenRedSocial': imagen, 'DeviceToken': deviceToken});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class LoginApple {
  Future<dynamic> loginapple(String username, String imagen, String deviceToken) async {
    final url = Uri.parse('$baseUrl/Login/Social');
    final body = jsonEncode({'Usuario': username, 'TipoLogin': 3, 'UrlImagenRedSocial': imagen, 'DeviceToken': deviceToken});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class RegistroGoogle {
  Future<dynamic> registrogoogle(String nombre, String apellidoP, String apellidoM, String email) async {
    final url = Uri.parse('$baseUrl/Login/Social/Account/Client');
    final body = jsonEncode({'Nombre': nombre, 'ApellidoPaterno': apellidoP, 'ApellidoMaterno': apellidoM, 'Correo': email});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class RegistroApple {
  Future<dynamic> registroapple(String nombre, String apellidoP, String apellidoM, String email) async {
    final url = Uri.parse('$baseUrl/Login/Social/Account/Client');
    final body = jsonEncode({'Nombre': nombre, 'ApellidoPaterno': apellidoP, 'ApellidoMaterno': apellidoM, 'Correo': email});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class InformacionUsuario {
  Future<String> informacionusuario(String token) async {
    final url = Uri.parse('$baseUrl/User/Profile');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2 = jsonDecode(response.body);
      final apellido = '${json2['Nombres']} ${json2['ApellidoPaterno']}';
      return apellido;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class InformacionPantallaPerfil {
  Map<String, dynamic> json2 = {};
  List<String> datos = [];
  var element;
  Future<dynamic> informacionpantallaperfil(String token) async {
    final url = Uri.parse('$baseUrl/User/Profile');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2.clear();
      datos.clear();

      json2 = jsonDecode(response.body);
      final nomCompleto = '${json2['Nombres']} ${json2['ApellidoPaterno'] ?? ''} ${json2['ApellidoMaterno'] ?? ''}';

      datos.add(json2['Nombres']); //0
      datos.add(nomCompleto); //1
      datos.add(json2['Email'].toString()); //2
      datos.add(json2['Telefono_celular'].toString()); //3
      datos.add(json2['PhoneNumberConfirmed'].toString()); //4
      datos.add(json2['UserId'].toString()); //5
      datos.add(json2['Id_Cuenta'].toString()); //6
      datos.add(json2['IdCliente'].toString()); //7

      return datos;
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ActualizarNombre {
  Future<int> actualizarnombre(String token, String idUsuario, int idCliente, String nombre, String segundoNombre, String apellidoP, String apellidoM, String email, String celular) async {
    final url = Uri.parse('$baseUrl/User/Update/User/Client/$idUsuario/$idCliente');
    final body = jsonEncode({"Nombre": nombre, "SegundoNombre": segundoNombre, "ApellidoPaterno": apellidoP, "ApellidoMaterno": apellidoM, "Telefono": celular, "Email": email, "EditarCorreo": false});
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class VerificacionEmail {
  Future<dynamic> verificacionemail(String email) async {
    //DEjar dinamic cuando este en el 200 de 1 dato y otro en el 400
    final url = Uri.parse('$baseUrl/Login/Email/CodeVerifiaction');
    final body = jsonEncode({"EmailContacto": email});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': ''}, body: body);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is int) {
        return decoded;
      }
      //return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class VerificacionCodigoE {
  Future<bool> verificacioncodigoe(String email, String codigo) async {
    final url = Uri.parse('$baseUrl/Login/Email/CodeVerifiaction/validar');
    final body = jsonEncode({"EmailContacto": email, "CodigoValidacion": codigo});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': ''}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class VerificacionCelular {
  Future<int> verificacioncelular(String token, String telefono) async {
    final url = Uri.parse('$baseUrl/Login/Phone/CodeVerification');
    final body = jsonEncode({'Telefono': telefono});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class VerificacionCodigoC {
  Future<bool> verificacioncodigoc(String token, String telefono, String codigo) async {
    final url = Uri.parse('$baseUrl/Login/Phone/CodeVerifiaction/validar');
    final body = jsonEncode({"Telefono": telefono, "CodigoValidacion": codigo});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      bool rr = false;
      return rr;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ActualizarEmail {
  Future<int> actualizaremail(String token, String idUsuario, int idCliente, String email, String celular) async {
    final url = Uri.parse('$baseUrl/User/Update/User/Client/$idUsuario/$idCliente');
    final body = jsonEncode({"Telefono": celular, "Email": email, "EditarCorreo": true});
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ActualizarCelular {
  Future<int> actualizarcelular(String token, String idUsuario, int idCliente, String email, String celular) async {
    final url = Uri.parse('$baseUrl/User/Update/User/Client/$idUsuario/$idCliente');
    final body = jsonEncode({"Telefono": celular, "Email": email, "EditarCorreo": false});
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CrearCuenta {
  Future<Map<String, dynamic>> crearcuenta(String nombre, String apellidoP, String apellidoM, String email, String password) async {
    final url = Uri.parse('$baseUrl/Login/Account/Client');
    final body = jsonEncode({'Nombre': nombre, 'ApellidoPaterno': apellidoP, 'ApellidoMaterno': apellidoM, 'Correo': email, 'Password': password});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al hacer login: ${response.statusCode}');
    }
  }
}

class CargarImagen {
  Future<dynamic> cargarimagen(String token, dynamic imagen) async {
    final url = Uri.parse('$baseUrl/User/Profile-photo');
    final http.Client client = await CustomHttpClient.createClient();
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer ${token.trim()}';
    http.MultipartFile multipartFile;

    if (kIsWeb) {
      // 🌐 WEB
      final bytes = await readWebFileAsBytes(imagen);
      final mimeType =
          lookupMimeType(imagen.name) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: imagen.name,
        contentType: MediaType(mimeParts[0], mimeParts[1]),
      );
    } else {
      final io.File file = imagen as io.File;
      final mimeType =
          lookupMimeType(file.path) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: basename(file.path),
        contentType: MediaType(mimeParts[0], mimeParts[1]),
      );
    }

    request.files.add(multipartFile);

    final response = await client.send(request);

    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      print('📩 Error: $responseBody');
      throw Exception(
        'Error al cargar la imagen: ${response.statusCode}',
      );
    }
  }
}

/*
class CargarImagen {
  Future<dynamic> cargarimagen(String token, dynamic imagen) async {
    final url = Uri.parse('$baseUrl/User/Profile-photo');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer ${token.trim()}';

    http.MultipartFile multipartFile;

    if (kIsWeb) {
      final bytes = await readWebFileAsBytes(imagen);
      final mimeType = lookupMimeType(imagen.name) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = http.MultipartFile.fromBytes('file', bytes, filename: imagen.name, contentType: MediaType(mimeParts[0], mimeParts[1]));
    } else {
      final io.File file = imagen as io.File;
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = await http.MultipartFile.fromPath('file', file.path, filename: basename(file.path), contentType: MediaType(mimeParts[0], mimeParts[1]));
    }

    request.files.add(multipartFile);
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      print('📩 Error: $responseBody');
      throw Exception('Error al cargar la imagen: ${response.statusCode}');
    }
  }
}
*/

class ActualizarImagen {
  Future<dynamic> actualizarimagen(String token, dynamic imagen) async {
    final url = Uri.parse('$baseUrl/User/Update-Profile-photo');
    final http.Client client = await CustomHttpClient.createClient();
    final request = http.MultipartRequest('PUT', url);
    request.headers['Authorization'] = 'Bearer ${token.trim()}';

    http.MultipartFile multipartFile;

    if (kIsWeb) {
      final bytes = await readWebFileAsBytes(imagen);
      final mimeType = lookupMimeType(imagen.name) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = http.MultipartFile.fromBytes('file', bytes, filename: imagen.name, contentType: MediaType(mimeParts[0], mimeParts[1]));
    } else {
      final io.File file = imagen as io.File;
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      final mimeParts = mimeType.split('/');

      multipartFile = await http.MultipartFile.fromPath('file', file.path, filename: basename(file.path), contentType: MediaType(mimeParts[0], mimeParts[1]));
    }

    request.files.add(multipartFile);
    final response = await client.send(request);
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      print('📩 Error: $responseBody');
      throw Exception('Error al cargar la imagen: ${response.statusCode}');
    }
  }
}

class ObtenerFotoPerfil {
  Future<dynamic> obtenerfotoperfil(String token) async {
    final url = Uri.parse('$baseUrl/User/Profile/Detail');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('📩 Error: ${response.body}');
      throw Exception('Error al cargar la imagen: ${response.statusCode}');
    }
  }
}

class MostrarFotoPerfil {
  Future<dynamic> mostrarfotoperfil(String token, String idUsuario) async {
    final url = Uri.parse('$baseUrl/User/Profile/Detail/$idUsuario');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // Caso 1: Foto social
      if (data['UserFotoSocial'] != null && data['UserFotoSocial'].toString().isNotEmpty) {
        return data['UserFotoSocial'];
      }

      // Caso 2: Foto normal
      if (data['NombreFoto'] != null && data['NombreFoto'].toString().isNotEmpty) {
        return data['NombreFoto'];
      }

      return null;
    }  else {
      print('📩 Error: ${response.body}');
      throw Exception('Error al cargar la imagen: ${response.statusCode}');
    }
  }
}

class PreguntasFrecuentesA {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<List<String>>> preguntasfrecuentesa(String token) async {
    final url = Uri.parse('$baseUrl/Info/FAQ');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Pregunta'].toString());
        datos.add(element['Respuesta']);

        respuestas.add(List.from(datos));
      }
      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class TipodeCambio {
  Map<String, dynamic> json2 = {};
  String vamoAVer = '';
  Future<String> tipodecambio(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/TipoCambio/2');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json2.clear();
      datos.clear();
      respuestas.clear();
      json2 = jsonDecode(response.body);
      vamoAVer = '${json2['TipoCambio']}';
      return vamoAVer;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosCoti {
  Future<dynamic> datoscoti(
    String token,
    int idCliente,
    int idMoneda,
    String nombreViaje,
    String descripcion,
    double montoPaquete,
    int numeroPersonas,
    String clavePaquete,
    String fechaSalida,
    bool internacional,
    int monedaProvedor,
    double tipoCambio,
    List<Map<String, dynamic>> lSuplemento,
    int adultos,
    int menores,
    int infantes,
    double tasaGeneral,
    String idObjetoPaquete,
    double montoTotal,
    List<Map<String, dynamic>> lFormatoPago,
    int idRegion,
  ) async {
    final url = Uri.parse('$baseUrl/Cotizacion/Add/V2');
    final body = jsonEncode({
      "IdAgente": "fd5a460c-1272-4210-bc98-a056d9dc48b9",
      "IdCliente": idCliente, // 8
      "IdMoneda": idMoneda, // 2
      "NombrePaquete": nombreViaje, // Japón, El Camino del Samurái.
      "Descripcion": descripcion, //Japón, El Camino del Samurái.
      "MontoPaquete": montoPaquete, // 3171.81
      "NumeroPersona": numeroPersonas, // 2
      "ClavePaquete": clavePaquete, //30208
      "FechaSalida": fechaSalida, //026-01-11 00:00:00.000Z
      "Internacional": internacional, //true
      "IdMonedaProveedor": monedaProvedor, // 2
      "TipoCambioPrevisto": tipoCambio, //21.0
      "lSuplemento": lSuplemento, //[{IdObejeto: IDO364990, Cantidad: 2}, {IdObejeto: IDO364983, Cantidad: 1}]
      "Adultos": adultos, //2
      "Menores": menores, //0
      "Infantes": infantes, //0
      "TasaGeneral": tasaGeneral, //0.0
      "IdObjetoPaquete": idObjetoPaquete, //IDO31187
      "MontoTotal": montoTotal, // 3171.81
      "lFormatoPago": lFormatoPago, //[{IdCatTipoPago: 1, PorcentajePago: 100.0, NumeroPagos: 6, BancoFormatoPago: {IdBanco: 0, TasaGeneral: 0.0, SobreTasa: 0.0}}]
      "IdCatRegion": idRegion,
    });
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosContratacion {
  Future<dynamic> datosContratacion(String token, int idCotizacion) async {
    final url = Uri.parse('$baseUrl/Cotizacion/Finish/$idCotizacion/V2');
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}
/*
class TopDiez {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<String>> clavepaquete(String token, int categoria, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final response = await http.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['ClavePaquete'].toString()); // 0 ClavePaquete
        datos.add(element['Nombre']); //1 Nombre
        datos.add(element['Dias'].toString()); //2 Dias
        datos.add(element['Noches'].toString()); //3 Noches
        datos.add(element['PrecioPublico'].toString()); //4 PrecioPublico
        datos.add(element['Moneda']['id_moneda'].toString()); //5 Moneda id_moneda
        datos.add(element['Moneda']['Clave']); //6 Moneda Clave
        datos.add(element['IdPaquete'].toString()); // 7 idPaquete

        respuestas.add(List.from(datos));
      }
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}
*/

class TopDiezz {
  List<dynamic> json = [];
  List<String> datos = [];
  List<String> d = [];
  List<List<String>> respuestas = [];
  List<List<String>> r = [];
  var element;
  List<int> claves = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
  Future<dynamic> topdiez(String token, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Top/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);

      for (element in json) {
        datos = [];
        datos.add('0');
        datos.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
        datos.add(element['Nombre']); //2 Nombre
        datos.add(element['Dias'].toString()); //3 Dias
        datos.add(element['Noches'].toString()); //4 Noches
        final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
        datos.add(precioPublico['PrecioPublico'].toString()); //5 PrecioPublico
        datos.add(element['Moneda']['id_moneda'].toString()); //6 Moneda id_moneda
        datos.add(element['Moneda']['Clave']); //7 Moneda Clave
        datos.add(element['IdPaquete'].toString()); // 8 idPaquete
        datos.add(precioPublico['PorcentajeDescuento'].toString()); //9 Porcentaje de Descuento
        datos.add(element['Descripcion']); //10 Descripcion
        datos.add(element['Internacional'].toString()); // 11 Internacional
        datos.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
        datos.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
        datos.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
        datos.add(element['TipoCambioPrevisto'].toString()); // 15
        //datos.add(
        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ProvedorVuelo {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<List<String>> provedorvuelo(String token, String idClavePaquete) async {
    final url = Uri.parse('$baseUrl/Supplier/flight/$idClavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['ClavePaquete'].toString()); // 0 ClavePaquete
        datos.add(element['ClaveProveedor']); //1 Clave del Proveedor
        datos.add(element['proveedor']['IdProveedor'].toString()); //2 Id delProveedor
        datos.add(element['proveedor']['RazonSocial'].toString()); //3 Razon Social
        datos.add(element['proveedor']['Nombre'].toString()); //4 Nombre del Provedor

        //respuestas.add(List.from(datos));
      }
      return datos;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class InfoCompleta {
  Future<Map<String, dynamic>> info(String token) async {
    final url = Uri.parse('$baseUrl/Trip/All');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosHotel {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<dynamic> datoshotel(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Hotel/Package/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element["Hotel"]["IdHotel"].toString()); // 0
        datos.add(element["Hotel"]["Origen"]["Nombre"].trim()); // 1
        datos.add(element["Hotel"]["IdPlace"]); //2
        datos.add(element["Hotel"]["Nombre"]); //3
        datos.add(element["Hotel"]["Direccion"].toString()); //4
        datos.add(element["Hotel"]["Coordenadas"].toString()); //5
        datos.add(element["Hotel"]["Estrellas"].toString()); //6
        datos.add(element["Hotel"]["GoogleMapsUri"]); //7

        respuestas.add(List.from(datos));
      }
      //return respuestas;
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class IdImagenesHotel {
  Future<List<int>> idimageneshotel(String token, int idHotel) async {
    final url = Uri.parse('$baseUrl/Hotel/Images/$idHotel');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);

      final List<int> idImagenes = jsonList.map((item) => item['IdHotelImagen'] as int).toList();

      return idImagenes;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ImagenesHotel {
  Future<Uint8List> imageneshotel(String token, int idHotelImagen) async {
    final url = Uri.parse('$baseUrl/Hotel/Download/Image/$idHotelImagen');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return response.bodyBytes; // Imagen en formato binario
    } else {
      throw Exception('Error al traer la imagen: ${response.statusCode}');
    }
  }
}

class DatosComentarios {
  Future<List<dynamic>> datoscomentarios(String token, int clavePaquete) async {
    final url = Uri.parse('$baseUrl/Review/Paquete/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      /*
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['NombreCliente']); // 0 ClavePaquete
        datos.add(element['Calificacion']); //1 Clave del Proveedor
        final hotel = element["Hotel"];
        datos.add(hotel["IdHotel"].toString()); // 0
        datos.add(hotel["Origen"]["Nombre"].trim()); // 1
        datos.add(hotel["IdPlace"]); //2
        datos.add(hotel["Nombre"]); //3
        datos.add(hotel["Direccion"].toString()); //4
        datos.add(hotel["Coordenadas"].toString()); //5
        datos.add(hotel["Estrellas"].toString()); //6
        datos.add(hotel["GoogleMapsUri"]); //7

        respuestas.add(List.from(datos));
      }
      //return respuestas;
      */
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}
/*
api Package/Prices/{IdCatRegion}/{ClavePaquete}
class PreciosPaquetes {

}
*/

class RecuperarContrasena {
  Future<String> recuperarcontrasena(String token, String email) async {
    final url = Uri.parse('$baseUrl/User/get-password-email');
    final body = jsonEncode({"Correo": email});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class MandarContrasena {
  Future<dynamic> mandarcontrasena(String token, String password) async {
    final url = Uri.parse('$baseUrl/User/reset-password');
    final body = jsonEncode({"password": password});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ObtenerViajesSesion {
  Future<Map<String, dynamic>> obtenerviajessesion(String token) async {
    final url = Uri.parse('$baseUrl/Trip/All');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class PrecioPublico {
  Map<String, dynamic> json = {};
  late double datos;
  var element;
  Future<dynamic> preciopublico(String token, String clavePaquete) async {
    int idRegion = 1;
    final url = Uri.parse('$baseUrl/Package/Prices/$idRegion/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      /*
      json.clear();
      json = jsonDecode(response.body);
      datos = json['PrecioPublico'];
      return datos;
      */
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class MensualidadesPrecioPublico {
  Map<String, dynamic> json = {};
  late double datos;
  var element;
  Future<dynamic> mensualidadespreciopublico(String token, String clavePaquete, int idRegion) async {
    //int idRegions = 1;
    // Prod
    final url = Uri.parse('$baseUrl/Package/Prices/$idRegion/$clavePaquete');
    //Pruebas
    //final url = Uri.parse('$baseUrl/Package/Prices/$idRegions/$clavePaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      json = jsonDecode(response.body);
      datos = json['MensualidadTDC'];
      return datos;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class Pruebas {
  Future<List<dynamic>> pruebas(String token, int categoria, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['ClavePaquete'].toString()); // 0 ClavePaquete
        datos.add(element['Nombre']); //1 Nombre
        datos.add(element['Dias'].toString()); //2 Dias
        datos.add(element['Noches'].toString()); //3 Noches
        datos.add(element['PrecioPublico'].toString()); //4 PrecioPublico
        datos.add(element['Moneda']['id_moneda'].toString()); //5 Moneda id_moneda
        datos.add(element['Moneda']['Clave']); //6 Moneda Clave
        datos.add(element['IdPaquete'].toString()); // 7 idPaquete

        respuestas.add(List.from(datos));
      }

      return respuestas;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class TerminosYCondiciones {
  Future<dynamic> terminosycondiciones(String token) async {
    final url = Uri.parse('$baseUrl/Info/TyC');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class AvisoDePrivacidad {
  Future<dynamic> avisodeprivacidad(String token) async {
    final url = Uri.parse('$baseUrl/Info/AP');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ListaPagos {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<dynamic> listapagos(String token, int referencia) async {
    final url = Uri.parse('$baseUrl/Trip/Movimientos/$referencia/1/100');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Fecha'].toString()); // 0
        datos.add(element['monto'].toString()); // 1
        datos.add(element['tipoCambio'].toString()); //2

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class ListaMovimientos {
  List<dynamic> json = [];
  List<String> datos = [];
  List<List<String>> respuestas = [];
  var element;
  Future<dynamic> listamovimientos(String token, int referencia) async {
    final url = Uri.parse('$baseUrl/Trip/Movements/$referencia/1/100');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        String nombre = '${element['Usuario']['Nombre']} ${element['Usuario']['ApellidoPaterno']} ${element['Usuario']['ApellidoMaterno']}';
        datos = [];
        final photo = await MostrarFotoPerfil().mostrarfotoperfil(token, element['Usuario']['Id'].toString());
        datos.add(element['Fecha'].toString()); // 0
        datos.add(element['monto'].toString()); // 1
        datos.add(element['tipoCambio'].toString()); //2
        datos.add(element['Usuario']['Id'].toString()); //3
        datos.add(nombre); //4
        datos.add(photo.toString()); //5
        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class PlanPagosG {
  Future<List<dynamic>> planpagos(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Package/PaymentPlan/Progress/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CambioPlanPagosFecha {
  Future<dynamic> cambioplanpagosfecha(String token, String referencia, String fechaSalida, Map<String, dynamic> solicitud) async {
    final url = Uri.parse('$baseUrl/Package/Change/TravelDate/Get/PaymentPlan');
    final body = jsonEncode({"Referencia": referencia, "FechaSalida": fechaSalida, "CambioSolicitudBanco": solicitud});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CambioPlanPagosPasajeros {
  Future<dynamic> cambioplanpagospasajeros(String token, String referencia, int adulto, int menor, int infante, List<Map<String, dynamic>> lSuplemento, Map<String, dynamic> solicitud) async {
    final url = Uri.parse('$baseUrl/Package/Change/Passengers/Get/PaymentPlan');
    final body = jsonEncode({"Referencia": referencia, "Adulto": adulto, "Menor": menor, "Infante": infante, "lPlaza": lSuplemento, "CambioSolicitudBanco": solicitud});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CambioPlanPagosPaquete {
  List<String> datos = [];
  List<List<String>> respuesta = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> cambioplanpagospaquete(String token, int clavePaquete, int idMoneda, double montoPaquete, String fechaSalida, List<Map<String, dynamic>> lFormato) async {
    final url = Uri.parse('$baseUrl/Package/Change/Get/PaymentPlan');
    final client = await CustomHttpClient.createClient();
    final body = jsonEncode({"ClavePaquete": clavePaquete, "IdMoneda": idMoneda, "MontoPaquete": montoPaquete, "FechaSalida": fechaSalida, "lFormatoPago": lFormato});
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CreacionTicketCambioFecha {
  Future<dynamic> creacionticketcambiofecha(String token, String referencia, String fechaSalida, Map<String, dynamic> solicitud) async {
    final url = Uri.parse('$baseUrl/Package/Change/TravelDate/Request');
    final body = jsonEncode({"Referencia": referencia, "FechaSalida": fechaSalida, "CambioSolicitudBanco": solicitud});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CreacionTicketCambioPasajeros {
  Future<dynamic> creacionticketcambiopasajeros(String token, String referencia, int adulto, int menor, int infante, List<Map<String, dynamic>> lSuplemento, Map<String, dynamic> solicitud) async {
    final url = Uri.parse('$baseUrl/Package/Change/Passengers/Request');
    final body = jsonEncode({"Referencia": referencia, "Adulto": adulto, "Menor": menor, "Infante": infante, "lPlaza": lSuplemento, "CambioSolicitudBanco": solicitud});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosTicketCambioPaquete {
  List<String> datos = [];
  List<List<String>> respuesta = [];
  Map<String, dynamic> json = {};
  var element;
  Future<dynamic> datosticketcambiopaquete(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Trip/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuesta.clear();
      json = jsonDecode(response.body);
      var listasSup = json['Contratacion']['PaqueteContratado']['ListaSuplementoContratado'];
      for (element in listasSup) {
        if (element['TipoSuplemento'].toString() == 'PLAZA') {
          datos = [];
          datos.add(element['Descripcion'].toString());
          datos.add(element['IdObjeto'].toString());
          datos.add(element['Cantidad'].toString());
          datos.add(element['Precio'].toString());
          respuesta.add(List.from(datos));
        }
      }
      return respuesta;
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CreacionTicketCambioPaquete {
  Future<dynamic> creacionticketcambiopaquete(
    String token,
    String referencia,
    int idCliente,
    int idMoneda,
    String nomPaquete,
    String descripcion,
    double montoPaquete,
    int numeroPersona,
    String clavePaquete,
    String fechaSalida,
    bool internacional,
    int idMonedaProveedor,
    double tipoCambioPrevisto,
    List<Map<String, dynamic>> lSuplemento,
    int adultos,
    int menores,
    int infantes,
    double tasaGeneral,
    String idObjetoPaquete,
    double montoTotal,
    List<Map<String, dynamic>> lFormato,
    int idRegion,
  ) async {
    final url = Uri.parse('$baseUrl/Package/Change/Request');
    final body = jsonEncode({
      "Referencia": referencia,
      "IdCliente": idCliente,
      "IdMoneda": idMoneda,
      "NombrePaquete": nomPaquete,
      "Descripcion": descripcion,
      "MontoPaquete": montoPaquete,
      "NumeroPersona": numeroPersona,
      "ClavePaquete": clavePaquete,
      "FechaSalida": fechaSalida,
      "Internacional": internacional,
      "IdMonedaProveedor": idMonedaProveedor,
      "TipoCambioPrevisto": tipoCambioPrevisto,
      "lSuplemento": lSuplemento,
      "Adultos": adultos,
      "Menores": menores,
      "Infantes": infantes,
      "TasaGeneral": tasaGeneral,
      "IdObjetoPaquete": idObjetoPaquete,
      "MontoTotal": montoTotal,
      "lFormatoPago": lFormato,
      "IdCatRegion": idRegion,
    });
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class InfoViaje {
  Future<dynamic> infoviaje(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Trip/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ObtenerIdPaquete {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<List<dynamic>> obteneridpaquete(String token, int categoria, int idcatPaquete, int idRegion) async {
    final url = Uri.parse('$baseUrl/Package/Availability/Client/$categoria/Region/$idRegion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        if (element['ClavePaquete'].toString() == idcatPaquete.toString()) {
          return [
            element['ClavePaquete'].toString(), // 0 ClavePaquete
            element['Nombre'], // 1 Nombre
            element['IdPaquete'].toString(), // 2 IdPaquete
          ];
        }
      }
      return [];
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ListaExtras {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> listaextras(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/Extras');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['idCatExtra'].toString());
        respuestas.add(List.from(datos));
      }
      return respuestas;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ExtrasViaje {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> extrasviaje(String token, int clavePaquete, int idExtra) async {
    final url = Uri.parse('$baseUrl/Package/Extra/Catalog/$clavePaquete/$idExtra');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['Suplemento'].toString()); //0
        datos.add(element['Extra']['Nombre']); //1
        datos.add(element['Extra']['DescripcionCorta']); //2
        datos.add(element['Extra']['IdExtra'].toString()); //3
        datos.add(element['PorcentajeServicio']['IdPorcentajeServicio'].toString()); //4
        datos.add(element['MontoServicio'].toString()); //5

        respuestas.add(List.from(datos));
      }
      return respuestas;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ListaExtrasE {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> listaextras(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/Extras');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['idCatExtra'].toString());
        datos.add(element['Descripcion'].toString());
        respuestas.add(List.from(datos));
      }
      return respuestas;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ExtrasViajeE {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> extrasviaje(String token, int clavePaquete, int idExtra) async {
    final url = Uri.parse('$baseUrl/Package/Extra/Catalog/$clavePaquete/$idExtra');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(idExtra.toString()); //0
        datos.add(element['Suplemento'].toString()); //1
        datos.add(element['Extra']['Nombre']); //2
        datos.add(element['Extra']['DescripcionCorta']); //3
        datos.add(element['Extra']['IdExtra'].toString()); //4
        datos.add(element['PorcentajeServicio']['IdPorcentajeServicio'].toString()); //5
        datos.add(element['MontoServicio'].toString()); //6

        respuestas.add(List.from(datos));
      }
      return respuestas;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ExtrasContratados {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> extrascontratados(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Package/Extra/Hired/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        for (var prueba in element['hired']) {
          datos = [];
          datos.add(prueba['Nombre'].toString()); //0
          datos.add(prueba['Extra']['DescripcionCorta'].toString()); //1
          datos.add(prueba['Precio'].toString()); //2
          datos.add(prueba['Extra']['IdExtra'].toString()); //3
          datos.add(prueba['CatExtra']['Descripcion'].toString()); //4
          datos.add(prueba['CatExtra']['idCatExtra'].toString()); //5
        }

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class AgregarExtras {
  Future<dynamic> agregarextras(String token, int idPaquete, int idExtra, int idPorcentaje) async {
    final url = Uri.parse('$baseUrl/Package/Extra/Add');
    final body = jsonEncode({"IdPaquete": idPaquete, "IdExtra": idExtra, "IdPorcentajeServicio": idPorcentaje});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class EliminarExtras {
  /*//Future<dynamic> eliminarextras(String token, int idPaquete, int idExtra, int idPorcentaje) async {*/
  Future<dynamic> eliminarextras(String token, int idPaquete, int idExtra) async {
    final url = Uri.parse('$baseUrl/Package/Extra/Delete');
    final body = jsonEncode({"IdPaquete": idPaquete, "IdExtra": idExtra, "IdPorcentajeServicio": 1});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class WalletDatos {
  Future<dynamic> wadocinfo(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Document/Package/Wallet/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class WalletDescarga {
  Future<Uint8List> wadocdown(String token, int walletId) async {
    final url = Uri.parse('$baseUrl/Document/Package/Wallet/Download/$walletId');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/pdf', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class InvitacionesPendientes {
  Future<dynamic> invitacionespendientes(String token) async {
    final url = Uri.parse('$baseUrl/Invitation/Pending');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class Invitacion {
  Future<dynamic> invitacion(String token, String referencia, String email) async {
    final url = Uri.parse('$baseUrl/Invitation');
    final body = jsonEncode({"Referencia": referencia, "Email": email});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class ListaInvitaciones {
  Future<dynamic> listainvitaciones(String token, String referencia) async {
    final url = Uri.parse('$baseUrl/Invitation/Guests/$referencia');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class AceptarInvitacion {
  Future<dynamic> aceptarinvitacion(String token, int idInvitacion) async {
    final url = Uri.parse('$baseUrl/Invitation/Accept/$idInvitacion');
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class EliminarInvitacion {
  Future<dynamic> eliminarinvitacion(String token, int idInvitacion) async {
    final url = Uri.parse('$baseUrl/Invitation/Guests/$idInvitacion');
    final client = await CustomHttpClient.createClient();
    final response = await client.delete(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class CheckinPasajeros {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> checkinpasajeros(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Passenger/CheckIn/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        if (element['Pasajero'] == null) {
          datos = [];
          datos.add(element['TipoPasajero']['IdCatTipoPasajero'].toString()); //0
          datos.add(element['TipoPasajero']['Descripcion'].toString()); //1
          datos.add(element['EsCheckIn'].toString()); //2
          respuestas.add(List.from(datos));
        } else {
          datos = [];
          final nombreCompleto = '${element['Pasajero']['Nombre']} ${element['Pasajero']['ApellidoPaterno']} ${element['Pasajero']['ApellidoMaterno']}';
          datos.add(element['TipoPasajero']['IdCatTipoPasajero'].toString()); // 0
          datos.add(element['TipoPasajero']['Descripcion']); // 1
          datos.add(element['Pasajero']['CheckIn'].toString()); // 2
          datos.add(element['Pasajero']['idPasajero'].toString()); // 4
          datos.add(nombreCompleto); // 3
          datos.add(element['Pasajero']['FecNacimientoFormat']); // 4
          datos.add(element['Pasajero']['Internacional'].toString()); // 5
          datos.add(element['Pasajero']['TienePasaporte'].toString()); // 6
          datos.add(element['Pasajero']['PasaporteVencido'].toString()); // 7
          datos.add(element['Pasajero']['documento']['catDocumento']['Descripcion']); // 8
          datos.add(element['Pasajero']['documento']['NumeroPasaporte']); // 9
          datos.add(element['Pasajero']['documento']['FecVencimientoFormato']); // 10
          respuestas.add(List.from(datos));
        }
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class OpcionesEscaneo {
  Future<dynamic> opcionesescaneo(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/CatDocument/Scan');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class EscanearPasaporte {
  Future<dynamic> escanearpasaporte(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Passenger/Scan/Passport/Url');
    final body = jsonEncode({'IdPaquete': idPaquete, 'esMobil': true});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class EscanearINE {
  Future<dynamic> escanearine(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Passenger/Scan/Ine/Url');
    final body = jsonEncode({'IdPaquete': idPaquete, 'esMobil': true});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class AgregarPasajeroCheck {
  Future<dynamic> agregarpasajerocheck(
    String token,
    int idPasajero,
    int idPaquete,
    int idCuenta,
    idTipoPasajero,
    String nombre,
    String apellidoP,
    String apellidoM,
    String nacionalidad,
    bool internacional,
    String fechaNac,
    String numPas,
    String fechaVenc,
  ) async {
    final url = Uri.parse('$baseUrl/Passenger/$idPasajero/$idPaquete');
    final body = jsonEncode({
      'idCuenta': idCuenta,
      'IdCatTipoPasajero': idTipoPasajero,
      'Nombre': nombre,
      'ApellidoPaterno': apellidoP,
      'ApellidoMaterno': apellidoM,
      'Nacionalidad': nacionalidad,
      'Internacional': internacional,
      'FechaNacimiento': fechaNac,
      "Pasaporte": {"NumeroPasaporte": numPas, "FechaVencimiento": fechaVenc},
    });
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ConfirmarDatosCheckin {
  Future<dynamic> confirmardatoscheckin(String token, int idPasajero) async {
    final url = Uri.parse('$baseUrl/Passenger/CheckIn/$idPasajero');
    final client = await CustomHttpClient.createClient();
    final response = await client.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class DatosEscaneados {
  Future<dynamic> datosescaneados(String token, String uuid) async {
    final url = Uri.parse('$baseUrl/Passenger/Scan/Document/Status/Operation/$uuid');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

/*
class AgregarPasajeroCheck{
  Future<dynamic> agregarpasajerocheck(String token, int idCuenta, String nombre, String apellidoP, String ApellidoM, String nacionalidad, String fechaNac) async{
    final url = Uri.parse('$baseUrl/Passenger/Add');

    final body = jsonEncode({'idCuenta': idCuenta, 'Nombre': nombre, 'ApellidoPaterno': apellidoP, 'ApellidoMaterno': apellidoP, 'Nacionalidad': nacionalidad,  'FechaNacimiento': fechaNac});
    final response = await http.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class AgregarPaqueteCheck{
  Future<dynamic> agregarpaquetecheck(String token, int idPasajero, int idPaquete) async{
    final url = Uri.parse('$baseUrl/Passenger/AddPackage');

    final body = jsonEncode({'idPasajero': idPasajero, 'idPaquete': idPaquete});
    final response = await http.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}


class AgregarPasaporteCheck{
  Future<dynamic> agregarpasaportecheck(String token, int idPasajero, String numPas, String fechaVenc) async{
    final url = Uri.parse('$baseUrl/Document/AddPassenger');

    final body = jsonEncode({'idPasajero': idPasajero, 'NumeroPasaporte': numPas, "FechaVencimiento": fechaVenc});
    final response = await http.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ActualizarPasajeroCheck{
  Future<dynamic> actualizarpasajerocheck(String token, int idPasajero, String nombre, String apellidoP, String apellidoM, String fechaNa) async{
    final url = Uri.parse('$baseUrl/Passenger/Update/$idPasajero');


    final body = jsonEncode({'Nombre': nombre, 'ApellidoPaterno': apellidoP, 'ApellidoMaterno': apellidoM, 'FechaNacimiento': fechaNa});
    final response = await http.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ActualizarPasaporteCheck{
  Future<dynamic> actualizarpasaportecheck(String token, int idPasajero, String numPas, String fechaVenc) async{
    final url = Uri.parse('$baseUrl/Document/UpdatePassenger');
    final body = jsonEncode({'idPasajero': idPasajero, 'NumeroPasaporte': numPas, "FechaVencimiento": fechaVenc});

    final response = await http.put(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}
*/

class SolicitudesAyuda {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  Map<String, dynamic> json2 = {};
  var element;
  Future<dynamic> solicitudesayuda(String token, String referencia) async {
    final url = Uri.parse('$baseUrl/Refound/Reference/$referencia');
    final url2 = Uri.parse('$baseUrl/Invoice/$referencia');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    final response2 = await client.get(url2, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});

    if (response.statusCode == 200 && response2.statusCode == 200) {
      respuestas.clear();

      final json1 = jsonDecode(response.body) as List;
      final json2 = jsonDecode(response2.body) as Map<String, dynamic>;

      // Primero recorremos json1 y agregamos cada List<String>
      for (var element in json1) {
        List<String> datos = [];
        datos.add(element['IdDevolucionSolicitud'].toString()); //0
        datos.add(element['CatDevolucion']['IdCatDevolucion'].toString());
        datos.add(element['CatDevolucion']['Descripcion'].toString());
        datos.add(element['CatEstatusDevolucion']['IdCatEstatusDevolucion'].toString());
        datos.add(element['CatEstatusDevolucion']['Descripcion'].toString());
        datos.add(element['Banco']['IdBanco'].toString());
        datos.add(element['Banco']['Nombre'].toString());
        datos.add(element['Referencia'].toString());
        datos.add(element['CuentaClave'].toString());
        datos.add(element['Nombre'].toString());
        datos.add(element['Apellidos'].toString());
        datos.add(element['RFC'].toString());
        datos.add(element['Motivo'].toString());
        datos.add(element['FechaRegistro'].toString());

        respuestas.add(datos);
      }

      // Al final, agregamos el Map json2 solo una vez
      if (json2['IdFactura'] != 0) {
        List<String> datosFactura = [];
        datosFactura.add(json2['IdFactura'].toString());
        datosFactura.add(json2['CatRegimenFiscal']['IdCatRegimenFiscal'].toString());
        datosFactura.add(json2['CatRegimenFiscal']['Descripcion'].toString());
        datosFactura.add(json2['CatEstatusFactura']['IdCatEstatusFactura'].toString());
        datosFactura.add(json2['CatEstatusFactura']['Descripcion'].toString());
        datosFactura.add(json2['Referencia'].toString());
        datosFactura.add(json2['Nombre'].toString());
        datosFactura.add(json2['Apellidos'].toString());
        datosFactura.add(json2['RFC'].toString());
        datosFactura.add(json2['RazonSolcial'].toString());
        datosFactura.add(json2['CodigoPostal'].toString());
        datosFactura.add(json2['EsFisica'].toString());
        datosFactura.add(json2['EsMoral'].toString());
        datosFactura.add('Factura');
        respuestas.add(datosFactura);
      }

      return respuestas;
    } else if (response.statusCode == 400 || response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la info: ${response.statusCode} - ${response.body}');
    }
  }
}

class SolicitudesAyudaVarios {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> solicitudesayudavarios(String token, String referencia, int idRembolso) async {
    final url = Uri.parse('$baseUrl/Refound/Reference/$referencia');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        if (element['CatDevolucion']['IdCatDevolucion'] == idRembolso) {
          datos = [];
          datos.add(element['IdDevolucionSolicitud'].toString());
          datos.add(element['CatDevolucion']['IdCatDevolucion'].toString());
          datos.add(element['CatDevolucion']['Descripcion'].toString());
          datos.add(element['CatEstatusDevolucion']['IdCatEstatusDevolucion'].toString());
          datos.add(element['CatEstatusDevolucion']['Descripcion'].toString());
          datos.add(element['Banco']['IdBanco'].toString());
          datos.add(element['Banco']['Nombre'].toString());
          datos.add(element['Referencia'].toString());
          datos.add(element['CuentaClave'].toString());
          datos.add(element['Nombre'].toString());
          datos.add(element['Apellidos'].toString());
          datos.add(element['RFC'].toString());
          datos.add(element['Motivo'].toString());
          datos.add(element['FechaRegistro'].toString());

          respuestas.add(List.from(datos));
        }
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class ListaBancos {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> listabancos(String token) async {
    final url = Uri.parse('$baseUrl/Bank/Available');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['IdBanco'].toString());
        datos.add(element['Nombre'].toString());

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class RembolsoApi {
  Future<dynamic> rembolsoapi(String token, int idDevolucion, int idBanco, String referencia, int cuentaClave, String nombre, String apellido, String rfc, String motivo, dynamic estadoCuenta, String extension) async {
    final url = Uri.parse('$baseUrl/Refound/Add');
    final body = jsonEncode({
      "IdCatDevolucion": idDevolucion,
      "IdBanco": idBanco,
      "Referencia": referencia,
      "CuentaClave": cuentaClave,
      "Nombre": nombre,
      "Apellidos": apellido,
      "RFC": rfc,
      "Motivo": motivo,
      "ImagenEstadoCuenta": estadoCuenta,
      "ExtensionArchivo": extension,
    });
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class ListaRegimen {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> listaregimen(String token) async {
    final url = Uri.parse('$baseUrl/Catalog/TaxRegime');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['IdCatRegimenFiscal'].toString());
        datos.add(element['Descripcion'].toString());

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class FacturaApi {
  Future<dynamic> facturaapi(String token, String referencia, String nombre, String apellido, String rfc, String razonSocial, String codigoPostal, int idRegimen, bool fisica, bool moral, dynamic situacionFiscal, String extension) async {
    final url = Uri.parse('$baseUrl/Invoice');
    final body = jsonEncode({
      "Referencia": referencia,
      "Nombre": nombre,
      "Apellidos": apellido,
      "RFC": rfc,
      "RazonSolcial": razonSocial,
      "CodigoPostal": codigoPostal,
      "IdCatRegimenFiscal": idRegimen,
      "EsFisica": fisica,
      "EsMoral": moral,
      "ImagenSituacionFiscal": situacionFiscal,
      "ExtensionArchivo": extension,
    });
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class SolicitarAyudaCorreo {
  Future<dynamic> solicitarayudacorreo(String token, int idPaquete, String asunto, String mensaje) async {
    final url = Uri.parse('$baseUrl/User/Customer/Help');
    final body = jsonEncode({"IdPaquete": idPaquete, "Asunto": asunto, "Mensaje": mensaje});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class DescargarFactura {
  Future<Uint8List> descargarfactura(String token, int idFactura) async {
    final url = Uri.parse('$baseUrl/Document/Invoice/TaxStatus/$idFactura');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/pdf', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class SolicitudesFacturacion {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> json = {};
  var element;
  Future<dynamic> solicitudesfacturacion(String token, String referencia) async {
    final url = Uri.parse('$baseUrl/Invoice/$referencia');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);

      datos = [];
      datos.add(json['IdFactura'].toString());
      datos.add(json['CatRegimenFiscal']['IdCatRegimenFiscal'].toString());
      datos.add(json['CatRegimenFiscal']['Descripcion'].toString());
      datos.add(json['CatEstatusFactura']['IdCatEstatusFactura'].toString());
      datos.add(json['CatEstatusFactura']['Descripcion'].toString());
      datos.add(json['Referencia'].toString());
      datos.add(json['Nombre'].toString());
      datos.add(json['Apellidos'].toString());
      datos.add(json['RFC'].toString());
      datos.add(json['RazonSolcial'].toString());
      datos.add(json['CodigoPostal'].toString());
      datos.add(json['EsFisica'].toString());
      datos.add(json['EsMoral'].toString());
      datos.add('Factura');

      respuestas.add(List.from(datos));
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class SolicitudesFacturacionVarios {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  Map<String, dynamic> json = {};
  var element;
  Future<dynamic> solicitudesfacturacionvarios(String token, String referencia, String rfc) async {
    final url = Uri.parse('$baseUrl/Invoice/$referencia');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      if (json['RFC'].toString() == rfc) {
        datos = [];
        datos.add(json['IdFactura'].toString());
        datos.add(json['CatRegimenFiscal']['IdCatRegimenFiscal'].toString());
        datos.add(json['CatRegimenFiscal']['Descripcion'].toString());
        datos.add(json['CatEstatusFactura']['IdCatEstatusFactura'].toString());
        datos.add(json['CatEstatusFactura']['Descripcion'].toString());
        datos.add(json['Referencia'].toString());
        datos.add(json['Nombre'].toString());
        datos.add(json['Apellidos'].toString());
        datos.add(json['RFC'].toString());
        datos.add(json['RazonSolcial'].toString());
        datos.add(json['CodigoPostal'].toString());
        datos.add(json['EsFisica'].toString());
        datos.add(json['EsMoral'].toString());
        datos.add('Factura');

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode} - ${response.body}');
    }
  }
}

class Notificaciones {
  Future<dynamic> notificaciones(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Notification/Pacakage/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class AgregarTarjetas {
  Future<dynamic> agregartajetas(String token, String tokenId, String deviceSessionId) async {
    final url = Uri.parse('$baseUrl/User/Card');
    final body = jsonEncode({"tokenId": tokenId, "deviceSessionId": deviceSessionId});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class MostrarTarjetas {
  Future<Map<String, dynamic>> mostrartajetas(String token) async {
    final url = Uri.parse('$baseUrl/User/Cards');
    try {
      final client = await CustomHttpClient.createClient();
      final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'status': 200, 'data': body};
      } else if (response.statusCode == 400) {
        return {'status': 400, 'message': body['Message'] ?? 'Error desconocido'};
      } else {
        return {'status': response.statusCode, 'message': 'Error al traer la Info: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': 500, 'message': 'Error al conectar con el servidor: $e'};
    }
  }
}

class ObtenerTarjetas {
  List<String> datos = [];
  List<List<String>> respuestas = [];
  List<dynamic> json = [];
  var element;
  Future<dynamic> obtenertarjetas(String token) async {
    final url = Uri.parse('$baseUrl/User/Cards');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      json.clear();
      datos.clear();
      respuestas.clear();
      json = jsonDecode(response.body);
      for (element in json) {
        datos = [];
        datos.add(element['id'].toString()); // 0
        datos.add(element['card_number'].toString()); // 1
        datos.add(element['holder_name'].toString()); // 2
        datos.add(element['expiration_year'].toString()); // 3
        datos.add(element['expiration_month'].toString()); // 4
        datos.add(element['brand'].toString()); // 5
        datos.add(element['type'].toString()); // 6
        datos.add(element['bank_name'].toString()); // 7
        datos.add(element['bank_code'].toString()); // 8

        respuestas.add(List.from(datos));
      }
      return respuestas;
      //return jsonDecode(response.body);
    } else {
      return {'status': response.statusCode, 'message': 'Error al traer la Info: ${response.statusCode}'};
    }
  }
}

class EliminarTarjetas {
  Future<dynamic> eliminartajetas(String token, String idTarjeta) async {
    final url = Uri.parse('$baseUrl/User/Card/$idTarjeta');
    final client = await CustomHttpClient.createClient();
    final response = await client.delete(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 400) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class IdViaje {
  Future<Map<String, dynamic>> idpaquete(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Trip/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class PlanPagos {
  Future<List<dynamic>> planpagos(String token, int idPaquete) async {
    final url = Uri.parse('$baseUrl/Package/PaymentPlan/Progress/$idPaquete');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class OpenPayAPI {
  Future<Map<String, dynamic>> openpayapi(String token, int idPlanPago ,String referencia, double monto, String cardToken, String deviceId) async {
    final url = Uri.parse('$baseUrl/User/Charge/PaymentPlan');
    final body = jsonEncode({"IdPlanPago":idPlanPago, "Referencia": referencia, "Monto": monto, "SourceId": cardToken, "DeviceSessionId": deviceId});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }
}

class OpenPayTarjetasGuardadasAPI {
  Future<dynamic> openpaytarjetasguardadasapi(String token, int idPlanPago, String referencia, double monto, String cardToken, String deviceId) async {
    final url = Uri.parse('$baseUrl/User/Charge/PaymentPlan/Customer');
    final body = jsonEncode({"IdPlanPago":idPlanPago, "Referencia": referencia, "Monto": monto, "SourceId": cardToken, "DeviceSessionId": deviceId});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode} ${response.body}');
    }
  }
}

class MSI {
  Future<Map<String, dynamic>> msi(String token, int idPlanPago, String referencia, double monto, String cardToken, String deviceId, int pagos) async {
    final url = Uri.parse('$baseUrl/User/Charge/MSI/PaymentPlan');
    final body = jsonEncode({"IdPlanPago": idPlanPago, "Referencia": referencia, "Monto": monto, "SourceId": cardToken, "DeviceSessionId": deviceId, "Pagos": pagos});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }
}

class MSITarjetasGuardadas {
  Future<dynamic> msitarjetasguardadas(String token, int idPlanPago, String referencia, double monto, String cardToken, String deviceId, int pagos) async {
    final url = Uri.parse('$baseUrl/User/Charge/MSI/PaymentPlan/Customer');
    final body = jsonEncode({"IdPlanPago": idPlanPago, "Referencia": referencia, "Monto": monto, "SourceId": cardToken, "DeviceSessionId": deviceId, "Pagos": pagos});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error: ${response.statusCode} ${response.body}');
    }
  }
}

class ValidarOpenPay {
  Future<Map<String, dynamic>> validaropenpay(String token, idTransaccion) async {
    final url = Uri.parse('$baseUrl/User/ValidarCargo/$idTransaccion');
    final client = await CustomHttpClient.createClient();
    final response = await client.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ValidacionApi {
  Future<int> validacionapi(String token, int idCuenta, double monto, double tipoCambio, String claveRastreo, String referencia) async {
    final url = Uri.parse('$baseUrl/User/bill/newMovement/openpay');
    final body = jsonEncode({"Id_cuenta": idCuenta, "Monto": monto, "TipoCambio": tipoCambio, "ClaveRastreo": claveRastreo, "Referencia": referencia, "Fecha": ''});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      var decodedResponse = jsonDecode(response.body);
      if (decodedResponse is int) {
        return decodedResponse;
      } else {
        throw Exception('La respuesta no es un entero');
      }
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class ValidacionApiMSI {
  Future<int> validacionapimsi(String token, int idPlanPago, int idCuenta, double monto, double tipoCambio, String claveRastreo, String referencia) async {
    final url = Uri.parse('$baseUrl/User/bill/newMovement/paymentplan/openpay');
    final body = jsonEncode({"IdPlanPago": idPlanPago, "Id_cuenta": idCuenta, "Monto": monto, "TipoCambio": tipoCambio, "ClaveRastreo": claveRastreo, "Referencia": referencia, "Fecha": ''});
    final client = await CustomHttpClient.createClient();
    final response = await client.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'}, body: body);
    if (response.statusCode == 200) {
      var decodedResponse = jsonDecode(response.body);
      if (decodedResponse is int) {
        return decodedResponse;
      } else {
        throw Exception('La respuesta no es un entero');
      }
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

class EliminarCuenta {
  Future<dynamic> eliminarcuenta(String token, int idCliente) async {
    final url = Uri.parse('$baseUrl/User/Delete/Client/$idCliente');
    final client = await CustomHttpClient.createClient();
    final response = await client.delete(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer ${token.trim()}'});
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al traer la Info: ${response.statusCode}');
    }
  }
}

final Map<String, Uint8List> imageCacheMemory = {};

Future<Uint8List> fetchImage(String url) async {
  if (imageCacheMemory.containsKey(url)) {
    return imageCacheMemory[url]!;
  }
  final client = await CustomHttpClient.createClient();
  final response = await client.get(Uri.parse(url));
  if (response.statusCode == 200) {
    imageCacheMemory[url] = response.bodyBytes;
    return response.bodyBytes;
  } else {
    throw Exception('Error imagen: ${response.statusCode}');
  }
}

final Map<String, Uint8List> imageCacheMemorys = {};
Future<Uint8List> fetchImages(String url) async {
  if (imageCacheMemorys.containsKey(url)) {
    return imageCacheMemorys[url]!;
  }
  final client = await CustomHttpClient.createClient();
  final response = await client.get(Uri.parse(url));
  if (response.statusCode == 200) {
    imageCacheMemorys[url] = response.bodyBytes;
    return response.bodyBytes;
  } else {
    throw Exception('Error imagen: ${response.statusCode}');
  }
}

final Map<String, Uint8List> imageCacheMemoryss = {};
Future<Uint8List> fetchImagesVuelos(String url) async {
  if (imageCacheMemoryss.containsKey(url)) {
    return imageCacheMemoryss[url]!;
  }
  final client = await CustomHttpClient.createClient();
  final response = await client.get(Uri.parse(url));
  if (response.statusCode == 200) {
    imageCacheMemoryss[url] = response.bodyBytes;
    return response.bodyBytes;
  } else {
    throw Exception('Error imagen: ${response.statusCode}');
  }
}
