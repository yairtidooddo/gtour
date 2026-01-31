import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

class FolderResult {
  final String path;
  final bool wasNew;

  FolderResult({required this.path, required this.wasNew});
}

class ShowPdfPage extends StatefulWidget {
  final Uint8List pdfData;
  final String nombreDoc;

  const ShowPdfPage({super.key, required this.pdfData, required this.nombreDoc});

  @override
  State<ShowPdfPage> createState() => _ShowPdfPageState();
}

class _ShowPdfPageState extends State<ShowPdfPage> {
  //final Uint8List pdfData;
  /*
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>(); // Crear la key
*/
  //ShowPdfPage({super.key, required this.pdfData});
/*
  Future<FolderResult?> createFolder() async {
    PermissionStatus status = await Permission.storage.request();
    if (status.isGranted) {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory != null) {
        String folderPath = '${directory.path}/GranTour';
        Directory newFolder = Directory(folderPath);

        bool created = false;
        if (!await newFolder.exists()) {
          await newFolder.create();
          print('Carpeta creada en $folderPath');
          created = true; // Se acaba de crear
        } else {
          print('La carpeta ya existe');
        }
        // ✅ Retorna la ruta y el estado
        return FolderResult(path: folderPath, wasNew: created);
      }
    } else {
      print('Permiso denegado para acceder al almacenamiento');
    }
    return null;
  }

  Future<String> savePdfToFile(Uint8List pdfData) async {
    await createFolder();

    Directory directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
    } else if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      throw 'Plataforma no soportada';
    }
    String folderPath = '${directory.path}/GranTour';
    Directory newFolder = Directory(folderPath);

    if (!await newFolder.exists()) {
      await newFolder.create();
    }

    final file = File('$folderPath/document.pdf');
    await file.writeAsBytes(pdfData);

    return file.path;
  }

  Future<void> downloadPdf(Uint8List pdfData) async {
    // 1. Obtiene la ruta del archivo y maneja la creación de la carpeta
    final FolderResult? folderResult = await createFolder();

    if (folderResult == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: Permiso de almacenamiento denegado.')),
      );
      return;
    }

    // 2. Si la carpeta fue creada por primera vez, muestra un mensaje (AQUÍ ESTÁ TU SOLUCIÓN)
    if (folderResult.wasNew) {
      if (!mounted) return; // Chequeo de seguridad
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Carpeta creada: ${folderResult.path}'),
          duration: Duration(seconds: 4),
        ),
      );
      // Opcional: Esperar un momento para que el usuario lea el primer mensaje
      await Future.delayed(Duration(seconds: 1));
    }

    // 3. Guarda el PDF (usando la ruta segura que ya tenemos)
    String folderPath = folderResult.path;
    final filePath = '$folderPath/document.pdf';
    final file = File(filePath);
    await file.writeAsBytes(pdfData);


    // 4. Muestra el mensaje de descarga.
    if (!mounted) return; // Chequeo de seguridad

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars(); // Limpia el Snackbar de 'Carpeta creada'
    messenger?.showSnackBar(
      SnackBar(
        content: Text('PDF descargado con éxito en: $filePath'),
        duration: Duration(seconds: 5),
      ),
    );
  }

  */
  Future<Directory> getDownloadsDirectory() async {
    if (Platform.isAndroid) {
      final directory = Directory("/storage/emulated/0/Download");
      if (await directory.exists()) return directory;
    }

    // Android 13+ fallback
    return await getApplicationDocumentsDirectory();
  }

