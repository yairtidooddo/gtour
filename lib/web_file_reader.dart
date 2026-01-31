import 'dart:async';
import 'dart:typed_data';
import 'package:universal_html/html.dart' as html;

Future<Uint8List> readWebFileAsBytes(dynamic file) async {
  final reader = html.FileReader();
  final completer = Completer<Uint8List>();

  reader.readAsArrayBuffer(file);
  reader.onLoadEnd.listen((event) {
    completer.complete(reader.result as Uint8List);
  });

  return completer.future;
}
