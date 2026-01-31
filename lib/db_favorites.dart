import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'viajes_guardados.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE viajes_guardados (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            clavePaquete TEXT,
            usuario TEXT,
            categoria TEXT,
            tipoCambio TEXT,
            nombrePaquete TEXT,
            dias TEXT,
            ciudades TEXT,
            precio TEXT,
            fechaGuardado TEXT
          )
        ''');

        await db.execute('''
        CREATE TABLE horas_pago (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          idviaje TEXT,
          referencia TEXT,
          horas TEXT
        )
      ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('''
          CREATE TABLE horas_pago (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            idviaje TEXT,
            referencia TEXT,
            horas TEXT
          )
        ''');
        }
      },
    );
  }

  // Insertar un viaje guardado
  static Future<int> guardarViaje(Map<String, dynamic> data) async {
    final db = await DBHelper.db;
    return await db.insert('viajes_guardados', data);
  }

  // Eliminar un viaje por su Clave Paquete
  static Future<int> eliminarViaje(String correo, String clavePaquete) async {
    final db = await DBHelper.db;
    return await db.delete('viajes_guardados', where: 'usuario = ? AND clavePaquete = ?', whereArgs: [correo, clavePaquete]);
  }

  // Verificar si un viaje ya está guardado
  static Future<bool> existeViaje(String correo, String clavePaquete) async {
    final db = await DBHelper.db;
    final res = await db.query('viajes_guardados', where: 'usuario = ? AND clavePaquete = ?', whereArgs: [correo, clavePaquete]);
    return res.isNotEmpty;
  }

  // Actualizar Tipo Cambio
  static Future<int> actualizarTipoCambio(String tipoCambio) async {
    final db = await DBHelper.db;
    return await db.update('viajes_guardados', {'tipoCambio': tipoCambio});
  }

  // Obtener todos los Clave Paquete por un usuario
  static Future<List<Map<String, dynamic>>> obtenerClavesPaqueteDeUsuario(String correo) async {
    final db = await DBHelper.db;
    return await db.query('viajes_guardados', where: 'usuario = ?', whereArgs: [correo], columns: ['clavePaquete']);
  }

  // Obtener todos las Categorias por un usuario
  static Future<List<Map<String, dynamic>>> obtenerCategoriasDeUsuario(String correo) async {
    final db = await DBHelper.db;
    return await db.query('viajes_guardados', where: 'usuario = ?', whereArgs: [correo], columns: ['categoria']);
  }

  // Obtener todos las Claves PAquetes y Categorias por un usuario
  static Future<List<Map<String, dynamic>>> obtenerCategoriasyClavesPaquetesDeUsuario(String correo) async {
    final db = await DBHelper.db;
    return await db.query('viajes_guardados', where: 'usuario = ?', whereArgs: [correo], columns: ['categoria', 'clavePaquete']);
  }

  // Obtener todos los viajes guardados por un usuario
  static Future<List<Map<String, dynamic>>> obtenerViajesDeUsuario(String correo) async {
    final db = await DBHelper.db;
    return await db.query('viajes_guardados', where: 'usuario = ?', whereArgs: [correo], orderBy: 'id ASC');
  }

  // Insertar un viaje guardado
  static Future<int> guardarTiempo(Map<String, dynamic> data) async {
    final db = await DBHelper.db;
    return await db.insert('horas_pago', data);
  }

  // Obtener todos los viajes guardados por un usuario
  static Future<List<Map<String, dynamic>>> obtenerTiempo(String referencia) async {
    final db = await DBHelper.db;
    return await db.query('viajes_guardados', where: 'referencia = ?', whereArgs: [referencia]);
  }
}
