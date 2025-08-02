import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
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

File profileImageFile;
String profileImageBase = '';

class UpdateProfileViewNew extends StatefulWidget {
  final EditMyProfileViewArguments editMyProfileViewArguments;

  UpdateProfileViewNew({this.editMyProfileViewArguments});

  @override
  ProfileViewState createState() => ProfileViewState();
}

const avatarSize = 80.0;
const minAvatarSize = 40.0;
const extraSpace = 100.0;

class ProfileViewState extends State<UpdateProfileViewNew> {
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
  List<String> _genderDropDownOptionsList = ['Male', 'Female', 'Transgender'];

  String imageExtension = '',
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
  var _passwordTextController1 = TextEditingController();
  var _confirmPasswordTextController1 = TextEditingController();

  var _changeMobileNumberFormKey = GlobalKey<FormState>();
  var _changeEmailFormKey = GlobalKey<FormState>();

  var _mobileNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  var passwordKey = GlobalKey<ScaffoldState>();

  ProfileDetailViewModel d;
  bool passwordVisible = false;
  bool confirmPasswordVisible = false;
  bool passwordVisible1 = false;
  bool confirmPasswordVisible1 = false;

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
    if (middleWare.validateSpinnerString(
            widget.editMyProfileViewArguments.userInfo.gender) !=
        null) {
      genderValue = middleWare.capitalizeFirstLetter(
          widget.editMyProfileViewArguments.userInfo.gender);
    } else {
      genderValue = middleWare.validateSpinnerString(
          widget.editMyProfileViewArguments.userInfo.gender);
    }
    print("genderValue $genderValue");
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
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);

    return Scaffold(
        backgroundColor: Colors.white,
        body: BaseWidgetWithNetworkConnectivity<ProfileDetailViewModel>(
            model: ProfileDetailViewModel(
                ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
            onModelReady: (model) async {
              model.callMyProfileDetail(context);
              return true;
            },
            builder: (context, model, child) {
              return Container(
                  color: Theme.of(context).backgroundColor,
                  child: model.state == ViewState.BUSY
                      ? Container(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : model.profileModel != null
                          ? model.profileModel.statusmsg != null
                              ? Center(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 26.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Image.asset(
                                          'assets/images/server_error.png',
                                          width: 163,
                                          height: 163,
                                        ),
                                        Text(
                                          "Something went wrong...please try after some time",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 18.6,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black
                                                  .withOpacity(0.45)),
                                        )
                                      ],
                                    ),
                                  ),
                                )
                              : Material(
                                  color: Colors.white,
                                  child: SafeArea(
                                    child: NestedScrollView(
                                      headerSliverBuilder:
                                          (context, innerBoxIsScrolled) {
                                        return [
                                          SliverPersistentHeader(
                                            delegate: MyHeaderDelegate(
                                                kToolbarHeight +
                                                    avatarSize +
                                                    extraSpace,
                                                MyProfileViewArguments(
                                                    profileImage:
                                                        profileImageInfo,
                                                    userName: firstNameInfo,
                                                    userEmailAddress:
                                                        emailInfo),
                                                model,
                                                scaffoldKey),
                                            pinned: true,
                                          ),
                                        ];
                                      },
                                      body: Stack(
                                        children: [
                                          Column(
                                            children: [
                                              Expanded(
                                                child: CustomScrollView(
                                                  slivers: [
                                                    SliverList(
                                                      delegate:
                                                          SliverChildListDelegate(
                                                        <Widget>[
                                                          Card(
                                                            shape: RoundedRectangleBorder(
                                                                borderRadius: BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            10.0))),
                                                            child: Container(
                                                                decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.only(
                                                                        topLeft:
                                                                            Radius.circular(
                                                                                60.0),
                                                                        topRight:
                                                                            Radius.circular(60.0))),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                          .only(
                                                                      top:
                                                                          10.0),
                                                                  child: Center(
                                                                    child: Form(
                                                                      key:
                                                                          _validationKey,
                                                                      child:
                                                                          Container(
                                                                        color: Theme.of(context)
                                                                            .backgroundColor,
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
                                                                                      padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 0),
                                                                                      child: Column(
                                                                                        mainAxisSize: MainAxisSize.max,
                                                                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        children: <Widget>[
                                                                                          Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("First Name", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Padding(
                                                                                              padding: EdgeInsets.only(bottom: 24),
                                                                                              child: TextFormField(

                                                                                                autofocus: false,
                                                                                                decoration:CustomAppTheme.textProfileFieldDecoration(context,"Enter First Name"),
                                                                                                controller: _firstNameTextEditingController,
                                                                                                ///CustomAppTheme.textProfileFieldDecoration(context,"Enter First Name"),
                                                                                                validator: (value) {
                                                                                                  if (value.isEmpty) {
                                                                                                    return 'Please enter the first name';
                                                                                                  }
                                                                                                  return null;
                                                                                                },
                                                                                                keyboardType: TextInputType.name,
                                                                                              )),
                                                                                          Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Last Name", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Padding(
                                                                                              padding: EdgeInsets.only(bottom: 24),
                                                                                              child: TextFormField(
                                                                                                autofocus: false,
                                                                                                controller: _lastNameTextEditingController,
                                                                                                decoration: CustomAppTheme.textProfileFieldDecoration(context, "Enter Last Name"),
                                                                                                /*validator: (value) {
                                                                                          if (value.isEmpty) {
                                                                                            return 'Please enter the last name';
                                                                                          }
                                                                                          return null;
                                                                                        },*/
                                                                                                keyboardType: TextInputType.name,
                                                                                              )),
                                                                                          Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Mobile Number", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Padding(
                                                                                              padding: EdgeInsets.only(bottom: 24),
                                                                                              child: TextFormField(
                                                                                                onTap: () {
                                                                                                  FocusScope.of(context).requestFocus(FocusNode());
                                                                                                  showBottomSheetForChangeMobileNumber(model, _mobileTextEditingController.text.toString().trim());
                                                                                                  showLog('message${_mobileTextEditingController.text.toString().trim()}');
                                                                                                },
                                                                                                autofocus: false,
                                                                                                controller: _mobileTextEditingController,
                                                                                                inputFormatters: [
                                                                                                  new LengthLimitingTextInputFormatter(10)
                                                                                                ],
                                                                                                validator: (String value) {
                                                                                                  if (value.toString().trim().isNotEmpty) {
                                                                                                    if (!phoneRegex.hasMatch(value.toString().trim())) return "Please enter valid mobile number";
                                                                                                  }
                                                                                                  return null;
                                                                                                },
                                                                                                keyboardType: TextInputType.phone,
                                                                                                decoration: CustomAppTheme.textProfileFieldDecoration(context, 'Enter Mobile Number'),
                                                                                              )),
                                                                                          Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Email Address", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Padding(
                                                                                              padding: EdgeInsets.only(bottom: 24),
                                                                                              child: TextFormField(
                                                                                                onTap: () {
                                                                                                  FocusScope.of(context).requestFocus(FocusNode());
                                                                                                  showBottomSheetForChangeEmailAddress(model, _emailTextEditingController.text.toString().trim());
                                                                                                },
                                                                                                autofocus: false,
                                                                                                decoration: CustomAppTheme.textProfileFieldDecoration(context, 'Enter Email Address'),
                                                                                                controller: _emailTextEditingController,
                                                                                                validator: (String value) {
                                                                                                  if (value.toString().trim().isNotEmpty) {
                                                                                                    if (!emailRegEx.hasMatch(value.toString().trim())) return "Please enter valid email address";
                                                                                                  }
                                                                                                  return null;
                                                                                                },
                                                                                                keyboardType: TextInputType.emailAddress,
                                                                                              )),
                                                                                          Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Gender", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Container(
                                                                                            width: double.infinity,
                                                                                            child: Column(
                                                                                              mainAxisSize: MainAxisSize.min,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: <Widget>[
                                                                                                Container(
                                                                                                  width: double.infinity,
                                                                                                  height: 57,
                                                                                                  child: DropdownButtonFormField<String>(
                                                                                                    isDense: true,
                                                                                                    decoration: CustomAppTheme.textProfileFieldDecoration(context, "Select Gender").copyWith(
                                                                                                      floatingLabelBehavior: FloatingLabelBehavior.always,
                                                                                                    ),
                                                                                                    value: genderValue,
                                                                                                    elevation: 1,
                                                                                                    items: _genderDropDownOptionsList
                                                                                                        .map(
                                                                                                          (e) => DropdownMenuItem(
                                                                                                            value: e.toString(),
                                                                                                            child: Opacity(
                                                                                                              opacity: 0.8,
                                                                                                              child: Text(
                                                                                                                e,
                                                                                                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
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
                                                                                                        padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                                                                                                        child: Text(
                                                                                                          _errorText,
                                                                                                          style: TextStyle(color: Colors.red[700], fontSize: 12.5),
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
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Language", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Container(
                                                                                            width: double.infinity,
                                                                                            child: Column(
                                                                                              mainAxisSize: MainAxisSize.min,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: <Widget>[
                                                                                                Container(
                                                                                                  width: double.infinity,
                                                                                                  height: 57,
                                                                                                  child: DropdownButtonFormField<String>(
                                                                                                    decoration: CustomAppTheme.textProfileFieldDecoration(context, "Select Language").copyWith(floatingLabelBehavior: FloatingLabelBehavior.never),
                                                                                                    value: languageValue,
                                                                                                    items: languages
                                                                                                        .map(
                                                                                                          (e) => DropdownMenuItem(
                                                                                                            value: e.name.toString().trim().toLowerCase(),
                                                                                                            child: Opacity(
                                                                                                              opacity: 0.8,
                                                                                                              child: Text(
                                                                                                                e.name.toString().trim(),
                                                                                                                maxLines: 1,
                                                                                                                overflow: TextOverflow.ellipsis,
                                                                                                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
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
                                                                                                        padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                                                                                                        child: Text(
                                                                                                          _errorText,
                                                                                                          style: TextStyle(color: Colors.red[700], fontSize: 12.5),
                                                                                                        ),
                                                                                                      )
                                                                                                    : Container()
                                                                                              ],
                                                                                            ),
                                                                                          ),
                                                                                          // SizedBox(
                                                                                          //   height: 24.0,
                                                                                          // ),
                                                                                          // Padding(
                                                                                          //   padding: const EdgeInsets.only(bottom: 8),
                                                                                          //   child: Text("Currency", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          // ),
                                                                                          // Container(
                                                                                          //   width: double.infinity,
                                                                                          //   child: Column(
                                                                                          //     mainAxisSize: MainAxisSize.min,
                                                                                          //     crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          //     children: <Widget>[
                                                                                          //       Container(
                                                                                          //         width: double.infinity,
                                                                                          //         height: 57,
                                                                                          //         child: DropdownButtonFormField<String>(
                                                                                          //           decoration: CustomAppTheme.textProfileFieldDecoration(context, "Select Currency").copyWith(
                                                                                          //             floatingLabelBehavior: FloatingLabelBehavior.never,
                                                                                          //           ),
                                                                                          //           value: currencyValue,
                                                                                          //           items: currencies
                                                                                          //               .map(
                                                                                          //                 (e) => DropdownMenuItem(
                                                                                          //                   value: e.name.toString().trim().toLowerCase(),
                                                                                          //                   child: Opacity(
                                                                                          //                     opacity: 0.8,
                                                                                          //                     child: Container(
                                                                                          //                       width: CustomAppTheme.fullWidth(context) * 0.75,
                                                                                          //                       child: Text(
                                                                                          //                         e.name.toString().trim(),
                                                                                          //                         maxLines: 1,
                                                                                          //                         overflow: TextOverflow.ellipsis,
                                                                                          //                         style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                                          //                       ),
                                                                                          //                     ),
                                                                                          //                   ),
                                                                                          //                 ),
                                                                                          //               )
                                                                                          //               .toList(),
                                                                                          //           onChanged: (value) {
                                                                                          //             setState(() {
                                                                                          //               currencyValue = value;
                                                                                          //             });
                                                                                          //           },
                                                                                          //         ),
                                                                                          //       ),
                                                                                          //       _isCurrencyError
                                                                                          //           ? Padding(
                                                                                          //               padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                                                                                          //               child: Text(
                                                                                          //                 _errorText,
                                                                                          //                 style: TextStyle(color: Colors.red[700], fontSize: 12.5),
                                                                                          //               ),
                                                                                          //             )
                                                                                          //           : Container()
                                                                                          //     ],
                                                                                          //   ),
                                                                                          // ),
                                                                                          // SizedBox(
                                                                                          //   height: 24.0,
                                                                                          // ),
                                                                                          // Padding(
                                                                                          //   padding: const EdgeInsets.only(bottom: 8),
                                                                                          //   child: Text("Time Zone", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          // ),
                                                                                          // Container(
                                                                                          //   width: double.infinity,
                                                                                          //   child: Column(
                                                                                          //     mainAxisSize: MainAxisSize.min,
                                                                                          //     crossAxisAlignment: CrossAxisAlignment.start,
                                                                                          //     children: <Widget>[
                                                                                          //       Container(
                                                                                          //         width: double.infinity,
                                                                                          //         height: 57,
                                                                                          //         child: DropdownButtonFormField<String>(
                                                                                          //           decoration: CustomAppTheme.textProfileFieldDecoration(context, "Select Time Zone").copyWith(
                                                                                          //             floatingLabelBehavior: FloatingLabelBehavior.never,
                                                                                          //           ),
                                                                                          //           value: timeZoneValue,
                                                                                          //           items: timezones
                                                                                          //               .map(
                                                                                          //                 (e) => DropdownMenuItem(
                                                                                          //                   value: e.id.toString().trim().toLowerCase(),
                                                                                          //                   child: Opacity(
                                                                                          //                     opacity: 0.8,
                                                                                          //                     child: Container(
                                                                                          //                       width: CustomAppTheme.fullWidth(context) * 0.75,
                                                                                          //                       child: Text(
                                                                                          //                         e.name.toString().trim(),
                                                                                          //                         maxLines: 1,
                                                                                          //                         overflow: TextOverflow.ellipsis,
                                                                                          //                         style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                                          //                       ),
                                                                                          //                     ),
                                                                                          //                   ),
                                                                                          //                 ),
                                                                                          //               )
                                                                                          //               .toList(),
                                                                                          //           onChanged: (value) {
                                                                                          //             setState(() {
                                                                                          //               timeZoneValue = value;
                                                                                          //             });
                                                                                          //           },
                                                                                          //         ),
                                                                                          //       ),
                                                                                          //       _isTimezoneError
                                                                                          //           ? Padding(
                                                                                          //               padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                                                                                          //               child: Text(
                                                                                          //                 _errorText,
                                                                                          //                 style: TextStyle(color: Colors.red[700], fontSize: 12.5),
                                                                                          //               ),
                                                                                          //             )
                                                                                          //           : Container()
                                                                                          //     ],
                                                                                          //   ),
                                                                                          // ),
                                                                                          // SizedBox(
                                                                                          //   height: 24.0,
                                                                                          // ),
                                                                                     ///changes country select
                                                                                     /*     Padding(
                                                                                            padding: const EdgeInsets.only(bottom: 8),
                                                                                            child: Text("Country", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                          ),
                                                                                          Container(
                                                                                            width: double.infinity,
                                                                                            child: Column(
                                                                                              mainAxisSize: MainAxisSize.min,
                                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                                              children: <Widget>[
                                                                                                Container(
                                                                                                  width: double.infinity,
                                                                                                  height: 57,
                                                                                                  child: DropdownButtonFormField<String>(
                                                                                                    decoration: CustomAppTheme.textProfileFieldDecoration(context, "Select Country").copyWith(
                                                                                                      floatingLabelBehavior: FloatingLabelBehavior.never,
                                                                                                    ),
                                                                                                    value: countryValue,
                                                                                                    isExpanded: true,
                                                                                                    items: countries
                                                                                                        .map(
                                                                                                          (e) => DropdownMenuItem(
                                                                                                            value: e.name.toString().trim().toLowerCase(),
                                                                                                            child: Opacity(
                                                                                                              opacity: 0.8,
                                                                                                              child: Container(
                                                                                                                width: CustomAppTheme.fullWidth(context) * 0.75,
                                                                                                                child: Text(
                                                                                                                  e.name.toString().trim(),
                                                                                                                  overflow: TextOverflow.ellipsis,
                                                                                                                  maxLines: 1,
                                                                                                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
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
                                                                                                        padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                                                                                                        child: Text(
                                                                                                          _errorText,
                                                                                                          style: TextStyle(color: Colors.red[700], fontSize: 12.5),
                                                                                                        ),
                                                                                                      )
                                                                                                    : Container()
                                                                                              ],
                                                                                            ),
                                                                                          ),
                                                                                          SizedBox(
                                                                                            height: 24.0,
                                                                                          ),*/
                                                                                          Form(
                                                                                            key: passwordKey,
                                                                                            child: Column(mainAxisSize: MainAxisSize.max, mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                                                                                              Padding(
                                                                                                padding: const EdgeInsets.only(bottom: 8.0),
                                                                                                child: Text("Old Password", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                              ),
                                                                                              Padding(
                                                                                                padding: const EdgeInsets.only(bottom: 24),
                                                                                                child: TextFormField(
                                                                                                  keyboardType: TextInputType.text,
                                                                                                  controller: _passwordTextController,
                                                                                                  onChanged: (text) {
                                                                                                    setState(() {});
                                                                                                  },
                                                                                                  obscureText: !passwordVisible,
                                                                                                  decoration: CustomAppTheme.textProfileFieldDecoration(context, 'Old Password').copyWith(
                                                                                                    suffixIcon: IconButton(
                                                                                                      icon: Icon(
                                                                                                        passwordVisible ? Icons.visibility : Icons.visibility_off,
                                                                                                      ),
                                                                                                      onPressed: () {
                                                                                                        setState(() {
                                                                                                          passwordVisible = !passwordVisible;
                                                                                                        });
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                  validator: (String value) {
                                                                                                    if (value.isEmpty) {
                                                                                                      return "Please enter your old password";
                                                                                                    }
                                                                                                    return null;
                                                                                                  },
                                                                                                ),
                                                                                              ),
                                                                                              Padding(
                                                                                                padding: const EdgeInsets.only(bottom: 8.0),
                                                                                                child: Text("New Password", style: TextStyle(fontSize: 14.0, color: primary, fontWeight: FontWeight.w500)),
                                                                                              ),
                                                                                              Padding(
                                                                                                padding: const EdgeInsets.only(bottom: 24),
                                                                                                child: TextFormField(
                                                                                                  keyboardType: TextInputType.text,
                                                                                                  controller: _confirmPasswordTextController,
                                                                                                  onChanged: (text) {
                                                                                                    setState(() {});
                                                                                                  },
                                                                                                  obscureText: !passwordVisible1,
                                                                                                  decoration: CustomAppTheme.textProfileFieldDecoration(context, 'New Password').copyWith(
                                                                                                    suffixIcon: IconButton(
                                                                                                      icon: Icon(
                                                                                                        passwordVisible1? Icons.visibility : Icons.visibility_off,
                                                                                                      ),
                                                                                                      onPressed: () {
                                                                                                        setState(() {
                                                                                                          passwordVisible1 = !passwordVisible1;
                                                                                                        });
                                                                                                      },
                                                                                                    ),
                                                                                                  ),
                                                                                                  validator: (String value) {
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
                                                                            ]),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                )),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          //BottomWidget(),
                                          Positioned.fill(
                                            child: Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Container(
                                                color: Colors.white,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Divider(
                                                      height: 0.0,
                                                      thickness: 1.0,
                                                      color: Colors.black38
                                                          .withOpacity(0.2),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          SizedBox(
                                                            height: 50,
                                                            width: 150,
                                                            child: RaisedButton(
                                                                shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        3),
                                                                ),

                                                                color: buttoncolor,
                                                                child: Center(
                                                            child: Text(
                                                              "Cancel",
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize:
                                                                      16,
                                                                  fontWeight:
                                                                      FontWeight.w500),
                                                            ),
                                                                ),

                                                                onPressed: () {
                                                            Navigator.pop(
                                                                context,
                                                                false);
                                                                },
                                                              ),
                                                          ),
                                               SizedBox(
                                                        height: 50,
                                                            width: 150,
                                                            child: Expanded(
                                                              child: RaisedButton(
                                                                  
                                                                  onPressed:
                                                                () async {
                                                              if (dataConnectionStatus ==
                                                                  DataConnectionStatus
                                                                      .connected) {
                                                                if (_mobileTextEditingController
                                                                        .text
                                                                        .toString()
                                                                        .trim()
                                                                        .isEmpty &&
                                                                    _emailTextEditingController
                                                                        .text
                                                                        .toString()
                                                                        .trim()
                                                                        .isEmpty) {
                                                                  showToast(
                                                                      context,
                                                                      "Enter Email or Mobile number");
                                                                  return;
                                                                }
                                                                if (_validationKey
                                                                        .currentState
                                                                        .validate() &&
                                                                    (genderValue.toString().trim().isNotEmpty ||
                                                                        genderValue !=
                                                                            null) &&
                                                                    (timeZoneValue.toString().trim().isNotEmpty ||
                                                                        timeZoneValue !=
                                                                            null) &&
                                                                    (currencyValue.toString().trim().isNotEmpty ||
                                                                        currencyValue !=
                                                                            null) &&
                                                                    (genderValue.toString().trim().isNotEmpty ||
                                                                        genderValue !=
                                                                            null) &&
                                                                    (languageValue.toString().trim().isNotEmpty ||
                                                                        languageValue !=
                                                                            null)) {
                                                                  if (_passwordTextController
                                                                      .text
                                                                      .toString()
                                                                      .trim()
                                                                      .isEmpty) {
                                                                    FocusScope.of(context)
                                                                        .unfocus();
                                                                    setState(
                                                                        () {
                                                                      _isCountryError =
                                                                          false;
                                                                      _isTimezoneError =
                                                                          false;
                                                                      _isCurrencyError =
                                                                          false;
                                                                      _isGenderError =
                                                                          false;
                                                                      _isLanguageError =
                                                                          false;
                                                                    });

                                                                    await model.updateMySkillProfile(
                                                                        context,
                                                                        _firstNameTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _lastNameTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _emailTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _mobileTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        genderValue,
                                                                        currencyValue,
                                                                        timeZoneValue == null
                                                                            ? "90"
                                                                            : timeZoneValue,
                                                                        countryValue,
                                                                        languageValue,
                                                                        _passwordTextController.text.toString().trim(),
                                                                        _confirmPasswordTextController.text.toString().trim(),
                                                                        profileImageFile,
                                                                        profileImageBase);
                                                                    if (model.state ==
                                                                        ViewState.IDLE) {
                                                                      if (model
                                                                          .profileUpdateStatus
                                                                          .contains('update Success')) {
                                                                        Navigator.pop(context,
                                                                            true);
                                                                      } else
                                                                        showSnackBar(context,
                                                                            content: Text("Old password mismatch"));
                                                                    }
                                                                  } else if (_confirmPasswordTextController
                                                                      .text
                                                                      .toString()
                                                                      .trim()
                                                                      .isNotEmpty) {
                                                                    await model.updateMySkillProfile(
                                                                        context,
                                                                        _firstNameTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _lastNameTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _emailTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        _mobileTextEditingController.text
                                                                            .toString()
                                                                            .trim(),
                                                                        genderValue,
                                                                        currencyValue,
                                                                        timeZoneValue == null
                                                                            ? "90"
                                                                            : timeZoneValue,
                                                                        countryValue,
                                                                        languageValue,
                                                                        _passwordTextController.text.toString().trim(),
                                                                        _confirmPasswordTextController.text.toString().trim(),
                                                                        profileImageFile,
                                                                        profileImageBase);
                                                                    if (model.state ==
                                                                        ViewState.IDLE) {
                                                                      if (model
                                                                          .profileUpdateStatus
                                                                          .contains('update Success')) {
                                                                        Navigator.pop(context,
                                                                            true);
                                                                      } else
                                                                        showSnackBar(context,
                                                                            content: Text("Old password mismatch"));
                                                                    }
                                                                  } else {
                                                                    FocusScope.of(context)
                                                                        .unfocus();
                                                                    showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text("Please enter new password"));
                                                                  }
                                                                }
                                                              } else {
                                                                showOfflineSnackBarUsingScaffoldKey(
                                                                    context,
                                                                    scaffoldKey);
                                                              }
                                                                  },
                                                                  color:
                                                                buttoncolor,
                                                                padding: EdgeInsets.symmetric(vertical: 15),
                                                                  child: Text(
                                                                "Confirm",
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        16.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: Colors
                                                                        .white)),
                                                                ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                          : Container());
            }));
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

                     /* PickedFile pickedFile;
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
    _mobileNumberTextController.text = mobileNumber.toString().trim();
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
            padding: EdgeInsets.only(bottom: 0.0),
            //bottom: MediaQuery.of(context).viewInsets.bottom),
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
                                  if (value.toString().trim().isEmpty) {
                                    return "Please enter mobile number";
                                  } else if (!mobileRegEx
                                      .hasMatch(value.toString().trim())) {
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
                                                      .text
                                                      .toString()
                                                      .trim());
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
                                                              .text
                                                              .toString()
                                                              .trim());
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
                                      _code = code.toString().trim();
                                      //});
                                      if (code.toString().trim().length == 5) {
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
                                                      .text
                                                      .toString()
                                                      .trim(),
                                                  _code.toString().trim());
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.toLowerCase() ==
                                              'Updated successfully'
                                                  .toLowerCase()) {
                                            await model
                                                .updateMobileNumberPreference(
                                                    _mobileNumberTextController
                                                        .text
                                                        .toString()
                                                        .trim());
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
    _emailTextController.text = email.toString().trim();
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
            padding: EdgeInsets.only(bottom: 0.0),
            //bottom: MediaQuery.of(context).viewInsets.bottom),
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
                                  if (value.toString().trim().isEmpty) {
                                    return "Please enter email address";
                                  } else if (!emailRegEx
                                      .hasMatch(value.toString().trim())) {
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
                                                  _emailTextController.text
                                                      .toString()
                                                      .trim(),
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
                                                              .text
                                                              .toString()
                                                              .trim(),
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
                                                _emailTextController.text
                                                    .toString()
                                                    .trim());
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

class AlbumWidget extends StatelessWidget {
  const AlbumWidget({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(60.0),
                  topRight: Radius.circular(60.0))),
          child: Row(
            children: [
              Image.network(
                'https://clanfmok.com/wp-content/uploads/2019/12/unnamed.png',
                height: 90,
              ),
              const SizedBox(
                width: 12,
              ),
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60.0),
                        topRight: Radius.circular(60.0))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BottomWidget extends StatelessWidget {
  const BottomWidget({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Image.network(
            'https://images.genius.com/aaedbb591aa119f91b9339bbe97f20ae.1000x998x1.png',
            height: 40,
          ),
          const SizedBox(
            width: 10,
          ),
          Text('Confirm'),
          Spacer(),
          IconButton(
            icon: Icon(
              Icons.play_arrow,
              color: Colors.white,
            ),
            onPressed: () => null,
          ),
          Align(
            widthFactor: 0.2,
            child: IconButton(
              icon: Icon(
                Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: () => null,
            ),
          ),
          Align(
            widthFactor: 0.2,
            child: IconButton(
              icon: Icon(
                Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: () => null,
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderWidget extends StatelessWidget {
  final String imagePath;
  final String nameStr;

  const HeaderWidget({this.imagePath, this.nameStr});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      leading: BackButton(
        color: Colors.white,
      ),
      expandedHeight: 300,
      stretch: true,
      backgroundColor: Color(0xFF0B0B14),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: [
          StretchMode.zoomBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.network(
                'https://pbs.twimg.com/media/DbQDvwGXkAgkh5f.jpg',
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nameStr,
                      style: Theme.of(context).textTheme.headline6.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    InkWell(
                      onTap: () {},
                      child: CircleAvatar(
                        backgroundColor: Colors.pinkAccent,
                        child: Icon(
                          Icons.edit,
                          color: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double extendedHeight;
  MyProfileViewArguments myProfileViewArguments;
  ProfileDetailViewModel profileDetailViewModel;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  MiddleWare middleWare = MiddleWare();
  File profileImageFile;
  String profileImageBase = '';
  bool isAppBar = false;
  MyHeaderDelegate(this.extendedHeight, this.myProfileViewArguments,
      this.profileDetailViewModel, this.scaffoldKey);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double newSize = maxExtent - shrinkOffset;
    double newSizePercent = avatarSize + extraSpace - shrinkOffset;
    double newAvatarSize = avatarSize - shrinkOffset;
    double newAvatarSpace = avatarSize - shrinkOffset;
    if (newSize < minExtent) {
      newSize = minExtent;
      isAppBar = true;
    } else {
      isAppBar = false;
    }
    if (newAvatarSize < minAvatarSize) {
      newAvatarSize = minAvatarSize;
    }
    if (newAvatarSpace < 0) {
      newAvatarSpace = 0;
    }
    final percent = (newSizePercent >= 0 ? newSizePercent : 0) /
        (avatarSize + extraSpace).abs();
    double avatarXPosition = max(
        ((MediaQuery.of(context).size.width / 2) - newAvatarSize / 2) * percent,
        15);

    double actionsXPosition = 50 * (1 - percent);

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
            image: AssetImage("assets/images/pragatiappBanner.png"),
            fit: BoxFit.cover),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: kToolbarHeight + newAvatarSpace,
            child: Stack(
              children: [
                AppBar(
                  backgroundColor: isAppBar ? Colors.white : Colors.transparent,
                  title: Text(""),
                  leading: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.black,
                      size: 24,
                    ),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  centerTitle: false,
                  elevation: 0.0,
                  actions: [],
                ),
                Positioned(
                  bottom: minAvatarSize / 4,
                  right: avatarXPosition,
                  child: GestureDetector(
                    onTap: () async {
                      await showBottomSheetForProfileImage(
                          context, profileDetailViewModel, scaffoldKey);
                    },
                    child: Center(
                      child:
                      /*profileDetailViewModel.profileImageInfo.isNotEmpty
                          ? CircleAvatar(
                              backgroundImage: NetworkImage(
                                  profileDetailViewModel.profileImageInfo),
                              radius: newAvatarSize / 2,
                              backgroundColor: Colors.white,
                            )
                          : */
                      CircleAvatar(
                              radius: newAvatarSize / 2,
                              backgroundColor: Colors.grey[400],
                              child: Icon(
                                Icons.person,
                                size: newAvatarSize / 2,
                                color: Colors.white,
                              )),
                    ),
                  ),
                )
              ],
            ),
          ),
          Expanded(
            child: Opacity(
              opacity: percent,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(profileDetailViewModel.firstNameInfo,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
                            color: Colors.white)),
                    SizedBox(
                      height: 10,
                    ),
                    Text(profileDetailViewModel.emailInfo,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 18,
                            color: Colors.white))
                  ]),
            ),
          ),
        ],
      ),
    );
  }

  showBottomSheetForProfileImage(BuildContext context,
      ProfileDetailViewModel model, GlobalKey<ScaffoldState> key) {
    showCustomBottomSheet(
        context: context,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                BottomSheetOption(
                 // icon: Icons.photo_camera,
                 image: "assets/images/cameraicon.png",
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
                  //icon: Icons.image,
                  image: "assets/images/galleryicon.png",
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
                  image:"assets/images/cancelicon.png" ,
                  //icon: Icons.cancel,
                  title: 'Cancel',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ));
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
      var result = await profileDetailViewModel.uploadUserProfile(
          context, imageBase64, croppedFile);
      if (result) {
        profileDetailViewModel.callMyProfileDetail(context);
      } else {
        key.currentState.showSnackBar(new SnackBar(
          content: new Text('Profile image upload fails'),
        ));
      }
    }
  }

  @override
  double get maxExtent => extendedHeight;

  @override
  double get minExtent => kToolbarHeight;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) => true;
}

class MyProfileViewArguments {
  String profileImage;
  String userName;
  String userEmailAddress;

  MyProfileViewArguments(
      {this.profileImage, this.userName, this.userEmailAddress});
}
