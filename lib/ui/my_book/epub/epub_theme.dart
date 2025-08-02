import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/my_book/epub/view/free_flow_epub_menu_drawer.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class EpubTheme {
  InAppWebViewController webController;

  EpubTheme({this.webController});

  changeFontSize(int fontSize) async {
    showLog("EpubTheme :: changeFontSize() :: $fontSize");
    await webController.evaluateJavascript(
        source:
            '''document.getElementsByTagName("body")[0].style.fontSize = "${fontSize + 60}%";''');
    /*await webController.evaluateJavascript(
        source:
        '''document.getElementsByTagName("body")[0].style.fontSize = "160%";''');*/
  }

  changeFontStyle(String fontStyle, String script) async {
    if (fontStyle == EpubTextFontStyle.PUBLISHER_DEFAULT.name) {
      fontStyle = "Noto Sans";
    }
    script = script +
        "initDocTags();" +
        "updatePreference('font-family','$fontStyle');";
    await webController.evaluateJavascript(source: "javascript:(function(){$script})()");
    /* await webController.evaluateJavascript(
        source:
            '''document.getElementsByTagName("body")[0].style.fontFamily = "Courier New";''');*/
  }

  changeTextAlignment(String alignment) async {
    if (alignment == EpubTextAlignment.PUBLISHER_DEFAULT.name)
      alignment = "start";
    //if (!alignment.equalsIgnoreCase("default")) {
    String script = "";
    script = "document.getElementsByTagName('body')[0].style.textAlign = ' " +
        alignment +
        "';" +
        "for( var i=0, ps=document.getElementsByTagName('p'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('div'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h1'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h2'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h3'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h4'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h5'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}" +
        "for( var i=0, ps=document.getElementsByTagName('h6'), len=ps.length; i < len; i++){" +
        "ps[i].style.textAlign = ' " +
        alignment +
        "';}";

    await webController.evaluateJavascript(
        source: "javascript:(function(){" + script + "})()");
    // }
  }

  changeColorTheme(String colorTheme) async {
    String strImportant = "";
    /*if (Common.CURRENT_API_LEVEL < 19) {
      strImportant = " !important';";
    } else {
      strImportant = "';";
    }*/
    strImportant = "';";
    String fontColor = '#000000';
    String backgroundColor = '#ffffff';
    if (colorTheme == EpubColorTheme.SEPIA.name) {
      fontColor = '#000000';
      backgroundColor = '#eae6db';
    } else if (colorTheme == EpubColorTheme.NIGHT_MODE.name) {
      fontColor = '#FFFFFF';
      backgroundColor = '#000000';
    }

    String script = "document.getElementsByTagName('body')[0].style.color = '" +
        fontColor +
        strImportant +
        "document.getElementsByTagName('body')[0].style.backgroundColor = '" +
        backgroundColor +
        strImportant +
        "for( var i=0, ps=document.getElementsByTagName('p'), len=ps.length; i < len; i++){" +
        "ps[i].style.color = '" +
        fontColor +
        strImportant +
        "}" +
        "for( var i=0, ps=document.getElementsByTagName('p'), len=ps.length; i < len; i++){" +
        "ps[i].style.color = '" +
        fontColor +
        strImportant +
        "}" +
        "for( var i=0, ps=document.getElementsByTagName('span'), len=ps.length; i < len; i++){" +
        "ps[i].style.color = '" +
        fontColor +
        strImportant +
        "}" +
        "for( var i=0, ps=document.getElementsByTagName('div'), len=ps.length; i < len; i++){" +
        "ps[i].style.color = '" +
        fontColor +
        strImportant +
        "}";

    await webController.evaluateJavascript(source: "javascript:(function(){" + script + "})()");
  }

}
