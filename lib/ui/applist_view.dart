import 'dart:async';

import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/models/applistitem.dart';
import 'package:ulektz/widgets/app_drawer.dart';
import 'package:ulektz/widgets/rounded_image.dart';

import 'base_widget.dart';
import 'package:ulektz/widgets/common.dart';

class AppListView extends StatefulWidget {
  AppListView({Key key}) : super(key: key);

  @override
  AppListViewState createState() {
    return AppListViewState();
  }
}

class AppListViewState extends State<AppListView> {
  MiddleWare middleWare = MiddleWare();
  var isAppListItemLoading = false;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      new GlobalKey<RefreshIndicatorState>();
  var appListItemMsg = '';
  List<AppListItem> appListItems = List();

  @override
  void initState() {
    super.initState();
    try {
      loadingAppListItemSetState(true);
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
        _refreshPage();
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget<AppDrawerViewModel>(
        model: AppDrawerViewModel(),
        onModelReady: (model) => model.getInitialData(),
        builder: (context, model, child) => Scaffold(
              backgroundColor: Colors.white,
              extendBodyBehindAppBar: true,
              /*appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Image.asset(
              "assets/images/applist_menu.png",
              height: 30.00,
              width: 30.00,
            ),
            title: Text(
              "uLektz",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  16.00, Colors.white, 'Roboto', true),
            ),
            centerTitle: false,
            actions: <Widget>[
              Padding(
                  padding:
                      EdgeInsets.only(right: middleWare.minimumPadding * 4),
                  child: GestureDetector(
                    onTap: () {},
                    child: Icon(
                      Icons.search,
                      size: 26.0,
                    ),
                  )),
            ],
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),*/
              body: Stack(
                children: [
                  getBgContainer(),
                  SafeArea(
                    child: Stack(
                      children: [
                        RefreshIndicator(
                          key: _refreshIndicatorKey,
                          color: middleWare.uiPacificBlueColor,
                          onRefresh: _refreshPage,
                          child: SingleChildScrollView(
                            physics: AlwaysScrollableScrollPhysics(),
                            child: getMainColumn(model),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ));
  }

  Column getMainColumn(AppDrawerViewModel model) {
    try {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                bottom: middleWare.minimumPadding * 2,
                left: middleWare.minimumPadding * 2,
                right: middleWare.minimumPadding * 2,
                top: middleWare.minimumPadding * 2,
              ),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(middleWare.minimumPadding * 2)),
                child: Container(
                  padding: EdgeInsets.only(
                    top: middleWare.minimumPadding * 1.5,
                    left: middleWare.minimumPadding * 1.5,
                    right: middleWare.minimumPadding * 1.5,
                    bottom: middleWare.minimumPadding * 1.5,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
                            child: RoundedImage(
                              //dummyProfileUrl,
                              model.profileImage,
                              width: 95.00,
                              height: 95.00,
                              previewWidget: CircleAvatar(
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey.withOpacity(0.4),
                                ),
                              ),
                            ),
                          ),
                          /*getUserImage(model.profileImage, 95.00, 95.00),*/
                          Expanded(
                            child: Container(
                              margin: EdgeInsets.only(
                                left: middleWare.minimumPadding * 1.5,
                                bottom: middleWare.minimumPadding * 2,
                              ),
                              child: Column(
                                children: [
                                  getTitle(model.userLogin
                                      ? model.name
                                      : "DummyName"),
                                  getSubTitle(
                                    model.userLogin
                                        ? model.professionalTitle
                                        : "DummyProfessionalTitle",
                                  ),
                                  getPlace("Chennai, Tamil Nadu"),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                      getDivider(),
                      getLabel("Profile Strength"),
                      getSlider(7),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              height: 15.00,
              color: middleWare.uiBgColor,
            ),
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  getSideLabel("uLektz Apps"),
                  getAppListItem(),
                ],
              ),
            ),
          ]);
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
          child: middleWare.putDivider(1.5, middleWare.uiFordGrayColor));
    } catch (e) {
      print(e);
    }
    return null;
  }

  void loadingAppListItemSetState(bool isValue) {
    try {
      setState(() {
        isAppListItemLoading = isValue;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _refreshPage() async {
    try {
      setState(() {
        _fetchAppListItemData();
      });
    } catch (e) {
      print(e);
    }
  }

  _fetchAppListItemData() async {
    try {
      if (Provider.of<DataConnectionStatus>(context, listen: false) ==
          DataConnectionStatus.connected) {
        appListItems.clear();
        loadingAppListItemSetState(true);
        appListItems.add(AppListItem(
            "assets/images/applist_connect.png",
            "Connect",
            "Social Learning Platform to connect, share and learn",
            "com.ulektz.Connect",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_campus.png",
            "Campus",
            "College / University Management Software(ERP)",
            "com.ulektz.BDU",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_meet.png",
            "Meet",
            "Audio & Video conferencing platform for live virtual classrooms",
            "com.aeldata.ulektzmeet",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_books.png",
            "Books",
            "Digital Learning Materials eBooks, Videos, Notes,etc.,",
            "com.ulektz.Books",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_skills.png",
            "Skills",
            "Industry-required latest skill courses with certifications",
            "com.ulektz.skills",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_interns.png",
            "Interns",
            "Internships to agin real-time industry experiences",
            "https://www.ulektz.com/interns",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_jobs.png",
            "Jobs",
            "Job & Placements directly from the industry",
            "https://www.ulektzjobs.com",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_news.png",
            "News",
            "Latest educational news & events from india & abroad",
            "com.ulektz.news",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_events.png",
            "Events",
            "latest events exclusively for Higher Education",
            "https://www.ulektzevents.com",
            false));
        appListItems.add(AppListItem(
            "assets/images/applist_scholarships.png",
            "Scholarships",
            "Scholarships exclusively for Higher Education",
            "https://www.ulektznews.com/2020/02/07/scholarships-for-indian-students-for-studying-abroad/",
            false));

        for (int i = 0; i < appListItems.length; i++) {
          final AppListItem appListItem = appListItems[i];
          checkAppStatus(appListItem).then((actionSuccess) async {
            if (actionSuccess) {
              appListItem.appInstalled = true;
            } else {
              appListItem.appInstalled = false;
            }
          });
        }

        loadingAppListItemSetState(false);
      } else {
        loadingAppListItemSetState(false);
        middleWare.showToastMsg("You are offline. Check your connection!!!",
            13.00, Colors.red, Colors.yellow, Toast.LENGTH_SHORT);
        appListItemMsg = "You are offline. Check your connection!!!";
      }
    } catch (e) {
      print(e);
    }
  }

  Container getAppListItem() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding * 2,
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
            bottom: middleWare.minimumPadding,
          ),
          child: isAppListItemLoading
              ? middleWare.circularProgressIndicator(
                  "Loading,Please Wait...",
                  middleWare.uiPacificBlueColor,
                  middleWare.uiNordicColor,
                )
              : appListItems.length > 0
                  ? ListView.separated(
                      physics: ClampingScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: appListItems.length,
                      itemBuilder: (BuildContext context, int index) {
                        final AppListItem appListItem = appListItems[index];
                        return getAppItem(appListItem, () {
                          navigationPage(appListItem);
                        });
                      },
                      separatorBuilder: (context, index) {
                        return getDivider();
                      },
                    )
                  : GestureDetector(
                      onTap: () {
                        _refreshPage();
                      },
                      child: middleWare.setErrorInfo(100.00, 100.00,
                          appListItemMsg, middleWare.uiNordicColor),
                    ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getAppItem(AppListItem appListItem, onClickEvent) {
    try {
      return Container(
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding,
          right: middleWare.minimumPadding,
        ),
        child: Column(
          children: [
            ListTile(
              leading: getItemImage(
                  middleWare.validString(appListItem.strImage), 50.00, 50.00),
              title: Text(
                middleWare.validString(appListItem.strTitle),
                style: middleWare.customTextStyle(
                    13.00, Colors.black, "Roboto", true),
              ),
              subtitle: Text(
                middleWare.validString(appListItem.strSubTitle),
                style: middleWare.customTextStyle(
                    12.00, Colors.grey, "Roboto", false),
              ),
              onTap: onClickEvent,
              trailing: appListItem.appInstalled
                  ? getOpenAppBtn(appListItem)
                  : getAppsBtn(appListItem),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  ClipRRect getItemImage(String strPath, double width, double height) {
    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(middleWare.minimumPadding),
        child: Image.asset(
          strPath,
          fit: BoxFit.fill,
          width: width,
          height: height,
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  void navigationPage(AppListItem appListItem) {
    try {
      if (appListItem.appInstalled) {
        /*DeviceApps.openApp(
            middleWare.validString(appListItem.strPlayStoreLink));*/
      } else {
        if (appListItem.strPlayStoreLink.contains("http")) {
          loadWebPage(appListItem);
          return;
        } else {
          middleWare.launchURL(
              'https://play.google.com/store/apps/details?id=${middleWare.validString(appListItem.strPlayStoreLink)}');
        }
      }
    } catch (e) {
      print(e);
    }
  }

  Container getOpenAppBtn(AppListItem appListItem) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
          left: middleWare.minimumPadding * 1.5,
          right: middleWare.minimumPadding * 1.5,
          bottom: middleWare.minimumPadding * 1.5,
        ),
        child: RaisedButton(
          shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.green, width: 1.2),
              borderRadius: BorderRadius.circular(middleWare.minimumPadding)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 1.5,
            bottom: middleWare.minimumPadding * 1.5,
            left: middleWare.minimumPadding * 3,
            right: middleWare.minimumPadding * 3,
          ),
          color: Colors.white,
          child: Text("Open App",
              style: middleWare.customTextStyle(
                  11.00, Colors.green, 'Roboto', false)),
          onPressed: () {
            navigationPage(appListItem);
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getAppsBtn(AppListItem appListItem) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
          left: middleWare.minimumPadding * 1.5,
          right: middleWare.minimumPadding * 1.5,
          bottom: middleWare.minimumPadding * 1.5,
        ),
        child: RaisedButton(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(middleWare.minimumPadding)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 1.5,
            bottom: middleWare.minimumPadding * 1.5,
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          color: Colors.green,
          child: Text("Download",
              style: middleWare.customTextStyle(
                  11.00, Colors.white, 'Roboto', false)),
          onPressed: () {
            navigationPage(appListItem);
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<bool> checkAppStatus(AppListItem appListItem) async {
    try {
      /*bool isInstalled = await DeviceApps.isAppInstalled(
          middleWare.validString(appListItem.strPlayStoreLink));*/
      return Future.value(true);
    } catch (e) {
      print(e);
    }
    return Future.value(false);
  }

  Container getUserImage(String strPath, double width, double height) {
    try {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Color(0xff7c94b6),
          image: DecorationImage(
            image: NetworkImage('$strPath'),
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.all(Radius.circular(100.0)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getTitle(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: middleWare.customTextStyle(
                  13.00, Colors.black, "Roboto", true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSubTitle(String strSubTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Text(
              "$strSubTitle",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: middleWare.customTextStyle(
                  11.00, middleWare.uiBlueColor, "Roboto", false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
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

  Container getLabel(String strLabel) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Text(
              "$strLabel",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: middleWare.customTextStyle(
                  12.00, Colors.black, "Roboto", false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSlider(int _value) {
    try {
      return Container(
        margin: EdgeInsets.only(
          right: middleWare.minimumPadding * 2,
        ),
        child: Row(
          children: [
            Slider(
                value: _value.toDouble(),
                min: 1.0,
                max: 10.0,
                activeColor: Colors.blue,
                inactiveColor: Colors.grey,
                onChanged: (double newValue) {
                  setState(() {
                    _value = newValue.round();
                  });
                },
                semanticFormatterCallback: (double newValue) {
                  return '${newValue.round()} dollars';
                }),
            Text(
              "80%",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontSize: 12.00,
                color: Colors.black,
                fontWeight: FontWeight.normal,
              ),
            ),
            middleWare.putSizedBoxWidth(middleWare.minimumPadding * 7),
            Text(
              "Update Profile",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontSize: 12.00,
                color: Colors.blue,
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSideLabel(String strSideLabel) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
          left: middleWare.minimumPadding * 5,
        ),
        child: Row(
          children: [
            Text(
              "$strSideLabel",
              textAlign: TextAlign.left,
              overflow: TextOverflow.clip,
              style: middleWare.customTextStyle(
                  16.00, Colors.black, "Roboto", false),
            ),
          ],
        ),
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
                image: AssetImage('assets/images/applist_bg.png'),
                fit: BoxFit.fill)),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  void loadWebPage(AppListItem appListItem) async {
    try {
      if (Provider.of<DataConnectionStatus>(context, listen: false) ==
          DataConnectionStatus.connected) {
        await openWebBrowser(
            context, "${middleWare.validString(appListItem.strPlayStoreLink)}");
      } else {
        showSnackBar(context, content: Text("You are Offline"));
      }
    } catch (e) {
      print(e);
    }
  }
}
