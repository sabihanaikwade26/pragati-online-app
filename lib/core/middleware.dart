import 'dart:convert';
import 'dart:core';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:html/parser.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';

class MiddleWare {
  static final MiddleWare _middleWare = MiddleWare._internal();

  factory MiddleWare() {
    return _middleWare;
  }

  MiddleWare._internal();

  Color uiPacificBlueColor = Color(0xff1B8AD6);
  Color uiDarkCeruleanColor = Color(0xff0C5180);
  Color uiAliceBlueColor = Color(0xffF4F7FA);
  Color uiHawkesBlueColor = Color(0xffD8DAE0);
  Color uiNordicColor = Color(0xff002F34);
  Color uiRoyalBlueColor = Color(0xff2A65EA);
  Color uiTangerineYellowColor = Color(0xffFFCC00);
  Color uiFordGrayColor = Color(0xff979797);
  Color uiSailColor = Color(0xffA4D0EF);
  Color uiBlueColor = Color(0xff002257);
  Color uiTextFormFieldBgColor = Color(0xfff5f5f5);
  Color uiBgColor = Color(0xfff5f5f5);
  Color textcolor = Color(0xff232121);

  double minimumPadding = 5.0;

  bool isFirstToast = false;

  String strRupeeCurrency = "\u20B9";

  String strDollarCurrency = "\$";

  String strBaseURL = "https://img.youtube.com/vi/";

  String strDefaultURL = "/hqdefault.jpg";

  static const String COURSES_LIST =
      'http://ulektz.com:8983/solr/ulektzskills/select?q=(user_id:450419)';

  static const String IMAGE_BASE_PATH =
      'https://s3.ap-south-1.amazonaws.com/ulektzmumbai/';

  // ignore: non_constant_identifier_names
  static int CONNECT_TIMEOUT = 20;

  String strPleaseTryAgain = "Please try again...";

  String strOfflineMsg = "You are offline. Check your connection!!!";
  String strSorrySomethingWentWrong = "Sorry, something went wrong";
  String strLoadingPleaseWait = "Loading,Please Wait...";

  int compressImage = 40;

  //SIAPublishers
  String strShareText =
      "Hi, I am using Pragati online App. It is interesting and useful. Download and check it out from https://tinyurl.com/yygrkjwz";

  String strSharePopupTitle = "Pragati Books";

  String strPubId = "64899";

  String strAppLogo = "assets/images/pragtionline-splashLogo.png";

  String strAppDrawerLogo = "assets/images/Pragati-online-logo.png";

  String strAppLoginLogo = "assets/images/pragatilogo.png";

  String strSplashImage = "assets/images/pragati_splashscreen_background.png";

  String strBannerImage = "assets/images/sia_banner_image.png";

  String strEmailSupport = "info@pragationline.com";

  String raZorPayKey = "rzp_live_bPXtVN45I8xM0n";

  String raZorPaySecret = "oI5UYZfzrFXwYuBH8NPpEZUM";

  String merchantId = "PRAGATIBOOKCENTREONLINE";

  String saltKey = "3609f2ba-17a8-44c3-9ea7-843adf2115a5";

  String saltKeyIndex = "1";

  static const String APP_VERSION = '2.0';

  static const String RELEASE_DATE = '21-08-2023';

  static const String APP_NAME = 'Pragati Books';

  static const String APP_STORE_URL =
      'https://play.google.com/store/apps/details?id=com.pragati.online';

  static const String PLAY_STORE_URL =
      'https://play.google.com/store/apps/details?id=com.pragati.online';

  static const String PACKAGE_NAME = 'com.pragati.online';

  bool isUserConnected = false;

  List printtypelist = ['Print', 'eBooks', 'Both'];
  int value1;
  void showAlertPopup(BuildContext context, String title, String msg,
      String btnText, VoidCallback onCustomOnPressed) async {
    void showDemoDialog<T>({BuildContext context, Widget child}) {
      showDialog<T>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => child,
      );
    }

