import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';

class EditProfileView extends StatefulWidget {
  EditProfileView({Key key}) : super(key: key);
  @override
  EditProfileViewState createState() {
    return EditProfileViewState();
  }
}

class EditProfileViewState extends State<EditProfileView> {
  MiddleWare middleWare = MiddleWare();
  var isRegisterLoading = false;
  var registerMsg = '';
  TextEditingController nameController = TextEditingController();
  TextEditingController professionalHeadlineController =
      TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  TextEditingController profileURLController = TextEditingController();

  @override
  void initState() {
    super.initState();
    try {
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
        nameController.text = "Ramkumar";
        professionalHeadlineController.text =
            "Founder & CEO - uLektz.com | We're hiring freshers who are passionate about Education..";
        locationController.text = "Chennai";
        countryController.text = "India";
        profileURLController.text = "ulektz.com/in/159886";
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  void dispose() {
    try {
      nameController.dispose();
      professionalHeadlineController.dispose();
      locationController.dispose();
      countryController.dispose();
      profileURLController.dispose();
      super.dispose();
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
            automaticallyImplyLeading: false,
            leading: Builder(builder: (BuildContext context) {
              return GestureDetector(
                onTap: () {},
                child: Icon(Icons.close, size: 30.0, color: Colors.black),
              );
            }),
            title: Text(
              "Profile Headline",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  16.00, Colors.black, 'Roboto', false),
            ),
            centerTitle: false,
            actions: <Widget>[
              Center(
                child: Padding(
                  padding:
                      EdgeInsets.only(right: middleWare.minimumPadding * 5),
                  child: Text(
                    "Save",
                    textAlign: TextAlign.center,
                    style: middleWare.customTextStyle(
                        16.00, Colors.blue, 'Roboto', false),
                  ),
                ),
              ),
            ],
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Container(child: getMainColumn()),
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
            Container(
              height: 15.00,
              color: middleWare.uiBgColor,
            ),
            getEditName(),
            getEditProfessionalHeadLine(),
            getEditLocation(),
            getEditCountry(),
            getEditProfileURL(),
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

  Container getEditName() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 4,
          left: middleWare.minimumPadding * 5,
          right: middleWare.minimumPadding * 5,
        ),
        child: TextFormField(
          inputFormatters: [
            LengthLimitingTextInputFormatter(100),
            FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]"))
          ],
          keyboardType: TextInputType.emailAddress,
          style:
              middleWare.customTextStyle(14.00, Colors.black, 'Roboto', false),
          controller: nameController,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) {
            FocusScope.of(this.context).nextFocus();
          },
          maxLines: 1,
          validator: (value) {
            if (value.length < 2) {
              return null;
            } else
              return null;
          },
          decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              contentPadding:
                  EdgeInsets.only(bottom: -middleWare.minimumPadding * 2),
              //labelText: getTranslated(this.context, 'prompt_fullname'),
              labelText: "Name",
              hintStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiFordGrayColor, 'Roboto', false),
              labelStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiPacificBlueColor, 'Roboto', false),
              errorStyle: middleWare.customTextStyle(
                  12.00, Colors.red, 'Roboto', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEditProfessionalHeadLine() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 5,
          left: middleWare.minimumPadding * 5,
          right: middleWare.minimumPadding * 5,
        ),
        child: TextFormField(
          keyboardType: TextInputType.emailAddress,
          style:
              middleWare.customTextStyle(15.00, Colors.black, 'Roboto', false),
          controller: professionalHeadlineController,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) {
            FocusScope.of(this.context).nextFocus();
          },
          maxLines: 3,
          validator: (value) {
            if (value.trim().isEmpty) {
              return null;
            } else
              return null;
          },
          decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              contentPadding: EdgeInsets.only(bottom: -0.3),
              labelText: "Professional HeadLine",
              hintStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiFordGrayColor, 'Roboto', false),
              labelStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiPacificBlueColor, 'Roboto', false),
              errorStyle: middleWare.customTextStyle(
                  13.00, Colors.red, 'Roboto', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEditLocation() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 5,
          left: middleWare.minimumPadding * 5,
          right: middleWare.minimumPadding * 5,
        ),
        child: TextFormField(
          keyboardType: TextInputType.emailAddress,
          style:
              middleWare.customTextStyle(15.00, Colors.black, 'Roboto', false),
          controller: locationController,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) {
            FocusScope.of(this.context).nextFocus();
          },
          maxLines: 1,
          validator: (value) {
            if (value.trim().isEmpty) {
              return null;
            } else
              return null;
          },
          decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              contentPadding:
                  EdgeInsets.only(bottom: -middleWare.minimumPadding * 2),
              labelText: "Location",
              hintStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiFordGrayColor, 'Roboto', false),
              labelStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiPacificBlueColor, 'Roboto', false),
              errorStyle: middleWare.customTextStyle(
                  13.00, Colors.red, 'Roboto', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEditCountry() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 5,
          left: middleWare.minimumPadding * 5,
          right: middleWare.minimumPadding * 5,
        ),
        child: TextFormField(
          keyboardType: TextInputType.emailAddress,
          style:
              middleWare.customTextStyle(15.00, Colors.black, 'Roboto', false),
          controller: countryController,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) {
            FocusScope.of(this.context).nextFocus();
          },
          maxLines: 1,
          validator: (value) {
            if (value.trim().isEmpty) {
              return null;
            } else
              return null;
          },
          decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              contentPadding:
                  EdgeInsets.only(bottom: -middleWare.minimumPadding * 2),
              labelText: "Country",
              hintStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiFordGrayColor, 'Roboto', false),
              labelStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiPacificBlueColor, 'Roboto', false),
              errorStyle: middleWare.customTextStyle(
                  13.00, Colors.red, 'Roboto', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getEditProfileURL() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 5,
          left: middleWare.minimumPadding * 5,
          right: middleWare.minimumPadding * 5,
        ),
        child: TextFormField(
          keyboardType: TextInputType.emailAddress,
          style:
              middleWare.customTextStyle(15.00, Colors.black, 'Roboto', false),
          controller: profileURLController,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) {
            FocusScope.of(this.context).nextFocus();
          },
          maxLines: 1,
          validator: (value) {
            if (value.trim().isEmpty) {
              return null;
            } else
              return null;
          },
          decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: middleWare.uiFordGrayColor),
              ),
              contentPadding:
                  EdgeInsets.only(bottom: -middleWare.minimumPadding * 2),
              labelText: "Profile URL",
              hintStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiFordGrayColor, 'Roboto', false),
              labelStyle: middleWare.customTextStyle(
                  14.00, middleWare.uiPacificBlueColor, 'Roboto', false),
              errorStyle: middleWare.customTextStyle(
                  13.00, Colors.red, 'Roboto', false)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }
}