  Future<FolderResult?> createVisibleFolder() async {
    Directory? baseDir;
    if (Platform.isAndroid) {
      final downloadsDir = await getDownloadsDirectory();
      final mainFolder = Directory("${downloadsDir.path}/GranTour");
      if (!await mainFolder.exists()) {
        await mainFolder.create(recursive: true);
      }

      final subFolder = Directory("${mainFolder.path}/Archivos");
      if (!await subFolder.exists()) {
        await subFolder.create(recursive: true);
      }

      bool created = false;

      if (!await mainFolder.exists()) {
        await mainFolder.create(recursive: true);
        created = true;
        print("📁 Carpeta general creada: ${mainFolder.path}");
      } else {
        print("📁 Carpeta general ya existe");
      }

      return FolderResult(path: mainFolder.path, wasNew: created);
    }

    // iOS sigue igual (sandbox App)
    if (Platform.isIOS) {
      baseDir = await getApplicationDocumentsDirectory();
      final targetFolder = Directory("${baseDir.path}/Wallet");

      bool created = false;

      if (!await targetFolder.exists()) {
        await targetFolder.create(recursive: true);
        created = true;
      }

      return FolderResult(path: targetFolder.path, wasNew: created);
    }

    return null;
  }

  Future<String> savePdfToFile(Uint8List pdfData) async {
    final folder = await createVisibleFolder();

    if (folder == null) throw "No se pudo crear la carpeta.";

    final file = File("${folder.path}/${widget.nombreDoc}.pdf");

    await file.writeAsBytes(pdfData);

    return file.path;
  }

  Future<void> downloadPdf(Uint8List pdfData) async {
    final folderResult = await createVisibleFolder();

    if (folderResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: permisos denegados.')),
      );
      return;
    }

    final filePath = "${folderResult.path}/${widget.nombreDoc}.pdf";
    final file = File(filePath);
    await file.writeAsBytes(pdfData);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    if (folderResult.wasNew) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("Carpeta creada en: ${folderResult.path}"),
          duration: Duration(seconds: 3),
        ),
      );
      await Future.delayed(Duration(seconds: 1));
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text("PDF guardado en: $filePath"),
        duration: Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //key: scaffoldMessengerKey,
      appBar: AppBar(
        title: Text("Visualizar PDF"),
        actions: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () async {
                  await Share.shareXFiles([XFile(await savePdfToFile(widget.pdfData))], text: 'Aquí está el PDF que quería compartir');
                },
              ),
              IconButton(
                icon: Icon(FontAwesomeIcons.download),
                onPressed: () async {
                  await downloadPdf(widget.pdfData);
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PDFView(
              pdfData: widget.pdfData,
            ),
          ),
        ],
      ),
    );
  }
}

class ShowPdfVouchers extends StatefulWidget {
  final Uint8List pdfData;
  final String nombreDoc;

  const ShowPdfVouchers({super.key, required this.pdfData, required this.nombreDoc});

  @override
  State<ShowPdfVouchers> createState() => _ShowPdfVouchers();
}

class _ShowPdfVouchers extends State<ShowPdfVouchers> {
  Future<FolderResult?> createVisibleFolder() async {
    Directory? baseDir;
    if (Platform.isAndroid) {
      await Permission.storage.request();

      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }

      final Directory mainDir = Directory("/storage/emulated/0/GranTour");

      bool created = false;

      if (!await mainDir.exists()) {
        await mainDir.create(recursive: true);
        created = true;
        print("📁 Carpeta general creada: ${mainDir.path}");
      } else {
        print("📁 Carpeta general ya existe");
      }

      return FolderResult(path: mainDir.path, wasNew: created);
    }

    if (Platform.isIOS) {
      baseDir = await getApplicationDocumentsDirectory();
      final targetFolder = Directory("${baseDir.path}/Vouchers");

      bool created = false;

      if (!await targetFolder.exists()) {
        await targetFolder.create(recursive: true);
        created = true;
      }

      return FolderResult(path: targetFolder.path, wasNew: created);
    }

