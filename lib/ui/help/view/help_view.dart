import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/help/view_model/help_view_model.dart';

import '../../base_widget.dart';
import 'package:wc_flutter_share/wc_flutter_share.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:ulektz/widgets/common.dart';

class HelpView extends StatefulWidget {
  @override
  _HelpViewState createState() => _HelpViewState();
}

class _HelpViewState extends State<HelpView> {
  HelpViewModel model;
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: (){
            Navigator.pop(context);
          },
            child: Icon(Icons.arrow_back_ios_outlined,size: 25,)),
        title: Text(
          "About",
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: BaseWidgetWithNetworkConnectivity<HelpViewModel>(
        model: HelpViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getHelpData(context);
          return true;
        },
        builder: (context, model, child) => Container(
          color: Theme.of(context).backgroundColor,
          child: model.state == ViewState.BUSY
              ? Container(
                  child: Center(
                    child: middleWare.circularProgressIndicator(
                      "Loading,Please Wait...",
                      middleWare.uiPacificBlueColor,
                      middleWare.uiNordicColor,
                    ),
                  ),
                )
              : Container(
                  color: Theme.of(context).dividerColor,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _basicDetails(model),
                        middleWare.putSizedBoxHeight(5.0),
                        _versionNumber(model),
                        middleWare.putSizedBoxHeight(15.0),
                        _emailSupport(model, () {
                          try {
                            middleWare.launchURL("mailto:${middleWare.strEmailSupport}");
                           /* WcFlutterShare.share(
                                sharePopupTitle: MiddleWare.APP_NAME,
                                text: 'Hi Team,',
                                mimeType: 'text/plain');*/
                          } catch (e) {
                            print(e);
                          }
                        }, () {
                          try {
                            middleWare.launchURL("");
                          } catch (e) {
                            print(e);
                          }
                        }),
                       // getChatSupportBtn(),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  _basicDetails(HelpViewModel model) {
    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(
        top: middleWare.minimumPadding * 2,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: middleWare.minimumPadding * 1.5,
          right: middleWare.minimumPadding * 1.5,
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Column(
          children: <Widget>[
            getLogo(),
          SizedBox(height: 10,),
          /*  getCenterText("The Operating System for Higher Education",
                Colors.black, 16.00, FontWeight.w500),*/
          //  middleWare.putSizedBoxHeight(10.0),
            getCenterText(
                "Pragati Book Centre is one of the top book stores in Pune, established in 1975. We sell a wide range of books spread across all genres.",
                Colors.black.withOpacity(0.6),
                13.50,
                FontWeight.w500),
            middleWare.putSizedBoxHeight(10.0),
          ],
        ),
      ),
    );
  }

  _versionNumber(HelpViewModel model) {
    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(
        top: middleWare.minimumPadding * 2,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          /*left: middleWare.minimumPadding * 1.5,
            right: middleWare.minimumPadding * 1.5,*/
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Column(
          children: <Widget>[
            middleWare.putSizedBoxHeight(5.0),
            getText("Version No.", Colors.black.withOpacity(0.9), 14.00,
                FontWeight.w500),
            middleWare.putSizedBoxHeight(10.0),
            getText("${MiddleWare.APP_VERSION}", buttoncolor, 14.00,
                FontWeight.w600),
            middleWare.putSizedBoxHeight(5.0),
            getDivider(),
            middleWare.putSizedBoxHeight(5.0),
            getText("Release Date", Colors.black.withOpacity(0.9), 14.00,
                FontWeight.w500),
            middleWare.putSizedBoxHeight(10.0),
            getText("${MiddleWare.RELEASE_DATE}", buttoncolor, 14.00,
                FontWeight.w600),
            middleWare.putSizedBoxHeight(5.0),
          ],
        ),
      ),
    );
  }

  Container getLogo() {
    try {
      return Container(
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding,
          right: middleWare.minimumPadding,
        ),
        child: Center(
          child: Image.asset(
            middleWare.strAppLogo,
            height: 100,
            //color: Colors.white,
            width: MediaQuery.of(context).size.width * 0.5,
            fit: BoxFit.fill,
          ),

        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Padding getCenterText(
      String strText, Color color, double fontSize, FontWeight fontWeight) {
    try {
      return Padding(
        padding: const EdgeInsets.only(right: 10,left: 10),
        child: Container(

          child: Text(
            strText,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: fontSize, color: color, fontWeight: fontWeight),
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getText(
      String strText, Color color, double fontSize, FontWeight fontWeight) {
    try {
      return Container(

        margin: EdgeInsets.only(
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Text(
              strText,
              textAlign: TextAlign.left,
              style: TextStyle(
                  fontSize: fontSize, color: color, fontWeight: fontWeight),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _emailSupport(HelpViewModel model, onClickEvent, onClickEventMobile) {
    return Container(
      color: Colors.white,
      margin: EdgeInsets.only(
          /*left: middleWare.minimumPadding * 2,
        right: middleWare.minimumPadding * 2,*/
          ),
      child: Padding(
        padding: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          /*left: middleWare.minimumPadding * 1.5,
          right: middleWare.minimumPadding * 1.5,*/
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Column(
          children: [
            middleWare.putSizedBoxHeight(10.00),
            getText("For any help or support, please contact us by",
                Colors.black, 13.00, FontWeight.w500),
            middleWare.putSizedBoxHeight(10.00),
            getDivider(),
            ListTile(
              title: Text(
                "Email",
                style: TextStyle(
                    fontSize: 15.00,
                    color: Colors.black.withOpacity(0.9),
                    fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                middleWare.strEmailSupport,
                style: TextStyle(
                    fontSize: 14.00,
                    color:buttoncolor,
                    fontWeight: FontWeight.w600),
              ),
              leading: ClipOval(
                child: Material(
                  color:buttoncolor,
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(
                      Icons.mail_outline_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
              onTap: onClickEvent,
            ),
            middleWare.putSizedBoxHeight(5.00),
            /*getDivider(),
            middleWare.putSizedBoxHeight(5.00),
            ListTile(
              title: Text(
                "Mobile",
                style: TextStyle(
                    fontSize: 15.00,
                    color: Colors.black.withOpacity(0.9),
                    fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                "+91 - 63816 33524",
                style: TextStyle(
                    fontSize: 14.00,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600),
              ),
              leading: ClipOval(
                child: Material(
                  color: Colors.blue,
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(
                      Icons.phone,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
              onTap: onClickEventMobile,
            ),*/
          ],
        ),
      ),
    );
  }

  Container getChatSupportBtn() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 5,
          bottom: middleWare.minimumPadding * 5,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
        ),
        child: RaisedButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 3,
            bottom: middleWare.minimumPadding * 3,
            left: middleWare.minimumPadding * 7,
            right: middleWare.minimumPadding * 7,
          ),
          color:buttoncolor,
          child: Text(
            "Chat for Support",
            style: TextStyle(
                fontSize: 16.00,
                color: Colors.white,
                fontWeight: FontWeight.w500),
          ),
          onPressed: () async {
            try {
              if (Provider.of<DataConnectionStatus>(context, listen: false) ==
                  DataConnectionStatus.connected) {
                await openWebBrowser(
                    context, "https://www.ulektz.com/Home/appChat");
              } else {
                showSnackBar(context, content: Text("You are Offline"));
              }
            } catch (e) {
              print(e);
            }
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            bottom: middleWare.minimumPadding,
          ),
          child: middleWare.putDivider(1.5, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }
}
