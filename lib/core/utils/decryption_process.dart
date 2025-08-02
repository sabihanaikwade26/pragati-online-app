import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aes_crypt/aes_crypt.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:ulektz/core/constants/common_const.dart';

import 'ael_utils.dart';
//import 'package:pdf/pdf.dart';
//import 'package:pdf/widgets.dart' as pw;

class DecryptionProcess {
  decrypt(String) {
    final plainText = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit';

    final key = Key.fromLength(32);
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key));

    final Encrypted encrypted = encrypter.encrypt(plainText, iv: iv);
    final decrypted = encrypter.decrypt(encrypted, iv: iv);

    /*print(decrypted);
    print(encrypted.bytes);
    print(encrypted.base16);
    print(encrypted.base64);*/
  }

  dec(String key, String sourcePath, String targetPath) {
    var crypt = AesCrypt();
    crypt.setPassword(key);
    crypt.setOverwriteMode(AesCryptOwMode.on);
    crypt.decryptFileSync(sourcePath, 'dec_file.pdf');
    showLog("decoded File :: ended");
  }

  Future decryptFile(String key, String sourcePath, String targetPath) async {
    var encodedKey = key;
    var encodedIv = 'fedcba9876543210';

    /*final plainText = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit';
    final key = Key.fromUtf8('my 32 length key................');
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    final decrypted = encrypter.decrypt(encrypted, iv: iv);
    print(decrypted); // Lorem ipsum dolor sit amet, consectetur adipiscing elit
    print(encrypted.base64);*/

    //var encodedKey = 'RhYPcFG6IceCreaMRhYPcFG6IceCreaMRhYPcFG6IceCreaMRhYPcFG6IceCreaM';
    //var encodedIv = 'fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210';

    //var encryptedBase64EncodedString = new File(sourcePath).readAsStringSync();
    var encryptedBase64EncodedString =
        new File(sourcePath).openSync().readSync(1024);
    //var decoded = base64.decode(encryptedBase64EncodedString);

    /*var stream = File(sourcePath).openRead();
    StringBuffer buffer = new StringBuffer();
    stream.transform(utf8.decoder).listen((data) {
      showLog("ERRR :: "+data);
      buffer.write(data);
    }, onDone: () => print(buffer.toString()), onError: (e) => showLog("ERRRE $e"));
    var decoded = base64.decode(buffer.toString());*/
    showLog("decoded File :: ${encryptedBase64EncodedString.toString()}");

    String df = base64.encode(utf8.encode(encodedKey));
    String df1 = base64.encode(utf8.encode(encodedIv));
    showLog("decoded File 1 :: $df");
    final key1 = Key.fromUtf8(encodedKey);
    final iv = IV.fromUtf8(encodedIv);
    //final iv = IV.fromBase16(encodedIv);

    //final key1 = Key.fromUtf8('my 32 length key................');
    //final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key1, mode: AESMode.cbc, padding: null));
    //var decoded = base64.decode(encryptedBase64EncodedString.toString());
    //final decrypted = encrypter.decryptBytes(Encrypted(decoded), iv: iv);
    final List<int> decrypted =
        encrypter.decryptBytes(Encrypted(encryptedBase64EncodedString), iv: iv);
    final filename = '${basenameWithoutExtension(sourcePath)}.pdf';
    //final directoryName=dirname(filePath);
    //final newFilePath = join(targetPath, filename);
    var newFile = new File(targetPath);
    var text = utf8.decode(decrypted);
    showLog("decoded File decrypted :: $text");
    //await newFile.writeAsBytes(decrypted);
    //await newFile.writeAsBytes(changeHexDecimal(text));
    final methodChannel = MethodChannel(CommonConst.nativeChannelName);
    await methodChannel
        .invokeMethod("writeBytes", {'data': text, 'targetPath': targetPath});

    //return newFilePath;

    /*final pdf = pw.Document();
    final image = PdfImage.file(
      pdf.document,
      bytes: Uint8List.fromList(changeHexDecimal(text)),
    );
    pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Image(image),
          ); // Center
        }));
    await newFile.writeAsBytes(pdf.save());*/

    /*var encodedKey = key;
    var encodedIv = 'fedcba9876543210';
    var text = File(sourcePath).readAsBytesSync();
    Stream<String> sd = File(sourcePath).openRead().transform(utf8.decoder);
    //final encrypter = Encrypter(AES(key));
    //final decrypted = encrypter.decrypt(encrypted, iv: iv);
    showLog("DecryptionProcess :: decryptFile() :: ${sd}");
    showLog("DecryptionProcess :: decryptFile() :: $text");
    var encodedText = utf8.decode(text,allowMalformed: true);
    final key1 = Key.fromUtf8(encodedKey);
    final iv = IV.fromUtf8(encodedIv);
    final encrypter = Encrypter(AES(key1));
    final decrypted = encrypter.decrypt(Encrypted.fromUtf8(encodedText), iv: iv);
    final filename = '${basenameWithoutExtension(sourcePath)}.pdf';
    //final directoryName = dirname(filePath);
    final newFilePath = join(targetPath, filename);
    List<int> bytes = utf8.encode(decrypted);
    //print(bytes);
    var newFile = new File(newFilePath);
    await newFile.writeAsBytes(bytes);
    //return newFilePath;*/

    /*//'filePath' contains the php encrypted video file.
    */ /*var encodedKey = 'FCAcEA0HBAoRGyALBQIeCAcaDxYWEQQPBxcXHgAFDgY=';
    var encodedIv = 'DB4gHxkcBQkKCxoRGBkaFA==';*/ /*
    var encodedKey = key;
    var encodedIv = 'fedcba9876543210';
    var text = new File(sourcePath).readAsStringSync();
    final key1 = Key.fromBase64(encodedKey);
    final iv = IV.fromBase64(encodedIv);
    final encrypter = Encrypter(AES(key1, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt(Encrypted.fromBase64(text), iv: iv);
    final filename = '${basenameWithoutExtension(sourcePath)}.pdf';
    //final directoryName = dirname(filePath);
    final newFilePath = join(targetPath, filename);
    List<int> bytes = utf8.encode(decrypted);
    //print(bytes);
    var newFile = new File(newFilePath);
    await newFile.writeAsBytes(bytes);
    //return newFilePath;*/
  }

  List<int> changeHexDecimal(String trim) {
    if (trim == null) {
      return null;
    } else if (trim.length < 2) {
      return null;
    } else {
      int len = (trim.length ~/ 2);
      Uint8List buffer = Uint8List(len);
      List<int> intList = [];
      for (int i = 0; i < len; i++) {
        intList.add(int.parse(trim.substring(i * 2, i * 2 + 2), radix: 16));
      }
      //return Uint8List.fromList(intList);
      return intList;
    }

    /*int len = (trim.length / 2) as int;
    Uint8List buffer = Uint8List(len);
    for (int i = 0; i <= trim.length - 8; i += 8) {
      final hex = trim.substring(i, i + 8);
     // List<Uint8List> rt = [int32BigEndianBytes(int.parse(hex, radix: 16))];
      buffer.add(int.parse(hex, radix: 16));
      //print(number);
    }*/
    //return buffer;
  }

  Uint8List int32BigEndianBytes(int value) =>
      Uint8List(4)..buffer.asByteData().setInt32(0, value, Endian.big);