    return null;
  }

  Future<String> savePdfToFile(Uint8List pdfData) async {
    final folder = await createVisibleFolder();

    if (folder == null) throw "No se pudo crear la carpeta.";

    final file = File("${folder.path}/${widget.nombreDoc}.pdf");

    await file.writeAsBytes(pdfData);

    return file.path;
  }

  Future<void> downloadPdf(Uint8List pdfData) async {
    final folderResult = await createVisibleFolder();

    if (folderResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: permisos denegados.')),
      );
      return;
    }

    final filePath = "${folderResult.path}/${widget.nombreDoc}.pdf";
    final file = File(filePath);
    await file.writeAsBytes(pdfData);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    if (folderResult.wasNew) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("Carpeta creada en: ${folderResult.path}"),
          duration: Duration(seconds: 3),
        ),
      );
      await Future.delayed(Duration(seconds: 1));
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text("PDF guardado en: $filePath"),
        duration: Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //key: scaffoldMessengerKey,
      appBar: AppBar(
        title: Text("Visualizar PDF"),
        actions: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () async {
                  await Share.shareXFiles([XFile(await savePdfToFile(widget.pdfData))], text: 'Aquí está el PDF que quería compartir');
                },
              ),
              IconButton(
                icon: Icon(FontAwesomeIcons.download),
                onPressed: () async {
                  await downloadPdf(widget.pdfData);
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PDFView(
              pdfData: widget.pdfData,
            ),
          ),
        ],
      ),
    );
  }
}

class ShowPdfFacturas extends StatefulWidget {
  final Uint8List pdfData;
  final String nombreDoc;

  const ShowPdfFacturas({super.key, required this.pdfData, required this.nombreDoc});

  @override
  State<ShowPdfFacturas> createState() => _ShowPdfFacturas();
}

class _ShowPdfFacturas extends State<ShowPdfFacturas> {
  Future<FolderResult?> createVisibleFolder() async {
    Directory? baseDir;
    if (Platform.isAndroid) {
      await Permission.storage.request();

      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }

      final Directory mainDir = Directory("/storage/emulated/0/GranTour");

      bool created = false;

      if (!await mainDir.exists()) {
        await mainDir.create(recursive: true);
        created = true;
        print("📁 Carpeta general creada: ${mainDir.path}");
      } else {
        print("📁 Carpeta general ya existe");
      }

      return FolderResult(path: mainDir.path, wasNew: created);
    }

    if (Platform.isIOS) {
      baseDir = await getApplicationDocumentsDirectory();
      final targetFolder = Directory("${baseDir.path}/Facturas");

      bool created = false;

      if (!await targetFolder.exists()) {
        await targetFolder.create(recursive: true);
        created = true;
      }

      return FolderResult(path: targetFolder.path, wasNew: created);
    }

    return null;
  }

  Future<String> savePdfToFile(Uint8List pdfData) async {
    final folder = await createVisibleFolder();

    if (folder == null) throw "No se pudo crear la carpeta.";

    final file = File("${folder.path}/${widget.nombreDoc}.pdf");

    await file.writeAsBytes(pdfData);

    return file.path;
  }

  Future<void> downloadPdf(Uint8List pdfData) async {
    final folderResult = await createVisibleFolder();

    if (folderResult == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: permisos denegados.')),
      );
      return;
    }

    final filePath = "${folderResult.path}/${widget.nombreDoc}.pdf";
    final file = File(filePath);
    await file.writeAsBytes(pdfData);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    if (folderResult.wasNew) {
      messenger.showSnackBar(
        SnackBar(
          content: Text("Carpeta creada en: ${folderResult.path}"),
          duration: Duration(seconds: 3),
        ),
      );
      await Future.delayed(Duration(seconds: 1));
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text("PDF guardado en: $filePath"),
        duration: Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //key: scaffoldMessengerKey,
      appBar: AppBar(
        title: Text("Visualizar PDF"),
        actions: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () async {
                  await Share.shareXFiles([XFile(await savePdfToFile(widget.pdfData))], text: 'Aquí está el PDF que quería compartir');
                },
              ),
              IconButton(
                icon: Icon(FontAwesomeIcons.download),
                onPressed: () async {
                  await downloadPdf(widget.pdfData);
                },
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PDFView(
              pdfData: widget.pdfData,
            ),
          ),
        ],
      ),
    );
  }
}