    return showDemoDialog<Null>(
        context: context,
        child: AlertDialog(
          title: Text(
            title,
            style: TextStyle(
                color: uiPacificBlueColor,
                fontSize: 16.00,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto'),
          ),
          content: Text(
            msg,
            style: TextStyle(
                color: uiPacificBlueColor,
                fontSize: 15.00,
                fontFamily: 'Roboto'),
          ),
          actions: [
            FlatButton(
                child: Text(
                  btnText,
                  style: TextStyle(
                      color: uiPacificBlueColor,
                      fontSize: 15.00,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Roboto'),
                ),
                onPressed: onCustomOnPressed),
          ],
        ));
  }

  //local storage read object function
  readObject(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return jsonDecode(prefs.getString(key));
    } catch (e) {
      print(e);
    }
  }

  //local storage write object function
  saveObject(String key, value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(key, jsonEncode(value));
    } catch (e) {
      print(e);
    }
  }

  //local storage remove function
  removeName(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      prefs.remove(key);
    } catch (e) {
      print(e);
    }
  }

  //local storage read function
  readName(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key) ?? '';
    } catch (e) {
      print(e);
    }
  }

  //local storage write function
  saveName(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString(key, value);
    } catch (e) {
      print(e);
    }
  }

  //material design SnackBar visible function
  void showInSnackBar(GlobalKey<ScaffoldState> _scaffoldKey, String value,
      String actionText, int flag, VoidCallback onCustomOnPressed) {
    try {
      _scaffoldKey.currentState.showSnackBar(SnackBar(
        content: Text(
          value,
          style: customTextStyle(15.0, uiPacificBlueColor, 'Roboto', false),
        ),
        duration: flag == 1 ? Duration(seconds: 1) : Duration(seconds: 2),
        action: flag == 0
            ? null
            : SnackBarAction(
                label: actionText.toUpperCase(),
                textColor: Colors.white,
                onPressed: onCustomOnPressed,
              ),
      ));
    } catch (e) {
      print(e);
    }
  }

  //back button press functionality
  void moveToLastScreen(BuildContext context) {
    try {
      Navigator.pop(context, true);
    } catch (e) {
      print(e);
    }
  }

  //parse html string
  String parseHtmlString(String htmlString) {
    try {
      var document = parse(htmlString);

      String parsedString = parse(document.body.text).documentElement.text;

      return parsedString;
    } catch (e) {
      print(e);
    }
    return "";
  }

  //circularProgressIndicator visible
  Column circularProgressIndicator(
      String strText, Color progressColor, Color textColor) {
    try {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(),
          /*SpinKitCircle(
            color: progressColor,
          ),*/
          /*Padding(
            padding: EdgeInsets.all(minimumPadding * 2),
            child: Text(
              strText,
              style: TextStyle(
                  color: textColor, fontSize: 14.00, fontFamily: 'Roboto'),
            ),
          ),*/
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  //check string format
  String validString(String strText) {
    try {
      if (strText == null)
        return "";
      else if (strText.trim().isEmpty)
        return "";
      else
        return strText.trim();
    } catch (e) {
      print(e);
    }
    return "";
  }

  String validateSpinnerString(String strText) {
    try {
      if (strText == null || strText.trim().isEmpty) {
        return null;
      } else {
        return strText.trim().toString().toLowerCase();
      }
    } catch (e) {
      print(e);
    }
    return null;
  }

  //hideKeyBoard function
  void hideKeyBoard(BuildContext context) {
    try {
      FocusScope.of(context).unfocus();
    } catch (e) {
      print(e);
    }
  }

  //custom textStyle
  TextStyle customTextStyle(
      double fontSize, Color textColor, String fontFamily, bool isBold) {
    try {
      return TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal);
    } catch (e) {
      print(e);
    }
    return null;
  }

  //custom toast message visible to user
  void showToastMsg(String strMsg, double fontSize, Color bgColor,
      Color textColor, Toast toastLength) {
    try {
      if (isFirstToast) {
        Fluttertoast.cancel();
      }

      Fluttertoast.showToast(
          msg: "$strMsg",
          toastLength: toastLength,
          timeInSecForIosWeb: 1,
          backgroundColor: bgColor,
          textColor: textColor,
          fontSize: fontSize);

      isFirstToast = true;
    } catch (e) {
      print(e);
    }
  }

  //launching intent function
  launchURL(String strPath) async {
    try {
      if (await canLaunch(strPath)) {
        await launch(strPath);
      } else {
        showToastMsg('Could not launch $strPath', 13.00, Colors.red,
            Colors.yellow, Toast.LENGTH_LONG);
        throw 'Could not launch $strPath';
      }
    } catch (e) {
      showToastMsg('$e', 13.00, Colors.red, Colors.yellow, Toast.LENGTH_LONG);
    }
  }

  void popupClose(BuildContext context) {
    try {
      Navigator.of(context).pop();
    } catch (e) {
      print(e);
    }
  }

  //custom divider with height
  SizedBox putSizedBoxHeight(double value) {
    try {
      return SizedBox(
        height: value,
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  //custom divider with width
  SizedBox putSizedBoxWidth(double value) {
    try {
      return SizedBox(
        width: value,
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  //divider with color
  Divider putDivider(double value, Color lineColor) {
    try {
      return Divider(height: value, color: lineColor);
    } catch (e) {
      print(e);
    }
    return null;
  }

  //visible simple material design dialog with two button
  displaySimpleDialog(
      BuildContext context,
      String msg,
      String btnNegativeText,
      String btnPositiveText,
      VoidCallback onNegativeOnPressed,
      VoidCallback onPositiveOnPressed) async {
    return await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.all(minimumPadding * 3),
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Container(
                        margin: EdgeInsets.only(
                          top: minimumPadding * 3,
                        ),
                        padding: EdgeInsets.only(
                          left: minimumPadding * 2,
                          right: minimumPadding * 2,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                margin: EdgeInsets.only(
                                  top: minimumPadding * 5,
                                  left: minimumPadding * 2,
                                  right: minimumPadding * 2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        msg.trim(),
                                        textAlign: TextAlign.center,
                                        style: customTextStyle(14.00,
                                            uiNordicColor, 'Roboto', false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(
                                  top: minimumPadding * 7,
                                  bottom: minimumPadding * 5,
                                  left: minimumPadding * 2,
                                  right: minimumPadding * 2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: RaisedButton(
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(5.0)),
                                        padding: EdgeInsets.only(
                                          top: minimumPadding * 2.6,
                                          bottom: minimumPadding * 2.6,
                                          left: minimumPadding * 4,
                                          right: minimumPadding * 4,
                                        ),
                                        textColor: Colors.white,
                                        color: uiPacificBlueColor,
                                        child: Text(
                                            btnNegativeText.toUpperCase(),
                                            style: customTextStyle(13.00,
                                                Colors.white, 'Roboto', true)),
                                        onPressed: onNegativeOnPressed,
                                      ),
                                      flex: 1,
                                    ),
                                    putSizedBoxWidth(15),
                                    Expanded(
                                      child: RaisedButton(
                                        shape: RoundedRectangleBorder(
                                            side: BorderSide(
                                                width: 1.5,
                                                color: uiPacificBlueColor),
                                            borderRadius:
                                                BorderRadius.circular(5.0)),
                                        padding: EdgeInsets.only(
                                          top: minimumPadding * 2.6,
                                          bottom: minimumPadding * 2.6,
                                          left: minimumPadding * 4,
                                          right: minimumPadding * 4,
                                        ),
                                        textColor: uiPacificBlueColor,
                                        color: Colors.white,
                                        disabledTextColor: Colors.white38,
                                        disabledColor: uiSailColor,
                                        child: Text(
                                            btnPositiveText.toUpperCase(),
                                            style: customTextStyle(
                                                13.00,
                                                uiPacificBlueColor,
                                                'Roboto',
                                                true)),
                                        onPressed: onPositiveOnPressed,
                                      ),
                                      flex: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ));
      },
    );
  }

  //visible simple material design dialog with one button
  displayShowSimpleDialog(BuildContext context, String msg, String btnText,
      VoidCallback onPressed) async {
    return await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.all(minimumPadding * 3),
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Container(
                        margin: EdgeInsets.only(
                          top: minimumPadding * 3,
                        ),
                        padding: EdgeInsets.only(
                          left: minimumPadding * 2,
                          right: minimumPadding * 2,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                margin: EdgeInsets.only(
                                  top: minimumPadding * 5,
                                  left: minimumPadding * 2,
                                  right: minimumPadding * 2,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        msg.trim(),
                                        textAlign: TextAlign.center,
                                        style: customTextStyle(14.00,
                                            uiNordicColor, 'Roboto', false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(
                                  top: minimumPadding * 7,
                                  bottom: minimumPadding * 5,
                                  left: minimumPadding * 2,
                                  right: minimumPadding * 2,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    RaisedButton(
                                      shape: RoundedRectangleBorder(
                                          side: BorderSide(
                                              width: 1.5,
                                              color: uiPacificBlueColor),
                                          borderRadius:
                                              BorderRadius.circular(5.0)),
                                      padding: EdgeInsets.only(
                                        top: minimumPadding * 2.6,
                                        bottom: minimumPadding * 2.6,
                                        left: minimumPadding * 4,
                                        right: minimumPadding * 4,
                                      ),
                                      textColor: uiPacificBlueColor,
                                      color: Colors.white,
                                      disabledTextColor: Colors.white38,
                                      disabledColor: uiSailColor,
                                      child: Text(btnText.toUpperCase(),
                                          style: customTextStyle(
                                              13.00,
                                              uiPacificBlueColor,
                                              'Roboto',
                                              true)),
                                      onPressed: onPressed,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ));
      },
    );
  }

  //format title
  String capitalizeFirstLetter(String strText) {
    try {
      if (strText == null || strText.trim().isEmpty)
        return "";
      else
        return strText[0].toUpperCase() + strText.substring(1);
    } catch (e) {
      print(e);
    }
    return "";
  }

  //visible error message
  Container setErrorMsg(String strText, Color textColor) {
    try {
      return Container(
        margin: EdgeInsets.all(minimumPadding * 1.5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Text(validString(strText),
                  textAlign: TextAlign.center,
                  style: customTextStyle(13.50, textColor, 'Roboto', true)),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  //visible error message container
  Column setErrorInfo(
      double width, double height, String strText, Color textColor) {
    try {
      return Column(
        children: [
          //getDefaultImage(50.00, 50.00),
          setErrorMsg(strText, textColor),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getBgContainer() {
    try {
      return Container(
        height: 190.00,
        decoration: new BoxDecoration(
            image: new DecorationImage(
                image: AssetImage('assets/images/bg.webp'), fit: BoxFit.fill)),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getAppBarBgContainer() {
    try {
      return Container(
        color: Colors.white,
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  bool checkEmptyOrNull(String strText) {
    if (strText == null || strText.toString().trim().isEmpty)
      return true;
    else
      return false;
  }

  showProgressDialog(BuildContext context) {
    AlertDialog alert = AlertDialog(
      content: Row(
        children: [
          CircularProgressIndicator(),
          putSizedBoxWidth(10.00),
          Container(child: Text("Loading...")),
        ],
      ),
    );
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  void checkUserConnected() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        isUserConnected = true;
        print('User Connected To The Internet');
      }
    } on SocketException catch (_) {
      isUserConnected = false;
      print('User Not Connected To The Internet');
    }
  }

  void showBotttomSheetForBookType(
    BuildContext context,
    String imageurl,
    String bookname,
    String discription,
    String rating,
    int printTypeRate,
    int ebookTypeRate,
    int bothRate,
  ) {
    showCustomBottomSheet(
        context: context,
        child: Padding(
          padding: const EdgeInsets.only(left: 15, right: 15),
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.center,
            // crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ///cancel button
              /*   Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 10,right: 10),
                child: InkWell(
                  onTap: (){
                    Navigator.pop(context);
                  },
                  child: Container(

                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                     // border: Border.all(width: 0.5,color: Colors.black38),
                      //  borderRadius: BorderRadius.circular(15)
                    ),
                    child: Icon(Icons.cancel,color: Colors.black54,size: 30,),

                  ),
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),*/

              Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                          border: Border.all(width: 0.5, color: Colors.black38),
                          borderRadius: BorderRadius.circular(5),
                          image: new DecorationImage(
                              image: NetworkImage(
                                  'https://www.pragationline.com/wp-content/uploads/2022/06/N6248.jpg'),
                              fit: BoxFit.fill)),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10, top: 10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Diploma Pharmacy (D.Pharm.)",
                              style:
                                  TextStyle(fontSize: 13, color: Colors.black)),
                          SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            width: 180,
                            child: Text(
                                "A PRACTICAL BOOK OF BIOCHEMISTRY AND CLINICAL  PATHOLOGY (Second Year SY Diploma Pharm. PCI - ER 2020)",
                                style: TextStyle(
                                    fontSize: 11, color: Colors.black26),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Text("book rating"),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              SizedBox(
                height: 10,
              ),
              InkWell(
                onTap: () {},
                child: Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(width: 0.5, color: Colors.black38),
                      borderRadius: BorderRadius.circular(5)),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 200,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Print",
                                  style: customTextStyle(
                                      15.00, textcolor, 'Roboto', true)),
                              SizedBox(
                                height: 5,
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: Text(
                                  "Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days "
                                  "from the date of placing the order.",
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10),
                                ),
                              )
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '\u{20B9}${'75'}',
                              style: TextStyle(
                                  fontSize: 15,
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text('\u{20B9}${'60'}',
                                style: TextStyle(fontSize: 25))
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              InkWell(
                onTap: () {},
                child: Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(width: 0.5, color: Colors.black38),
                      borderRadius: BorderRadius.circular(5)),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 200,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("eBook",
                                  style: customTextStyle(
                                      15.00, textcolor, 'Roboto', true)),
                              SizedBox(
                                height: 5,
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: Text(
                                  "eBook: No physical copy will be delivered. "
                                  "The ebooks offered through this platform are designed to be read only through web browsers or ebook "
                                  "reader apps.",
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10),
                                ),
                              )
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '\u{20B9}${'75'}',
                              style: TextStyle(
                                  fontSize: 15,
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text('\u{20B9}${'60'}',
                                style: TextStyle(fontSize: 25))
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              InkWell(
                onTap: () {},
                child: Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(width: 0.5, color: Colors.black38),
                      borderRadius: BorderRadius.circular(5)),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 200,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Both",
                                  style: customTextStyle(
                                      15.00, textcolor, 'Roboto', true)),
                              SizedBox(
                                height: 5,
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: Text(
                                  "Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days "
                                  "from the date of placing the order.",
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10),
                                ),
                              )
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '\u{20B9}${'75'}',
                              style: TextStyle(
                                  fontSize: 15,
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text('\u{20B9}${'60'}',
                                style: TextStyle(fontSize: 25))
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(
                height: 10,
              ),
              Container(
                alignment: Alignment.center,
                height: 50,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: buttoncolor, borderRadius: BorderRadius.circular(5)),
                child: Text(
                  "ADD TO CART",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ));
  }
}
