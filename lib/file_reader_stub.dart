import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readWebFileAsBytes(dynamic file) async {
  final f = file as File;
  return await f.readAsBytes();
}
