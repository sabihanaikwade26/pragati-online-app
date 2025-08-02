import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/widgets/rating_Bar.dart';

class HomeView extends StatefulWidget {
  HomeView({Key key}) : super(key: key);
  @override
  HomeViewState createState() {
    return HomeViewState();
  }
}

class HomeViewState extends State<HomeView> {
  MiddleWare middleWare = MiddleWare();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      new GlobalKey<RefreshIndicatorState>();
  double _width = 0.0;

  @override
  void initState() {
    super.initState();
    try {
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Image.asset(
          middleWare.strAppLogo,
          height: 130,
          width: 130,
          /*alignment: Alignment.centerLeft,*/
        ),
        centerTitle: false,
        actions: <Widget>[
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.search,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.notifications,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
        ],
        elevation: 0,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              /*physics: AlwaysScrollableScrollPhysics(),*/
              child: getMainColumn(),
            ),
          ],
        ),
      ),
    );
  }

  Column getMainColumn() {
    try {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            getBannerImage(),
            getCategoryBtnItems(),
            getLabels("Top Selling"),
            getTopSellingItems(),
            getLabels("New Releases"),
            getNewReleaseItems(),
            getLabels("eBooks"),
            getEBooksItems(),
            getLabels("Lecture Notes"),
            getLectureNotesItems(),
            getLabels("Syllabus"),
            getSyllabusItems(),
            getLabels("Important Questions"),
            getImportantQuestionsItems(),
            getLabels("Videos"),
            getVideosItems(),
            middleWare.putSizedBoxHeight(25.00),
            getLabels("Sell your eContent on ${MiddleWare.APP_NAME}"),
            Container(
              margin: EdgeInsets.only(
                top: middleWare.minimumPadding * 3,
                left: middleWare.minimumPadding * 2.5,
                right: middleWare.minimumPadding * 2.5,
              ),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: Colors.grey.withOpacity(0.4))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(0.0),
                child: Image.asset(
                  "assets/images/ic_sell_your_econtent.png",
                  fit: BoxFit.fill,
                  height: 160,
                ),
              ),
            ),
            getEContentDesc(
                "We help publishers, content providers, expert professionals, and individual authors to upload, promote and sell their eContent on ${MiddleWare.APP_NAME}."),
            getEContentPoints("Get you own branded mobile reader app"),
            getEContentPoints("Promote your company"),
            getEContentPoints("Protect your ebooks from piracy."),
            getEContentPoints("Sell your ebooks with a higher profit margin"),
            getContactUsTodayBtn(),
            getSignInBtn(),
          ]);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getBannerImage() {
    try {
      return Container(
          width: MediaQuery.of(context).size.width,
          height: 200,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: Container(
                  height: 200,
                  decoration: new BoxDecoration(
                      image: new DecorationImage(
                          image: AssetImage('assets/images/Image_slider_1.png'),
                          fit: BoxFit.fill)),
                  foregroundDecoration: new BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                        Color(0xffad000000),
                        Color(0xffa0000000)
                      ])),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      margin: EdgeInsets.only(
                        left: middleWare.minimumPadding * 2,
                        right: middleWare.minimumPadding * 2,
                      ),
                      child: Text(
                        "Get study Materials for any college and university course or subject",
                        textAlign: TextAlign.center,
                        style: middleWare.customTextStyle(
                            13.50, Colors.white, 'Roboto', true),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(
                        left: middleWare.minimumPadding * 2,
                        right: middleWare.minimumPadding * 2,
                        top: middleWare.minimumPadding * 2,
                      ),
                      child: Text(
                        "eBooks | Lecture Notes | Important Questions | Syllabus | Videos | Journals",
                        textAlign: TextAlign.center,
                        style: middleWare.customTextStyle(
                            11.50, Colors.white, 'Roboto', false),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getCategoryBtnItems() {
    try {
      return Container(
          height: 50.0,
          width: _width,
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          child: Row(
            children: [
              RaisedButton(
                shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.grey, width: 1.2),
                    borderRadius:
                        BorderRadius.circular(middleWare.minimumPadding * 3)),
                padding: EdgeInsets.only(
                  top: middleWare.minimumPadding * 1.5,
                  bottom: middleWare.minimumPadding * 1.5,
                  left: middleWare.minimumPadding * 3,
                  right: middleWare.minimumPadding * 3,
                ),
                color: Colors.white,
                child: Text("eBooks",
                    style: middleWare.customTextStyle(
                        10.00, Colors.grey, 'Roboto', true)),
                onPressed: () {
                  //TODO
                },
              ),
              middleWare.putSizedBoxWidth(middleWare.minimumPadding * 2),
              RaisedButton(
                shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.grey, width: 1.2),
                    borderRadius:
                        BorderRadius.circular(middleWare.minimumPadding * 3)),
                padding: EdgeInsets.only(
                  top: middleWare.minimumPadding * 1.5,
                  bottom: middleWare.minimumPadding * 1.5,
                  left: middleWare.minimumPadding * 3,
                  right: middleWare.minimumPadding * 3,
                ),
                color: Colors.white,
                child: Text("Lecture Notes",
                    style: middleWare.customTextStyle(
                        10.00, Colors.grey, 'Roboto', true)),
                onPressed: () {
                  //TODO
                },
              ),
              middleWare.putSizedBoxWidth(middleWare.minimumPadding * 2),
              RaisedButton(
                shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.grey, width: 1.2),
                    borderRadius:
                        BorderRadius.circular(middleWare.minimumPadding * 3)),
                padding: EdgeInsets.only(
                  top: middleWare.minimumPadding * 1.5,
                  bottom: middleWare.minimumPadding * 1.5,
                  left: middleWare.minimumPadding * 3,
                  right: middleWare.minimumPadding * 3,
                ),
                color: Colors.white,
                child: Text("Videos",
                    style: middleWare.customTextStyle(
                        10.00, Colors.grey, 'Roboto', true)),
                onPressed: () {
                  //TODO
                },
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getLabels(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  14.00, Colors.black, "Roboto", true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getTopSellingItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(
                          middleWare.validString("Computerised Accounting")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getNewReleaseItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(
                          middleWare.validString("Computerised Accounting")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEBooksItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(middleWare
                          .validString("Cellular and Mobile Mommunications")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getLectureNotesItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(middleWare
                          .validString("Current Concepts in Drug Design")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSyllabusItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(middleWare
                          .validString("Current Concepts in Drug Design")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getImportantQuestionsItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(middleWare
                          .validString("Cellular and Mobile Communications")),
                      getItemCollegeName(
                          middleWare.validString("Osmania University")),
                      putRatingsValue("4.0"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          getItemPrice("${middleWare.strRupeeCurrency}999",
                              "${middleWare.strRupeeCurrency}799"),
                          middleWare.putSizedBoxWidth(180.00),
                          RaisedButton(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(2.0)),
                            padding: EdgeInsets.only(
                              top: middleWare.minimumPadding * 1.5,
                              bottom: middleWare.minimumPadding * 1.5,
                              left: middleWare.minimumPadding * 2,
                              right: middleWare.minimumPadding * 2,
                            ),
                            color: Colors.blue,
                            child: Text("Buy Now".toUpperCase(),
                                style: middleWare.customTextStyle(
                                    11.00, Colors.white, 'Roboto', false)),
                            onPressed: () {
                              //TODO
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getVideosItems() {
    try {
      return Container(
          width: _width,
          margin: EdgeInsets.only(
            left: middleWare.minimumPadding * 2,
            right: middleWare.minimumPadding * 2,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          child: Row(
            children: [
              Card(
                margin: EdgeInsets.all(middleWare.minimumPadding),
                elevation: 5.0,
                /*shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),*/
                child: Container(
                  padding: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: Colors.grey.withOpacity(0.4))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0.0),
                          child: Image.asset(
                            "assets/images/Image_slider_2.png",
                            fit: BoxFit.fill,
                            height: 210,
                          ),
                        ),
                      ),
                      getItemTitle(middleWare
                          .validString("Cellular and Mobile Communications")),
                      getItemCollegeName(
                          middleWare.validString("By Engineer Clearly")),
                      putRatingsValue("4.0"),
                      RaisedButton(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2.0)),
                        padding: EdgeInsets.only(
                          top: middleWare.minimumPadding * 1.5,
                          bottom: middleWare.minimumPadding * 1.5,
                          left: middleWare.minimumPadding * 18.5,
                          right: middleWare.minimumPadding * 18.5,
                        ),
                        color: Colors.blue,
                        child: Text("Add to My Videos".toUpperCase(),
                            style: middleWare.customTextStyle(
                                11.00, Colors.white, 'Roboto', false)),
                        onPressed: () {
                          //TODO
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  12.00, Colors.black, 'Roboto', true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemCollegeName(String strCollegeName) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Row(
          children: [
            Text(
              "$strCollegeName",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  11.00, Colors.grey, 'Roboto', false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container putRatingsValue(String strValue) {
    try {
      double ratingsValue = middleWare.validString(strValue).trim().isNotEmpty
          ? double.parse(middleWare.validString(strValue))
          : "0.0";
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Rating_Bar.readOnly(
              initialRating: 4,
              isHalfAllowed: false,
              //halfFilledIcon: Icons.star_half,
              filledIcon: Icons.star,
              emptyIcon: Icons.star,
              emptyColor: Colors.grey.withOpacity(0.45),
              filledColor: Colors.amber,
              size: 16,
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemPrice(String strPrice, String strDiscountPrice) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Column(
          children: [
            Text(
              "$strPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 11.00,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            Text(
              "$strDiscountPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style:
                  middleWare.customTextStyle(14.00, Colors.red, 'Roboto', true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEContentDesc(String strDesc) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 3,
          left: middleWare.minimumPadding * 2,
          right: middleWare.minimumPadding * 2,
        ),
        child: Text(
          "$strDesc",
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(12.00, Colors.black, 'Roboto', false),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEContentPoints(String strPoint) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 3,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Icon(Icons.fiber_manual_record, size: 14.0, color: Colors.orange),
            middleWare.putSizedBoxWidth(8.00),
            Text(
              "$strPoint",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  12.00, Colors.black, 'Roboto', false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getContactUsTodayBtn() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Center(
          child: RaisedButton(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(3.0)),
            padding: EdgeInsets.only(
              top: middleWare.minimumPadding * 2.5,
              bottom: middleWare.minimumPadding * 2.5,
              left: middleWare.minimumPadding * 7,
              right: middleWare.minimumPadding * 7,
            ),
            color: Colors.blue,
            child: Text("Contact Us Today",
                style: middleWare.customTextStyle(
                    12.00, Colors.white, 'Roboto', false)),
            onPressed: () {
              //TODO
            },
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSignInBtn() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 1.5,
          right: middleWare.minimumPadding * 1.5,
        ),
        child: RaisedButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(3.0)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 2.5,
            bottom: middleWare.minimumPadding * 2.5,
            left: middleWare.minimumPadding * 7,
            right: middleWare.minimumPadding * 7,
          ),
          color: Colors.orange,
          child: Text("Sign In",
              style: middleWare.customTextStyle(
                  14.00, Colors.white, 'Roboto', false)),
          onPressed: () {
            //TODO
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }
}
