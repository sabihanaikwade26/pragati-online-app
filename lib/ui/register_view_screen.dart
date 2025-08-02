import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';

class RegisterViewScreen extends StatefulWidget {
  RegisterViewScreen({Key key}) : super(key: key);
  @override
  RegisterViewScreenState createState() {
    return RegisterViewScreenState();
  }
}

class RegisterViewScreenState extends State<RegisterViewScreen> {
  MiddleWare middleWare = MiddleWare();
  var isRegisterLoading = false;
  var registerMsg = '';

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
    return ScopedModelDescendant<MainModel>(
      builder: (BuildContext context, Widget child, MainModel model) {
        return Scaffold(
          backgroundColor: Colors.white,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Builder(builder: (BuildContext context) {
              return GestureDetector(
                onTap: () {
                  //TODO
                },
                child: Icon(Icons.arrow_back, size: 26.0, color: Colors.white),
              );
            }),
            title: Text(
              "Registration Form",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  16.00, Colors.white, 'Roboto', false),
            ),
            centerTitle: false,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: Stack(
            /*fit: StackFit.expand,*/
            children: <Widget>[
              middleWare.getBgContainer(),
              SafeArea(
                child: SingleChildScrollView(
                  child: Container(
                      margin: EdgeInsets.only(
                        left: 0.5,
                        right: 0.5,
                      ),
                      padding: EdgeInsets.only(
                          left: middleWare.minimumPadding,
                          right: middleWare.minimumPadding),
                      child: getMainColumn()),
                ),
              )
            ],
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
            Padding(
              padding: EdgeInsets.only(
                  top: 80.0, bottom: middleWare.minimumPadding * 2),
              child: Container(
                child: Stack(
                  children: <Widget>[
                    Card(
                      child: Container(
                        padding: EdgeInsets.only(
                          top: middleWare.minimumPadding * 15,
                          left: middleWare.minimumPadding * 3.5,
                          right: middleWare.minimumPadding * 3.5,
                          bottom: middleWare.minimumPadding * 3,
                        ),
                        child: Column(
                          children: [
                            getLabels("First Name"),
                            getEditField("Surya"),
                            getLabels("Last Name"),
                            getEditField("Moorthy"),
                            getLabels("Mobile Number"),
                            getEditField("80727 97014"),
                            getLabels("Email Address"),
                            getEditField("suryamoorthy@gmail.com"),
                            getLabels("Occupation"),
                            getEditField("Developer"),
                            getLabels("Department"),
                            getEditField("ECE Department"),
                            getLabels("Experience"),
                            getEditField("5 Years"),
                            getLabels("Address"),
                            getEditField("No. 1/14 A, East Street"),
                            getLabels("City"),
                            getEditField("Chennai"),
                            getLabels("State"),
                            getEditField("Tamil Nadu"),
                            getLabels("Photo & Address ID (Aadhar / Passport)"),
                            getAdditionProof(),
                            getLabels("Employee ID Proof"),
                            getPhotoAdditionProof(),
                            getLabels("Educational Proof"),
                            getAdditionProof(),
                          ],
                        ),
                      ),
                    ),
                    FractionalTranslation(
                      translation: Offset(0.0, -0.4),
                      child: Align(
                        child: Stack(fit: StackFit.loose, children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Container(
                                width: 120.0,
                                height: 120.0,
                                decoration: BoxDecoration(
                                  color: Color(0xff7c94b6),
                                  image: DecorationImage(
                                    image: ExactAssetImage(
                                        'assets/images/Image_slider_1.png'),
                                    fit: BoxFit.cover,
                                  ),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(100.0)),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                              padding: EdgeInsets.only(top: 80, left: 95.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  CircleAvatar(
                                    backgroundColor: Colors.black45,
                                    radius: 20.0,
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  )
                                ],
                              )),
                        ]),
                        alignment: FractionalOffset(0.5, 0.0),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            getSubmitBtn(),
          ]);
    } catch (e) {
      print(e);
    }
    return null;
  }

  void loadingAppListItemSetState(bool isValue) {
    try {
      setState(() {
        isRegisterLoading = isValue;
      });
    } catch (e) {
      print(e);
    }
  }

  Container getLabels(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  13.00, middleWare.uiBlueColor, "Roboto", false),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEditField(String strHint) {
    try {
      return Container(
        margin: EdgeInsets.only(top: middleWare.minimumPadding),
        padding: EdgeInsets.only(
          top: middleWare.minimumPadding * 0.2,
          bottom: middleWare.minimumPadding * 0.2,
          left: middleWare.minimumPadding * 2,
          right: middleWare.minimumPadding,
        ),
        decoration: BoxDecoration(
            color: middleWare.uiTextFormFieldBgColor,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(3.0)),
        child: TextFormField(
          textAlign: TextAlign.left,
          decoration: InputDecoration(
            hintText: '$strHint',
            hintStyle: middleWare.customTextStyle(
                14.00, Colors.black, "Roboto", false),
            border: InputBorder.none,
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getAdditionProof() {
    try {
      return Container(
          height: 150,
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 0.5),
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(3.0)),
          child: Container(
              decoration: BoxDecoration(
                  color: middleWare.uiTextFormFieldBgColor,
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(3.0)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    radius: 18.0,
                    child: Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                ],
              )));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getPhotoAdditionProof() {
    try {
      return Container(
          height: 150,
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
          ),
          padding: EdgeInsets.all(middleWare.minimumPadding),
          decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 0.5),
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(3.0)),
          child: Container(
              decoration: BoxDecoration(
                  color: middleWare.uiTextFormFieldBgColor,
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(3.0)),
              child: Stack(
                children: [
                  Container(
                    margin: EdgeInsets.all(middleWare.minimumPadding),
                    child: getItemImage("assets/images/Image_slider_1.png"),
                  ),
                  getItemDeleteIcon(),
                ],
              )));
    } catch (e) {
      print(e);
    }
    return null;
  }

  ClipRRect getItemImage(String imgPath) {
    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(5.0),
        child: Image.asset(
          imgPath,
          height: 140.0,
          width: double.infinity,
          fit: BoxFit.fill,
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Positioned getItemDeleteIcon() {
    try {
      return Positioned(
        top: 20,
        right: 15,
        child: GestureDetector(
          onTap: () {},
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2.0,
              ),
            ),
            child: CircleAvatar(
              radius: 15.0,
              backgroundColor: Colors.red,
              child: Icon(
                Icons.clear,
                color: Colors.white,
                size: 20.0,
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getSubmitBtn() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 3,
        ),
        child: RaisedButton(
          shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(middleWare.minimumPadding * 1.5)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 3,
            bottom: middleWare.minimumPadding * 3,
            left: middleWare.minimumPadding * 3,
            right: middleWare.minimumPadding * 3,
          ),
          color: middleWare.uiBlueColor,
          child: Text("Submit Form",
              style: middleWare.customTextStyle(
                  14.50, Colors.white, 'Roboto', true)),
          onPressed: () {},
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }
}
