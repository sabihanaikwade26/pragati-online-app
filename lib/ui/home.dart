import 'package:flutter/material.dart';
//import 'package:flutter_svg/svg.dart';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';
import 'package:ulektz/widgets/app_drawer.dart';

import 'base_widget.dart';
import 'home_books/view/home_books_view.dart';

class Home extends StatefulWidget {
  Home({Key key}) : super(key: key);
  @override
  State<StatefulWidget> createState() {
    return HomeState();
  }
}

class HomeState extends State<Home> {
  int _tabSelectedIndex = 0;
  MiddleWare middleWare = MiddleWare();
  MainModel _model;
  DateTime currentBackPressTime;

  _getDrawerItemWidget(int pos, AppDrawerViewModel model) {
    try {
      switch (pos) {
        case 0:
          return HomeBooksView();
        case 1:
          return HomeBooksView();
        case 2:
          return HomeBooksView();
        case 3:
          return HomeBooksView();

        default:
          return HomeBooksView();
      }
    } catch (e) {
      print(e);
    }
  }

  _onSelectItem(int index) {
    try {
      setState(() {
        _tabSelectedIndex = index;
      });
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
    return WillPopScope(
      onWillPop: () async {
        return onBackPress();
      },
      child: BaseWidget<AppDrawerViewModel>(
        model: AppDrawerViewModel(),
        onModelReady: (model) => model.getInitialData(),
        builder: (context, model, child) => Scaffold(
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            currentIndex: _tabSelectedIndex,
            selectedFontSize: 12.00,
            unselectedFontSize: 11.00,
            onTap: _onSelectItem,
            items: [
              getHomeItem(),
              getMyLibraryItem(),
              getCartItem(),
              getAccountItem(),
            ],
          ),
          body: _getDrawerItemWidget(_tabSelectedIndex, model),
        ),
      ),
    );
  }

  BottomNavigationBarItem getHomeItem() {
    try {
      return BottomNavigationBarItem(
        icon: Padding(
          padding: EdgeInsets.only(
              top: middleWare.minimumPadding,
              bottom: middleWare.minimumPadding),
          child: Image.asset(
            _tabSelectedIndex == 0
                ? middleWare.validString("assets/images/home_select.png")
                : middleWare.validString("assets/images/home.png"),
            height: 30.0,
            width: 30.0,
            fit: BoxFit.fill,
          ),
        ),
        // ignore: deprecated_member_use
        label: "home".toUpperCase(),
        /*title: Column(
          children: [
            Text(
              "home".toUpperCase(),
              style: middleWare.customTextStyle(
                  _tabSelectedIndex == 0 ? 12.02 : 12.00,
                  _tabSelectedIndex == 0 ? Colors.blue : Colors.grey,
                  'Roboto',
                  false),
            ),
          ],
        )*/
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  BottomNavigationBarItem getMyLibraryItem() {
    try {
      return BottomNavigationBarItem(
        icon: Padding(
          padding: EdgeInsets.only(
              top: middleWare.minimumPadding,
              bottom: middleWare.minimumPadding),
          child: Image.asset(
            _tabSelectedIndex == 1
                ? middleWare.validString("assets/images/library_select.png")
                : middleWare.validString("assets/images/library.png"),
            height: 30.0,
            width: 30.0,
            fit: BoxFit.fill,
          ),
        ),
        // ignore: deprecated_member_use
        label:"My eBooks".toUpperCase() ,
        /*title: Column(
          children: [
            Text(
              "My Library".toUpperCase(),
              style: middleWare.customTextStyle(
                  _tabSelectedIndex == 1 ? 12.02 : 12.00,
                  _tabSelectedIndex == 1 ? Colors.blue : Colors.grey,
                  'Roboto',
                  false),
            ),
          ],
        ),*/
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  BottomNavigationBarItem getCartItem() {
    try {
      return BottomNavigationBarItem(
        icon: Padding(
          padding: EdgeInsets.only(
              top: middleWare.minimumPadding,
              bottom: middleWare.minimumPadding),
          child: Image.asset(
            _tabSelectedIndex == 2
                ? middleWare.validString("assets/images/cart_select.png")
                : middleWare.validString("assets/images/cart.png"),
            height: 30.0,
            width: 30.0,
            fit: BoxFit.fill,
          ),
        ),
        // ignore: deprecated_member_use
        label: "Cart".toUpperCase(),
        /*title: Column(
          children: [
            Text(
              "Cart".toUpperCase(),
              style: middleWare.customTextStyle(
                  _tabSelectedIndex == 2 ? 12.02 : 12.00,
                  _tabSelectedIndex == 2 ? Colors.blue : Colors.grey,
                  'Roboto',
                  false),
            ),
          ],
        ),*/
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  BottomNavigationBarItem getAccountItem() {
    try {
      return BottomNavigationBarItem(
        icon: Padding(
          padding: EdgeInsets.only(
              top: middleWare.minimumPadding,
              bottom: middleWare.minimumPadding),
          child:_tabSelectedIndex == 3
              ?  Icon(Icons.stream)
          /*SvgPicture.asset(
            "assets/images/acoounticon.svg",
            height: 30,
            width: 30,
            //color: Color(0xffFF9100),
            fit: BoxFit.contain,
          )*/ :
          Image.asset(
           middleWare.validString("assets/images/account.png"),
            height: 30.0,
            width: 30.0,
            fit: BoxFit.fill,
          ),
        ),
        // ignore: deprecated_member_use
        label: "Account".toUpperCase(),
        /*title: Column(
          children: [
            Text(
              "Account".toUpperCase(),
              style: middleWare.customTextStyle(
                  _tabSelectedIndex == 3 ? 12.02 : 12.00,
                  _tabSelectedIndex == 3 ? Colors.blue : Colors.grey,
                  'Roboto',
                  false),
            ),
          ],
        ),*/
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  bool onBackPress() {
    try {
      DateTime now = DateTime.now();
      if (_tabSelectedIndex != 0) {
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
}
