import 'dart:convert';
import 'dart:io';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/profile_view/model/profile_model.dart';
import 'package:ulektz/ui/profile_view/view/profile_view_new.dart';
import 'package:ulektz/ui/profile_view/view_model/profile_view_model.dart';
import 'package:ulektz/widgets/bottomSheet.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import '../../base_widget.dart';

class UpdateProfileView extends StatefulWidget {
  final EditMyProfileViewArguments editMyProfileViewArguments;

  UpdateProfileView({this.editMyProfileViewArguments});

  @override
  UpdateProfileViewState createState() => UpdateProfileViewState();
}

class UpdateProfileViewState extends State<UpdateProfileView> {
  String genderValue = '',
      currencyValue = '',
      languageValue = '',
      countryValue = '',
      timeZoneValue = '';
  MiddleWare middleWare = MiddleWare();
  final _validationKey = GlobalKey<FormState>();
  final RegExp phoneRegex = new RegExp(r'^[6-9]\d{9}$');
  final RegExp emailRegex = new RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*$");
  String _errorText = 'Please fill this field';
  List<String> _genderDropDownOptionsList = ['male', 'female', 'transgender'];

  File profileImageFile;
  String profileImageBase = '',
      imageExtension = '',
      profileImageInfo = '',
      _code = '',
      firstNameInfo = '',
      lastNameInfo = '',
      emailInfo = '';

  int selectedItem = 0;
  UserInfo userInfo;
  List<Language> languages;
  List<Currency> currencies;
  List<Timezone> timezones;
  List<Country> countries;
  var _firstNameTextEditingController = TextEditingController();
  var _lastNameTextEditingController = TextEditingController();
  var _mobileTextEditingController = TextEditingController();
  var _emailTextEditingController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _confirmPasswordTextController = TextEditingController();

  var _changeMobileNumberFormKey = GlobalKey<FormState>();
  var _changeEmailFormKey = GlobalKey<FormState>();

  var _mobileNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  var passwordKey = GlobalKey<ScaffoldState>();

  ProfileDetailViewModel model;
  bool passwordVisible = false;
  bool confirmPasswordVisible = false;

  bool _isGenderError = false;
  bool _isCurrencyError = false;
  bool _isLanguageError = false;
  bool _isTimezoneError = false;
  bool _isCountryError = false;

