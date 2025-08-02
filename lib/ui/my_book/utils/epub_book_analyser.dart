import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/my_book/utils/decrypt_file.dart';

//import 'package:connect/ui/routes/my_book/epub/utils/decrypt_file.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as dom;

class EpubBookAnalyser {
  String aelId;
  String version;
  int drmBook;
  int fileType;
  String aelPass;
  String title;
  String bookId;
  String _tableOfContentsFilePath;
  LinkedHashMap bookReadingOrdersMap = LinkedHashMap();
  List<TableOfContentItem> tableOfContentItemList = [];
  List<String> cssFileList = [];
  List<String> imageFileList = [];
  String rootPath;
  EpubBookType epubBookType;
  String encryptionType;

  readBookDetails(String filePath, String bookName, String bookId,
      String encryptionType) async {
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
      var lektzElements = document.getElementsByTagName('lektz');
      if (lektzElements.isNotEmpty) {
        version = lektzElements.first.text;
      }

      var aelIdElements = document.getElementsByTagName('ael_id');
      if (aelIdElements.isNotEmpty) {
        aelId = aelIdElements.first.text;
      }

      /* var metaData = document.getElementsByTagName('metadata');
      print('metadata');
      //metaData.forEach((element) {
        metaData[0].nodes.forEach((temp) {
          if(temp.attributes.isNotEmpty) {
            if (temp.attributes['id'] != null) {
              if(temp.attributes['id'] == 'title'){
                title = temp.text;
                return;
              }
            }
          }
        });*/
      //});
      if (contentFileData.contains("dc:title")) {
        var titleget = document.getElementById('title');
        if (titleget == null) {
          var start = contentFileData.indexOf("dc:title");
          var end = contentFileData.indexOf("</dc:title");
          showLog(
              "BookAnalyser :: TITLE :: $start :: $end :: ${contentFileData.substring(start + 9, end)}");
          title = contentFileData.substring(start + 9, end);
        } else {
          title = titleget.text;
          showLog("BookAnalyser :: TITLE123 :: ${titleget.text}");
        }
      }

      /*if (contentFileData.contains("dc:title")) {
        var start = contentFileData.indexOf("dc:title");
        var end = contentFileData.indexOf("</dc:title");
        showLog(
            "BookAnalyser :: TITLE :: $start :: $end :: ${contentFileData.substring(start + 9, end)}");
        title = contentFileData.substring(start + 9, end);
      }*/

      var drmBookElements = document.getElementsByTagName('drmbook');
      if (drmBookElements.isNotEmpty) {
        drmBook = int.parse(drmBookElements.first.text);
      }

      var fileTypeElements = document.getElementsByTagName('filetype');
      if (fileTypeElements.isNotEmpty) {
        fileType = int.parse(fileTypeElements.first.text);
      }

      var aelPassElements = document.getElementsByTagName('aelpass');
      if (aelPassElements.isNotEmpty) {
        aelPass = aelPassElements.first.text;
        Uint8List bytes = base64.decode(aelPass);
        aelPass = utf8.decode(bytes);
      }

      _readingOrders(document);
      await _readTableOfContent(rootPath);
      await _readTypeOfBook();
    }
  }

  _readTypeOfBook() async {
    if (bookReadingOrdersMap.entries.isNotEmpty) {
      var contentFileData;
      var firstFilePath =
          '$rootPath/${bookReadingOrdersMap.entries.first.value}';
      if (drmBook == 1) {
        showLog("drmBookOne :: $drmBook");
        contentFileData = await DecryptFile().execute(
            key: '${aelId}PragaTii',
            filePath: File(firstFilePath).path,
            encryptionType: encryptionType);
      } else {
        showLog("drmBook :: $drmBook");
        contentFileData = File(firstFilePath).readAsStringSync();
      }
      final document = dom.parse(contentFileData);
      var metaTagList = document.getElementsByTagName('meta');
      if (metaTagList.isNotEmpty) {
        try {
          epubBookType = EpubBookType.SANDWICH;
          /*if (metaTagList.first.attributes['name'] == 'viewport') {
            print("contain viewport ");
            epubBookType = EpubBookType.SANDWICH;
          } else {
            print("else contain viewport ");
            epubBookType = EpubBookType.FREE_FLOW;
          }*/
        } on Exception catch (e) {
          epubBookType = EpubBookType.FREE_FLOW;
        }
      } else {
        epubBookType = EpubBookType.FREE_FLOW;
      }
    }
  }

  _readingOrders(Document fileDocument) {
    var spineTagList = fileDocument.getElementsByTagName('spine');
    var fileIdList = [];
    spineTagList.forEach((spineElement) {
      spineElement.getElementsByTagName('itemref').forEach((element) {
        fileIdList.add(element.attributes['idref']);
      });
    });

    var manifestTagList = fileDocument.getElementsByTagName('manifest');
    manifestTagList.forEach((manifestTagElement) {
      manifestTagElement.getElementsByTagName('item').forEach((element) {
        if (element.attributes['id'] == 'ncx' ||
            element.attributes['id'] == 'toc') {
          _tableOfContentsFilePath = element.attributes['href'];
        }
        if (element.attributes['media-type'] == 'text/css') {
          cssFileList.add(element.attributes['href']);
        }
        if (element.attributes['media-type'].startsWith('image/')) {
          imageFileList.add(element.attributes['href']);
        }
        if (fileIdList.contains(element.attributes['id'])) {
          bookReadingOrdersMap[element.attributes['id']] =
              element.attributes['href'];
        }
      });
    });
    showLog("BookAnalyser :: ${json.encode(bookReadingOrdersMap)}");
  }

  _readTableOfContent(String filePath) async {
    if (_tableOfContentsFilePath.endsWith('.xhtml') ||
        _tableOfContentsFilePath.endsWith('.html')) {
      showLog("drmBookOne :: $encryptionType");

      var contentFileData = await DecryptFile().execute(
          key: '${aelId}PragaTii',
          filePath: File('$filePath/$_tableOfContentsFilePath').path,
          encryptionType: encryptionType);

      final document = dom.parse(contentFileData);
      var aTagList = document.getElementsByTagName('a');
      for (int i = 0; i < aTagList.length; i++) {
        tableOfContentItemList.add(TableOfContentItem(
          key: aTagList[i].attributes['href'],
          value: aTagList[i].text,
          level: i,
        ));
      }
    } else {
      String contentFileData =
          File('$filePath/$_tableOfContentsFilePath').readAsStringSync();
      final document = dom.parse(contentFileData);
      var navMapTag = document.getElementsByTagName('navMap').first;
      var navPointList = navMapTag.getElementsByTagName('navPoint');
      for (int i = 0; i < navPointList.length; i++) {
        tableOfContentItemList.add(TableOfContentItem(
            key: navPointList[i]
                .getElementsByTagName('content')
                .first
                .attributes['src'],
            value: navPointList[i]
                .getElementsByTagName('navLabel')
                .first
                .getElementsByTagName('text')
                .first
                .text,
            level: i));
      }
    }
    showLog(
        "BookAnalyser :: _readTableOfContent :: ${tableOfContentItemList.toString()}");
  }
}

class TableOfContentItem {
  String key;
  String value;
  int level;

  TableOfContentItem({this.key, this.value, this.level});
}

class ContentFileValues {
  String aelId;
  String version;
  String drmBook;
  String fileType;
  String aelPass;

  ContentFileValues(
      {this.aelId, this.version, this.drmBook, this.fileType, this.aelPass});
}

enum EpubBookType { SANDWICH, FREE_FLOW, FIXED_LAYOUT }
