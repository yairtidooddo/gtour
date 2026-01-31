import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:firebase_core/firebase_core.dart';
import 'changes.dart';
import 'conexion_service.dart';
import 'endDrawer.dart';
import 'filters.dart';
import 'help.dart';
import 'info_paquete.dart';
import 'openpay_web.dart';
import 'reservation.dart';
import 'hours.dart';
import 'apis_conecction.dart';
import 'session.dart';
import 'info_tour.dart';
import 'profile.dart';
import 'auth_provider.dart';
import 'countdown_provider.dart';
import 'openpay.dart';
import 'firebase_options.dart';
import 'mixpanel_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'db_favorites.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'paymentes.dart';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

const AndroidNotificationChannel channel = AndroidNotificationChannel('high_importance_channel', 'Notificaciones Importantes', description: 'Este canal se usa para notificaciones importantes.', importance: Importance.max);
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authProvider = AuthProvider();
  await authProvider.loadSession();
  ConexionService().inicializar();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
  await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true);

  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid, iOS: initializationSettingsIOS);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Mensaje recibido en ${Platform.operatingSystem}');

    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && !kIsWeb && Platform.isAndroid) {
      if (kDebugMode) {
        print('Mostrando notificación local (solo Android): ${notification.title}');
      }

      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(channel.id, channel.name, channelDescription: channel.description, icon: android?.smallIcon ?? '@mipmap/ic_launcher', importance: Importance.max, priority: Priority.high),
        ),
      );
    }
  });
  await MixpanelService.instance.init("5d1843e968eac1784448405824e78512"); //Productivo
  //await MixpanelService.instance.init("0f1d399d6e5e38d9ca5a3c4d7d221c41"); //Pruebas
  if (kDebugMode) {
    // print('Mixpanel inicializado');
  }

  await initializeDateFormatting('es_ES', null);
  await AppsFlyerService.init();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider.value(value: authProvider)],
      child: const MyApp(),
    ),
  );
  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  OneSignal.initialize("97357c0e-abca-4618-a773-af1d1469c210");
  OneSignal.Notifications.requestPermission(false);
}

class VersionText extends StatelessWidget {
  const VersionText({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          final info = snapshot.data!;
          return Text('V${info.version}', style: TextStyle(fontSize: 12, color: Colors.grey));
        } else {
          return const SizedBox.shrink(); // O un loader si prefieres
        }
      },
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '');
        // Ruta raíz
        if (uri.path == '/') {
          return MaterialPageRoute(builder: (_) => const HomeWithIntroGif(), settings: settings);
        }
        if (uri.path == '/recover') {
          final doke = uri.queryParameters['doke'];
          return MaterialPageRoute(
            builder: (_) => RecuperarContrasenaForm(doke: doke),
            settings: settings,
          );
        }
        switch (uri.path) {
          case '/searchdate':
            return MaterialPageRoute(builder: (_) => const SearchDate(), settings: settings);
          case '/searchregions':
            return MaterialPageRoute(builder: (_) => const SearchRegions(), settings: settings);
          case '/select':
            return MaterialPageRoute(builder: (_) => const SeleccionPaqueteP(), settings: settings);
          case '/reservation':
            return MaterialPageRoute(builder: (_) => Reservaciones(), settings: settings);
          case '/hours':
            return MaterialPageRoute(builder: (_) => const HistoriasImagenTexto(), settings: settings);
          case '/hourssession':
            return MaterialPageRoute(builder: (_) => const HistoriasImagenTextoSesion(), settings: settings);
          case '/session':
            return MaterialPageRoute(builder: (_) => const IniciarSesion(), settings: settings);
          case '/registerer':
            return MaterialPageRoute(builder: (_) => const OpcionesRegistro(), settings: settings);
          case '/sharedscreen':
            return MaterialPageRoute(builder: (_) => const PantallaCompartida(), settings: settings);
          case '/infotour':
            final args = settings.arguments as Map;
            final idPaquete = args['idViaje'];
            final categoria = args['lugare'];

            return MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => CountdownTimerProvider(uniqueKey: idPaquete, timeRemaining: categoria == 2 ? const Duration(hours: 24) : const Duration(hours: 48)),
                child: const DetalleViaje(),
              ),
              settings: settings,
            );
          case '/profile':
            return MaterialPageRoute(builder: (_) => const PerfilCliente(), settings: settings);
          case '/helpcenter':
            return MaterialPageRoute(builder: (_) => const PreguntasFrecuentes(), settings: settings);
          case '/payments':
            return MaterialPageRoute(builder: (_) => const Pagos(), settings: settings);
          case '/formpayments':
            return MaterialPageRoute(builder: (_) => const FormularioPago(), settings: settings);
          case '/formpaymentscard':
            return MaterialPageRoute(builder: (_) => const FormularioPagoTarjetasGuardadas(), settings: settings);
          case '/openpayllenado':
            return MaterialPageRoute(builder: (_) => const LlenadoOpenPay(), settings: settings);
          case '/openpayllenadoweb':
            return MaterialPageRoute(builder: (_) => const LlenadoOpenPayWeb(), settings: settings);
          /*
          case '/openpay':
            return MaterialPageRoute(
              builder: (_) => const MobileFrameWrapper(child: OpenPay()),
              settings: settings,
            );
            */
          case '/movements':
            return MaterialPageRoute(builder: (_) => const Movimientos(), settings: settings);
          case '/ticket':
            return MaterialPageRoute(builder: (_) => const PantallaTicket(), settings: settings);
          case '/refundsummary':
            return MaterialPageRoute(builder: (_) => const Resumen(), settings: settings);
          default:
            return MaterialPageRoute(builder: (_) => const MyHomePage(), settings: settings);
        }
      },
    );
  }
}

class HomeWithIntroGif extends StatelessWidget {
  const HomeWithIntroGif({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [const MyHomePage(), if (!IntroGifOnce.shown) const _IntroGifOverlay()]);
  }
}

class IntroGifOnce {
  static bool shown = false;
}

class _IntroGifOverlay extends StatefulWidget {
  const _IntroGifOverlay();

  @override
  State<_IntroGifOverlay> createState() => _IntroGifOverlayState();
}

