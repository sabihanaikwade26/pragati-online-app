import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/login_and_register/view/set_password_view.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import '../../base_widget.dart';

class OtpVerifyView extends StatefulWidget {
  final OtpVerifyViewArguments arguments;

  OtpVerifyView({this.arguments});

  @override
  _OtpVerifyViewState createState() => _OtpVerifyViewState();
}

class _OtpVerifyViewState extends State<OtpVerifyView> {
  var _otpTextController = TextEditingController();
  var _key = GlobalKey<FormState>();

  String _code = '';
  String errorText = '';
  DataConnectionStatus dataConnectionStatus;
  MiddleWare middleWare = MiddleWare();

  @override
  void initState() {
    super.initState();
    SmsAutoFill().listenForCode;
  }

  @override
  void dispose() {
    super.dispose();
    SmsAutoFill().unregisterListener();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<RegisterViewModel>(
          model: RegisterViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false),
              context: context1,
              otpValue: widget.arguments.otpValue),
          //onModelReady: (model) => model.showNetworkStatus(),
          onModelReady: (model) async => true,
          isOffline: true,
          builder: (context, model, child) => Container(
            color: Theme.of(context).backgroundColor,
            height: double.infinity,
            child: Center(
              child: ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: <Widget>[
                  SizedBox(
                    height: 20,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Container(
                      //color: Colors.red,
                      child: Image.asset(
                        middleWare.strAppLoginLogo,
                        height: 75,
                        width: MediaQuery.of(context).size.width * 0.5,
                      ),
                    ),
                  ),
                  _otpForm(model, context1),
                  SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  _otpForm(RegisterViewModel model, BuildContext context1) {
    return Form(
      key: _key,
      child: Container(
        child: Padding(
          padding: const EdgeInsets.all(35.0),
          child: ListView(
            shrinkWrap: true,
            physics: ClampingScrollPhysics(),
            children: <Widget>[
              Theme(
                data: ThemeData(
                  primaryColor: errorText.isEmpty
                      ? Colors.blue
                      : Colors.red.withOpacity(0.8),
                ),
                /*child: TextFormField(
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  controller: _otpTextController,
                  decoration: CustomAppTheme.boxTextFieldDecoration('Enter OTP')
                      .copyWith(
                    suffix: SizedBox(
                      child: InkWell(
                        onTap: () async {
                          if (!model.isShowProgress) {
                            if (widget.arguments.forRegister) {
                              var isSuccess = await model.sendOtp(
                                  widget.arguments.mobileNumber,
                                  widget.arguments.email);
                              if (isSuccess != null) {
                                if (isSuccess) {
                                  showSnackBar(model.context,
                                      content: Text('OTP sent successfully'));
                                }
                              }
                            } else {
                              var isSuccess;
                              if (widget.arguments.inputType == "Email") {
                                isSuccess =
                                    await model.sendOtpForForgotPassword(
                                        "", widget.arguments.inputText);
                              } else {
                                isSuccess =
                                    await model.sendOtpForForgotPassword(
                                        widget.arguments.inputText, "");
                              }
                              if (isSuccess != null) {
                                if (isSuccess) {
                                  showSnackBar(model.context,
                                      content: Text('OTP sent successfully'));
                                }
                              }
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                "Resend OTP",
                                style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    color: Colors.blue,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500),
                              ),
                              SizedBox(
                                width: 4.0,
                              ),
                              model.isShowProgress
                                  ? Container(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.3,
                                      ),
                                    )
                                  : Container()
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  validator: (String value) {
                    if (value.isEmpty) {
                      return "Please enter otp";
                    } else if (value.length < 5) {
                      return "Please enter correct otp";
                    }
                    return null;
                  },
                ),*/
                child: Stack(
                  children: <Widget>[
                    TextFieldPinAutoFill(
                      style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Colors.black
                                  : Colors.white),
                      autoFocus: true,
                      decoration:
                          CustomAppTheme.boxTextFieldDecoration('Enter OTP')
                              .copyWith(
                        suffix: SizedBox(
                          child: InkWell(
                            onTap: () async {
                              if (dataConnectionStatus ==
                                  DataConnectionStatus.connected) {
                                if (!model.isShowProgress) {
                                  if (widget.arguments.forRegister) {
                                    var isSuccess =
                                        await model.sendOtpForSignUp(
                                            widget.arguments.mobileNumber,
                                            widget.arguments.email);
                                    if (isSuccess != null) {
                                      if (isSuccess.toLowerCase() ==
                                          'Otp Sent Successfully'
                                              .toLowerCase()) {
                                        showSnackBar(model.context,
                                            content:
                                                Text('OTP sent successfully'));
                                      }
                                    }
                                  } else {
                                    var response =
                                        await model.sendOtpForForgotPassword(
                                            widget.arguments.inputText);
                                    /*if (widget.arguments.inputType == "Email") {
                                    isSuccess =
                                        await model.sendOtpForForgotPassword(
                                            "", widget.arguments.inputText);
                                  } else {
                                    isSuccess =
                                        await model.sendOtpForForgotPassword(
                                            widget.arguments.inputText, "");
                                  }*/
                                    if (response != null) {
                                      if (response.toLowerCase() ==
                                          'Otp Sent Successfully'
                                              .toLowerCase()) {
                                        showSnackBar(model.context,
                                            content:
                                                Text('OTP sent successfully'));
                                      }
                                    }
                                  }
                                }
                              } else {
                                showSnackBar(context1,
                                    content: Text('You are Offline'));
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    "Resend OTP",
                                    style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Colors.blue,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  SizedBox(
                                    width: 4.0,
                                  ),
                                  model.isShowProgress
                                      ? Container(
                                          width: 15,
                                          height: 15,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.3,
                                          ),
                                        )
                                      : Container()
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      currentCode: _code,
                      // prefill with a code
                      onCodeChanged: (code) {
                        setState(() {
                          _code = code;
                        });
                        if (code.length == 5) {
                          FocusScope.of(context).unfocus();
                        }
                      },
                      codeLength: 5,
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 5.0),
                          child: Text(
                            errorText,
                            style: TextStyle(color: Colors.red, fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 13.0,
              ),
              /*Text(
                "${model.otpValue}",
                style: TextStyle(fontSize: 12),
              ),*/
              widget.arguments.forRegister
                  ? Opacity(
                      opacity: 0.77,
                      child: RichText(
                        textAlign: TextAlign.left,
                        text: TextSpan(
                          text: 'One time Password (OTP) has been sent to',
                          style: TextStyle(
                            fontSize: 12.8,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            //color: Colors.black.withOpacity(0.7),
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: widget.arguments.mobileNumber.isNotEmpty
                                  ? ' ${widget.arguments.mobileNumber}'
                                  : '',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                //color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: widget.arguments.email.isNotEmpty &&
                                      widget.arguments.mobileNumber.isNotEmpty
                                  ? ' and'
                                  : '',
                            ),
                            TextSpan(
                              text: widget.arguments.email.isNotEmpty
                                  ? ' ${widget.arguments.email}'
                                  : '',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                //color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: ' Please enter the OTP and Continue.',
                            ),
                          ],
                        ),
                      ),
                    )
                  : Opacity(
                      opacity: 0.77,
                      child: RichText(
                        textAlign: TextAlign.left,
                        text: TextSpan(
                          text: 'One time Password (OTP) has been sent to',
                          style: TextStyle(
                            fontSize: 12.8,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.black.withOpacity(0.7)
                                    : Colors.white.withOpacity(0.7),
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' ${widget.arguments.inputText} ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: 'Please enter the OTP and Continue.',
                            ),
                          ],
                        ),
                      ),
                    ),
              SizedBox(height: 17.0),
              Container(
                //color: Color(0xffF2F2F2),
                color: Theme.of(context).hoverColor,
                child: Column(
                  children: <Widget>[
                    SizedBox(
                      height: 12,
                    ),
                    Text(
                      "Important Note",
                      style: TextStyle(color: Colors.red),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 8.0, left: 12.0, right: 12.0, bottom: 12.0),
                      child: RichText(
                        textAlign: TextAlign.left,
                        text: TextSpan(
                          text:
                              'Sometimes the OTP email from uLektz.com may land into your',
                          style: TextStyle(
                            fontSize: 12.8,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.black.withOpacity(0.7)
                                    : Colors.white.withOpacity(0.7),
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' SPAM / Junk folder ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                            TextSpan(
                              text:
                                  "Please check, in case you don't find this email in your inbox.",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 23.0,
              ),
              Container(
                height: 48,
                child: CustomButtonWithProgress(
                  text: 'Continue',
                  isShowProgress: model.state == ViewState.BUSY &&
                      model.isShowProgress == false,
                  onPressed: () async {
                    if (_code.isEmpty) {
                      errorText = "Please enter otp";
                      setState(() {});
                    } else if (_code.length < 5) {
                      errorText = "Please enter correct otp";
                      setState(() {});
                    } else {
                      errorText = '';
                      FocusScope.of(context).unfocus();
                      model.setState(ViewState.BUSY);
                      /*Future.delayed(Duration(seconds: 1), () {
                        if (_code == model.otpValue) {
                          Navigator.pushNamed(context, RoutePaths.SetPassword,
                              arguments: SetPasswordViewArguments(
                                  forRegister: widget.arguments.forRegister,
                                  inputType: widget.arguments.inputType,
                                  inputText: widget.arguments.inputText,
                                  name: widget.arguments.name,
                                  email: widget.arguments.email,
                                  mobileNumber: widget.arguments.mobileNumber,
                                  otpValue: model.otpValue));
                        } else {
                          showSnackBar(
                            model.context,
                            content:
                                Text('OTP you have entered is INCORRECT.!!'),
                          );
                        }
                        model.setState(ViewState.IDLE);
                      });*/
                      var statusMsg;
                      if (widget.arguments.forRegister) {
                        statusMsg = await model.verifyOtpForSignUp(
                            widget.arguments.email,
                            widget.arguments.mobileNumber,
                            _code);
                      } else {
                        statusMsg = await model.verifyOtpForForgotPassword(
                            widget.arguments.inputText, _code);
                      }
                      if (statusMsg != null) {
                        if (statusMsg.toLowerCase() ==
                            'Otp verified'.toLowerCase()) {
                          Navigator.pushNamed(context, RoutePaths.SetPassword,
                              arguments: SetPasswordViewArguments(
                                  forRegister: widget.arguments.forRegister,
                                  inputType: widget.arguments.inputType,
                                  inputText: widget.arguments.inputText,
                                  name: widget.arguments.name,
                                  email: widget.arguments.email,
                                  mobileNumber: widget.arguments.mobileNumber,
                                  otpValue: model.otpValue));
                        } else {
                          showSnackBar(model.context, content: Text(statusMsg));
                        }
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpVerifyViewArguments {
  bool forRegister;
  String inputType;
  String inputText;
  String otpValue;
  String name;
  String email;
  String mobileNumber;
  String appSignature;

  OtpVerifyViewArguments(
      {this.forRegister,
      this.inputType,
      this.inputText,
      this.name,
      this.email,
      this.mobileNumber,
      this.otpValue,
      this.appSignature});
}
