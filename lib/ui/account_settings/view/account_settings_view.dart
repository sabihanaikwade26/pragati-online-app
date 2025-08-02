import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/services/storage/storage_utils.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/account_settings/view_model/account_settings_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:ulektz/widgets/labeled_radio_button.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import '../../base_widget.dart';

class AccountSettingsView extends StatefulWidget {
  @override
  _AccountSettingsViewState createState() => _AccountSettingsViewState();
}

class _AccountSettingsViewState extends State<AccountSettingsView> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 1,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Account Settings",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white),
          ),
          /*bottom: TabBar(
            indicatorWeight: 2,
            unselectedLabelColor:
                Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white,
            labelColor: Colors.blue,
            indicatorColor: primaryColor,
            indicatorSize: TabBarIndicatorSize.tab,
            unselectedLabelStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            tabs: <Widget>[
              Tab(
                text: "Login & Security",
              )
            ],
          ),*/
        ),
        body: TabBarView(
          children: <Widget>[LoginAndSecurityView()],
        ),
      ),
    );
  }
}

class LoginAndSecurityView extends StatefulWidget {
  @override
  _LoginAndSecurityViewState createState() => _LoginAndSecurityViewState();
}

class _LoginAndSecurityViewState extends State<LoginAndSecurityView> {
  List<RadioOption> optionsList = [
    RadioOption(index: 1, name: 'Student (S)'),
    RadioOption(index: 2, name: 'Teacher/Faculty/HOD (T)'),
    RadioOption(index: 3, name: 'Dean/Principal/Management (M)'),
    RadioOption(index: 4, name: 'Industry Professional (P)'),
    RadioOption(index: 5, name: 'Others (O)')
  ];

  int id = 1;
  DataConnectionStatus dataConnectionStatus;
  String _code = '';
  var _changePasswordFormKey = GlobalKey<FormState>();
  var _changeMobileNumberFormKey = GlobalKey<FormState>();
  var _changeEmailFormKey = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  var _mobileNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();

  var _oldPasswordTextController = TextEditingController();
  var _newPasswordTextController = TextEditingController();
  String mobileNumber = "", emailAddress = "";

  @override
  void dispose() {
    _mobileNumberTextController.dispose();
    _emailTextController.dispose();
    _oldPasswordTextController.dispose();
    _newPasswordTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);