class _IntroGifOverlayState extends State<_IntroGifOverlay> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();

    if (!IntroGifOnce.shown) {
      _visible = true;
      IntroGifOnce.shown = true;

      Future.delayed(const Duration(seconds: 6), () {
        if (!mounted) return;
        setState(() => _visible = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();

    return Positioned.fill(
      child: Container(
        color: Color(0XFFB1DEF8),
        child: Center(child: Image.asset('assets/images/inicial.gif', gaplessPlayback: true, fit: BoxFit.cover)),
      ),
    );
  }
}

class AppsFlyerService {
  static late AppsflyerSdk _appsflyerSdk;

  static Future<void> init() async {
    if (kIsWeb) return;
    final options = AppsFlyerOptions(
      afDevKey: 'ThVeTDGHwYYhCxH88v46BL',
      appId: '6755313643', // solo iOS
      showDebug: false, // quítalo en producción
    );

    _appsflyerSdk = AppsflyerSdk(options);

    await _appsflyerSdk.initSdk(registerConversionDataCallback: true, registerOnAppOpenAttributionCallback: true, registerOnDeepLinkingCallback: true);

    _appsflyerSdk.onAppOpenAttribution((data) {
      debugPrint('📩 Push / Re-engagement AppsFlyer');
      debugPrint(data.toString());
    });

    _appsflyerSdk.onDeepLinking((result) {
      if (result.status == Status.FOUND) {
        debugPrint('🔗 DeepLink AppsFlyer: ${result.deepLink?.deepLinkValue}');
      }
    });
  }

  static void allEvent(String eventName, Map<String, dynamic> params) {
    if (kIsWeb) return; // protección Web
    _appsflyerSdk.logEvent(eventName, params);
  }
}

class AttService {
  static Future<void> requestPermission() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;

      if (status == TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (e) {
      print('ATT error: $e');
    }
  }
}

String token =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1bmlxdWVfbmFtZSI6Ik5vbWkiLCJBUGF0ZXJubyI6IkFiYXNvbG8iLCJVc2VyTmFtZSI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJUb2tlbiI6IlNlc3Npb24iLCJlbWFpbCI6Ik5hb21pQGNsaWVudGVkZC5jb20iLCJVc2VySWQiOiJmYTAzNGY3YS01ODMyLTQxZDAtYmY3Yy00NjBjMTUyYzM0MTUiLCJuYmYiOjE3NDA1OTA4MzAsImV4cCI6MjA1NjE2NjgzMCwiaWF0IjoxNzQwNTkwODMwLCJpc3MiOiJEb29kZG8uQWRtaW4iLCJhdWQiOiJEb29kZG8uQWRtaW4uQXBpIn0.0fM9mQcQ4xWQcoZY-iSefhPPTJ0uoOPHIlPpxUik32E';
String baseUrl = "https://service.dooddo.com/api";

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ScrollController _scrollController = ScrollController();
  late List<ScrollController> _controllersTop = [];
  late List<int> _currentIndexesTop;
  String ubicacion = 'Ubicación no disponible';
  String paisss = '';
  int _currentIndex = 0;
  final double itemWidth = 195 + 16;
  final double itemWidthss = 195 + 16;
  String tC = '';
  String pais = '';
  int cantidadFavoritos = 0;
  bool isLoading = false;
  bool loadingTop = false;
  bool loadingTopCat = false;
  List<String> listaPaquetes = [];
  List<List<String>> pruebas = [];
  List<List<String>> topCategorias = [];
  List<List<String>> viajesActivos = [];
  List<List<String>> viajesPerdidos = [];
  List<List<String>> favoritos = [];
  List<bool> _mostrarDetalles = [];
  List<String> nombreTopCategorias = [];
  List<String> listaStrings = ['2'];
  List<int> claves = [5, 4, 2, 1, 3, 6];
  List<List<String>> viajesIncluyen = [
    ['avion', 'Garantizamos una tarifa aérea preferencial para el grupo.'],
    ['hospedaje', 'Te hospedarás en hoteles de alta calidad y siempre bien ubicados.'],
    ['traslado', 'Todos los traslados del aeropuerto y entre ciudades van por nuestra cuenta en autobuses privados.'],
    ['guia', 'Te acompañarán guías certificados que hablan perfectamente tu idioma.'],
    ['equipaje', 'El costo de tu equipaje ya está cubierto. Cero gastos inesperados.'],
    ['tours', 'Combinamos increíbles tours guiados con tiempo libre para que vivas el viaje a tu gusto.'],
  ];
  List<List<String>> letrasViajesIncluyen = [
    ['Vuelos'],
    ['Hospedaje'],
    ['Traslado'],
    ['Guía'],
    ['Equipaje'],
    ['Tours'],
  ];
  List<List<String>> continentes = [
    ['Europa'],
    ['Norte américa'],
    ['Sud américa'],
    ['Asia'],
    ['África'],
    ['Medio oriente'],
  ];
  List<List<String>> nomContinentes = [
    ['Europa'],
    ['Norte\namérica'],
    ['Sud\namérica'],
    ['Asia'],
    ['África'],
    ['Medio\noriente'],
  ];
  bool _isNavigating = false;
  int? expandedIndex;

  Future<void> topDiez() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!mounted) return;
    setState(() {
      loadingTop = true;
    });
    try {
      pruebas = await TopDiezz().topdiez(token, auth.idRegion);
      /*
      for (var index in claves) {
        final response = await ClavePaquete().clavepaquete(token, index, auth.idRegion);
        if (index == 3 || index == 6) {
          int count = 0;
          for (var element in response) {
            if (count >= 1) break;
            List<String> nuevaPrueba = [];
            List<String> nuevaIdPaquete = [];
            nuevaPrueba.add(index.toString()); // 0 CategoriaPertenece
            nuevaPrueba.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
            nuevaPrueba.add(element['Nombre']); // 2 Nombre
            nuevaPrueba.add(element['Dias'].toString()); // 3 Dias
            nuevaPrueba.add(element['Noches'].toString()); // 4 Noches
            final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
            nuevaPrueba.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
            nuevaPrueba.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
            nuevaPrueba.add(element['Moneda']['Clave']); // 7 Moneda Clave
            nuevaPrueba.add(element['IdPaquete'].toString()); // 8 idPaquete
            nuevaIdPaquete.add(element['ClavePaquete'].toString());
            //final destinosResponse = await Destinos().destinos(token, element['IdPaquete']);
            nuevaPrueba.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
            nuevaPrueba.add(element['Descripcion']); //10 Descripcion
            nuevaPrueba.add(element['Internacional'].toString()); // 11 Internacional
            nuevaPrueba.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
            nuevaPrueba.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
            nuevaPrueba.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
            nuevaPrueba.add(element['TipoCambioPrevisto'].toString());
            setState(() {
              pruebas.add(List.from(nuevaPrueba));
            });

            count++;
          }
        } else {
          int count = 0;
          for (var element in response) {
            if (count >= 2) break;
            List<String> nuevaPrueba = [];
            List<String> nuevaIdPaquete = [];
            nuevaPrueba.add(index.toString()); // 0 CategoriaPertenece
            nuevaPrueba.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
            nuevaPrueba.add(element['Nombre']); // 2 Nombre
            nuevaPrueba.add(element['Dias'].toString()); // 3 Dias
            nuevaPrueba.add(element['Noches'].toString()); // 4 Noches
            final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
            nuevaPrueba.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
            nuevaPrueba.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
            nuevaPrueba.add(element['Moneda']['Clave']); // 7 Moneda Clave
            nuevaPrueba.add(element['IdPaquete'].toString()); // 8 idPaquete
            nuevaIdPaquete.add(element['ClavePaquete'].toString());
            //final destinosResponse = await Destinos().destinos(token, element['IdPaquete']);
            nuevaPrueba.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
            nuevaPrueba.add(element['Descripcion']); //10 Descripcion
            nuevaPrueba.add(element['Internacional'].toString()); // 11 Internacional
            nuevaPrueba.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
            nuevaPrueba.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
            nuevaPrueba.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
            nuevaPrueba.add(element['TipoCambioPrevisto'].toString());
            setState(() {
              pruebas.add(List.from(nuevaPrueba));
            });

            count++;
          }
        }
      }
      */
    } finally {
      if (!mounted) return;
      setState(() {
        loadingTop = false;
      });
    }
  }

  Future<void> tipoDeCambios() async {
    String? toktok;
    final response = await TipodeCambio().tipodecambio(token);
    tC = response;
    await DBHelper.actualizarTipoCambio(tC);
    toktok = await OneSignal.User.getOnesignalId();
    if (kDebugMode) {
      print('Este es el tipo de cambio: $tC');
      print('Este es el token de OneSignal: $toktok');
    }
  }

  Future<void> categoriasTop() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!mounted) return;
    setState(() {
      loadingTopCat = true;
    });
    nombreTopCategorias.clear();
    List<String> nuevaPrueba = [];
    try {
      final response = await TipoViajeTop().tipoviajetop(token);
      for (var element in response) {
        nombreTopCategorias.add(element['Descripcion']);
        final response2 = await TopCategorias().topcategorias(token, element['IdTipoViaje'], auth.idRegion);
        for (var element2 in response2) {
          nuevaPrueba = [];
          nuevaPrueba.add(element2['TipoPaquete'][0]['Descripcion'].toString()); // 0 CategoriaPertenece
          nuevaPrueba.add(element2['ClavePaquete'].toString()); // 1 ClavePaquete
          nuevaPrueba.add(element2['Nombre']); // 2 Nombre
          nuevaPrueba.add(element2['Dias'].toString()); // 3 Dias
          nuevaPrueba.add(element2['Noches'].toString()); // 4 Noches
          final precioPublico = await PrecioPublico().preciopublico(token, element2['ClavePaquete'].toString());
          nuevaPrueba.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
          nuevaPrueba.add(element2['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
          nuevaPrueba.add(element2['Moneda']['Clave']); // 7 Moneda Clave
          nuevaPrueba.add(element2['IdPaquete'].toString()); // 8 idPaquete
          //final destinosResponse = await Destinos().destinos(token, element2['IdPaquete']);
          nuevaPrueba.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
          nuevaPrueba.add(element2['Descripcion']); //10 Descripcion
          nuevaPrueba.add(element2['Internacional'].toString()); // 11 Internacional
          nuevaPrueba.add(element2['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
          nuevaPrueba.add(element2['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
          nuevaPrueba.add(element2['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
          nuevaPrueba.add(element2['TipoCambioPrevisto'].toString());
          nuevaPrueba.add(element['IdTipoViaje'].toString());
          setState(() {
            topCategorias.add(List.from(nuevaPrueba));
          });
        }
      }
    } finally {
      if (!mounted) return;
      setState(() {
        loadingTopCat = false;
      });
    }
    /*
    if (kDebugMode) {
      print('Estos son las categorias: $topCategorias');
      print('Estos son las categorias: $nombreTopCategorias');
    }
    */
    if (!mounted) return;
    setState(() {
      _controllersTop = List.generate(nombreTopCategorias.length, (_) => ScrollController());
      _currentIndexesTop = List.generate(nombreTopCategorias.length, (_) => 0);
    });

    for (int i = 0; i < _controllersTop.length; i++) {
      _controllersTop[i].addListener(() {
        _onScrollTop(i);
      });
    }
  }

  String formatearNumero(String numero) {
    double valor = double.tryParse(numero) ?? 0;
    return valor % 1 == 0 ? valor.toInt().toString() : valor.toStringAsFixed(2).replaceAll(RegExp(r"0+$"), "").replaceAll(RegExp(r"\.$"), "");
  }

  @override
  void initState() {
    super.initState();
    if (kDebugMode) {
      print("Ejecutando API...");
    }
    _mostrarDetalles = List.generate(continentes.length, (_) => false);
    tipoDeCambios();
    topDiez();
    //getDeviceToken();
    WidgetsBinding.instance.addPostFrameCallback((_) {});
    //_setupNotifications();
    categoriasTop();
    /*
    //_inicializarDatos();
    Future.delayed(Duration(seconds: 2), () {
      mostrarUbicacion();
    });
    */
    mostrarUbicacion();
    conteoMenuDespeganble();
    Future.delayed(Duration(seconds: 6), () {
      if (!mounted) return;
      _setupNotifications();
    });
    Future.delayed(const Duration(seconds: 8), () {
      AttService.requestPermission();
    });
    _scrollController.addListener(_onScroll);
    _controllersTop = List.generate(nombreTopCategorias.length, (_) => ScrollController());
    _currentIndexesTop = List.generate(nombreTopCategorias.length, (_) => 0);

    for (int i = 0; i < _controllersTop.length; i++) {
      _controllersTop[i].addListener(() {
        _onScrollTop(i);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final c in _controllersTop) {
      c.dispose();
    }
    super.dispose();
  }
  /*
  Future<void> _setupNotifications() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(alert: true, badge: true, sound: true);

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Espera que APNs esté listo (solo iOS)
      String? apnsToken = await messaging.getAPNSToken();
      if (apnsToken == null) {
        print('⚠️ Aún no se ha recibido el APNs token');
        return;
      }

      String? token = await messaging.getToken();
      auth.setDeviceToken(token!);
      print('Token del dispositivo: $token');
      print('Token guardado: ${auth.deviceToken}');
    } else {
      print('Permiso de notificaciones denegado');
    }
  }
  */

  Future<void> _setupNotifications() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(alert: true, badge: true, sound: true);

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? apnsToken;
      if (!kIsWeb && Platform.isIOS) {
        int attempts = 0;
        while (apnsToken == null && attempts < 10) {
          apnsToken = await messaging.getAPNSToken();
          if (apnsToken == null) {
            await Future.delayed(const Duration(milliseconds: 300));
          }
          attempts++;
        }
        ("📌 APNS Token: $apnsToken");
      }

      // 3. Solo obtener FCM token cuando APNS EXISTE
      String? token = await messaging.getToken();

      if (token != null) {
        auth.setDeviceToken(token);
        // print("✅ FCM Token disponible: $token");
      }

      messaging.onTokenRefresh.listen((newToken) {
        auth.setDeviceToken(newToken);
        //print("🔄 Token refrescado: $newToken");
      });
    } else {
      print("❌ Permiso de notificaciones denegado");
    }
  }

  void _onScrollTop(int listIndex) {
    int index = (_controllersTop[listIndex].offset / itemWidthss).round();
    if (index != _currentIndexesTop[listIndex] && mounted) {
      setState(() {
        _currentIndexesTop[listIndex] = index;
      });
    }
  }

  void _onScroll() {
    int index = (_scrollController.offset / itemWidth).round();
    if (index != _currentIndex && index >= 0 && index < pruebas.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pruebas.length, (index) {
        return AnimatedContainer(
          duration: Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: _currentIndex == index ? 10 : 10,
          height: _currentIndex == index ? 10 : 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: _currentIndex == index ? Color(0XFFFF8027) : Colors.grey),
        );
      }),
    );
  }

  Widget _buildDotss(int cantidad, int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(cantidad, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: currentIndex == index ? const Color(0XFFFF8027) : Colors.grey),
        );
      }),
    );
  }

  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print("📲 App volvió al foreground");
      mostrarUbicacion();
      conteoMenuDespeganble();
    }
  }

  Future<void> conteoMenuDespeganble() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isLoggedIn) {
      List<List<String>> datosPantalla = [];
      List<List<String>> viajesFinalizadoss = [];
      List<List<String>> datosTarjetas = [];
      List<List<String>> viajesList = [];
      List<String> viajeData = [];
      final datos = await DBHelper.obtenerViajesDeUsuario(auth.email);
      datosPantalla = await ObtenerViajesImpago().obtenerviajesimpago(auth.token);
      viajesFinalizadoss = await ObtenerViajesFinalizados().obtenerviajesfinalizados(auth.token);
      final tarjetasGuardadas = await MostrarTarjetas().mostrartajetas(auth.token);
      final res = await InfoCompleta().info(auth.token);
      if (tarjetasGuardadas['status'] == 200) {
        final obtenerTarjetas = await ObtenerTarjetas().obtenertarjetas(auth.token);
        datosTarjetas = obtenerTarjetas;
      } else if (tarjetasGuardadas['status'] == 400) {
        datosTarjetas = [];
      }
      final datosConvertidos = datos.map((fila) {
        return fila.values.map((valor) => valor.toString()).toList();
      }).toList();
      for (var viaje in res['Viajes'] ?? []) {
        viajeData = [];
        viajeData.add(viaje['paquete']['Nombre']); //index 0
        viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
        viajeData.add(viaje['Movimiento']['Referencia']); //index 2
        viajesList.add(viajeData);
      }

      for (var viaje in res['ViajesInvitados'] ?? []) {
        viajeData = [];
        viajeData.add(viaje['paquete']['Nombre']); //index 0
        viajeData.add(viaje['paquete']['Fecha_Viaje']); //index 1
        viajeData.add(viaje['Movimiento']['Referencia']); //index 2
        viajesList.add(viajeData);
      }

      auth.setViajesActivos(viajesList);
      auth.setViajesVencidos(datosPantalla.length);
      auth.setViajesFinzalizados(viajesFinalizadoss.length);
      auth.setBilletera(datosTarjetas.length);
      auth.setFavoritos(datosConvertidos.length);
      print(viajesList);
      print(datosPantalla.length);
      print(viajesFinalizadoss.length);
      print(datosTarjetas.length);
      print(datosConvertidos.length);
    } else {
      print("No se encontraron datos de usuario");
    }
  }

  Future<Position> obtenerUbicacion() async {
    if (kIsWeb) {
      print("🌐 Web detectado → obteniendo ubicación sin Platform...");
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        //timeLimit: Duration(seconds: 15),
      );
    }

    bool servicioHabilitado;
    LocationPermission permiso;

    servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      if (!kIsWeb && Platform.isIOS) {
        // En iOS, podemos mostrar un diálogo para ir a ajustes
        _mostrarDialogoActivacionGPS();
      }
      throw Exception('Los servicios de ubicación están deshabilitados.');
    }

    // Verificar y solicitar permisos
    permiso = await Geolocator.checkPermission();

    if (permiso == LocationPermission.denied) {
      print("📱 Solicitando permisos de ubicación...");
      permiso = await Geolocator.requestPermission();

      if (permiso == LocationPermission.denied) {
        print("❌ Usuario denegó los permisos");
        throw Exception('Los permisos de ubicación fueron denegados');
      }
    }

    if (permiso == LocationPermission.deniedForever) {
      print("🚫 Permisos permanentemente denegados");
      _mostrarDialogoAjustes();
      throw Exception('Los permisos están permanentemente denegados.');
    }

    // En iOS, verificar permisos específicos
    if (!kIsWeb && Platform.isIOS) {
      if (permiso == LocationPermission.whileInUse) {
        print("✅ Permisos iOS concedidos");
      }
    }

    //print("✅ Permisos concedidos, obteniendo ubicación...");
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best, // Mejor para ambas plataformas
      timeLimit: Duration(seconds: 15), // Timeout para evitar bloqueos
    );
  }

  void _mostrarDialogoAjustes() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Permisos requeridos"),
          content: Text("Los permisos de ubicación están desactivados. ¿Quieres abrir ajustes para activarlos?"),
          actions: [
            TextButton(child: Text("Cancelar"), onPressed: () => Navigator.of(context).pop()),
            TextButton(
              child: Text("Ajustes"),
              onPressed: () {
                Navigator.of(context).pop();
                Geolocator.openAppSettings();
              },
            ),
          ],
        );
      },
    );
  }

  void _mostrarDialogoActivacionGPS() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("GPS desactivado"),
          content: Text("Por favor activa el GPS para usar esta funcionalidad"),
          actions: [
            TextButton(child: Text("OK"), onPressed: () => Navigator.of(context).pop()),
            if (!kIsWeb && Platform.isAndroid)
              TextButton(
                child: Text("Ajustes GPS"),
                onPressed: () {
                  Navigator.of(context).pop();
                  Geolocator.openLocationSettings();
                },
              ),
          ],
        );
      },
    );
  }

  void mostrarUbicacion() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    try {
      print(" Iniciando obtención de ubicación...");
      Position pos = await obtenerUbicacion();
      //print(" Ubicación obtenida: ${pos.latitude}, ${pos.longitude}");

      List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      Placemark lugar = placemarks.first;

      setState(() {
        paisss = lugar.country!;
        ubicacion =
            '''
        Latitud: ${pos.latitude}
        Longitud: ${pos.longitude}
        Altitud: ${pos.altitude}
        Ciudad: ${lugar.locality}
        Provincia/Estado: ${lugar.administrativeArea}
        País: ${lugar.country}
        Código postal: ${lugar.postalCode}
        Calle: ${lugar.street}
        Timestamp: ${pos.timestamp}
        ''';
      });

      if (paisss == 'Estados Unidos') {
        paisss = 'USA';
      }

      //print(" País detectado: $paisss");
    } catch (e) {
      print("❌ Error al obtener ubicación: $e");
      setState(() {
        ubicacion = 'Error: ${e.toString()}';
      });
      return; // Salir si hay error
    }

    try {
      final region = await ObtenerRegion().obtenerregion(token, paisss);
      //print("Región obtenida: $region");
      auth.setIdRegion(region);
    } catch (e) {
      print("❌ Error al obtener región: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;
    double letter = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    double letraa = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.05;
    double icon = orientation == Orientation.portrait ? 45 : 45;
    double textfield = orientation == Orientation.portrait ? screenWidth * 0.1 : screenHeight * 0.35;
    final auth = Provider.of<AuthProvider>(context);
    return Stack(
      children: [
        Scaffold(
          backgroundColor: kIsWeb ? Colors.white : Color(0XFFB1DEF8),
          appBar: AppBar(
            backgroundColor: kIsWeb ? Colors.white : Color(0XFFB1DEF8),
            automaticallyImplyLeading: false,
            title: kIsWeb
                ? HeaderWeb(
                    tipoCambio: tC,
                    isLoading: (value) {
                      setState(() => isLoading = value);
                    },
                  )
                /*Row(
                    children: [
                      Flexible(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: Image.asset(
                            'assets/images/logo_web.png',
                            height: 40,
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            //Flexible(child: FittedBox(child: TextButton(onPressed: (){}, child: Text('')))),
                            Flexible(
                                child: FittedBox(
                                    child: Text(
                              'Europa',
                              style: TextStyle(fontSize: 12),
                            ))),
                            Flexible(child: FittedBox(child: Text('Medio Oriente', style: TextStyle(fontSize: 12)))),
                            Flexible(child: FittedBox(child: Text('Norte América', style: TextStyle(fontSize: 12)))),
                            Flexible(child: FittedBox(child: Text('Asia', style: TextStyle(fontSize: 12)))),
                            Flexible(child: FittedBox(child: Text('Sudamérica', style: TextStyle(fontSize: 12)))),
                            Flexible(child: FittedBox(child: Text('Africa', style: TextStyle(fontSize: 12)))),
                            Flexible(
                                child: FittedBox(
                                    child: TextButton(
                                        onPressed: () async {
                                          setState(() {
                                            isLoading = true;
                                          });
                                          int currentYear = DateTime.now().year;
                                          List<String> numeros = [];
                                          List<String> nombres = [];
                                          List<String> catPaquetes = [];
                                          List<List<String>> unionPaquetes = [];
                                          try {
                                            final response = await CategoriaPaquete().categoriapaquete(auth.token);
                                            numeros = response.map((e) => e[0].toString()).toList();
                                            nombres = response.map((e) => e[1].toString()).toList();
                                            if (kDebugMode) {
                                              //print(numeros);
                                              //print(nombres);
                                            }
                                            for (int i = 0; i < numeros.length; i++) {
                                              final nombreCategoria = nombres[i];
                                              final numeroCategoria = int.parse(numeros[i]);

                                              final response2 = await FiltroDias().filtrodias(auth.token, numeroCategoria, currentYear, 0);
                                              int count = 0;

                                              for (var element in response2) {
                                                if (count >= 7) break;

                                                catPaquetes = [];

                                                catPaquetes.add(nombreCategoria); // 0 CategoriaPertenece
                                                catPaquetes.add(element['ClavePaquete'].toString()); // 1
                                                catPaquetes.add(element['Nombre']); // 2
                                                catPaquetes.add(element['Dias'].toString()); // 3
                                                catPaquetes.add(element['Noches'].toString()); // 4
                                                final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
                                                catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                                                //catPaquetes.add(element['PrecioPublico'].toString()); // 5
                                                catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6
                                                catPaquetes.add(element['Moneda']['Clave']); // 7
                                                catPaquetes.add(element['IdPaquete'].toString()); // 8
                                                //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                                catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); // 9
                                                catPaquetes.add(numeros[i]); // 10
                                                catPaquetes.add(element['Descripcion']); // 11
                                                catPaquetes.add(element['Internacional'].toString()); // 12
                                                catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 13
                                                catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); // 14
                                                catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 15
                                                catPaquetes.add(element['TipoCambioPrevisto'].toString()); // 16

                                                unionPaquetes.add(List.from(catPaquetes));
                                                count++;
                                              }
                                            }
                                          } catch (e) {
                                            if (kDebugMode) {
                                              print("Error: $e");
                                            }
                                          } finally {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }

                                          MixpanelService.instance.track("Salidas por Fecha", properties: {"cantidad_paquetes": unionPaquetes.length});

                                          Navigator.pushNamed((context.mounted) ? context : context, '/searchdate', arguments: {'unionPaquetes': unionPaquetes, 'nombres': nombres, 'numeros': numeros, 'tC': tC});
                                        },
                                        child: Text('Salidas por mes', style: TextStyle(fontSize: 12, color: Colors.black))))),
                          ],
                        ),
                      ),
                    ],
                  )
            */
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[Image.asset('assets/images/logo.png', width: screenWidth * 0.4)],
                  ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: ImagenPerfil(radius: icon / 2),
                  /*
    CircleAvatar(
                    radius: icon / 2,
                    backgroundImage: auth.isLoggedIn
                        //? ((auth.userID != '') ? (auth.fotoPerfilRS != '') ? NetworkImage(auth.fotoPerfilRS) : NetworkImage('https://devservice.grantour.app/api/user/photo/${auth.userID}/${auth.fotoPerfil}/${auth.extension}') : AssetImage('assets/images/avatar.png'))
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
                    MixpanelService.instance.track("Menu Deslizable Home", properties: {});
                    Scaffold.of(context).openEndDrawer();
                  },
                ),
              ),
            ],
          ),
          endDrawer: EndDrawer(tC: tC),
          body: kIsWeb
              ? ListView(
                  children: <Widget>[
                    Continentes(
                      isLoadingg: isLoading,
                      onLoadingChanged: (value) {
                        setState(() => isLoading = value);
                      },
                    ),
                    SizedBox(height: 50),
                    Container(
                      decoration: BoxDecoration(color: Color(0XFFB1DEF8)),
                      child: Padding(padding: EdgeInsets.symmetric(vertical: 40), child: _topDiez()),
                    ),
                    Container(
                      decoration: BoxDecoration(color: Color(0XFFFF8027)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              children: <Widget>[
                                Text(
                                  'APP\nGRANTOUR',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 30),
                                ),
                                Divider(color: Color(0XFF014C82), thickness: 2),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: () {},
                                  child: Text('DESCÁRGALA', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            Image.asset('assets/images/dispositivo_movil.png', width: 500, height: 500),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Paquetes TOP',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letraa),
                          ),
                          SizedBox(height: 40),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(nombreTopCategorias.length, (index) {
                              String categoria = nombreTopCategorias[index].split(' ')[0];
                              List<List<String>> detallesFiltrados = topCategorias.where((detalle) {
                                return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                              }).toList();
                              return Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TOP en ${nombreTopCategorias[index]}',
                                      style: const TextStyle(color: Color(0xFF014C82), fontSize: 22, fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 12),
                                    ...detallesFiltrados.map((detalle) {
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              overlayColor: Colors.transparent, // quita ripple y hover
                                              splashFactory: NoSplash.splashFactory,
                                            ),
                                            onPressed: () async {
                                              if (_isNavigating) return;
                                              setState(() => _isNavigating = true);
                                              try {
                                                //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                                final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                                //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                                String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                List<String> unicos = elementos.toSet().toList();
                                                List<String> conjunto = [
                                                  detalle[2], // 0 Nombre del Paquete
                                                  detalle[3], // 1 Dias
                                                  detalle[4], // 2 Noches
                                                  detalle[5], // 3 PrecioPublico
                                                  detalle[7], // 4 Moneda Clave
                                                  unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim(), // 5 Ciudades,
                                                  detalle[8], // 6 IdPaquete
                                                  detalle[1], // 7 ClavePaquete
                                                  detalle[6], // 8 Moneda ID_Moneda
                                                  detalle[10], // 9 Descripcion
                                                  detalle[11], // 10 Internacional
                                                  detalle[12], // 11 Moneda Proveedor
                                                  detalle[13], // 12 Moneda Proveedor Clave
                                                  detalle[14], // 13 id Objeto Paquete
                                                  detalle[15], // 14 Tipo CambioPrevisto
                                                  detalle[0], // 15 Categoria
                                                ];
                                                if (kDebugMode) {
                                                  //print(conjunto);
                                                  //print(detalle[0]);
                                                  //print(detalle[1]);
                                                }
                                                final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                                Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                              } finally {
                                                if (mounted) {
                                                  setState(() => _isNavigating = false);
                                                }
                                              }
                                            },
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                detalle[2],
                                                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                          ),
                                          Divider(indent: 10, endIndent: 80, thickness: 2.5),
                                        ],
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    /*
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                    child: Row(children: <Widget>[
                      Text(
                        'Paquetes TOP',
                        style: TextStyle(
                          color: Color(0xFF014C82),
                          fontWeight: FontWeight.bold,
                          fontSize: letraa,
                        ),
                      ),
                      SizedBox(height: 20),
                      ...List.generate(nombreTopCategorias.length, (index) {
                        String categoria = nombreTopCategorias[index].split(' ')[0];
                        List<List<String>> detallesFiltrados = topCategorias.where((detalle) {
                          return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                        }).toList();
                        return Column(
                          children: <Widget>[
                            Text(
                              'TOP en ${nombreTopCategorias[index]}',
                              style: TextStyle(color: Color(0xFF014C82), fontSize: 22, fontWeight: FontWeight.bold),
                              //textAlign: TextAlign.right,
                            ),
                            SizedBox(height: 10),
                            ...detallesFiltrados.map(
                              (detalle) {
                                return TextButton(
                                    onPressed: () async{
                                      if (_isNavigating) return;
                                      setState(() => _isNavigating = true);
                                      try {
                                        //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                        final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                        //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                        String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                        List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                        List<String> unicos = elementos.toSet().toList();
                                        List<String> conjunto = [
                                          detalle[2], // 0 Nombre del Paquete
                                          detalle[3], // 1 Dias
                                          detalle[4], // 2 Noches
                                          detalle[5], // 3 PrecioPublico
                                          detalle[7], // 4 Moneda Clave
                                          unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim(), // 5 Ciudades,
                                          detalle[8], // 6 IdPaquete
                                          detalle[1], // 7 ClavePaquete
                                          detalle[6], // 8 Moneda ID_Moneda
                                          detalle[10], // 9 Descripcion
                                          detalle[11], // 10 Internacional
                                          detalle[12], // 11 Moneda Proveedor
                                          detalle[13], // 12 Moneda Proveedor Clave
                                          detalle[14], // 13 id Objeto Paquete
                                          detalle[15], // 14 Tipo CambioPrevisto
                                          detalle[0], // 15 Categoria
                                        ];
                                        if (kDebugMode) {
                                          //print(conjunto);
                                          //print(detalle[0]);
                                          //print(detalle[1]);
                                        }
                                        final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                        Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                      } finally {
                                        if (mounted) {
                                          setState(() => _isNavigating = false);
                                        }
                                      }
                                    },
                                    child: Text(detalle[2],style: TextStyle(color: Colors.black), textAlign: TextAlign.left));
                                //Text(detalle[2], textAlign: TextAlign.justify);
                              },
                            ),
                          ],
                        );
                      }),
                    ]),
                  ),
                  */
                    /*
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Paquetes TOP',
                          style: TextStyle(
                            color: Color(0xFF014C82),
                            fontWeight: FontWeight.bold,
                            fontSize: letraa,
                          ),
                        ),
                        SizedBox(height: 20),
                        ...List.generate(nombreTopCategorias.length, (index) {
                          String categoria = nombreTopCategorias[index].split(' ')[0];
                          List<List<String>> detallesFiltrados = topCategorias.where((detalle) {
                            return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                          }).toList();
                          return
                            Column(
                            children: <Widget>[
                              Text(
                                'TOP en ${nombreTopCategorias[index]}',
                                style: TextStyle(color: Color(0xFF014C82), fontSize: 22, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.right,
                              ),
                              SizedBox(height: 10),
                              ...detallesFiltrados.map(
                                (detalle) {
                                  return Text(detalle[2]);
                                },
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  */
                    SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(color: Color(0XFF014C82)),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 50, vertical: 50),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Todos nuestros viajes incluyen',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: letraa),
                                  ),
                                  SizedBox(height: 25),
                                  ...List.generate(viajesIncluyen.length, (index) {
                                    final isExpanded = expandedIndex == index;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          expandedIndex = isExpanded ? null : index;
                                        });
                                      },
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                letrasViajesIncluyen[index][0],
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: isExpanded ? Colors.white : Colors.white.withAlpha(600)),
                                              ),
                                              SizedBox(width: 10),
                                              Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.white),
                                            ],
                                          ),
                                          SizedBox(height: 8),
                                          AnimatedCrossFade(
                                            duration: Duration(milliseconds: 250),
                                            firstChild: SizedBox(),
                                            secondChild: Padding(
                                              padding: const EdgeInsets.only(bottom: 15),
                                              child: Text(viajesIncluyen[index][1], style: TextStyle(fontSize: 16, color: Colors.white)),
                                            ),
                                            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                          ),
                                          SizedBox(height: 20),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            SizedBox(width: 40),
                            Image.asset('assets/images/viajeros.jpeg', width:50, height: 50),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'Socios comerciales',
                        style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letraa),
                      ),
                    ),
                    SizedBox(height: 20),
                    MarquesinaDelgada(),
                    SizedBox(height: 40),
                    FooterWeb(),
                    /*
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: (BoxDecoration(color: Color(0XFFFF8027))),
                    child: Column(children: <Widget>[
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          TextButton(
                              onPressed: () {},
                              child: Text(
                                'Permisos',
                                style: TextStyle(color: Colors.white),
                              )),
                          TextButton(onPressed: () {}, child: Text('Contacto', style: TextStyle(color: Colors.white))),
                          TextButton(
                              onPressed: () async {
                                final response = await AvisoDePrivacidad().avisodeprivacidad(auth.token);
                                if (kDebugMode) {
                                  print(response);
                                }
                                showDialog(
                                  context: (context.mounted) ? context : context,
                                  builder: (context) => DTerminosYAviso(tyA: response),
                                );
                              },
                              child: Text('Aviso de privacidad', style: TextStyle(color: Colors.white))),
                          TextButton(
                              onPressed: () async {
                                final response = await TerminosYCondiciones().terminosycondiciones(auth.token);
                                //print(response);
                                showDialog(
                                  context: (context.mounted) ? context : context,
                                  builder: (context) => DTerminosYAviso(tyA: response),
                                );
                              },
                              child: Text('Términos y condiciones', style: TextStyle(color: Colors.white))),
                        ],
                      ),
                      SizedBox(height: 15),
                      Text('© Copyright 2025', style: TextStyle(color: Colors.white))
                    ]),
                  )
            */
                  ],
                )
              : ListView(
                  children: <Widget>[
                    Text(
                      'Viajes todo incluido',
                      style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letter),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: textfield),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 17, spreadRadius: 0, offset: Offset(0, 8))],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0))),
                          onPressed: () async {
                            setState(() {
                              isLoading = true;
                            });
                            int currentYear = DateTime.now().year;
                            List<String> numeros = [];
                            List<String> nombres = [];
                            List<String> catPaquetes = [];
                            List<List<String>> unionPaquetes = [];
                            try {
                              final response = await CategoriaPaquete().categoriapaquete(auth.token);
                              numeros = response.map((e) => e[0].toString()).toList();
                              nombres = response.map((e) => e[1].toString()).toList();
                              if (kDebugMode) {
                                //print(numeros);
                                //print(nombres);
                              }
                              for (int i = 0; i < numeros.length; i++) {
                                final nombreCategoria = nombres[i];
                                final numeroCategoria = int.parse(numeros[i]);

                                final response2 = await FiltroDias().filtrodias(auth.token, numeroCategoria, currentYear, 0);
                                int count = 0;

                                for (var element in response2) {
                                  if (count >= 7) break;

                                  catPaquetes = [];

                                  catPaquetes.add(nombreCategoria); // 0 CategoriaPertenece
                                  catPaquetes.add(element['ClavePaquete'].toString()); // 1
                                  catPaquetes.add(element['Nombre']); // 2
                                  catPaquetes.add(element['Dias'].toString()); // 3
                                  catPaquetes.add(element['Noches'].toString()); // 4
                                  final precioPublico = await PrecioPublico().preciopublico(token, element['ClavePaquete'].toString());
                                  catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                                  //catPaquetes.add(element['PrecioPublico'].toString()); // 5
                                  catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6
                                  catPaquetes.add(element['Moneda']['Clave']); // 7
                                  catPaquetes.add(element['IdPaquete'].toString()); // 8
                                  //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                  catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); // 9
                                  catPaquetes.add(numeros[i]); // 10
                                  catPaquetes.add(element['Descripcion']); // 11
                                  catPaquetes.add(element['Internacional'].toString()); // 12
                                  catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); // 13
                                  catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); // 14
                                  catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); // 15
                                  catPaquetes.add(element['TipoCambioPrevisto'].toString()); // 16

                                  unionPaquetes.add(List.from(catPaquetes));
                                  count++;
                                }
                              }
                            } catch (e) {
                              if (kDebugMode) {
                                print("Error: $e");
                              }
                            } finally {
                              setState(() {
                                isLoading = false;
                              });
                            }

                            AppsFlyerService.allEvent('search_general', {'Busqueda': 'General'});

                            MixpanelService.instance.track("Salidas por Fecha", properties: {"cantidad_paquetes": unionPaquetes.length});

                            Navigator.pushNamed((context.mounted) ? context : context, '/searchdate', arguments: {'unionPaquetes': unionPaquetes, 'nombres': nombres, 'numeros': numeros, 'tC': tC});
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Salidas por fecha',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                              ),
                              Icon(Icons.search_rounded, color: Color(0XFFFF8027), size: 30),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    Padding(
                      padding: EdgeInsets.only(left: 20),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            child: Column(
                              children: List.generate(listaStrings.length, (index) {
                                return Column(
                                  children: <Widget>[
                                    Container(
                                      padding: EdgeInsets.all(8.0),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 15),
                                        child: Row(
                                          children: [
                                            Text(
                                              'TOP 10 más vendidos',
                                              style: TextStyle(color: Color(0xFF014C82), fontSize: letter, fontWeight: FontWeight.bold),
                                              textAlign: TextAlign.right,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Stack(
                                      children: <Widget>[
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          controller: _scrollController,
                                          child: Row(
                                            children: pruebas.map((detalle) {
                                              return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                                child: SizedBox(
                                                  width: 175,
                                                  height: 230,
                                                  child: GestureDetector(
                                                    onTap: () async {
                                                      if (_isNavigating) return;
                                                      setState(() => _isNavigating = true);
                                                      try {
                                                        if (kDebugMode) {
                                                          //print(detalle[8]);
                                                        }
                                                        //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                                        //final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                                        //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                                        //String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                        //List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                        //List<String> unicos = elementos.toSet().toList();

                                                        List<String> conjunto = [
                                                          detalle[2], // 0 Nombre del Paquete
                                                          detalle[3], // 1 Dias
                                                          detalle[4], // 2 Noches
                                                          detalle[5], // 3 PrecioPublico
                                                          detalle[7], // 4 Moneda Clave
                                                          detalle[9], // 5 porcentaje Descuento,
                                                          detalle[8], // 6 IdPaquete
                                                          detalle[1], // 7 ClavePaquete
                                                          detalle[6], // 8 Moneda ID_Moneda
                                                          detalle[10], // 9 Descripcion
                                                          detalle[11], // 10 Internacional
                                                          detalle[12], // 11 Moneda Proveedor
                                                          detalle[13], // 12 Moneda Proveedor Clave
                                                          detalle[14], // 13 id Objeto Paquete
                                                          detalle[15], // 14 Tipo CambioPrevisto
                                                          detalle[0], //15 Categoria
                                                        ];
                                                        if (kDebugMode) {
                                                          //print('Este es la Clave del PAquete ${detalle[1]}');
                                                          //print(conjunto);
                                                        }
                                                        final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                                        await Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                                      } finally {
                                                        if (mounted) {
                                                          setState(() => _isNavigating = false);
                                                        }
                                                      }
                                                    },
                                                    child: Stack(
                                                      alignment: Alignment.bottomCenter,
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                          child: PackageImage(url: 'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura', width: 175, height: 230),
                                                          /*
                                                          Image.network(
                                                            'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                            width: 175,
                                                            height: 230,
                                                            fit: BoxFit.cover,
                                                            errorBuilder: (context, error, stackTrace) {
                                                              debugPrint('❌ Error cargando imagen: $error');
                                                              debugPrint('📌 URL: https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura');
                                                              return Image.asset(
                                                                'assets/images/paqueteNuevo.png',
                                                                width: 175,
                                                                height: 230,
                                                                fit: BoxFit.cover,
                                                              );
                                                            },
                                                            loadingBuilder: (context, child, loadingProgress) {
                                                              if (loadingProgress == null) return child;
                                                              return Container(
                                                                width: 175,
                                                                height: 230,
                                                                color: Colors.grey.shade200,
                                                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                              );
                                                            },
                                                          )
                                                          */
                                                        ),
                                                        Align(
                                                          alignment: Alignment.bottomRight,
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.end,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              if (detalle[9] != '0.0')
                                                                Padding(
                                                                  padding: const EdgeInsets.only(right: 5),
                                                                  child: Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                                    decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                                    child: Text(
                                                                      '${formatearNumero(detalle[9])}% de descuento',
                                                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                                    ),
                                                                  ),
                                                                ),
                                                              Container(
                                                                margin: const EdgeInsets.only(bottom: 7, left: 5, right: 5),
                                                                padding: const EdgeInsets.all(4),
                                                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                                                child: Column(
                                                                  mainAxisSize: MainAxisSize.min,
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    Text(detalle[2], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
                                                                    const SizedBox(height: 4),
                                                                    Row(
                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                      children: [
                                                                        Text(
                                                                          '${detalle[3]} días',
                                                                          style: const TextStyle(fontSize: 8.5, color: Color(0xFF7A7474), fontWeight: FontWeight.w600),
                                                                        ),
                                                                        Text(
                                                                          auth.isUSD
                                                                              ? (detalle[7] == 'MXN')
                                                                                    ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                                    : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                              : (detalle[7] == 'MXN')
                                                                              ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                              : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                          style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),

                                                    /*
                                              Card(
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                                child: Column(
                                                  children: [
                                                    Stack(
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: const BorderRadius.all( Radius.circular(15)),
                                                          child: Image.network(
                                                            'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                            width: 175,
                                                            height: 222,
                                                            fit: BoxFit.cover,
                                                            // Muestra un ícono si falla la imagen
                                                            errorBuilder: (context, error, stackTrace) {
                                                              return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                                                            },
                                                            // Muestra un loader mientras carga la imagen
                                                            loadingBuilder: (context, child, loadingProgress) {
                                                              if (loadingProgress == null) return child;
                                                              return Container(
                                                                height: 129,
                                                                width: 190,
                                                                color: Colors.grey.shade200,
                                                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    /*
                                                    Container(
                                                      decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                      child: Padding(
                                                        padding: const EdgeInsets.only(left: 7),
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                              child: Text(detalle[2], style: TextStyle(fontSize: 10.6, fontWeight: FontWeight.w900)),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                      child: Align(
                                                        alignment: Alignment.centerLeft,
                                                        child: Text(
                                                          '${detalle[3]} días',
                                                          style: const TextStyle(fontSize: 9, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                          maxLines: 1,
                                                        ),
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                          color: Color(0XFFFF8027),
                                                          child: Padding(
                                                            padding: EdgeInsets.only(left: 7, right: 7),
                                                            child: const Text(
                                                              '10% de descuento',
                                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Spacer(),
                                                    Padding(
                                                      padding: EdgeInsets.only(right: 10),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                        children: [
                                                          Text(
                                                            auth.isUSD
                                                                ? (detalle[7] == 'MXN')
                                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                : (detalle[7] == 'MXN')
                                                                ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                            style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    */
                                                  ],
                                                ),
                                              ),
                                              */
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                        if (loadingTop)
                                          Container(
                                            color: Color(0XFFB1DEF8),
                                            height: 250,
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                children: List.generate(10, (index) {
                                                  return SizedBox(
                                                    height: 250,
                                                    width: 200,
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(15),
                                                      child: Center(
                                                        child: Image.asset(
                                                          'assets/images/pqttop.gif',
                                                          width: 165,
                                                          height: 200, // tamaño fijo del GIF
                                                          fit: BoxFit.none, // evita escalarlo
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 30),
                                    _buildDots(),
                                  ],
                                );
                              }),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Todos nuestros viajes incluyen:',
                            style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letter),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 10),
                          GridView.builder(
                            itemCount: continentes.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 125, mainAxisExtent: 110, crossAxisSpacing: 10, mainAxisSpacing: 10),
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _mostrarDetalles[index] = !_mostrarDetalles[index];
                                  });
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 4,
                                  color: _mostrarDetalles[index] ? Color(0XFFFF8027) : Colors.white,
                                  child: _mostrarDetalles[index]
                                      ? Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              viajesIncluyen[index][1],
                                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        )
                                      : Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: <Widget>[
                                            Image.asset('assets/images/${viajesIncluyen[index][0]}.gif', width: 70, fit: BoxFit.cover),
                                            Text(
                                              letrasViajesIncluyen[index][0],
                                              style: TextStyle(color: Color(0XFF014C82), fontSize: 19, fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              child: Column(
                                children: List.generate(nombreTopCategorias.length, (index) {
                                  String categoria = nombreTopCategorias[index].split(' ')[0];
                                  pais = nombreTopCategorias[index];
                                  List<List<String>> detallesFiltrados = topCategorias.where((detalle) {
                                    return detalle[0].toLowerCase().contains(categoria.toLowerCase());
                                  }).toList();
                                  bool contieneElemento = detallesFiltrados.expand((e) => e).contains(nombreTopCategorias[index]);
                                  return Column(
                                    children: <Widget>[
                                      contieneElemento
                                          ? Container(
                                              padding: EdgeInsets.all(8.0),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 10),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      'TOP en ${nombreTopCategorias[index]}',
                                                      style: TextStyle(color: Color(0xFF014C82), fontSize: 22, fontWeight: FontWeight.bold),
                                                      textAlign: TextAlign.right,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : SizedBox.shrink(),
                                      Stack(
                                        children: [
                                          if (loadingTop)
                                            Container(
                                              color: Color(0XFFB1DEF8),
                                              height: 250,
                                              child: SingleChildScrollView(
                                                scrollDirection: Axis.horizontal,
                                                child: Row(
                                                  children: List.generate(10, (index) {
                                                    return SizedBox(
                                                      height: 250,
                                                      width: 200,
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(15),
                                                        child: Center(
                                                          child: Image.asset(
                                                            'assets/images/cattops.gif',
                                                            width: 170,
                                                            height: 160, // tamaño fijo del GIF
                                                            fit: BoxFit.none, // evita escalarlo
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                ),
                                              ),
                                            ),
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            controller: (_controllersTop.isNotEmpty && index < _controllersTop.length) ? _controllersTop[index] : null,
                                            child: Column(
                                              children: <Widget>[
                                                Row(
                                                  children: [
                                                    if (detallesFiltrados.isNotEmpty)
                                                      ...detallesFiltrados.map((detalle) {
                                                        //if (index >= _controllersTop.length) return const SizedBox.shrink();
                                                        return Padding(
                                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                                          child: SizedBox(
                                                            width: 200,
                                                            height: 217,
                                                            child: GestureDetector(
                                                              onTap: () async {
                                                                if (_isNavigating) return;
                                                                setState(() => _isNavigating = true);
                                                                try {
                                                                  //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                                                  final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                                                  //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                                                  String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                                                  List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                                                  List<String> unicos = elementos.toSet().toList();
                                                                  List<String> conjunto = [
                                                                    detalle[2], // 0 Nombre del Paquete
                                                                    detalle[3], // 1 Dias
                                                                    detalle[4], // 2 Noches
                                                                    detalle[5], // 3 PrecioPublico
                                                                    detalle[7], // 4 Moneda Clave
                                                                    unicos.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim(), // 5 Ciudades,
                                                                    detalle[8], // 6 IdPaquete
                                                                    detalle[1], // 7 ClavePaquete
                                                                    detalle[6], // 8 Moneda ID_Moneda
                                                                    detalle[10], // 9 Descripcion
                                                                    detalle[11], // 10 Internacional
                                                                    detalle[12], // 11 Moneda Proveedor
                                                                    detalle[13], // 12 Moneda Proveedor Clave
                                                                    detalle[14], // 13 id Objeto Paquete
                                                                    detalle[15], // 14 Tipo CambioPrevisto
                                                                    detalle[0], // 15 Categoria
                                                                  ];
                                                                  if (kDebugMode) {
                                                                    //print(conjunto);
                                                                    //print(detalle[0]);
                                                                    //print(detalle[1]);
                                                                  }
                                                                  final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                                                  Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                                                } finally {
                                                                  if (mounted) {
                                                                    setState(() => _isNavigating = false);
                                                                  }
                                                                }
                                                              },
                                                              child: Stack(
                                                                alignment: Alignment.bottomCenter,
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                                    child: PackageImage(url: 'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura', width: 200, height: 217),
                                                                    /*
                                                                    Image.network(
                                                                      'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                                      width: 200,
                                                                      height: 217,
                                                                      fit: BoxFit.cover,
                                                                      errorBuilder: (context, error, stackTrace) => Image.asset('assets/images/paqueteNuevoCH.png', width: 200, height: 217, fit: BoxFit.cover),
                                                                      loadingBuilder: (context, child, loadingProgress) {
                                                                        if (loadingProgress == null) return child;
                                                                        return Container(
                                                                          width: 200,
                                                                          height: 217,
                                                                          color: Colors.grey.shade200,
                                                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                                        );
                                                                      },
                                                                    ),
                                                                    */
                                                                  ),
                                                                  Align(
                                                                    alignment: Alignment.bottomRight,
                                                                    child: Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                                      mainAxisSize: MainAxisSize.min,
                                                                      children: [
                                                                        if (detalle[9] != '0.0')
                                                                          Padding(
                                                                            padding: const EdgeInsets.only(right: 5),
                                                                            child: Container(
                                                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                                              decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                                              child: Text(
                                                                                '${formatearNumero(detalle[9])}% de descuento',
                                                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        Container(
                                                                          margin: const EdgeInsets.only(bottom: 7, left: 5, right: 5),
                                                                          padding: const EdgeInsets.all(4),
                                                                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                                                          child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: [
                                                                              Text(detalle[2], style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800)),
                                                                              const SizedBox(height: 4),
                                                                              Row(
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Text(
                                                                                    '${detalle[3]} días',
                                                                                    style: const TextStyle(fontSize: 8.5, color: Color(0xFF7A7474), fontWeight: FontWeight.w600),
                                                                                  ),
                                                                                  Text(
                                                                                    auth.isUSD
                                                                                        ? (detalle[7] == 'MXN')
                                                                                              ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                                              : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                                        : (detalle[7] == 'MXN')
                                                                                        ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                                        : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              /*
                                                        Card(
                                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                                          child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Stack(
                                                                children: [
                                                                  ClipRRect(
                                                                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                                                                    child: Image.network(
                                                                      '$baseUrl/Trip/Package/${detalle[1]}/Miniatura',
                                                                      height: 129,
                                                                      width: 190,
                                                                      fit: BoxFit.cover,
                                                                      errorBuilder: (context, error, stackTrace) {
                                                                        return Image.asset('assets/images/paqueteNuevoCH.png', height: 129, width: 190, fit: BoxFit.cover);
                                                                      },
                                                                      loadingBuilder: (context, child, loadingProgress) {
                                                                        if (loadingProgress == null) return child;
                                                                        return Container(
                                                                          height: 129,
                                                                          width: 190,
                                                                          color: Colors.grey.shade200,
                                                                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Container(
                                                                decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                                child: Padding(
                                                                  padding: const EdgeInsets.only(left: 7),
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(
                                                                        child: Text(detalle[2], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                              Padding(
                                                                padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                                child: Align(
                                                                  alignment: Alignment.centerLeft,
                                                                  child: Text(
                                                                    '${detalle[3]} días',
                                                                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                    overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                                    maxLines: 1,
                                                                  ),
                                                                ),
                                                              ),
                                                              Spacer(),
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.end,
                                                                children: [
                                                                  Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                                    color: Color(0XFFFF8027),
                                                                    child: Padding(
                                                                      padding: EdgeInsets.only(left: 7, right: 7),
                                                                      child: const Text(
                                                                        '10% de descuento',
                                                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Spacer(),
                                                              Padding(
                                                                padding: const EdgeInsets.only(right: 10),
                                                                child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                                  children: [
                                                                    Text(
                                                                      auth.isUSD
                                                                          ? (detalle[7] == 'MXN')
                                                                                ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                                : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                          : (detalle[7] == 'MXN')
                                                                          ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                          : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                      style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              Spacer(),
                                                            ],
                                                          ),
                                                        ),
                                                        */
                                                            ),
                                                          ),
                                                        );
                                                      }),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (loadingTopCat)
                                            Container(
                                              color: Color(0XFFB1DEF8),
                                              height: 250,
                                              child: SingleChildScrollView(
                                                scrollDirection: Axis.horizontal,
                                                child: Row(
                                                  children: List.generate(10, (index) {
                                                    return SizedBox(
                                                      height: 250,
                                                      width: 200,
                                                      child: ClipRRect(
                                                        borderRadius: BorderRadius.circular(15),
                                                        child: Center(
                                                          child: Image.asset(
                                                            'assets/images/cattops.gif',
                                                            width: 170,
                                                            height: 160, // tamaño fijo del GIF
                                                            fit: BoxFit.none, // evita escalarlo
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 30),
                                      _buildDotss(detallesFiltrados.length, index < _currentIndexesTop.length ? _currentIndexesTop[index] : 0),
                                      const SizedBox(height: 5),
                                    ],
                                  );
                                }),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(height: 10),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Mejores ofertas',
                              style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letter),
                            ),
                          ),
                          SizedBox(height: 20),
                          Continentes(
                            isLoadingg: isLoading,
                            onLoadingChanged: (value) {
                              setState(() => isLoading = value);
                            },
                          ),
                          /*
                          GridView.builder(
                            itemCount: continentes.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 125, mainAxisExtent: 100, crossAxisSpacing: 10, mainAxisSpacing: 10),
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () async {
                                  setState(() {
                                    isLoading = true;
                                  });
                                  List<String> catPaquetes = [];
                                  List<List<String>> unionPaquetes = [];
                                  late int idCategoria;
                                  try {
                                    String continente = continentes[index][0].toUpperCase();
                                    if (continente == 'MEDIO ORIENTE') {
                                      continente = continentes[index][0].toUpperCase();
                                    } else {
                                      continente = continentes[index][0].toUpperCase().replaceAll(' ', '');
                                    }
                                    final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, continente);
                                    idCategoria = response;
                                    if (kDebugMode) {
                                      //print(response);
                                    }
                                    final response2 = await ClavePaquete().clavepaquete(auth.token, response, auth.idRegion);
                                    for (var element in response2) {
                                      catPaquetes = [];
                                      catPaquetes.add(response.toString()); // 0 CategoriaPertenece
                                      catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                                      catPaquetes.add(element['Nombre']); // 2 Nombre
                                      catPaquetes.add(element['Dias'].toString()); // 3 Dias
                                      catPaquetes.add(element['Noches'].toString()); // 4 Noches
                                      final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                                      catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                                      catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                                      catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                                      catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                                      //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                                      catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                                      catPaquetes.add(element['Descripcion']); //10 Descripcion
                                      catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                                      catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                                      catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                                      catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                                      catPaquetes.add(element['TipoCambioPrevisto'].toString());

                                      unionPaquetes.add(List.from(catPaquetes));
                                    }
                                  } catch (e) {
                                    if (kDebugMode) {
                                      print("Error: $e");
                                    }
                                  } finally {
                                    setState(() {
                                      isLoading = false;
                                    });
                                  }
                                  MixpanelService.instance.track("Continente seleccionado", properties: {"nombre_continente": continentes[index][0], "id_categoria": idCategoria, "cantidad_paquetes": unionPaquetes.length});
                                  Navigator.pushNamed(
                                    (context.mounted) ? context : context,
                                    '/searchregions',
                                    arguments: {'continente': continentes[index][0], 'mes': '', 'numero': 0, 'anio': 2025, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                                  );
                                },
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 4,
                                  color: Color(0xFF014C82),
                                  child: Center(
                                    child: Text(
                                      nomContinentes[index][0],
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, decoration: TextDecoration.underline, decorationColor: Colors.white),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          */
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'Socios comerciales',
                        style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold, fontSize: letter),
                      ),
                    ),
                    SizedBox(height: 10),
                    MarquesinaDelgada(),
                    SizedBox(height: 20),
                  ],
                ),
        ),
        if (isLoading)
          Container(
            color: Color(0XFFB1DEF8),
            width: double.infinity,
            height: double.infinity,
            child: Center(child: Image.asset('assets/images/general.gif', fit: BoxFit.cover)),
          ),
      ],
    );
  }

  Widget _topDiez() {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;
    double letter = orientation == Orientation.portrait ? screenWidth * 0.05 : screenHeight * 0.07;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return kIsWeb
        ? Padding(
            padding: EdgeInsets.only(left: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: Column(
                    children: List.generate(listaStrings.length, (index) {
                      return Column(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.all(8.0),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              child: Row(
                                children: [
                                  Text(
                                    'TOP 10 más vendidos',
                                    style: TextStyle(color: Color(0xFF014C82), fontSize: letter, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.right,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Stack(
                            children: <Widget>[
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                controller: _scrollController,
                                child: Row(
                                  children: pruebas.map((detalle) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: SizedBox(
                                        width: 175,
                                        height: 230,
                                        child: GestureDetector(
                                          onTap: () async {
                                            /*
                                            if (_isNavigating) return;
                                            setState(() => _isNavigating = true);
                                            try {
                                              if (kDebugMode) {
                                                //print(detalle[8]);
                                              }
                                              //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                              //final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                              //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                              //String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                              //List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                              //List<String> unicos = elementos.toSet().toList();

                                              List<String> conjunto = [
                                                detalle[2], // 0 Nombre del Paquete
                                                detalle[3], // 1 Dias
                                                detalle[4], // 2 Noches
                                                detalle[5], // 3 PrecioPublico
                                                detalle[7], // 4 Moneda Clave
                                                detalle[9], // 5 porcentaje Descuento,
                                                detalle[8], // 6 IdPaquete
                                                detalle[1], // 7 ClavePaquete
                                                detalle[6], // 8 Moneda ID_Moneda
                                                detalle[10], // 9 Descripcion
                                                detalle[11], // 10 Internacional
                                                detalle[12], // 11 Moneda Proveedor
                                                detalle[13], // 12 Moneda Proveedor Clave
                                                detalle[14], // 13 id Objeto Paquete
                                                detalle[15], // 14 Tipo CambioPrevisto
                                                detalle[0], //15 Categoria
                                              ];
                                              if (kDebugMode) {
                                                //print('Este es la Clave del PAquete ${detalle[1]}');
                                                //print(conjunto);
                                              }
                                              final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                              await Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                            } finally {
                                              if (mounted) {
                                                setState(() => _isNavigating = false);
                                              }
                                            }
                                            */
                                          },
                                          child: Stack(
                                            alignment: Alignment.bottomCenter,
                                            children: [
                                              ClipRRect(
                                                borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                child: Image.network(
                                                  'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                  width: 175,
                                                  height: 230,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => Image.asset('assets/images/paqueteNuevo.png', width: 175, height: 230, fit: BoxFit.cover),
                                                  loadingBuilder: (context, child, loadingProgress) {
                                                    if (loadingProgress == null) return child;
                                                    return Container(
                                                      width: 175,
                                                      height: 230,
                                                      color: Colors.grey.shade200,
                                                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                    );
                                                  },
                                                ),
                                              ),
                                              Align(
                                                alignment: Alignment.bottomRight,
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    if (detalle[9] != '0')
                                                      Padding(
                                                        padding: const EdgeInsets.only(right: 5),
                                                        child: Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                          decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                          child: Text(
                                                            '${formatearNumero(detalle[9])}% de descuento',
                                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                          ),
                                                        ),
                                                      ),
                                                    Container(
                                                      margin: const EdgeInsets.only(bottom: 7, left: 5, right: 5),
                                                      padding: const EdgeInsets.all(4),
                                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(detalle[2], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
                                                          const SizedBox(height: 4),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Text(
                                                                '${detalle[3]} días',
                                                                style: const TextStyle(fontSize: 8.5, color: Color(0xFF7A7474), fontWeight: FontWeight.w600),
                                                              ),
                                                              Text(
                                                                auth.isUSD
                                                                    ? (detalle[7] == 'MXN')
                                                                          ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                          : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                    : (detalle[7] == 'MXN')
                                                                    ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                    : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          /*
                                              Card(
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                                child: Column(
                                                  children: [
                                                    Stack(
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: const BorderRadius.all( Radius.circular(15)),
                                                          child: Image.network(
                                                            'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                            width: 175,
                                                            height: 222,
                                                            fit: BoxFit.cover,
                                                            // Muestra un ícono si falla la imagen
                                                            errorBuilder: (context, error, stackTrace) {
                                                              return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                                                            },
                                                            // Muestra un loader mientras carga la imagen
                                                            loadingBuilder: (context, child, loadingProgress) {
                                                              if (loadingProgress == null) return child;
                                                              return Container(
                                                                height: 129,
                                                                width: 190,
                                                                color: Colors.grey.shade200,
                                                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    /*
                                                    Container(
                                                      decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                      child: Padding(
                                                        padding: const EdgeInsets.only(left: 7),
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                              child: Text(detalle[2], style: TextStyle(fontSize: 10.6, fontWeight: FontWeight.w900)),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                      child: Align(
                                                        alignment: Alignment.centerLeft,
                                                        child: Text(
                                                          '${detalle[3]} días',
                                                          style: const TextStyle(fontSize: 9, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                          maxLines: 1,
                                                        ),
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                          color: Color(0XFFFF8027),
                                                          child: Padding(
                                                            padding: EdgeInsets.only(left: 7, right: 7),
                                                            child: const Text(
                                                              '10% de descuento',
                                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Spacer(),
                                                    Padding(
                                                      padding: EdgeInsets.only(right: 10),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                        children: [
                                                          Text(
                                                            auth.isUSD
                                                                ? (detalle[7] == 'MXN')
                                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                : (detalle[7] == 'MXN')
                                                                ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                            style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    */
                                                  ],
                                                ),
                                              ),
                                              */
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              if (loadingTop)
                                Container(
                                  color: Color(0XFFB1DEF8),
                                  height: 250,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(10, (index) {
                                        return SizedBox(
                                          height: 250,
                                          width: 200,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: Center(
                                              child: Image.asset(
                                                'assets/images/pqttop.gif',
                                                width: 165,
                                                height: 200, // tamaño fijo del GIF
                                                fit: BoxFit.none, // evita escalarlo
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 30),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 30),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[ElevatedButton(onPressed: () {}, child: Text('Ver más'))],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                );
              },
            ),
          )
        : Padding(
            padding: EdgeInsets.only(left: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: Column(
                    children: List.generate(listaStrings.length, (index) {
                      return Column(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.all(8.0),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              child: Row(
                                children: [
                                  Text(
                                    'TOP 10 más vendidos',
                                    style: TextStyle(color: Color(0xFF014C82), fontSize: letter, fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.right,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Stack(
                            children: <Widget>[
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                controller: _scrollController,
                                child: Row(
                                  children: pruebas.map((detalle) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: SizedBox(
                                        width: 175,
                                        height: 230,
                                        child: GestureDetector(
                                          onTap: () async {
                                            if (_isNavigating) return;
                                            setState(() => _isNavigating = true);
                                            try {
                                              if (kDebugMode) {
                                                //print(detalle[8]);
                                              }
                                              //final response = await DetallePaquete().detallepaquete(auth.token, int.parse(detalle[8]));
                                              //final response2 = await Destinos().destinos(auth.token, int.parse(detalle[8]));
                                              //final response3 = await ItinerarioPaquete().itinerariopaquete(auth.token, int.parse(detalle[8]));
                                              //String ciudades = response2.toString().replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
                                              //List<String> elementos = ciudades.split(',').map((e) => e.trim()).toList();
                                              //List<String> unicos = elementos.toSet().toList();

                                              List<String> conjunto = [
                                                detalle[2], // 0 Nombre del Paquete
                                                detalle[3], // 1 Dias
                                                detalle[4], // 2 Noches
                                                detalle[5], // 3 PrecioPublico
                                                detalle[7], // 4 Moneda Clave
                                                detalle[9], // 5 porcentaje Descuento,
                                                detalle[8], // 6 IdPaquete
                                                detalle[1], // 7 ClavePaquete
                                                detalle[6], // 8 Moneda ID_Moneda
                                                detalle[10], // 9 Descripcion
                                                detalle[11], // 10 Internacional
                                                detalle[12], // 11 Moneda Proveedor
                                                detalle[13], // 12 Moneda Proveedor Clave
                                                detalle[14], // 13 id Objeto Paquete
                                                detalle[15], // 14 Tipo CambioPrevisto
                                                detalle[0], //15 Categoria
                                              ];
                                              if (kDebugMode) {
                                                //print('Este es la Clave del PAquete ${detalle[1]}');
                                                //print(conjunto);
                                              }
                                              final precioMensual = await MensualidadesPrecioPublico().mensualidadespreciopublico(auth.token, detalle[1], auth.idRegion);
                                              await Navigator.pushNamed((context.mounted) ? context : context, '/select', arguments: {'conjunto': conjunto, 'tC': tC, 'precioMensual': precioMensual});
                                            } finally {
                                              if (mounted) {
                                                setState(() => _isNavigating = false);
                                              }
                                            }
                                          },
                                          child: Stack(
                                            alignment: Alignment.bottomCenter,
                                            children: [
                                              ClipRRect(
                                                borderRadius: const BorderRadius.all(Radius.circular(10)),
                                                child: Image.network(
                                                  'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                  width: 175,
                                                  height: 230,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    print('❌ Error cargando imagen: $error');
                                                    print('📌 URL: https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura');
                                                    return Image.asset('assets/images/paqueteNuevo.png', width: 175, height: 230, fit: BoxFit.cover);
                                                  },
                                                  loadingBuilder: (context, child, loadingProgress) {
                                                    if (loadingProgress == null) return child;
                                                    return Container(
                                                      width: 175,
                                                      height: 230,
                                                      color: Colors.grey.shade200,
                                                      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                    );
                                                  },
                                                ),
                                              ),
                                              Align(
                                                alignment: Alignment.bottomRight,
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    if (detalle[9] != '0.0' && detalle[9] != '0')
                                                      Padding(
                                                        padding: const EdgeInsets.only(right: 5),
                                                        child: Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                          decoration: BoxDecoration(color: const Color(0XFFFF8027), borderRadius: BorderRadius.circular(10)),
                                                          child: Text(
                                                            '${formatearNumero(detalle[9])}% de descuento',
                                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                          ),
                                                        ),
                                                      ),
                                                    Container(
                                                      margin: const EdgeInsets.only(bottom: 7, left: 5, right: 5),
                                                      padding: const EdgeInsets.all(4),
                                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(detalle[2], style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800)),
                                                          const SizedBox(height: 4),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Text(
                                                                '${detalle[3]} días',
                                                                style: const TextStyle(fontSize: 8.5, color: Color(0xFF7A7474), fontWeight: FontWeight.w600),
                                                              ),
                                                              Text(
                                                                auth.isUSD
                                                                    ? (detalle[7] == 'MXN')
                                                                          ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                          : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                    : (detalle[7] == 'MXN')
                                                                    ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                    : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                                style: const TextStyle(fontSize: 9.5, color: Color(0xFF014C82), fontWeight: FontWeight.bold),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          /*
                                              Card(
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                                child: Column(
                                                  children: [
                                                    Stack(
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius: const BorderRadius.all( Radius.circular(15)),
                                                          child: Image.network(
                                                            'https://service.dooddo.com/api/Trip/Package/${detalle[1]}/Miniatura',
                                                            width: 175,
                                                            height: 222,
                                                            fit: BoxFit.cover,
                                                            // Muestra un ícono si falla la imagen
                                                            errorBuilder: (context, error, stackTrace) {
                                                              return Image.asset('assets/images/paqueteNuevo.png', height: 129, width: 190, fit: BoxFit.cover);
                                                            },
                                                            // Muestra un loader mientras carga la imagen
                                                            loadingBuilder: (context, child, loadingProgress) {
                                                              if (loadingProgress == null) return child;
                                                              return Container(
                                                                height: 129,
                                                                width: 190,
                                                                color: Colors.grey.shade200,
                                                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    /*
                                                    Container(
                                                      decoration: BoxDecoration(color: Color(0XFFFF8027)),
                                                      child: Padding(
                                                        padding: const EdgeInsets.only(left: 7),
                                                        child: Row(
                                                          children: [
                                                            Expanded(
                                                              child: Text(detalle[2], style: TextStyle(fontSize: 10.6, fontWeight: FontWeight.w900)),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(left: 10, top: 2.5),
                                                      child: Align(
                                                        alignment: Alignment.centerLeft,
                                                        child: Text(
                                                          '${detalle[3]} días',
                                                          style: const TextStyle(fontSize: 9, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          overflow: TextOverflow.ellipsis, // evita desbordes si es muy largo
                                                          maxLines: 1,
                                                        ),
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 1),
                                                          color: Color(0XFFFF8027),
                                                          child: Padding(
                                                            padding: EdgeInsets.only(left: 7, right: 7),
                                                            child: const Text(
                                                              '10% de descuento',
                                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 9),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Spacer(),
                                                    Padding(
                                                      padding: EdgeInsets.only(right: 10),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.end,
                                                        children: [
                                                          Text(
                                                            auth.isUSD
                                                                ? (detalle[7] == 'MXN')
                                                                      ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}'
                                                                      : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) * double.parse(tC))} MXN'
                                                                : (detalle[7] == 'MXN')
                                                                ? 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]) / double.parse(tC))} USD'
                                                                : 'Desde: \$${NumberFormat("#,###", "en_US").format(double.parse(detalle[5]))} ${detalle[7]}',
                                                            style: TextStyle(fontSize: 11.5, color: Color(0xFF014C82), fontWeight: FontWeight.w600),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Spacer(),
                                                    */
                                                  ],
                                                ),
                                              ),
                                              */
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              if (loadingTop)
                                Container(
                                  color: Color(0XFFB1DEF8),
                                  height: 250,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(10, (index) {
                                        return SizedBox(
                                          height: 250,
                                          width: 200,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(15),
                                            child: Center(
                                              child: Image.asset(
                                                'assets/images/pqttop.gif',
                                                width: 165,
                                                height: 200, // tamaño fijo del GIF
                                                fit: BoxFit.none, // evita escalarlo
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          _buildDots(),
                        ],
                      );
                    }),
                  ),
                );
              },
            ),
          );
  }
}

class PackageImage extends StatefulWidget {
  final String url;
  final double width;
  final double height;

  const PackageImage({super.key, required this.url, required this.width, required this.height});

  @override
  State<PackageImage> createState() => _PackageImageState();
}

class _PackageImageState extends State<PackageImage> with AutomaticKeepAliveClientMixin {
  late Future<Uint8List> _imageFuture;

  @override
  void initState() {
    super.initState();
    _imageFuture = fetchImage(widget.url);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // requerido por KeepAlive

    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }

        if (snapshot.hasError) {
          return Image.asset('assets/images/paqueteNuevo.png', width: widget.width, height: widget.height, fit: BoxFit.cover);
        }

        return Image.memory(snapshot.data!, width: widget.width, height: widget.height, fit: BoxFit.cover, cacheWidth: 400);
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class Continentes extends StatefulWidget {
  final bool isLoadingg;
  final Function(bool) onLoadingChanged;
  const Continentes({super.key, required this.isLoadingg, required this.onLoadingChanged});
  @override
  State<Continentes> createState() => _Continentes();
}

class _Continentes extends State<Continentes> {
  bool isLoading = false;
  String tC = '';
  List<List<String>> nomContinentes = [
    ['Europa'],
    ['Medio\nOriente'],
    ['Norte\nAmérica'],
    ['Asia'],
    ['Sudamérica'],
    ['África'],
  ];
  List<List<String>> continentes = [
    ['Europa'],
    ['Medio oriente'],
    ['Norte américa'],
    ['Asia'],
    ['Sud américa'],
    ['África'],
  ];
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    double screenWidth = MediaQuery.of(context).size.width;
    double targetWidth = screenWidth * 0.80;
    double horizontalPadding = (screenWidth - targetWidth) / 2;
    return kIsWeb
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: GridView.builder(
                  itemCount: continentes.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 1),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () async {
                        widget.onLoadingChanged(true);
                        List<String> catPaquetes = [];
                        List<List<String>> unionPaquetes = [];
                        late int idCategoria;
                        try {
                          String continente = continentes[index][0].toUpperCase();
                          if (continente == 'MEDIO ORIENTE') {
                            continente = continentes[index][0].toUpperCase();
                          } else {
                            continente = continentes[index][0].toUpperCase().replaceAll(' ', '');
                          }
                          final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, continente);
                          idCategoria = response;
                          if (kDebugMode) {
                            //print(response);
                          }
                          final response2 = await ClavePaquete().clavepaquete(auth.token, response, auth.idRegion);
                          for (var element in response2) {
                            catPaquetes = [];
                            catPaquetes.add(response.toString()); // 0 CategoriaPertenece
                            catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                            catPaquetes.add(element['Nombre']); // 2 Nombre
                            catPaquetes.add(element['Dias'].toString()); // 3 Dias
                            catPaquetes.add(element['Noches'].toString()); // 4 Noches
                            final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                            catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                            catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                            catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                            catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                            catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                            catPaquetes.add(element['Descripcion']); //10 Descripcion
                            catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                            catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                            catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                            catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                            catPaquetes.add(element['TipoCambioPrevisto'].toString());
                            final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                            catPaquetes.add(destinosResponse.toString()); //16

                            unionPaquetes.add(List.from(catPaquetes));
                          }
                          tC = await TipodeCambio().tipodecambio(token);
                        } catch (e) {
                          if (kDebugMode) {
                            print("Error: $e");
                          }
                        } finally {
                          widget.onLoadingChanged(false);
                        }
                        MixpanelService.instance.track("Continente seleccionado", properties: {"nombre_continente": continentes[index][0], "id_categoria": idCategoria, "cantidad_paquetes": unionPaquetes.length});
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchRegionsWeb(unionPaquetes: unionPaquetes, tC: tC),
                          ),
                        );
                        /*
                        Navigator.pushNamed(
                          (context.mounted) ? context : context,
                          '/searchregions',
                          arguments: {'continente': continentes[index][0], 'mes': '', 'numero': 0, 'anio': 2025, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                        );
                        */
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/${nomContinentes[index][0]}.jpeg',
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.2),
                                    Colors.black.withOpacity(0.7),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Spacer(),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      nomContinentes[index][0],
                                      textAlign: TextAlign.left,
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: <Widget>[
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Ver más',
                                          textAlign: TextAlign.left,
                                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      /*
                                  Icon(Icons.arrow_forward_ios, size: subtitleSize,
                                    color: Colors.white,),
                                  */
                                    ],
                                  ),
                                  Spacer(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          )
        : GridView.builder(
            itemCount: continentes.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 125, mainAxisExtent: 100, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  widget.onLoadingChanged(true);
                  List<String> catPaquetes = [];
                  List<List<String>> unionPaquetes = [];
                  late int idCategoria;
                  try {
                    String continente = continentes[index][0].toUpperCase();
                    if (continente == 'MEDIO ORIENTE') {
                      continente = continentes[index][0].toUpperCase();
                    } else {
                      continente = continentes[index][0].toUpperCase().replaceAll(' ', '');
                    }
                    final response = await NuevoCategoriaPaquete().categoriapaquete(auth.token, continente);
                    idCategoria = response;
                    if (kDebugMode) {
                      //print(response);
                    }
                    final response2 = await ClavePaquete().clavepaquete(auth.token, response, auth.idRegion);
                    for (var element in response2) {
                      catPaquetes = [];
                      catPaquetes.add(response.toString()); // 0 CategoriaPertenece
                      catPaquetes.add(element['ClavePaquete'].toString()); // 1 ClavePaquete
                      catPaquetes.add(element['Nombre']); // 2 Nombre
                      catPaquetes.add(element['Dias'].toString()); // 3 Dias
                      catPaquetes.add(element['Noches'].toString()); // 4 Noches
                      final precioPublico = await PrecioPublico().preciopublico(auth.token, element['ClavePaquete'].toString());
                      catPaquetes.add(precioPublico['PrecioPublico'].toString()); // 5 PrecioPublico
                      catPaquetes.add(element['Moneda']['id_moneda'].toString()); // 6 Moneda id_moneda
                      catPaquetes.add(element['Moneda']['Clave']); // 7 Moneda Clave
                      catPaquetes.add(element['IdPaquete'].toString()); // 8 idPaquete
                      //final destinosResponse = await Destinos().destinos(auth.token, element['IdPaquete']);
                      catPaquetes.add(precioPublico['PorcentajeDescuento'].toString()); //9 Destinos
                      catPaquetes.add(element['Descripcion']); //10 Descripcion
                      catPaquetes.add(element['Internacional'].toString()); // 11 Internacional
                      catPaquetes.add(element['MonedaPagoProveedor']['id_moneda'].toString()); //12 Moneda Provedor id_moneda
                      catPaquetes.add(element['MonedaPagoProveedor']['Clave'].toString()); //13 Moneda Proveedor Clave
                      catPaquetes.add(element['envioPaqueteProveedor']['IdObjeto'].toString()); //14 ID Objeto
                      catPaquetes.add(element['TipoCambioPrevisto'].toString());

                      unionPaquetes.add(List.from(catPaquetes));
                    }
                    tC = await TipodeCambio().tipodecambio(token);
                  } catch (e) {
                    if (kDebugMode) {
                      print("Error: $e");
                    }
                  } finally {
                    widget.onLoadingChanged(false);
                  }
                  AppsFlyerService.allEvent('search_Categorias', {'id_Categoria': 'Categoria: $idCategoria', 'Busqueda de Categoria': 'Nombre de la Categoria: ${continentes[index][0]}'});
                  MixpanelService.instance.track("Continente seleccionado", properties: {"nombre_continente": continentes[index][0], "id_categoria": idCategoria, "cantidad_paquetes": unionPaquetes.length});
                  Navigator.pushNamed(
                    (context.mounted) ? context : context,
                    '/searchregions',
                    arguments: {'continente': continentes[index][0], 'mes': '', 'numero': 0, 'anio': 2025, 'unionPaquetes': unionPaquetes, 'categoriaPaquete': idCategoria, 'tC': tC},
                  );
                },
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 4,
                  color: Color(0xFF014C82),
                  child: Center(
                    child: Text(
                      nomContinentes[index][0],
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, decoration: TextDecoration.underline, decorationColor: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          );
  }
}

class MarquesinaDelgada extends StatefulWidget {
  const MarquesinaDelgada({super.key});

  @override
  State<MarquesinaDelgada> createState() => _MarquesinaDelgadaState();
}

class _MarquesinaDelgadaState extends State<MarquesinaDelgada> {
  late ScrollController _scrollController;
  Timer? _timer;

  final List<String> logos = [
    'assets/images/aeromexico.png',
    'assets/images/british.png',
    'assets/images/emirates.png',
    'assets/images/aircanada.png',
    'assets/images/airfrance.png',
    'assets/images/americanairlines.png',
    'assets/images/avianca.png',
    'assets/images/iberia.png',
    'assets/images/klm.png',
    'assets/images/lufthansa.png',
    'assets/images/turkish.png',
    'assets/images/united.png',
    'assets/images/volaris.png',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() {
    const scrollSpeed = 0.3;
    const duration = Duration(milliseconds: 16);

    _timer = Timer.periodic(duration, (_) {
      if (!_scrollController.hasClients) return;

      double maxScroll = _scrollController.position.maxScrollExtent;
      double current = _scrollController.offset;

      if (current >= maxScroll) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(current + scrollSpeed);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repeatedLogos = [...logos, ...logos, ...logos];

    return Container(
      height: 80,
      color: Colors.white,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        itemCount: repeatedLogos.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(width: 180, child: Image.asset(repeatedLogos[index % logos.length], fit: BoxFit.contain)),
          );
        },
      ),
    );
  }
}

/*
class Favoritos extends StatefulWidget {
  //final List<List<String>> favoritos = [];
  //final List<Map<String, dynamic>> favoritos;
  const Favoritos({super.key, required favoritos});
  @override
  State<Favoritos> createState() => _Favoritos();
}

class _Favoritos extends State<Favoritos> {
  List<List<String>> favoritos = [];
  /*
  List<List<String>> favoritos = [
    ['40001', 'Europa Perfecta', 'España, Francia, Londres, Bélgica, Zurich, Venecia, ...', '3011', 'USD', '3750', 'USD'],
    ['40001', 'Corazón de Europa', 'Francia, Bélgica, Holanda,Alemania', '3011', 'USD', '3750', 'USD'],
  ];
  */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0XFFB1DEF8),
      appBar: AppBar(
        backgroundColor: Color(0XFFB1DEF8),
        title: Row(
          children: <Widget>[
            Text(
              'Favoritos',
              style: TextStyle(color: Color(0xFF014C82), fontWeight: FontWeight.bold),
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
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: <Widget>[
            if (favoritos.isEmpty)
              Column(
                children: <Widget>[
                  SizedBox(height: 70),
                  Text(
                    'Upss... por el momento no has guardado ningún viaje.',
                    style: TextStyle(color: Color(0XFF014C82), fontSize: 30, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 20),
                  Text(
                    '¡Es momento de empezar!',
                    style: TextStyle(color: Color(0XFFFF8027), fontSize: 30, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            if (favoritos.isNotEmpty)
              Column(
                children: <Widget>[
                  Text('${favoritos.length} tours guardados'),
                  SizedBox(height: 20),
                  SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: favoritos.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      if (kDebugMode) {
                                        print("Elemento clickeado");
                                      }
                                    },
                                    child: Card(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      elevation: 4,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.white),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(16),
                                              child: Image.network('https://service.dooddo.com/api/Trip/Package/40001/Miniatura', width: 150, height: 150, fit: BoxFit.cover),
                                            ),
                                            SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: <Widget>[
                                                      Text(favoritos[index][1], style: const TextStyle(fontWeight: FontWeight.bold)),
                                                      IconButton(onPressed: () {}, icon: Image.asset('assets/images/heartf.png', width: 25, height: 25)),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Icon(Icons.location_on, color: Colors.blueAccent, size: 18),
                                                      SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(favoritos[index][2], style: const TextStyle(fontSize: 14, color: Colors.indigo)),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      Text("Desde: ${favoritos[index][3]}"),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        favoritos[index][5],
                                                        style: TextStyle(color: Colors.orange, decoration: TextDecoration.lineThrough),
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
          ],
        ),
      ),
    );
  }
}
*/
