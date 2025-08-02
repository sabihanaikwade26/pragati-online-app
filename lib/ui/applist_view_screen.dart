import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/models/applistitem.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';

class AppListViewScreen extends StatefulWidget {
  AppListViewScreen({Key key}) : super(key: key);
  @override
  AppListViewScreenState createState() {
    return AppListViewScreenState();
  }
}

class AppListViewScreenState extends State<AppListViewScreen> {
  MiddleWare middleWare = MiddleWare();
  MainModel _model;
  var isAppListItemLoading = false;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      new GlobalKey<RefreshIndicatorState>();
  var appListItemMsg = '';
  CarouselSlider carouselSlider;
  List<AppListItem> appListItems = List();
  int _current = 0;
  List imgList = [
    'assets/images/Image_slider_1.png',
    'assets/images/Image_slider_2.png',
  ];

  List titleList = [
    'Lorem Ipsum is first one simply dummy text of the printing and typesetting industry.',
    'Lorem Ipsum is second one simply dummy text of the printing and typesetting industry.',
  ];

  List<T> map<T>(List list, Function handler) {
    List<T> result = [];
    for (var i = 0; i < list.length; i++) {
      result.add(handler(i, list[i]));
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    try {
      _model = ScopedModel.of(this.context);
      loadingAppListItemSetState(true);
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
        Future.delayed(Duration(seconds: 3), () {
          _refreshPage();
        });
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScopedModelDescendant<MainModel>(
      builder: (BuildContext context, Widget child, MainModel model) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.blue,
            automaticallyImplyLeading: false,
            leading: GestureDetector(
              onTap: () {/* Write listener code here */},
              child: Icon(
                Icons.menu,
                size: 26.0,
              ),
            ),
            title: Text(
              "uLektz Apps",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  14.00, Colors.white, 'Roboto', true),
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
            elevation: 0,
          ),
          body: SafeArea(
            child: Stack(
              children: [
                RefreshIndicator(
                  key: _refreshIndicatorKey,
                  color: middleWare.uiPacificBlueColor,
                  onRefresh: _refreshPage,
                  child: SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: getMainColumn(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Column getMainColumn() {
    try {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            getCarouselSlider(),
            getSliderIndicator(),
            getDivider(),
            getAppListItem(),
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

  Container putLabel(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 3,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
          bottom: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                strTitle,
                textAlign: TextAlign.left,
                style: middleWare.customTextStyle(
                    14.00, middleWare.uiNordicColor, 'Roboto', true),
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
      if (_model.isOnline) {
        appListItems.clear();
        loadingAppListItemSetState(true);
        appListItems.add(AppListItem(
            "assets/images/ic_connect.png",
            "Connect",
            "Social Learning Platform to connect, share and learn",
            "com.ulektz.Connect",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_campus.png",
            "Campus",
            "College / University Management Software(ERP)",
            "com.ulektz.BDU",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_meet.png",
            "Meet",
            "Audio & Video conferencing platform for live virtual classrooms",
            "com.aeldata.ulektzmeet",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_books.png",
            "Books",
            "Digital Learning Materials eBooks, Videos, Notes,etc.,",
            "com.ulektz.ubooks",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_skills.png",
            "Skills",
            "Industry-required latest skill courses with certifications",
            "com.ulektz.skills",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_interns.png",
            "Interns",
            "Internships to agin real-time industry experiences",
            "com.aeldata.ulektz",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_jobs.png",
            "Jobs",
            "Job & Placements directly from the industry",
            "com.aeldata.ulektz",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_news.png",
            "News",
            "Latest educational news & events from india & abroad",
            "com.ulektz.news",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_events.png",
            "Events",
            "latest events exclusively for Higher Education",
            "com.aeldata.ulektz",
            false));
        appListItems.add(AppListItem(
            "assets/images/ic_scholarships.png",
            "Scholarships",
            "Scholarships exclusively for Higher Education",
            "com.aeldata.ulektz",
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

  Container getSliderIndicator() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: map<Widget>(imgList, (index, url) {
            return Container(
              width: _current == index ? 10.00 : 7.00,
              height: _current == index ? 10.00 : 7.00,
              margin: EdgeInsets.only(
                left: middleWare.minimumPadding * 1.5,
                top: middleWare.minimumPadding,
                right: middleWare.minimumPadding * 1.5,
              ),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _current == index
                    ? middleWare.uiPacificBlueColor
                    : middleWare.uiHawkesBlueColor,
              ),
            );
          }),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  CarouselSlider getCarouselSlider() {
    try {
      return carouselSlider = CarouselSlider(
        options: CarouselOptions(
          height: 190,
          viewportFraction: 1.0,
          initialPage: 0,
          enableInfiniteScroll: true,
          reverse: false,
          autoPlay: true,
          autoPlayInterval: Duration(seconds: 2),
          autoPlayAnimationDuration: Duration(milliseconds: 500),
          autoPlayCurve: Curves.fastOutSlowIn,
          enlargeCenterPage: true,
          onPageChanged: (index, reason) {
            setState(() {
              _current = index;
            });
          },
          scrollDirection: Axis.horizontal,
        ),
        items: imgList.map((imgUrl) {
          return Builder(
            builder: (BuildContext context) {
              return Container(
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.only(
                    left: middleWare.minimumPadding * 3,
                    top: middleWare.minimumPadding * 2,
                    right: middleWare.minimumPadding * 3,
                  ),
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                              middleWare.minimumPadding * 2),
                          child: Image.asset(
                            imgUrl,
                            fit: BoxFit.fill,
                            height: 190,
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          titleList[_current],
                          textAlign: TextAlign.center,
                          style: middleWare.customTextStyle(
                              13.00, Colors.white, 'Roboto', true),
                        ),
                      ),
                    ],
                  ));
            },
          );
        }).toList(),
      );
    } catch (e) {
      print(e);
    }
    return null;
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
                  ? ListView.builder(
                      physics: ClampingScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: appListItems.length,
                      itemBuilder: (BuildContext context, int index) {
                        final AppListItem appListItem = appListItems[index];
                        return getAppItem(appListItem, () {
                          navigationPage(appListItem);
                        }, appListItems.length - 1 == index ? false : true);
                      })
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

  Container getAppItem(
      AppListItem appListItem, onClickEvent, bool isDividerVisible) {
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
            isDividerVisible == true ? getDivider() : Container(),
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
        middleWare.launchURL(
            'https://play.google.com/store/apps/details?id=${middleWare.validString(appListItem.strPlayStoreLink)}');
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
              side: BorderSide(color: Colors.blue, width: 1.2),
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
                  10.00, Colors.blue, 'Roboto', true)),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.arrow_circle_down,
                size: 22.0,
                color: Colors.white,
              ),
              middleWare.putSizedBoxWidth(2.0),
              Text("Get Apps",
                  style: middleWare.customTextStyle(
                      10.00, Colors.white, 'Roboto', true)),
            ],
          ),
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
}