    return BaseWidgetWithNetworkConnectivity<AccountSettingsViewModel>(
        model: AccountSettingsViewModel(
            context: context, ulektzApis: Provider.of(context)),
        onModelReady: (model) async {
          await model.initData();
          return true;
        },
        builder: (context, model, child) {
          return Container(
            color: Theme.of(context).backgroundColor,
            child: Stack(
              children: <Widget>[
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        color: Theme.of(context).dividerColor,
                        height: 10,
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            showBottomSheetForChangeEmailAddress(
                                model, emailAddress);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 4.0, top: 4.0, bottom: 2.0),
                            child: ListTile(
                              title: Opacity(
                                opacity: 0.6,
                                child: Text(
                                  "Email address",
                                  style: TextStyle(fontSize: 15.4),
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Opacity(
                                  opacity: 0.8,
                                  child: model.email.isNotEmpty
                                      ? Text(
                                          //"Suriyanarayanamoorthy@gmail.com",
                                          model.email,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 17,
                                          ),
                                        )
                                      : Opacity(
                                          opacity: 0.8,
                                          child: Text(
                                            //"Suriyanarayanamoorthy@gmail.com",
                                            "You haven't added your email",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            showBottomSheetForChangeMobileNumber(
                                model, mobileNumber);
                            //bottom();
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 4.0, top: 4.0, bottom: 2.0),
                            child: ListTile(
                              title: Opacity(
                                opacity: 0.6,
                                child: Text(
                                  "Mobile number",
                                  style: TextStyle(fontSize: 15.4),
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Opacity(
                                  opacity: 0.8,
                                  child: model.mobileNumber.isNotEmpty
                                      ? Text(
                                          model.mobileNumber,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 17,
                                          ),
                                        )
                                      : Opacity(
                                          opacity: 0.8,
                                          child: Text(
                                            "You haven't added your mobile number",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            showBottomSheetForChangePassword(model);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 4.0, top: 6.0, bottom: 2.0),
                            child: ListTile(
                              title: Opacity(
                                opacity: 0.6,
                                child: Text(
                                  "Password",
                                  style: TextStyle(fontSize: 15.4),
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Opacity(
                                  opacity: 0.9,
                                  child: Text(
                                    "********",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      Material(
                        color: Colors.transparent,
                        child: GestureDetector(
                          onTap: () {
                            //Navigator.pushNamed(context, RoutePaths.ChangeRole);
                            //showBottomSheetForChangeRole();
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(
                                left: 4.0, top: 4.0, bottom: 5.0),
                            child: ListTile(
                              title: Opacity(
                                opacity: 0.6,
                                child: Text(
                                  "Change role",
                                  style: TextStyle(fontSize: 15.4),
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Opacity(
                                  opacity: 0.8,
                                  child: Text(
                                    "Teacher / Faculty / HOD (T)",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        color: Theme.of(context).dividerColor,
                        height: 10,
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            if (Provider.of<DataConnectionStatus>(context,
                                    listen: false) ==
                                DataConnectionStatus.connected) {
                              await openWebBrowser(context,
                                  "https://www.ulektz.com/home/termsofService");
                            } else {
                              showSnackBar(context,
                                  content: Text("You are Offline"));
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  top: 16.0, bottom: 16.0, left: 20),
                              child: Opacity(
                                opacity: 0.63,
                                child: Text(
                                  "Terms of Services",
                                  style: TextStyle(
                                    fontSize: 16.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            if (Provider.of<DataConnectionStatus>(context,
                                    listen: false) ==
                                DataConnectionStatus.connected) {
                              /*Navigator.pushNamed(context, RoutePaths.LoadWebView,
                                arguments: LoadWebViewArguments(
                                    url:
                                        'https://www.ulektz.com/home/privacyPolicy',
                                    title: 'Privacy Policy'));*/
                              await openWebBrowser(context,
                                  "https://www.ulektz.com/home/privacyPolicy");
                            } else {
                              showSnackBar(context,
                                  content: Text("You are Offline"));
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  top: 16.0, bottom: 16.0, left: 20),
                              child: Opacity(
                                opacity: 0.63,
                                child: Text(
                                  "Privacy Policy",
                                  style: TextStyle(
                                    fontSize: 16.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            if (Provider.of<DataConnectionStatus>(context,
                                    listen: false) ==
                                DataConnectionStatus.connected) {
                              /*Navigator.pushNamed(context, RoutePaths.LoadWebView,
                                arguments: LoadWebViewArguments(
                                    url:
                                        'https://www.ulektz.com/home/takedownPolicy',
                                    title: 'Take Down Policy'));*/
                              await openWebBrowser(context,
                                  "https://www.ulektz.com/home/takedownPolicy");
                            } else {
                              showSnackBar(context,
                                  content: Text("You are Offline"));
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  top: 16.0, bottom: 16.0, left: 20),
                              child: Opacity(
                                opacity: 0.63,
                                child: Text(
                                  "Take Down Policy",
                                  style: TextStyle(
                                    fontSize: 16.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _divider(),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    height: 55,
                    child: CustomRaisedButton(
                      text: 'LOGOUT',
                      buttonColor: Colors.blue[700],
                      onPressed: () async {
                        try {
                          await PreferenceHelper.clearPreference();
                          await StorageUtils().deleteAllFolderBeforeLogin();
                          await DataBaseHelper().cleanDatabase();
                          await DataBaseHelper().deleteMyBook();
                          Navigator.pop(context);
                          Navigator.pushReplacementNamed(context, RoutePaths.Login);
                        } catch (e) {
                          print(e);
                        }
                      },
                      borderRadius: 0.0,
                    ),
                  ),
                )
              ],
            ),
          );
        });
  }

  _divider() {
    return Container(
      height: 1,
      color: Colors.grey.withOpacity(0.5),
    );
  }

  showBottomSheetForChangeMobileNumber(
      AccountSettingsViewModel model, String mobileNumber) async {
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
                                              mobileNumber =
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
      AccountSettingsViewModel model, String email) async {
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
                                      _code = code.toString().trim();
                                      if (code.toString().trim().length == 5) {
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
                                              emailAddress =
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

  showBottomSheetForChangePassword(AccountSettingsViewModel model) async {
    String statusMsg = '';
    bool isError;
    bool passwordVisible = false;
    var result = await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context1) {
        return StatefulBuilder(builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context1).viewInsets.bottom),
            child: Container(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _changePasswordFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            "Change Password",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            icon: Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          )
                        ],
                      ),
                      SizedBox(height: 17),
                      AnimatedCrossFade(
                          duration: Duration(milliseconds: 800),
                          firstChild: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextFormField(
                                keyboardType: TextInputType.text,
                                controller: _oldPasswordTextController,
                                obscureText: !passwordVisible,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                            'Enter Old Password')
                                        .copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      passwordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      state(() {
                                        passwordVisible = !passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                                validator: (String value) {
                                  if (value.toString().trim().isEmpty) {
                                    return 'Please enter old password';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 15),
                              TextFormField(
                                keyboardType: TextInputType.text,
                                controller: _newPasswordTextController,
                                obscureText: !passwordVisible,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                            'Enter New Password')
                                        .copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      passwordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      state(() {
                                        passwordVisible = !passwordVisible;
                                      });
                                    },
                                  ),
                                ),
                                validator: (String value) {
                                  if (value.toString().trim().isEmpty) {
                                    return 'Please enter new password';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              Container(
                                width: double.infinity,
                                height: 45,
                                child: CustomBottomSheetButtonWithProgress(
                                  text: 'SAVE',
                                  isShowProgress: model.state == ViewState.BUSY,
                                  onNetworkError: () {
                                    state(() {
                                      isError = true;
                                      statusMsg = 'You are Offline';
                                    });
                                  },
                                  onPressed: () async {
                                    if (model.state == ViewState.IDLE) {
                                      if (_changePasswordFormKey.currentState
                                          .validate()) {
                                        FocusScope.of(context).unfocus();
                                        var result = await model.changePassword(
                                            _oldPasswordTextController.text
                                                .toString()
                                                .trim(),
                                            _newPasswordTextController.text
                                                .toString()
                                                .trim());
                                        if (result != null) {
                                          if (result.toLowerCase() ==
                                              'password changed successfully') {
                                            state(() {
                                              isError = false;
                                              statusMsg = result;
                                            });
                                          } else {
                                            /*showSnackBar(context,
                                                  content: Text(result));*/
                                            state(() {
                                              isError = true;
                                              statusMsg = result;
                                            });
                                          }
                                        }
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          secondChild: Column(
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
                                  : Container(height: 60),
                              SizedBox(height: 15),
                              Text(statusMsg,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500)),
                              SizedBox(height: 30),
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
                                        isError = null;
                                        statusMsg = '';
                                      });
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                              )
                            ],
                          ),
                          crossFadeState: isError == null
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
    _oldPasswordTextController.text = '';
    _newPasswordTextController.text = '';
  }

  showBottomSheetForChangeRole() {
    showModalBottomSheet<void>(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Change Role",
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
                        children: optionsList
                            .map(
                              (e) => LabeledRadio(
                                label: e.name,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5.0),
                                value: e.index,
                                groupValue: id,
                                onChanged: (int newValue) {
                                  state(() {
                                    id = e.index;
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 16.0),
                      child: Container(
                        width: double.infinity,
                        height: 45,
                        child: CustomRaisedButton(
                          buttonColor: Colors.blue[600],
                          text: "SAVE",
                          onPressed: () {},
                        ),
                      ),
                    ),
                    SizedBox(height: 6),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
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

class RadioOption {
  int index;
  String name;
  String value;

  RadioOption({this.index, this.name, this.value});
}

class CheckboxOption {
  int index;
  String name;
  String value;
  bool isChecked;

  CheckboxOption({this.index, this.name, this.value, this.isChecked = false});
}

class ChangeRoleView extends StatefulWidget {
  final String title;

  ChangeRoleView({this.title});

  @override
  _ChangeRoleViewState createState() => _ChangeRoleViewState();
}

class _ChangeRoleViewState extends State<ChangeRoleView> {
  List<RadioOption> optionsList = [
    RadioOption(index: 1, name: 'Student (S)'),
    RadioOption(index: 2, name: 'Teacher/Faculty/HOD (T)'),
    RadioOption(index: 3, name: 'Dean/Principal/Management (M)'),
    RadioOption(index: 4, name: 'Industry Professional (P)'),
    RadioOption(index: 5, name: 'Others (O)')
  ];

  int id = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Change Role',
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(
                  top: 23.0, left: 23, bottom: 5.0, right: 17.0),
              child: Text(
                'Change Role as',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Colors.black.withOpacity(0.95)),
              ),
            ),
            Column(
              children: optionsList
                  .map(
                    (e) => Container(
                      height: 35,
                      child: RadioListTile(
                        //dense: false,
                        title: Text(
                          e.name,
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withOpacity(0.78)),
                        ),
                        groupValue: id,
                        value: e.index,
                        onChanged: (value) {
                          setState(() {
                            //radioItem = data.name ;
                            id = e.index;
                          });
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 33.0, left: 16, right: 16.0),
              child: Container(
                width: double.infinity,
                height: 45,
                child: CustomRaisedButton(
                  text: 'SAVE',
                  buttonColor: Colors.blue[600],
                  onPressed: () {},
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
