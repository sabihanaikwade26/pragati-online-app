import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/common_providers/theme_provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/services/storage/storage_utils.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'labeled_radio_button.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AppDrawer extends StatefulWidget {
  @override
  AppDrawerState createState() {
    return AppDrawerState();
  }
}

class AppDrawerState extends State<AppDrawer> {
  GoogleSignIn _googleSignIn = GoogleSignIn();
  MiddleWare middleWare = MiddleWare();
  wooComApiHandler wooComApihandler = wooComApiHandler();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BaseWidget<AppDrawerViewModel>(
        model: AppDrawerViewModel(),
        onModelReady: (model) => model.getInitialData(),
        builder: (context, model, child) => Container(
          color: Theme.of(context).backgroundColor,
          child: ListView(
            children: <Widget>[
              Stack(
                children: <Widget>[
                  Container(
                      child: Image.asset("assets/images/pragatiappBanner.png",
                          height:
                              middleWare.strPubId.trim().isNotEmpty ? 155 : 145,
                          width: double.infinity,
                          alignment: Alignment.center,
                          fit: BoxFit.cover)),
                  // Container(
                  //   color: Colors.black.withOpacity(0.3),
                  //   height: 150,
                  //  // middleWare.strPubId.trim().isNotEmpty ? 185 : 175,
                  // ),
                  model.userLogin
                      ? Positioned(
                          top: 25,
                          right: 30,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop();
                              Navigator.pushNamed(
                                  context, RoutePaths.MyProfile);
                            },
                            child: Image.asset('assets/images/editicon.png',
                                height: 30, width: 30, fit: BoxFit.contain),
                          )

                          //Icon(Icons.edit,color: Colors.white,)

                          )
                      : Container(),
                  model.userLogin
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                                padding: EdgeInsets.only(top: 16.0, left: 20),
                                child: model.profileImage
                                            .toLowerCase()
                                            .contains(".png") &&
                                        model.profileImage
                                            .toLowerCase()
                                            .contains(".jpg")
                                    ? ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(40.0),
                                        child: Image.network(
                                          model.profileImage,
                                          height: 60.0,
                                          width: 60,
                                          fit: BoxFit.cover,
                                        ))
                                    : CircleAvatar(
                                        radius: 30,
                                        backgroundColor: Colors.white,
                                        child: Icon(
                                          Icons.person,
                                          size: 30,
                                          color: Colors.grey.withOpacity(0.4),
                                        ),
                                      )),
                            Flexible(
                              //fit: FlexFit.loose,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: 15.0,
                                    right: 8.0,
                                    bottom: 4.0,
                                    top: 10),
                                child: Text(
                                  model.name.isNotEmpty ? model.name : "",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                            Flexible(
                              //fit: FlexFit.loose,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: 15.0, right: 18.0, bottom: 8.0),
                                child: Text(
                                  model.userEmail.isNotEmpty
                                      ? model.userEmail
                                      : "",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 15.7, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, RoutePaths.Login);
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Padding(
                                  padding:
                                      EdgeInsets.only(top: 16.0, bottom: 12.0),
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.grey.withOpacity(0.4),
                                    ),
                                  ),
                                ),
                                Flexible(
                                  //fit: FlexFit.loose,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 8.0, right: 8.0, bottom: 4.0),
                                    child: Text(
                                      "Welcome to ${MiddleWare.APP_NAME}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 18.5,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.white),
                                    ),
                                  ),
                                ),
                                Flexible(
                                  //fit: FlexFit.loose,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        top: 5.0,
                                        left: 18.0,
                                        right: 18.0,
                                        bottom: 8.0),
                                    child: Text(
                                      "Login/Signup",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 15.7, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),

              SizedBox(
                height: 10,
              ),
              drawerItemView(

                  //   'drawer_profile.webp',
                  'My eBooks',
                  context, onTap: () async {
                try {
                  if (model.userLogin) {
                    Navigator.pushNamed(context, RoutePaths.MyBookViewPage);
                  } else {
                    Navigator.pushNamed(context, RoutePaths.Login);
                  }
                } catch (e) {
                  print(e);
                }
              }),
              _divider(),
              drawerItemView(
                  //'drawer_books.webp',
                  'My Orders',
                  context, onTap: () {
                try {
                  if (model.userLogin) {
                    Navigator.pushNamed(context, RoutePaths.MyOrders);
                  } else {
                    Navigator.pushNamed(context, RoutePaths.Login);
                  }
                } catch (e) {
                  print(e);
                }
              }),
              _divider(),
              drawerItemView('My Cart', context, onTap: () {
                try {
                  if (model.userLogin) {
                    Navigator.pushNamed(context, RoutePaths.BookCartViewPage);
                  } else {
                    Navigator.pushNamed(context, RoutePaths.Login);
                  }
                } catch (e) {
                  print(e);
                }
              }),
              _divider(),
              drawerItemView('Address', context, onTap: () {
                try {
                  if (model.userLogin) {
                    Navigator.pushNamed(context, RoutePaths.Addresstype);
                  } else {
                    Navigator.pushNamed(context, RoutePaths.Login);
                  }
                } catch (e) {
                  print(e);
                }
              }),
              _divider(),
              drawerItemView('About', context, onTap: () {
                Navigator.pushNamed(context, RoutePaths.Help);
              }),
              _divider(),
              drawerItemView('Takedown Policy', context, onTap: () async {
                try {
                  if (model.userLogin) {
                    if (Provider.of<DataConnectionStatus>(context,
                            listen: false) ==
                        DataConnectionStatus.connected) {
                      await openWebBrowser(context,
                          "https://www.pragationline.com/privacy-policy/");
                    } else {
                      showSnackBar(context, content: Text("You are Offline"));
                    }
                  } else {
                    //    navigateLoginPage();
                  }
                } catch (e) {
                  print(e);
                }
              }),

              _divider(),
              // drawerItemView(
              //     //'drawer_help.webp',
              //     'Help', context, onTap: () {
              //   try {
              //     Navigator.pushNamed(context, RoutePaths.Help);
              //   } catch (e) {
              //     print(e);
              //   }
              // }),
              drawerItemView(
                  //  model.userLogin ?
                  //'drawer_logout.png' : "drawer_login.png",
                  model.userLogin ? 'Logout' : "Login",
                  context, onTap: () async {
                try {
                  if (model.userLogin) {
                  print("Logout button tapped. User is logged in.");
                     if (_googleSignIn.currentUser != null) {
                     print("User is currently signed in. Logging out...");
                              await _googleSignIn.signOut().then((_) {
                                  print("User has successfully logged out from Google.");
                                }).catchError((error) {
                                  print("Error during Google logout: $error");
                                });
                            }
                    await PreferenceHelper.clearPreference();
                    await wooComApihandler.wooCommerce.logUserOut();
                    Navigator.pushReplacementNamed(context, RoutePaths.Login);
                    await StorageUtils().deleteAllFolderBeforeLogin();
                    await DataBaseHelper().cleanDatabase();
                    //await DataBaseHelper().deleteMyBook();
                  } else {
                    Navigator.pushReplacementNamed(context, RoutePaths.Login);
                  }
                } catch (e) {
                  print(e);
                }
              }),
              /*Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 50.0),
                child: Container(
                  height: 1,
                  color: Colors.grey.withOpacity(0.35),
                ),
              ),*/
              /*Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 50.0),
                child: Container(
                  height: 1,
                  color: Colors.grey.withOpacity(0.35),
                ),
              ),*/
              /*Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      showBottomSheetForGetSortByKey(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Opacity(
                        opacity: 0.8,
                        child: Icon(Icons.wb_sunny, size: 35),
                      ),
                    ),
                  ),
                ],
              )*/
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding:
          const EdgeInsets.only(top: 10.0, bottom: 10.0, right: 20, left: 20),
      child: Container(
        height: 1,
        color: Colors.grey.withOpacity(0.35),
      ),
    );
  }

  drawerItemView(
      // String imagePath,
      String name,
      BuildContext context,
      {Function onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashColor: Colors.grey.withOpacity(0.7),
        onTap: () {
          Navigator.of(context).pop();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.only(right: 15, left: 15),
          child: Container(
            // color: Colors.red,
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Padding(
                  //   padding: const EdgeInsets.only(
                  //       left: 20.0, right: 12, top: 7.0, bottom: 6.0),
                  //   child: name == 'Profile'
                  //       ? Container(
                  //           //color: Colors.white,
                  //           width: 36,
                  //           height: 36,
                  //           child: Image.asset('assets/images/$imagePath'),
                  //         )
                  //       : Container(
                  //           //color: Colors.white,
                  //           width: 37,
                  //           height: 37,
                  //           child: Image.asset('assets/images/$imagePath'),
                  //         ),
                  // ),
                  Text(
                    name,
                    style: TextStyle(fontSize: 17.6, color: Colors.black87),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Colors.black54),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  showBottomSheetForGetSortByKey(BuildContext context) async {
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              child: Padding(
                padding:
                    const EdgeInsets.only(top: 16.0, bottom: 16.0, left: 2.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(height: 0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Appearance",
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(height: 6),
                    Container(
                      //color: Colors.red,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabeledRadio(
                            label: 'Device Theme',
                            padding:
                                const EdgeInsets.symmetric(horizontal: 5.0),
                            value: ThemeMode.system,
                            groupValue:
                                Provider.of<ThemeProvider>(context).themeMode,
                            onChanged: (newValue) {
                              Provider.of<ThemeProvider>(context, listen: false)
                                  .setThemeMode(ThemeMode.system);
                              Navigator.pop(context);
                            },
                          ),
                          SizedBox(height: 4),
                          LabeledRadio(
                            label: 'Light Theme',
                            padding:
                                const EdgeInsets.symmetric(horizontal: 5.0),
                            value: ThemeMode.light,
                            groupValue:
                                Provider.of<ThemeProvider>(context).themeMode,
                            onChanged: (newValue) {
                              Provider.of<ThemeProvider>(context, listen: false)
                                  .setThemeMode(ThemeMode.light);
                              Navigator.pop(context);
                            },
                          ),
                          SizedBox(height: 4),
                          LabeledRadio(
                            label: 'Dark Theme',
                            padding:
                                const EdgeInsets.symmetric(horizontal: 5.0),
                            value: ThemeMode.dark,
                            groupValue:
                                Provider.of<ThemeProvider>(context).themeMode,
                            onChanged: (newValue) {
                              Provider.of<ThemeProvider>(context, listen: false)
                                  .setThemeMode(ThemeMode.dark);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 11),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Container getPlace(String strPlace) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Text(
              "$strPlace",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: middleWare.customTextStyle(
                  11.00, Colors.grey, "Roboto", false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }
}

class AppDrawerViewModel extends BaseModel {
  String profileImage = '';
  String name = '';
  String professionalTitle = '';
  String userEmail = '';
  bool userLogin = false;
  String username = '';

  getInitialData() async {
    try {
      profileImage =
          await PreferenceHelper.getString(PreferenceConst.profileImage);
      name = await PreferenceHelper.getString(PreferenceConst.userName);

      userEmail = await PreferenceHelper.getString(PreferenceConst.userEmail);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      professionalTitle =
          await PreferenceHelper.getString(PreferenceConst.professionalTitle);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}

class DrawerItem {
  String imagePath;
  String name;

  DrawerItem({this.imagePath, this.name});
}
