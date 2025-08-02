import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:html/parser.dart' as dom;
import 'package:ulektz/core/utils/ael_utils.dart';

class PdfBookAnalyser {
  String aelId;
  String version;
  int drmBook;
  String fileType;
  String aelPass;
  int totalPage;
  String title;
  String bookId;
  String rootPath;
  String encryptionType;

  readBookDetails(String filePath, String bookName, String bookId,String encryptionType) {
    this.title = bookName;
    this.bookId = bookId;
    this.encryptionType = encryptionType;
    String containerFileData =
        File(filePath + '/META-INF/container.xml').readAsStringSync();
    showLog("drmBookEncryptionType :: $encryptionType");

    final document = dom.parse(containerFileData);

    String rootFile;

    var rootFileElements = document.getElementsByTagName('rootfile');
    if (rootFileElements.isNotEmpty) {
      rootFile = rootFileElements.first.attributes['full-path'];
      var containerFile = File('$filePath/$rootFile');
      String contentFileData = containerFile.readAsStringSync();
      rootPath = containerFile.parent.path;
      final document = dom.parse(contentFileData);

      var aelIdElements = document.getElementsByTagName('ael_id');
      if (aelIdElements.isNotEmpty) {
        aelId = aelIdElements.first.text;
      }


      var drmBookElements = document.getElementsByTagName('drmbook');
      if (drmBookElements.isNotEmpty) {
        drmBook = int.parse(drmBookElements.first.text);
      }

      var fileTypeElements = document.getElementsByTagName('filetype');
      if (fileTypeElements.isNotEmpty) {
        fileType = fileTypeElements.first.text;
      }

      var totalPageElements = document.getElementsByTagName('total_pages');
      if (totalPageElements.isNotEmpty) {
        totalPage = int.parse(totalPageElements.first.text);
      }

      var aelPassElements = document.getElementsByTagName('aelpass');
      if (aelPassElements.isNotEmpty) {
        aelPass = aelPassElements.first.text;
        Uint8List bytes = base64.decode(aelPass);
        aelPass = utf8.decode(bytes);
      }
    }
  }
}
