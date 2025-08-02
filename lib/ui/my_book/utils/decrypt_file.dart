import 'dart:io';

import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/my_book/epub/model/api_model/epub_video_tag_response.dart';
//import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DecryptFile
{
  final methodChannel = MethodChannel(CommonConst.nativeChannelName);

  Future<String> execute({String key, String filePath, String rootPath,String encryptionType}) async
  {
    return await methodChannel.invokeMethod("decryptFile", {'key': key, 'sourcePath': filePath, 'encryptionType': encryptionType});
  }

  Future<String> html({BuildContext context, int drmBook, String key, String filePath, String rootPath, List<VideoTag> videoTags,String encryptionType}) async
  {String fileData = "";
    if (drmBook == 1)
    {
      showLog("drmBook :: $encryptionType");
      fileData = await methodChannel.invokeMethod("decryptFile", {'key': key, 'sourcePath': filePath,'encryptionType': encryptionType});
    }
    else
    {
      showLog("drmBook :: $drmBook");
      fileData = File(filePath).readAsStringSync();
    }
    showLog("DecryptFile :: $rootPath :: $filePath");
    var path = File(filePath).parent.path;


    fileData = fileData.replaceFirst('<div', '''<script>
        window.addEventListener("click", () => {
          console.log("TOUCH EVENT");
        });
        document.addEventListener('selectionchange', () => {
          var range = android.selection.getSelectedTextRange();
          //console.log("range "+range);
          //console.log(document.getSelection());
          console.log("SELECTION CHANGE EVENT");
        });
        document.addEventListener('swiped-left', function(e) {
          console.log("SWIPE LEFT EVENT");
          //console.log(e.target); // the element that was swiped
        });
        document.addEventListener('swiped-right', function(e) {
          console.log("SWIPE RIGHT EVENT");
          //console.log(e.target); // the element that was swiped
        });
    </script><div''');
    var shortestSide = MediaQuery.of(context).size.shortestSide;
    var width;
    var height;
    if (shortestSide < 600) {
      width = 100;
      height = 350;
    } else {
      width = 75;
      height = 300;
    }
    videoTags.forEach((element) {
      fileData = fileData.replaceAll(
          '''<div class="oer" id="video_${element.topicId}"></div>''',
          '''<div class="center"><iframe 
                 src="${element.urlLink}" 
                 frameborder="0" 
                 allowfullscreen="true" 
                 height ="${height}px" width="$width%" >
             </iframe></div>''');
    });
    if (File('$path/sample.xhtml').existsSync()) {
      showLog("DecryptFile :: $rootPath :: $filePath");
      File('$path/sample.xhtml').writeAsStringSync(fileData);
    } else {
      var file = await File('$path/sample.xhtml').create();
      var sink = file.openWrite();
      sink.write(fileData);
      await sink.flush();
      await sink.close();
    }
    showLog("DecryptFile :: data :: ${File('$path/sample.xhtml').readAsStringSync()}");
    return "//$path/sample.xhtml";
  }

  Future<String> freeFlowHtml({int drmBook, String key, String filePath, String rootPath, bool forBackgroundProcess,String encryptionType}) async
  {
    String fileData = "";
    if (drmBook == 1)
    {
      showLog("drmBook :: $encryptionType");
      fileData = await methodChannel.invokeMethod("decryptFile", {'key': key, 'sourcePath': filePath,'encryptionType': encryptionType});
    }
    else
    {
        showLog("drmBook :: $drmBook");
        fileData = File(filePath).readAsStringSync();
    }

    showLog("DecryptFile :: $rootPath :: $filePath");
    var path = File(filePath).parent.path;
    showLog("DecryptFile :: freeFlowHtml() step 1 :: $fileData");


    var metaTagString = "";
    if (fileData.contains('<meta')) {
      var start = fileData.indexOf("<meta");
      for (int i = start; i < fileData.length; i++) {
        if (fileData[i] == '>') {
          metaTagString = fileData.substring(start, i + 1);
          showLog(
              "DecryptFile :: freeFlowHtml() :: meta tag :: $metaTagString");
          fileData = fileData.replaceFirst(metaTagString,
              '<meta name="viewport" content="http://www.w3.org/1999/xhtml; charset=utf-8; width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0"/>');
          break;
        }
      }
    } else {
      fileData = fileData.replaceFirst('<head>',
          '<head>\n<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0"/>');
    }


    if(fileData.contains('<div')){
      showLog("DecryptFile :: freeFlowHtml() :: xml STEP 1 :: IF");
    }else{
      showLog("DecryptFile :: freeFlowHtml() :: xml STEP 2 :: IF ELSE");
    }


    fileData = fileData.replaceFirst('<div', '''<script>
        window.addEventListener("click", () => {
          console.log("TOUCH EVENT");
        });
        document.addEventListener('selectionchange', () => {
          var range = android.selection.getSelectedTextRange();
          //console.log("range "+range);
          //console.log(document.getSelection());
          console.log("SELECTION CHANGE EVENT");
        });
        document.addEventListener('swiped-left', function(e) {
          console.log("SWIPE LEFT EVENT");
          //console.log(e.target); // the element that was swiped
        });
        document.addEventListener('swiped-right', function(e) {
          console.log("SWIPE RIGHT EVENT");
          //console.log(e.target); // the element that was swiped
        });
    </script><div''');

    showLog("DecryptFile :: freeFlowHtml() :: xml tag :: STEP 1 :: fileData :: $fileData");
    fileData = fileData.replaceAll(
        "<head>",
        "<head><style type='text/css'>.highlight-lk{position: relative;}.highlight-lk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/audio_icon.png) ;" +
            " top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-lk{position: relative;}.highlight-lk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/audio_icon.png) ; " +
            "top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-yk{position: relative;}.highlight-yk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/video_icon.png) ; " +
            "top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-tk{position: relative;}.highlight-tk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/notes_icon.png) ; " +
            "top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-ck{position: relative;}.highlight-ck:after { content: ''; position: absolute; display: block; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }</style><script></script>");
    var imageSize = "<style>" +
        "* { -webkit-tap-highlight-color: rgba(0, 0, 0, 0); }" +
        "img, video { max-width: 80%; max-height: 80%;}" +
        "body,pre,p,div,span,h1, h2, h3, h4, h5, h6,header,section,footer { " +
        "line-height: 1.5em !important; text-indent: 0em !important;}" +
        "body,pre,p,div,span,h1, h2, h3, h4, h5, h6,header,section,footer {margin: 0px !important; padding: 0px !important; text-indent: 0em !important;}" +
        "</style>";
    String html = (imageSize + fileData);

    var xmlTagString = "";
    if (fileData.contains('<?xml')) {
      var start = fileData.indexOf("<?xml");
      for (int i = start; i < fileData.length; i++) {
        if (fileData[i] == '>') {
          xmlTagString = fileData.substring(start, i + 1);
          showLog("DecryptFile :: freeFlowHtml() :: xml tag :: $xmlTagString");
          break;
        }
      }
    }
    var htmlTagString = "";
    if (fileData.contains('<html')) {
      var start = fileData.indexOf("<html");
      for (int i = start; i < fileData.length; i++) {
        if (fileData[i] == '>') {
          htmlTagString = fileData.substring(start, i + 1);
          showLog(
              "DecryptFile :: freeFlowHtml() :: html tag :: $htmlTagString");
          break;
        }
      }
    }


    html = html.replaceAll('<!DOCTYPE html>', "");
    html = html.replaceAll(xmlTagString, "");
    html = html.replaceAll(htmlTagString, "");
    html = xmlTagString + "\n" + htmlTagString + html;

    var fileName = forBackgroundProcess ? 'sample1.xhtml' : 'sample.xhtml';
    if (File('$path/$fileName').existsSync())
    {
      showLog("DecryptFile :: $rootPath :: $filePath");
      showLog("DecryptFile :: HTML if :: $html");
      File('$path/$fileName').writeAsStringSync("");
      File('$path/$fileName').writeAsStringSync(html);
    } else {
      var file = await File('$path/$fileName').create();
      var sink = file.openWrite();
      showLog("DecryptFile :: HTML else :: $html");
      sink.write(html);
      await sink.flush();
      await sink.close();
    }
    showLog("DecryptFile :: data :: ${File('$path/$fileName').readAsStringSync()}");
    return "//$path/$fileName";

  }

  Future<String> pdf(int drmBook, String key, String sourcePath, String targetPath,String encryptionType) async
  {
    if (drmBook == 1)
    {
      showLog("drmBook :: $drmBook");
      try
      {
        await methodChannel.invokeMethod("decryptPdf", {
          'key': '${key}IceCreaM',
          'sourcePath': sourcePath,
          'targetPath': targetPath,
          'encryptionType': encryptionType
        });
        return targetPath;
      } on Exception catch (e) {
        return "";
      }
    } else {
      return sourcePath;
    }
  }

  var data = '''<?xml version='1.0' encoding='utf-8'?> <html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en"><style>* { -webkit-tap-highlight-color: rgba(0, 0, 0, 0); }img, video { max-width: 80%; max-height: 80%;}body,pre,p,div,span,h1, h2, h3, h4, h5, h6,header,section,footer { line-height: 1.5em !important; text-indent: 0em !important;}body,pre,p,div,span,h1, h2, h3, h4, h5, h6,header,section,footer {margin: 0px !important; padding: 0px !important; text-indent: 0em !important;}</style> <head><style type='text/css'>.highlight-lk{position: relative;}.highlight-lk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/audio_icon.png) ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-lk{position: relative;}.highlight-lk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/audio_icon.png) ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-yk{position: relative;}.highlight-yk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/video_icon.png) ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-tk{position: relative;}.highlight-tk:after { content: ''; position: absolute; display: block; background: url(file:///android_asset/notes_icon.png) ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.highlight-ck{position: relative;}.highlight-ck:after { content: ''; position: absolute; display: block; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }</style><script></script> <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/> <meta name="calibre:cover" content="true"/> <title>Cover</title> <style type="text/css" title="override_css"> @page {padding: 0pt; margin:0pt} body { text-align: center; padding:0pt; margin: 0pt; } </style> </head> <body> <div> <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" version="1.1" width="100%" height="100%" viewBox="0 0 526 751" preserveAspectRatio="none"> <image width="526" height="751" xlink:href="cover.jpeg"/> </svg> </div> </body> </html> ''';
}

class DecryptFreeFlowHtmlBundle {
  String filePath;
  String fileData;

  DecryptFreeFlowHtmlBundle({this.filePath, this.fileData});
}