/*Future<String> decryptFile(filePath) async{  //'filePath' contains the php encrypted video file.
    var encodedKey = 'FCAcEA0HBAoRGyALBQIeCAcaDxYWEQQPBxcXHgAFDgY=';
    var encodedIv = 'DB4gHxkcBQkKCxoRGBkaFA==';
    var text = new File(filePath).readAsStringSync();
    final key1 = enc.Key.fromBase64(encodedKey);
    final iv = enc.IV.fromBase64(encodedIv);
    final encrypter = enc.Encrypter(enc.AES(key1, mode: enc.AESMode.cbc));
    final decrypted = encrypter.decrypt(enc.Encrypted.fromBase64(text), iv: iv);
    final filename = '${p.basenameWithoutExtension(filePath)}.mp4';
    final directoryName=p.dirname(filePath);
    final newFilePath=p.join(directoryName, filename);
    List<int> bytes = utf8.encode(decrypted);print(bytes);
    var newFile = new File(newFilePath);
    await newFile.writeAsBytes(bytes);
    return newFilePath;
  }*/

  Future<String> decryptFile1(filePath) async {
    //'filePath' contains the php encrypted video file.
    var encodedKey = 'FCAcEA0HBAoRGyALBQIeCAcaDxYWEQQPBxcXHgAFDgY=';
    var encodedIv = 'DB4gHxkcBQkKCxoRGBkaFA==';
    var encryptedBase64EncodedString = new File(filePath).readAsStringSync();
    var decoded = base64.decode(encryptedBase64EncodedString);
    final key1 = Key.fromBase64(encodedKey);
    final iv = IV.fromBase64(encodedIv);
    final encrypter = Encrypter(AES(key1, mode: AESMode.cbc));
    final List<int> decrypted =
        encrypter.decryptBytes(Encrypted(decoded), iv: iv);
    final filename = '${basenameWithoutExtension(filePath)}.mp4';
    final directoryName = dirname(filePath);
    final newFilePath = join(directoryName, filename);
    var newFile = new File(newFilePath);
    //decrypted.
    await newFile.writeAsBytes(decrypted);
    return newFilePath;
  }
}
