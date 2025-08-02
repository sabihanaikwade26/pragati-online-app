import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';

import 'applist_view.dart';

class DrawerItem {
  String title;
  String image;
  DrawerItem(this.title, this.image);
}

class HomeNavigation extends StatefulWidget {
  HomeNavigation({Key key}) : super(key: key);

  final drawerItems = [
    /*DrawerItem("My Shopping Cart", "assets/images/ic_cart.png"),
    DrawerItem("My Orders", "assets/images/ic_order.png"),
    DrawerItem("Notifications", "assets/images/ic_notifications.png"),*/
    DrawerItem("Account Settings", "assets/images/drawer_settings.png"),
    DrawerItem("Account Settings", "assets/images/drawer_settings.png"),
    DrawerItem("Help", "assets/images/drawer_help.png")
  ];

  @override
  State<StatefulWidget> createState() {
    return HomeNavigationState();
  }
}

class HomeNavigationState extends State<HomeNavigation> {
  MiddleWare middleWare = MiddleWare();
  MainModel _model;
  DateTime currentBackPressTime;
  int _selectedDrawerIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();

  _getDrawerItemWidget(int pos) {
    switch (pos) {
      case 0:
        return AppListView();
      //return DemoApp();
      case 1:
        return AppListView();
      case 2:
        return AppListView();
      case 3:
        return AppListView();
      case 4:
        return AppListView();

      default:
        return AppListView();
    }
  }

  _onSelectItem(int index) {
    try {
      setState(() => _selectedDrawerIndex = index);
      closeNavDrawer(); // close the drawer
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    try {
      _model = ScopedModel.of(this.context);
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> drawerOptions = [];
    for (var i = 0; i < widget.drawerItems.length; i++) {
      var d = widget.drawerItems[i];
      drawerOptions.add(Container(
        margin: EdgeInsets.only(top: middleWare.minimumPadding * 1.5),
        child: ListTile(
          leading: Image.asset(
            middleWare.validString(d.image),
            height: 45.0,
            width: 45.0,
            fit: BoxFit.fill,
          ),
          title: Text(d.title,
              style: middleWare.customTextStyle(
                  i == _selectedDrawerIndex ? 14.50 : 14.50,
                  i == _selectedDrawerIndex ? Colors.black : Colors.black,
                  'Poppins',
                  false)),
          selected: i == _selectedDrawerIndex,
          onTap: () => _onSelectItem(i),
        ),
      ));
    }
    return WillPopScope(
      onWillPop: () async {
        return onBackPress();
      },
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: GestureDetector(
            onTap: () {
              openNavDrawer();
            },
            child: Image.asset(
              "assets/images/applist_menu.png",
              height: 30.00,
              width: 30.00,
            ),
          ),
          title: Text(
            "uLektz",
            textAlign: TextAlign.left,
            style:
                middleWare.customTextStyle(16.00, Colors.white, 'Roboto', true),
          ),
          centerTitle: false,
          actions: <Widget>[
            Padding(
                padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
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
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              createDrawerHeader(),
              Column(children: drawerOptions)
            ],
          ),
        ),
        body: _getDrawerItemWidget(_selectedDrawerIndex),
      ),
    );
  }

  Container createDrawerHeader() {
    try {
      return Container(
        margin: EdgeInsets.only(top: middleWare.minimumPadding * 2),
        padding: EdgeInsets.only(
          top: middleWare.minimumPadding,
          bottom: middleWare.minimumPadding,
        ),
        child: Column(children: <Widget>[
          setProfileImage(),
          setUserName(),
          setUserLocation(),
          setWalletShareBtn(),
        ]),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Center setProfileImage() {
    try {
      AssetImage assetImage = AssetImage('assets/images/ic_connect.png');
      return Center(
        child: Container(
          margin: EdgeInsets.only(top: middleWare.minimumPadding * 2),
          child: ClipOval(
              child: Image(
            width: 110.00,
            height: 110.00,
            image: assetImage,
          )),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getCloseIcon() {
    try {
      return Container(
        margin: EdgeInsets.only(top: middleWare.minimumPadding),
        child: Align(
          alignment: Alignment.topRight,
          child: IconButton(
            icon: Icon(
              Icons.close,
              color: Colors.black,
              size: 30.00,
            ),
            onPressed: () {
              try {
                closeNavDrawer();
              } catch (e) {
                print(e);
              }
            },
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Center setUserName() {
    try {
      return Center(
        child: Container(
          margin: EdgeInsets.only(top: middleWare.minimumPadding * 1.5),
          child: Text(
              /*getTranslated(context, 'login'),*/
              'Faculty of Medicine, The National Ribat University',
              textAlign: TextAlign.center,
              style: middleWare.customTextStyle(
                  14.00, Colors.black, 'Poppins', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Center setUserLocation() {
    try {
      return Center(
        child: Container(
          margin: EdgeInsets.only(top: middleWare.minimumPadding * 1.5),
          child: Text(
              /*getTranslated(context, 'login'),*/
              'Chennai, Tamilnadu.',
              textAlign: TextAlign.center,
              style: middleWare.customTextStyle(
                  12.00, Colors.grey, 'Poppins', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container setWalletShareBtn() {
    try {
      return Container(
        color: Colors.blueAccent,
        height: 100.00,
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 3,
          bottom: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.white,
                    size: 23.0,
                  ),
                  middleWare.putSizedBoxHeight(middleWare.minimumPadding),
                  Text('My Wallet',
                      textAlign: TextAlign.center,
                      style: middleWare.customTextStyle(
                          15.00, Colors.white, 'Poppins', false)),
                ],
              ),
              flex: 1,
            ),
            VerticalDivider(color: Colors.white, width: 1.0),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.share_sharp,
                    color: Colors.white,
                    size: 23.0,
                  ),
                  middleWare.putSizedBoxHeight(middleWare.minimumPadding),
                  Text('Share & Earn',
                      textAlign: TextAlign.center,
                      style: middleWare.customTextStyle(
                          15.00, Colors.white, 'Poppins', false)),
                ],
              ),
              flex: 1,
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  bool onBackPress() {
    try {
      DateTime now = DateTime.now();
      if (_selectedDrawerIndex != 0) {
        _onSelectItem(0);
        return false;
      } else {
        if ((currentBackPressTime == null ||
            now.difference(currentBackPressTime) > Duration(seconds: 2))) {
          currentBackPressTime = now;
          middleWare.showToastMsg("Press back again to exit", 14.00,
              Colors.black, Colors.white, Toast.LENGTH_SHORT);
          return false;
        }
      }
      return true;
    } catch (e) {
      print(e);
    }
    return true;
  }

  void closeNavDrawer() {
    try {
      Navigator.of(context).pop();
    } catch (e) {
      print(e);
    }
  }

  void openNavDrawer() {
    try {
      _scaffoldKey.currentState.openDrawer();
    } catch (e) {
      print(e);
    }
  }
}
