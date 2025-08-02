import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/services/storage/storage_utils.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:wc_flutter_share/wc_flutter_share.dart';

import '../../base_widget.dart';

class AccountsView extends StatefulWidget {
  final bool isBackArrow;

  AccountsView({this.isBackArrow});

  @override
  _AccountsViewState createState() => _AccountsViewState();
}

class _AccountsViewState extends State<AccountsView> {
  MyProfileViewModel myProfileViewModel;
  MiddleWare middleWare = MiddleWare();

  @override
  void initState() {
    try {
      super.initState();
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.isBackArrow,
        titleSpacing: 2,
        title: Padding(
          padding: EdgeInsets.only(left: 10.0),
          child: Image.asset(
            middleWare.strAppLogo,
            height: 30,
            width: double.maxFinite,
            alignment: Alignment.centerLeft,
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: BaseWidgetWithNetworkConnectivity<MyProfileViewModel>(
        model: MyProfileViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getInitialData(context);
          myProfileViewModel = model;
          return true;
        },
        builder: (context, model, child) => Container(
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
                  height: double.infinity,
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 55),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _divider(10.00, Theme.of(context).dividerColor),
                              getUserDetail(model, () {
                                try {
                                  if (model.userLogin) {
                                    Navigator.pushNamed(
                                        context, RoutePaths.MyProfile);
                                  } else {
                                    navigateLoginPage();
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              }),
                              _divider(10.00, Theme.of(context).dividerColor),
                              getAccountsItem("Settings", () {
                                try {
                                  if (model.userLogin) {
                                    Navigator.pushNamed(
                                        context, RoutePaths.AccountSettings);
                                  } else {
                                    navigateLoginPage();
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              }),
                              getAccountsItem("About", () {
                                try {
                                  Navigator.pushNamed(context, RoutePaths.Help);
                                } catch (e) {
                                  print(e);
                                }
                              }),
                              getAccountsItem("Terms of Services", () async {
                                try {
                                  if (model.userLogin) {
                                    if (Provider.of<DataConnectionStatus>(
                                            context,
                                            listen: false) ==
                                        DataConnectionStatus.connected) {
                                      await openWebBrowser(context,
                                          "https://www.ulektz.com/home/termsofService");
                                    } else {
                                      showSnackBar(context,
                                          content: Text("You are Offline"));
                                    }
                                  } else {
                                    navigateLoginPage();
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              }),
                              getAccountsItem("Take Down Policy", () async {
                                try {
                                  if (model.userLogin) {
                                    if (Provider.of<DataConnectionStatus>(
                                            context,
                                            listen: false) ==
                                        DataConnectionStatus.connected) {
                                      await openWebBrowser(context,
                                          "https://www.ulektz.com/home/takedownPolicy");
                                    } else {
                                      showSnackBar(context,
                                          content: Text("You are Offline"));
                                    }
                                  } else {
                                    navigateLoginPage();
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              }),
                              getAccountsItem(
                                  "Share the ${MiddleWare.APP_NAME} App", () {
                                try {
                                  if (model.userLogin) {
                                    WcFlutterShare.share(
                                        sharePopupTitle:
                                            '${MiddleWare.APP_NAME}',
                                        text: middleWare.strShareText,
                                        mimeType: 'text/plain');
                                  } else {
                                    navigateLoginPage();
                                  }
                                } catch (e) {
                                  print(e);
                                }
                              })
                            ],
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          height: 55,
                          child: CustomRaisedButton(
                            text: model.userLogin
                                ? 'LOGOUT'
                                : "Login".toUpperCase(),
                            buttonColor: Colors.blue[700],
                            onPressed: () async {
                              try {
                                if (model.userLogin) {
                                  try {
                                    await PreferenceHelper.clearPreference();
                                    await StorageUtils()
                                        .deleteAllFolderBeforeLogin();
                                    await DataBaseHelper().cleanDatabase();
                                    await DataBaseHelper().deleteMyBook();
                                    Navigator.pop(context);
                                    Navigator.pushNamed(
                                        context, RoutePaths.Login);
                                  } catch (e) {
                                    print(e);
                                  }
                                } else {
                                  navigateLoginPage();
                                }
                              } catch (e) {
                                print(e);
                              }
                            },
                            borderRadius: 0.0,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
          ),
          child: middleWare.putDivider(1, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }

  _divider(double height, Color color) {
    return Container(
      color: color,
      height: height,
    );
  }

  Container getAccountsItem(String strText, onClickEvent) {
    try {
      return Container(
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: middleWare.minimumPadding,
                left: middleWare.minimumPadding * 1.5,
                right: middleWare.minimumPadding * 2,
                bottom: middleWare.minimumPadding,
              ),
              child: ListTile(
                title: Text(
                  strText,
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                onTap: onClickEvent,
                trailing: InkWell(
                  onTap: onClickEvent,
                  child: Icon(
                    Icons.keyboard_arrow_right,
                    color: Colors.grey,
                    size: 26.00,
                  ),
                ),
              ),
            ),
            getDivider(),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getUserDetail(MyProfileViewModel myProfileViewModel, onClickEvent) {
    try {
      return Container(
        color: Colors.white,
        child: GestureDetector(
          onTap: onClickEvent,
          child: Padding(
            padding: EdgeInsets.all(middleWare.minimumPadding * 2),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    Container(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: myProfileViewModel.userProfileImage.isNotEmpty
                            ? Container(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(60.0),
                                    border: Border.all(
                                        color: Colors.grey.withOpacity(0.2))),
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(60.0),
                                    child: Image.network(
                                        myProfileViewModel.userProfileImage,
                                        height: 80,
                                        width: 80,
                                        fit: BoxFit.fill)),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(60.0),
                                  border: Border.all(
                                      color: Colors.grey.withOpacity(0.5)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.4),
                                      blurRadius: 3.0, // soften the shadow
                                      spreadRadius: 0.0, //extend the shadow
                                      offset: Offset(
                                        0.0, // Move to right 10  horizontally
                                        3.0, // Move to bottom 10 Vertically
                                      ),
                                    )
                                  ],
                                ),
                                height: 80.0,
                                width: 80.0,
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.grey.withOpacity(0.5),
                                  child: Icon(
                                    Icons.person,
                                    size: 40,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                (myProfileViewModel.userLogin)
                    ? Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              left: 15, right: 15, top: 15, bottom: 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                  myProfileViewModel.userName.trim().isNotEmpty
                                      ? myProfileViewModel.userName
                                      : "",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500)),
                              middleWare.putSizedBoxHeight(10.00),
                              Text(
                                  myProfileViewModel.userEmail.trim().isNotEmpty
                                      ? myProfileViewModel.userEmail
                                      : "",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500))
                            ],
                          ),
                        ),
                      )
                    : Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              left: 15, right: 15, top: 15, bottom: 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text("Welcome to ${MiddleWare.APP_NAME}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500)),
                              middleWare.putSizedBoxHeight(10.00),
                              Text("Login/Signup",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500))
                            ],
                          ),
                        ),
                      )
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  void navigateLoginPage() {
    try {
      Navigator.pushNamed(context, RoutePaths.Login);
    } catch (e) {
      print(e);
    }
  }
}