  @override
  void initState() {
    languages = widget.editMyProfileViewArguments.languages;
    currencies = widget.editMyProfileViewArguments.currencies;
    timezones = widget.editMyProfileViewArguments.timezones;
    countries = widget.editMyProfileViewArguments.countries;

    _firstNameTextEditingController.text =
        widget.editMyProfileViewArguments.userInfo.firstname;
    _lastNameTextEditingController.text =
        widget.editMyProfileViewArguments.userInfo.lastname;
    _mobileTextEditingController.text =
        widget.editMyProfileViewArguments.userInfo.mobileNo;
    _emailTextEditingController.text =
        widget.editMyProfileViewArguments.userInfo.email;
    profileImageInfo = widget.editMyProfileViewArguments.userInfo.profileImage;
    firstNameInfo = widget.editMyProfileViewArguments.userInfo.firstname;
    lastNameInfo = widget.editMyProfileViewArguments.userInfo.lastname;
    emailInfo = widget.editMyProfileViewArguments.userInfo.email;
    genderValue = middleWare
        .validateSpinnerString(
            widget.editMyProfileViewArguments.userInfo.gender)
        .toLowerCase();
    currencyValue = middleWare.validateSpinnerString(
        widget.editMyProfileViewArguments.userInfo.currency);
    languageValue = middleWare.validateSpinnerString(
        widget.editMyProfileViewArguments.userInfo.language);
    countryValue = middleWare.validateSpinnerString(
        widget.editMyProfileViewArguments.userInfo.country);
    timeZoneValue = middleWare.validateSpinnerString(
        widget.editMyProfileViewArguments.userInfo.timezone);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final key = new GlobalKey<ScaffoldState>();
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      //resizeToAvoidBottomPadding: true,
      appBar: AppBar(
        titleSpacing: 10,
        title: Text('Update Profile',
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () => Navigator.pop(context, false),
        ),
        /*actions: <Widget>[
          FlatButton(
            onPressed: () async {

            },
            child: Text("Save",
              style: TextStyle(color: primary, fontSize: 21),
            ),
          )
        ],*/
      ),
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<ProfileDetailViewModel>(
            model: ProfileDetailViewModel(ulektzApis: Provider.of(context)),
            builder: (context, model, child) {
              this.model = model;
              return Container(
                  color: Theme.of(context).dividerColor,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: Center(
                      child: Form(
                        key: _validationKey,
                        child: Container(
                          color: Theme.of(context).backgroundColor,
                          child: Stack(
                            children: [
                              SingleChildScrollView(
                                  child: Padding(
                                padding: const EdgeInsets.only(bottom: 55.0),
                                child: ListView(
                                  shrinkWrap: true,
                                  physics: ClampingScrollPhysics(),
                                  children: <Widget>[
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Stack(
                                            children: <Widget>[
                                              Container(
                                                alignment: Alignment.topCenter,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(5.0),
                                                  child:
                                                      profileImageFile != null
                                                          ? Container(
                                                              decoration: BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              60.0),
                                                                  border: Border.all(
                                                                      color: Colors
                                                                          .grey
                                                                          .withOpacity(
                                                                              0.2))),
                                                              child: ClipRRect(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              60.0),
                                                                  child: Image.file(
                                                                      profileImageFile,
                                                                      height:
                                                                          80,
                                                                      width: 80,
                                                                      fit: BoxFit
                                                                          .fill)),
                                                            )
                                                          : profileImageInfo
                                                                  .isNotEmpty
                                                              ? Container(
                                                                  decoration: BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              60.0),
                                                                      border: Border.all(
                                                                          color: Colors
                                                                              .grey
                                                                              .withOpacity(0.2))),
                                                                  child: ClipRRect(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              60.0),
                                                                      child: Image.network(
                                                                          profileImageInfo,
                                                                          height:
                                                                              80,
                                                                          width:
                                                                              80,
                                                                          fit: BoxFit
                                                                              .cover)),
                                                                )
                                                              : Container(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: Colors
                                                                        .white,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            60.0),
                                                                    border: Border.all(
                                                                        color: Colors
                                                                            .grey
                                                                            .withOpacity(0.5)),
                                                                    boxShadow: [
                                                                      BoxShadow(
                                                                        color: Colors
                                                                            .grey
                                                                            .withOpacity(0.4),
                                                                        blurRadius:
                                                                            3.0,
                                                                        // soften the shadow
                                                                        spreadRadius:
                                                                            0.0,
                                                                        //extend the shadow
                                                                        offset:
                                                                            Offset(
                                                                          0.0,
                                                                          // Move to right 10  horizontally
                                                                          3.0, // Move to bottom 10 Vertically
                                                                        ),
                                                                      )
                                                                    ],
                                                                  ),
                                                                  height: 80.0,
                                                                  width: 80.0,
                                                                  child:
                                                                      CircleAvatar(
                                                                    radius: 30,
                                                                    backgroundColor: Colors
                                                                        .grey
                                                                        .withOpacity(
                                                                            0.5),
                                                                    child: Icon(
                                                                      Icons
                                                                          .person,
                                                                      size: 40,
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                ),
                                              ),
                                              Positioned(
                                                top: 60,
                                                right: 0,
                                                child: GestureDetector(
                                                  onTap: () async {
                                                    await showBottomSheetForProfileImage(
                                                        context, model, key);
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.black45,
                                                      borderRadius:
                                                          new BorderRadius
                                                              .circular(50.0),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      child: Image.asset(
                                                          "assets/images/camera_icon.png",
                                                          height: 10.0),
                                                    ),
                                                  ),
                                                ),
                                              )
                                            ],
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Padding(
                                                padding: EdgeInsets.only(
                                                    left: 15,
                                                    right: 15,
                                                    top: 15,
                                                    bottom: 0),
                                                child: Text(
                                                    firstNameInfo.isNotEmpty
                                                        ? firstNameInfo
                                                        : "",
                                                    style: TextStyle(
                                                        fontSize: 16.0,
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                    left: 15,
                                                    right: 15,
                                                    top: 15,
                                                    bottom: 0),
                                                child: Text(
                                                    emailInfo.isNotEmpty
                                                        ? emailInfo
                                                        : "",
                                                    style: TextStyle(
                                                        fontSize: 16.0,
                                                        color: Colors.grey[600],
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 8.0,
                                        color: Color(0xffF1F2F6)),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 15,
                                          right: 15,
                                          top: 15,
                                          bottom: 0),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("First Name",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 24),
                                              child: TextFormField(
                                                autofocus: false,
                                                controller:
                                                    _firstNameTextEditingController,
                                                decoration: CustomAppTheme
                                                    .textProfileFieldDecoration(
                                                        context,
                                                        "Enter First Name"),
                                                validator: (value) {
                                                  if (value.isEmpty) {
                                                    return 'Please enter the first name';
                                                  }
                                                  return null;
                                                },
                                                keyboardType:
                                                    TextInputType.name,
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Last Name",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 24),
                                              child: TextFormField(
                                                autofocus: false,
                                                controller:
                                                    _lastNameTextEditingController,
                                                decoration: CustomAppTheme
                                                    .textProfileFieldDecoration(
                                                        context,
                                                        "Enter Last Name"),
                                                validator: (value) {
                                                  if (value.isEmpty) {
                                                    return 'Please enter the last name';
                                                  }
                                                  return null;
                                                },
                                                keyboardType:
                                                    TextInputType.name,
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Mobile Number",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 24),
                                              child: TextFormField(
                                                onTap: () {
                                                  FocusScope.of(context)
                                                      .requestFocus(
                                                          FocusNode());
                                                  showBottomSheetForChangeMobileNumber(
                                                      model,
                                                      _mobileTextEditingController
                                                          .text
                                                          .toString()
                                                          .trim());
                                                  showLog(
                                                      'message${_mobileTextEditingController.text.toString().trim()}');
                                                },
                                                autofocus: false,
                                                controller:
                                                    _mobileTextEditingController,
                                                inputFormatters: [
                                                  new LengthLimitingTextInputFormatter(
                                                      10)
                                                ],
                                                validator: (value) {
                                                  if (value.isEmpty) {
                                                    return 'Please enter the mobile number';
                                                  } else if (!phoneRegex
                                                      .hasMatch(value)) {
                                                    return 'Please enter valid phone number';
                                                  }

                                                  return null;
                                                },
                                                keyboardType:
                                                    TextInputType.phone,
                                                decoration: CustomAppTheme
                                                    .textProfileFieldDecoration(
                                                        context,
                                                        'Enter Mobile Number'),
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Email Address",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 24),
                                              child: TextFormField(
                                                onTap: () {
                                                  FocusScope.of(context)
                                                      .requestFocus(
                                                          FocusNode());
                                                  showBottomSheetForChangeEmailAddress(
                                                      model,
                                                      _emailTextEditingController
                                                          .text
                                                          .toString()
                                                          .trim());
                                                },
                                                autofocus: false,
                                                decoration: CustomAppTheme
                                                    .textProfileFieldDecoration(
                                                        context,
                                                        'Enter Email Address'),
                                                controller:
                                                    _emailTextEditingController,
                                                validator: (value) {
                                                  if (value.isEmpty) {
                                                    return 'Please enter the email address';
                                                  } else if (!emailRegex
                                                      .hasMatch(value)) {
                                                    return 'Please enter valid email address';
                                                  }
                                                  return null;
                                                },
                                                keyboardType:
                                                    TextInputType.emailAddress,
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Gender",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Container(
                                            width: double.infinity,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Container(
                                                  width: double.infinity,
                                                  height: 57,
                                                  child:
                                                      DropdownButtonFormField<
                                                          String>(
                                                    isDense: true,
                                                    decoration: CustomAppTheme
                                                            .textProfileFieldDecoration(
                                                                context,
                                                                "Select Gender")
                                                        .copyWith(
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .always,
                                                    ),
                                                    value: genderValue,
                                                    elevation: 1,
                                                    items:
                                                        _genderDropDownOptionsList
                                                            .map(
                                                              (e) =>
                                                                  DropdownMenuItem(
                                                                value: e
                                                                    .toString(),
                                                                child: Opacity(
                                                                  opacity: 0.8,
                                                                  child: Text(
                                                                    e,
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                            17,
                                                                        fontWeight:
                                                                            FontWeight.w400),
                                                                  ),
                                                                ),
                                                              ),
                                                            )
                                                            .toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        genderValue = value;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                _isGenderError
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 8.0,
                                                                top: 5.0),
                                                        child: Text(
                                                          _errorText,
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .red[700],
                                                              fontSize: 12.5),
                                                        ),
                                                      )
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Language",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Container(
                                            width: double.infinity,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Container(
                                                  width: double.infinity,
                                                  height: 57,
                                                  child:
                                                      DropdownButtonFormField<
                                                          String>(
                                                    decoration: CustomAppTheme
                                                            .textProfileFieldDecoration(
                                                                context,
                                                                "Select Language")
                                                        .copyWith(
                                                            floatingLabelBehavior:
                                                                FloatingLabelBehavior
                                                                    .never),
                                                    value: languageValue,
                                                    items: languages
                                                        .map(
                                                          (e) =>
                                                              DropdownMenuItem(
                                                            value: e.name
                                                                .toString()
                                                                .trim(),
                                                            child: Opacity(
                                                              opacity: 0.8,
                                                              child: Text(
                                                                e.name
                                                                    .toString()
                                                                    .trim(),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        17,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        languageValue = value;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                _isLanguageError
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 8.0,
                                                                top: 5.0),
                                                        child: Text(
                                                          _errorText,
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .red[700],
                                                              fontSize: 12.5),
                                                        ),
                                                      )
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Currency",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Container(
                                            width: double.infinity,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Container(
                                                  width: double.infinity,
                                                  height: 57,
                                                  child:
                                                      DropdownButtonFormField<
                                                          String>(
                                                    decoration: CustomAppTheme
                                                            .textProfileFieldDecoration(
                                                                context,
                                                                "Select Currency")
                                                        .copyWith(
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .never,
                                                    ),
                                                    value: currencyValue,
                                                    items: currencies
                                                        .map(
                                                          (e) =>
                                                              DropdownMenuItem(
                                                            value: e.name
                                                                .toString()
                                                                .trim(),
                                                            child: Opacity(
                                                              opacity: 0.8,
                                                              child: Container(
                                                                width: CustomAppTheme
                                                                        .fullWidth(
                                                                            context) *
                                                                    0.75,
                                                                child: Text(
                                                                  e.name
                                                                      .toString()
                                                                      .trim(),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          17,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        currencyValue = value;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                _isCurrencyError
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 8.0,
                                                                top: 5.0),
                                                        child: Text(
                                                          _errorText,
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .red[700],
                                                              fontSize: 12.5),
                                                        ),
                                                      )
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Time Zone",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Container(
                                            width: double.infinity,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Container(
                                                  width: double.infinity,
                                                  height: 57,
                                                  child:
                                                      DropdownButtonFormField<
                                                          String>(
                                                    decoration: CustomAppTheme
                                                            .textProfileFieldDecoration(
                                                                context,
                                                                "Select Time Zone")
                                                        .copyWith(
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .never,
                                                    ),
                                                    value: timeZoneValue,
                                                    items: timezones
                                                        .map(
                                                          (e) =>
                                                              DropdownMenuItem(
                                                            value: e.id
                                                                .toString()
                                                                .trim(),
                                                            child: Opacity(
                                                              opacity: 0.8,
                                                              child: Container(
                                                                width: CustomAppTheme
                                                                        .fullWidth(
                                                                            context) *
                                                                    0.75,
                                                                child: Text(
                                                                  e.name
                                                                      .toString()
                                                                      .trim(),
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          17,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        timeZoneValue = value;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                _isTimezoneError
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 8.0,
                                                                top: 5.0),
                                                        child: Text(
                                                          _errorText,
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .red[700],
                                                              fontSize: 12.5),
                                                        ),
                                                      )
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: Text("Country",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    color: primary,
                                                    fontWeight:
                                                        FontWeight.w500)),
                                          ),
                                          Container(
                                            width: double.infinity,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Container(
                                                  width: double.infinity,
                                                  height: 57,
                                                  child:
                                                      DropdownButtonFormField<
                                                          String>(
                                                    decoration: CustomAppTheme
                                                            .textProfileFieldDecoration(
                                                                context,
                                                                "Select Country")
                                                        .copyWith(
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .never,
                                                    ),
                                                    value: countryValue,
                                                    isExpanded: true,
                                                    items: countries
                                                        .map(
                                                          (e) =>
                                                              DropdownMenuItem(
                                                            value: e.name
                                                                .toString()
                                                                .trim(),
                                                            child: Opacity(
                                                              opacity: 0.8,
                                                              child: Container(
                                                                width: CustomAppTheme
                                                                        .fullWidth(
                                                                            context) *
                                                                    0.75,
                                                                child: Text(
                                                                  e.name
                                                                      .toString()
                                                                      .trim(),
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  maxLines: 1,
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          17,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        countryValue = value;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                _isCountryError
                                                    ? Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 8.0,
                                                                top: 5.0),
                                                        child: Text(
                                                          _errorText,
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .red[700],
                                                              fontSize: 12.5),
                                                        ),
                                                      )
                                                    : Container()
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 24.0,
                                          ),
                                          Form(
                                            key: passwordKey,
                                            child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 8.0),
                                                    child: Text("Old Password",
                                                        style: TextStyle(
                                                            fontSize: 14.0,
                                                            color: primary,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w500)),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 24),
                                                    child: TextFormField(
                                                      keyboardType:
                                                          TextInputType.text,
                                                      controller:
                                                          _passwordTextController,
                                                      onChanged: (text) {
                                                        setState(() {});
                                                      },
                                                      obscureText:
                                                          !passwordVisible,
                                                      decoration: CustomAppTheme
                                                              .textProfileFieldDecoration(
                                                                  context,
                                                                  'Old Password')
                                                          .copyWith(
                                                        suffixIcon: IconButton(
                                                          icon: Icon(
                                                            passwordVisible
                                                                ? Icons
                                                                    .visibility
                                                                : Icons
                                                                    .visibility_off,
                                                          ),
                                                          onPressed: () {
                                                            setState(() {
                                                              passwordVisible =
                                                                  !passwordVisible;
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                      validator:
                                                          (String value) {
                                                        if (value.isEmpty) {
                                                          return "Please enter your old password";
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 8.0),
                                                    child: Text("New Password",
                                                        style: TextStyle(
                                                            fontSize: 14.0,
                                                            color: primary,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w500)),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        bottom: MediaQuery.of(
                                                                context)
                                                            .viewInsets
                                                            .bottom),
                                                    child: TextFormField(
                                                      enabled:
                                                          _passwordTextController
                                                                  .text
                                                                  .toString()
                                                                  .trim()
                                                                  .isEmpty
                                                              ? false
                                                              : true,
                                                      keyboardType:
                                                          TextInputType.text,
                                                      controller:
                                                          _confirmPasswordTextController,
                                                      obscureText:
                                                          !confirmPasswordVisible,
                                                      decoration: CustomAppTheme
                                                              .textProfileFieldDecoration(
                                                                  context,
                                                                  'New Password')
                                                          .copyWith(
                                                        suffixIcon: IconButton(
                                                          icon: Icon(
                                                            confirmPasswordVisible
                                                                ? Icons
                                                                    .visibility
                                                                : Icons
                                                                    .visibility_off,
                                                          ),
                                                          onPressed: () {
                                                            setState(() {
                                                              confirmPasswordVisible =
                                                                  !confirmPasswordVisible;
                                                            });
                                                          },
                                                        ),
                                                      ),
                                                      validator:
                                                          (String value) {
                                                        if (value.isEmpty) {
                                                          return "Please enter your new password";
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                                  ),
                                                ]),
                                          ),
                                          SizedBox(height: 20.0),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20.0),
                                  ],
                                ),
                              )),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: double.infinity,
                                  height: 55,
                                  child: RaisedButton(
                                    onPressed: () async {
                                      if (dataConnectionStatus ==
                                          DataConnectionStatus.connected) {
                                        if (_validationKey.currentState
                                                .validate() &&
                                            (genderValue
                                                    .toString()
                                                    .trim()
                                                    .isNotEmpty ||
                                                genderValue != null) &&
                                            (timeZoneValue
                                                    .toString()
                                                    .trim()
                                                    .isNotEmpty ||
                                                timeZoneValue != null) &&
                                            (currencyValue
                                                    .toString()
                                                    .trim()
                                                    .isNotEmpty ||
                                                currencyValue != null) &&
                                            (genderValue
                                                    .toString()
                                                    .trim()
                                                    .isNotEmpty ||
                                                genderValue != null) &&
                                            (languageValue
                                                    .toString()
                                                    .trim()
                                                    .isNotEmpty ||
                                                languageValue != null)) {
                                          if (_passwordTextController.text
                                              .toString()
                                              .trim()
                                              .isEmpty) {
                                            FocusScope.of(context).unfocus();
                                            setState(() {
                                              _isCountryError = false;
                                              _isTimezoneError = false;
                                              _isCurrencyError = false;
                                              _isGenderError = false;
                                              _isLanguageError = false;
                                            });

                                            await model.updateMySkillProfile(
                                                context,
                                                _firstNameTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                _lastNameTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                _emailTextEditingController.text
                                                    .toString()
                                                    .trim(),
                                                _mobileTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                genderValue,
                                                currencyValue,
                                                timeZoneValue == null
                                                    ? "90"
                                                    : timeZoneValue,
                                                countryValue,
                                                languageValue,
                                                _passwordTextController.text
                                                    .toString()
                                                    .trim(),
                                                _confirmPasswordTextController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                profileImageFile,
                                                profileImageBase);
                                            if (model.state == ViewState.IDLE) {
                                              if (model.profileUpdateStatus
                                                  .contains('update Success')) {
                                                Navigator.pop(context, true);
                                              } else
                                                showSnackBar(context,
                                                    content: Text(
                                                        "Old password mismatch"));
                                            }
                                          } else if (_confirmPasswordTextController
                                              .text
                                              .toString()
                                              .trim()
                                              .isNotEmpty) {
                                            await model.updateMySkillProfile(
                                                context,
                                                _firstNameTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                _lastNameTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                _emailTextEditingController.text
                                                    .toString()
                                                    .trim(),
                                                _mobileTextEditingController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                genderValue,
                                                currencyValue,
                                                timeZoneValue == null
                                                    ? "90"
                                                    : timeZoneValue,
                                                countryValue,
                                                languageValue,
                                                _passwordTextController.text
                                                    .toString()
                                                    .trim(),
                                                _confirmPasswordTextController
                                                    .text
                                                    .toString()
                                                    .trim(),
                                                profileImageFile,
                                                profileImageBase);
                                            if (model.state == ViewState.IDLE) {
                                              if (model.profileUpdateStatus
                                                  .contains('update Success')) {
                                                Navigator.pop(context, true);
                                              } else
                                                showSnackBar(context,
                                                    content: Text(
                                                        "Old password mismatch"));
                                            }
                                          } else {
                                            FocusScope.of(context).unfocus();
                                            showSnackBar(context,
                                                content: Text(
                                                    "Please enter new password"));
                                          }
                                        }
                                      } else {
                                        showOfflineSnackBarUsingScaffoldKey(
                                            context, scaffoldKey);
                                      }
                                    },
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(5.0)),
                                    color: colorPrimary,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          top: 14.0, bottom: 14.0),
                                      child: Text("Confirm",
                                          style: TextStyle(
                                              fontSize: 16.0,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ));
            });
      }),
    );
  }

  showBottomSheetForProfileImage(BuildContext context,
      ProfileDetailViewModel model, GlobalKey<ScaffoldState> key) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      builder: (BuildContext bc) {
        return Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                BottomSheetOption(
                  icon: Icons.photo_camera,
                  title: 'Take Photo',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), model,
                            context, key);
                      }
                      /*PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.camera,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), model, context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                  },
                ),
                BottomSheetOption(
                  icon: Icons.image,
                  title: 'Choose From Gallery',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), model,
                            context, key);
                      }
                      /*PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.gallery,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), model, context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                  },
                ),
                BottomSheetOption(
                  icon: Icons.cancel,
                  title: 'Cancel',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future cropImage(File image, ProfileDetailViewModel model,
      BuildContext context, GlobalKey<ScaffoldState> key) async {
    File croppedFile = await ImageCropper.cropImage(
      sourcePath: image.path,
      aspectRatioPresets: [
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.ratio3x2,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio16x9,
        CropAspectRatioPreset.square
      ],
      maxWidth: 512,
      maxHeight: 512,
    );

    if (croppedFile != null) {
      final bytes = croppedFile.readAsBytesSync();
      String imageBase64 = base64Encode(bytes);
      setState(() {
        profileImageFile = croppedFile;
        profileImageBase = imageBase64;
      });
    }
  }

  showBottomSheetForChangeMobileNumber(
      ProfileDetailViewModel model, String mobileNumber) async {
    String statusMsg = '';
    bool isError;
    bool isOtpScreen = false;
    bool isBusy = false;
    _mobileNumberTextController.text = mobileNumber;
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            //padding: MediaQuery.of(context).viewInsets,
            child: Container(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Change Mobile number",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(height: 20),
                    AnimatedCrossFade(
                      duration: Duration(milliseconds: 800),
                      firstChild: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Form(
                          key: _changeMobileNumberFormKey,
                          child: Column(
                            children: [
                              TextFormField(
                                keyboardType: TextInputType.number,
                                controller: _mobileNumberTextController,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                        'Enter Mobile number'),
                                validator: (String value) {
                                  if (value.isEmpty) {
                                    return "Please enter mobile number";
                                  } else if (!mobileRegEx.hasMatch(value)) {
                                    return "Please enter valid mobile number";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Container(
                                width: double.infinity,
                                height: 45,
                                child: CustomBottomSheetButtonWithProgress(
                                  text: 'Continue',
                                  isShowProgress: isBusy,
                                  onNetworkError: () {
                                    state(() {
                                      isBusy = false;
                                      isOtpScreen = false;
                                      isError = true;
                                      statusMsg = 'You are Offline';
                                    });
                                  },
                                  onPressed: () async {
                                    try {
                                      _code = "";
                                      if (!isBusy) {
                                        if (_changeMobileNumberFormKey
                                            .currentState
                                            .validate()) {
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumber(
                                                  '',
                                                  _mobileNumberTextController
                                                      .text);
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.toLowerCase() ==
                                              'Otp Sent Successfully'
                                                  .toLowerCase()) {
                                            state(() {
                                              isOtpScreen = true;
                                              isError = null;
                                              statusMsg = '';
                                            });
                                          } else {
                                            state(() {
                                              isOtpScreen = false;
                                              isError = true;
                                              statusMsg = status;
                                            });
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      print(e);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      secondChild: isOtpScreen
                          ? Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                children: [
                                  TextFieldPinAutoFill(
                                    decoration:
                                        CustomAppTheme.boxTextFieldDecoration(
                                                'Enter OTP')
                                            .copyWith(
                                      suffix: SizedBox(
                                        child: InkWell(
                                          onTap: () async {
                                            if (dataConnectionStatus ==
                                                DataConnectionStatus
                                                    .connected) {
                                              if (!isBusy) {
                                                FocusScope.of(context)
                                                    .unfocus();
                                                if (_changeMobileNumberFormKey
                                                    .currentState
                                                    .validate()) {
                                                  state(() {
                                                    isBusy = true;
                                                  });
                                                  var status = await model
                                                      .changeEmailOrMobileNumber(
                                                          '',
                                                          _mobileNumberTextController
                                                              .text);
                                                  state(() {
                                                    isBusy = false;
                                                  });
                                                  if (status.toLowerCase() ==
                                                      'Otp Sent Successfully'
                                                          .toLowerCase()) {
                                                    showToast(context,
                                                        "OTP sent successfully");
                                                    state(() {
                                                      isOtpScreen = true;
                                                      isError = null;
                                                      statusMsg = '';
                                                    });
                                                  } else {
                                                    state(() {
                                                      isOtpScreen = false;
                                                      isError = true;
                                                      statusMsg = status;
                                                    });
                                                  }
                                                }
                                              }
                                            } else {
                                              showSnackBar(context,
                                                  content:
                                                      Text('You are Offline'));
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(2.0),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  "Resend OTP",
                                                  style: TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                      color: Colors.blue,
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    currentCode: _code,
                                    onCodeChanged: (code) {
                                      //state(() {
                                      _code = code;
                                      //});
                                      if (code.length == 5) {
                                        FocusScope.of(context).unfocus();
                                      }
                                    },
                                    codeLength: 5,
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 45,
                                    child: CustomBottomSheetButtonWithProgress(
                                      text: 'Continue',
                                      isShowProgress: isBusy,
                                      onNetworkError: () {
                                        state(() {
                                          isBusy = false;
                                          isOtpScreen = false;
                                          isError = true;
                                          statusMsg = 'You are Offline';
                                        });
                                      },
                                      onPressed: () async {
                                        if (!isBusy) {
                                          FocusScope.of(context).unfocus();
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumberVerifyOtp(
                                                  '',
                                                  _mobileNumberTextController
                                                      .text,
                                                  _code);
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.toLowerCase() ==
                                              'Updated successfully'
                                                  .toLowerCase()) {
                                            await model
                                                .updateMobileNumberPreference(
                                                    _mobileNumberTextController
                                                        .text);
                                            state(() {
                                              isOtpScreen = false;
                                              isError = false;
                                              statusMsg =
                                                  'Mobile number changed successfully';
                                              _mobileTextEditingController
                                                      .text =
                                                  _mobileNumberTextController
                                                      .text
                                                      .toString()
                                                      .trim();
                                            });
                                          } else {
                                            state(() {
                                              isOtpScreen = false;
                                              isError = true;
                                              statusMsg = status;
                                            });
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                isError != null
                                    ? CircleAvatar(
                                        backgroundColor: isError
                                            ? Colors.red.withOpacity(0.9)
                                            : Colors.green.withOpacity(0.9),
                                        radius: 35,
                                        child: Icon(
                                          isError
                                              ? Icons.error_outline
                                              : Icons.check,
                                          color: Colors.white,
                                          size: 40,
                                        ),
                                      )
                                    : Container(
                                        height: 60,
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                Text(statusMsg,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500)),
                                SizedBox(
                                  height: 30,
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 45,
                                  child: CustomRaisedButton(
                                    buttonColor: Color(0xff0077E3),
                                    text: isError != null
                                        ? isError
                                            ? 'Try Again'
                                            : 'OK'
                                        : 'OK',
                                    onPressed: () {
                                      if (isError) {
                                        state(() {
                                          isOtpScreen = false;
                                          isError = null;
                                          statusMsg = '';
                                          isBusy = false;
                                        });
                                      } else {
                                        Navigator.pop(context, true);
                                      }
                                    },
                                  ),
                                )
                              ],
                            ),
                      crossFadeState: isError == null && !isOtpScreen
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    _mobileNumberTextController.text = '';
  }

  showBottomSheetForChangeEmailAddress(
      ProfileDetailViewModel model, String email) async {
    String statusMsg = '';
    bool isError;
    bool isOtpScreen = false;
    bool isBusy = false;
    _emailTextController.text = email;
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 4,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Change Email address",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    AnimatedCrossFade(
                      duration: Duration(milliseconds: 800),
                      firstChild: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Form(
                          key: _changeEmailFormKey,
                          child: Column(
                            children: [
                              TextFormField(
                                keyboardType: TextInputType.emailAddress,
                                controller: _emailTextController,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                        'Enter Email address'),
                                validator: (String value) {
                                  if (value.isEmpty) {
                                    return "Please enter email address";
                                  } else if (!emailRegEx.hasMatch(value)) {
                                    return "Please enter valid email addess";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              Container(
                                width: double.infinity,
                                height: 45,
                                child: CustomBottomSheetButtonWithProgress(
                                  text: 'Continue',
                                  isShowProgress: isBusy,
                                  onNetworkError: () {
                                    state(() {
                                      isBusy = false;
                                      isOtpScreen = false;
                                      isError = true;
                                      statusMsg = 'You are Offline';
                                    });
                                  },
                                  onPressed: () async {
                                    try {
                                      _code = "";
                                      FocusScope.of(context).unfocus();
                                      if (!isBusy) {
                                        if (_changeEmailFormKey.currentState
                                            .validate()) {
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumber(
                                                  _emailTextController.text,
                                                  '');
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.toLowerCase() ==
                                              'Otp Sent Successfully'
                                                  .toLowerCase()) {
                                            isOtpScreen = true;
                                            isError = null;
                                            statusMsg = '';
                                            state(() {});
                                          } else {
                                            isOtpScreen = false;
                                            isError = true;
                                            statusMsg = status;
                                            state(() {});
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      print(e);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      secondChild: isOtpScreen
                          ? Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                children: [
                                  TextFieldPinAutoFill(
                                    decoration:
                                        CustomAppTheme.boxTextFieldDecoration(
                                                'Enter OTP')
                                            .copyWith(
                                      suffix: SizedBox(
                                        child: InkWell(
                                          onTap: () async {
                                            if (dataConnectionStatus ==
                                                DataConnectionStatus
                                                    .connected) {
                                              if (!isBusy) {
                                                FocusScope.of(context)
                                                    .unfocus();
                                                if (_changeEmailFormKey
                                                    .currentState
                                                    .validate()) {
                                                  state(() {
                                                    isBusy = true;
                                                  });
                                                  var status = await model
                                                      .changeEmailOrMobileNumber(
                                                          _emailTextController
                                                              .text,
                                                          '');
                                                  state(() {
                                                    isBusy = false;
                                                  });
                                                  if (status.toLowerCase() ==
                                                      'Otp Sent Successfully'
                                                          .toLowerCase()) {
                                                    showToast(context,
                                                        "OTP sent successfully");
                                                    state(() {
                                                      isOtpScreen = true;
                                                      isError = null;
                                                      statusMsg = '';
                                                    });
                                                  } else {
                                                    state(() {
                                                      isOtpScreen = false;
                                                      isError = true;
                                                      statusMsg = status;
                                                    });
                                                  }
                                                }
                                              }
                                            } else {
                                              showSnackBar(context,
                                                  content:
                                                      Text('You are Offline'));
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(2.0),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  "Resend OTP",
                                                  style: TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                      color: Colors.blue,
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    currentCode: _code,
                                    onCodeChanged: (code) {
                                      _code = code;
                                      if (code.length == 5) {
                                        FocusScope.of(context).unfocus();
                                      }
                                    },
                                    codeLength: 5,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 45,
                                    child: CustomBottomSheetButtonWithProgress(
                                      text: 'Continue',
                                      isShowProgress: isBusy,
                                      onNetworkError: () {
                                        state(() {
                                          isBusy = false;
                                          isOtpScreen = false;
                                          isError = true;
                                          statusMsg = 'You are Offline';
                                        });
                                      },
                                      onPressed: () async {
                                        if (!isBusy) {
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumberVerifyOtp(
                                                  _emailTextController.text
                                                      .toString()
                                                      .trim(),
                                                  '',
                                                  _code);
                                          state(() {
                                            isBusy = false;
                                          });

                                          if (status.toLowerCase() ==
                                              'Updated successfully'
                                                  .toLowerCase()) {
                                            await model.updateEmailPreference(
                                                _emailTextController.text);
                                            state(() {
                                              isOtpScreen = false;
                                              isError = false;
                                              statusMsg =
                                                  'Email changed successfully';
                                              _emailTextEditingController.text =
                                                  _emailTextController.text
                                                      .toString()
                                                      .trim();
                                            });
                                          } else {
                                            state(() {
                                              isOtpScreen = false;
                                              isError = true;
                                              statusMsg = status;
                                            });
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                isError != null
                                    ? CircleAvatar(
                                        backgroundColor: isError
                                            ? Colors.red.withOpacity(0.9)
                                            : Colors.green.withOpacity(0.9),
                                        radius: 35,
                                        child: Icon(
                                          isError
                                              ? Icons.error_outline
                                              : Icons.check,
                                          color: Colors.white,
                                          size: 40,
                                        ),
                                      )
                                    : Container(
                                        height: 60,
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                Text(statusMsg,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500)),
                                SizedBox(
                                  height: 30,
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 45,
                                  child: CustomRaisedButton(
                                    buttonColor: Color(0xff0077E3),
                                    text: isError != null
                                        ? isError
                                            ? 'Try Again'
                                            : 'OK'
                                        : 'OK',
                                    onPressed: () {
                                      if (isError) {
                                        state(() {
                                          isOtpScreen = false;
                                          isError = null;
                                          statusMsg = '';
                                          isBusy = false;
                                        });
                                      } else {
                                        Navigator.pop(context, true);
                                      }
                                    },
                                  ),
                                )
                              ],
                            ),
                      crossFadeState: isError == null && !isOtpScreen
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    _emailTextController.text = '';
  }

  @override
  void dispose() {
    super.dispose();
    _firstNameTextEditingController.dispose();
    _lastNameTextEditingController.dispose();
    _mobileTextEditingController.dispose();
    _emailTextEditingController.dispose();
    _passwordTextController.dispose();
    _confirmPasswordTextController.dispose();
  }

  showToast(BuildContext context, String strMsg) {
    try {
      middleWare.showToastMsg("${middleWare.validString(strMsg)}", 13.00,
          Colors.black, Colors.white, Toast.LENGTH_SHORT);
    } catch (e) {
      print(e);
    }
  }
}
