import 'package:csc_picker/csc_picker.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
/*import 'package:location/location.dart';*/
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/checkout/view/my_checkout_view.dart';
import 'package:ulektz/ui/payment_field/view_model/mandatory_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';

import '../../base_widget.dart';

class PaymentMandatoryFieldView extends StatefulWidget {
  final PaymentMandatoryFieldViewArguments arguments;

  PaymentMandatoryFieldView({this.arguments});

  @override
  _PaymentMandatoryFieldViewState createState() =>
      _PaymentMandatoryFieldViewState();
}

class _PaymentMandatoryFieldViewState extends State<PaymentMandatoryFieldView> {
  String countryValue = '', stateValue = '', cityValue = '';
  var _mobileTextEditingController = TextEditingController();
  var _emailTextEditingController = TextEditingController();
  var _addressTextEditingController = TextEditingController();
  var _userNameTextController = TextEditingController();
  MiddleWare middleWare = MiddleWare();
  final _validationKey = GlobalKey<FormState>();
  String _code = '';

  var _changeMobileNumberFormKey = GlobalKey<FormState>();
  var _changeEmailFormKey = GlobalKey<FormState>();

  var _mobileNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();

  var scaffoldKey = GlobalKey<ScaffoldState>();

  DataConnectionStatus dataConnectionStatus;

  var _key = GlobalKey<FormState>();
  //final Location location = Location();

  @override
  void initState() {
    try {
      _userNameTextController.text =
          middleWare.validString(widget.arguments.paymentApiModel.firstname);
      _mobileTextEditingController.text =
          middleWare.validString(widget.arguments.paymentApiModel.phone);
      _emailTextEditingController.text =
          middleWare.validString(widget.arguments.paymentApiModel.email);
      super.initState();
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Checkout",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
      ),
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<PaymentMandatoryViewModel>(
          model: PaymentMandatoryViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
          onModelReady: (model) async => true,
          isOffline: true,
          builder: (context, model, child) => Container(
            color: Theme.of(context).backgroundColor,
            height: double.infinity,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Center(
                    child: ListView(
                      shrinkWrap: true,
                      physics: ClampingScrollPhysics(),
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "All the fields mentioned below are mandatory for payment process...",
                                style: TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 22),
                              ),
                              SizedBox(height: 30),
                              _loginForm(model, context1),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.0),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: _cartCheckoutView(model),
                  ),
                )
              ],
            ),
          ),
        );
      }),
    );
  }

  _loginForm(PaymentMandatoryViewModel model, BuildContext context1) {
    return Form(
      key: _key,
      child: Container(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: <Widget>[
                  Container(
                    height: 45,
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _userNameTextController,
                      decoration: CustomAppTheme.textFieldDecorationLine(
                          context, 'Name'),
                    ),
                  ),
                  SizedBox(
                    height: 16.0,
                  ),
                  Container(
                    height: 45,
                    child: TextFormField(
                      autofocus: false,
                      keyboardType: TextInputType.text,
                      controller: _emailTextEditingController,
                      decoration: CustomAppTheme.textFieldDecorationLine(
                          context, 'Email Address'),
                      validator: (String value) {
                        if (value.toString().trim().isEmpty) {
                          return "Please enter email address";
                        } else if (!emailRegEx
                            .hasMatch(value.toString().trim())) {
                          return "Please enter valid email address";
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(
                    height: 16.0,
                  ),
                  Container(
                    height: 45,
                    child: TextFormField(
                      autofocus: false,
                      keyboardType: TextInputType.number,
                      controller: _mobileTextEditingController,
                      decoration: CustomAppTheme.textFieldDecorationLine(
                              context, 'Mobile Number')
                          .copyWith(prefix: Text('+91 ')),
                      inputFormatters: [
                        new LengthLimitingTextInputFormatter(10)
                      ],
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
                  ),
                  SizedBox(
                    height: 16.0,
                  ),
                  /*   Container(
                    height: 45,
                    child: TextFormField(
                      onTap: () {
                        getUserLocation();
                      },
                      autofocus: false,
                      keyboardType: TextInputType.text,
                      controller: _addressTextEditingController,
                      decoration: CustomAppTheme.textFieldDecorationLine(
                          context, 'Location'),
                      validator: (String value) {
                        if (value.toString().trim().isEmpty) {
                          return "Please Allow the Permission for location";
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(
                    height: 40.0,
                  ),
                  Center(
                    child: Text(
                      "Please Allow the Permission for location",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                    ),
                  ),
                  SizedBox(
                    height: 20.0,
                  ),
                  Stack(
                    children: <Widget>[
                      Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: _divider(),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          color: Theme.of(context).backgroundColor,
                          child: Padding(
                            padding:
                                const EdgeInsets.only(left: 10.0, right: 10.0),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),*/
                  SizedBox(
                    height: 20.0,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CSCPicker(
                        showStates: true,
                        showCities: false,
                        layout: Layout.vertical,
                        onCountryChanged: (value) {
                          setState(() {
                            countryValue = value;
                          });
                        },
                        onStateChanged: (value) {
                          setState(() {
                            stateValue = value;
                            print("stateValue $stateValue");
                          });
                        },
                        onCityChanged: (value) {
                          setState(() {
                            cityValue = value;
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 50.0,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _cartCheckoutView(PaymentMandatoryViewModel model) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 4,
          )
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 4.0, right: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(
                      top: 8.0,
                      left: middleWare.minimumPadding * 2,
                      right: 8.0),
                  child: Text(
                    middleWare
                            .validString(widget.arguments.totalPrice)
                            .trim()
                            .isNotEmpty
                        ? "${middleWare.strRupeeCurrency}${middleWare.validString(widget.arguments.totalPrice)}"
                        : "",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 23.0,
                        color: Colors.red),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      left: middleWare.minimumPadding * 2, bottom: 8.0),
                  child: Text(
                    middleWare
                            .validString(widget.arguments.crossPrice)
                            .trim()
                            .isNotEmpty
                        ? "${middleWare.strRupeeCurrency}${middleWare.validString(widget.arguments.crossPrice)}"
                        : "",
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 13.00,
                      color: Colors.grey,
                      fontWeight: FontWeight.normal,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: CustomRaisedButton(
                text: "Payment".toUpperCase(),
                textColor: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                buttonColor: primary,
                onPressed: () async {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    String state = middleWare.validString(stateValue);
                    if (middleWare
                        .validString(
                            _emailTextEditingController.text.toString())
                        .trim()
                        .isEmpty) {
                      showToast(context, "Please enter email address");
                      return;
                    } else if (!emailRegEx.hasMatch(
                        _emailTextEditingController.text.toString().trim())) {
                      showToast(context, "Please enter valid email address");
                      return;
                    } else if (middleWare
                        .validString(
                            _mobileTextEditingController.text.toString())
                        .trim()
                        .isEmpty) {
                      showToast(context, "Please enter mobile number");
                      return;
                    } else if (!mobileRegEx.hasMatch(
                        _mobileTextEditingController.text.toString().trim())) {
                      showToast(context, "Please enter valid mobile number");
                      return;
                    } else if (middleWare.validString(state).trim().isEmpty) {
                      showToast(context, "Please select state");
                      return;
                    }
                    FocusScope.of(context).unfocus();
                    await model.updatePaymentField(
                      context,
                      middleWare.validString(
                          _emailTextEditingController.text.toString()),
                      middleWare.validString(
                          _mobileTextEditingController.text.toString()),
                      state,
                    );

                    if (model.state == ViewState.IDLE) {
                      if (model.profileUpdateStatus
                          .contains('Details updated successfully')) {
                        if (model.state == ViewState.IDLE) {
                          FocusScope.of(context).unfocus();
                          var result = await model.getPaymentDetails(
                              widget.arguments.walletApplyStatus,
                              middleWare.validString(
                                  widget.arguments.totalPrice.toString()),
                              middleWare.validString(widget
                                  .arguments.walletAppiledAmt
                                  .toString()));
                          if (result != null) {
                            if (result) {
                              Navigator.pushNamed(
                                  context, RoutePaths.PaymentWebView,
                                  arguments: ProceedToPaymentViewArguments(
                                      walletApplyStatus:
                                          widget.arguments.walletApplyStatus,
                                      paymentApiModel: model.paymentApiModel,
                                      totalPrice: widget.arguments.totalPrice
                                          .toString()));
                            }
                          }
                        }
                      }
                    } else {
                      showToast(context,
                          middleWare.validString(model.profileUpdateStatus));
                    }
                  } else {
                    showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
                  }
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  /*getUserLocation() async {
    LocationData myLocation;
    String error;
    Location location = new Location();
    try {
      PermissionStatus test = await location.requestPermission();
      switch (test) {
        case PermissionStatus.deniedForever:
          await openLocationSetting();
          break;
        case PermissionStatus.granted:
          myLocation = await location.getLocation();
          if (myLocation != null) {
            var currentLocation = myLocation;
            final coordinates =
                new Coordinates(myLocation.latitude, myLocation.longitude);
            var addresses =
                await Geocoder.local.findAddressesFromCoordinates(coordinates);
            var first = addresses.first;
            setState(() {
              _addressTextEditingController.text = first.adminArea;
            });
            print(
                ' ${first.locality}, ${first.adminArea},${first.subLocality}, ${first.subAdminArea},${first.addressLine}, ${first.featureName},${first.thoroughfare}, ${first.subThoroughfare}');
            return first;
          }
          break;
        case PermissionStatus.grantedLimited:
          myLocation = await location.getLocation();
          if (myLocation != null) {
            var currentLocation = myLocation;
            final coordinates =
                new Coordinates(myLocation.latitude, myLocation.longitude);
            var addresses =
                await Geocoder.local.findAddressesFromCoordinates(coordinates);
            var first = addresses.first;
            setState(() {
              _addressTextEditingController.text = first.adminArea;
            });
            print(
                ' ${first.locality}, ${first.adminArea},${first.subLocality}, ${first.subAdminArea},${first.addressLine}, ${first.featureName},${first.thoroughfare}, ${first.subThoroughfare}');
            return first;
          }
          break;
        case PermissionStatus.denied:
          await location.requestPermission();
          break;
      }
      print('test$test');
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        error = 'Please grant location permission for payment process...';
        print(error);
      }
      if (e.code == 'PERMISSION_DENIED_NEVER_ASK') {
        error = 'permission denied- please enable it from app settings';
        print(error);
      }
      myLocation = null;
    }
  }*/

  Future openLocationSetting() async {}

  _divider() {
    return Container(
      height: 0.5,
      //color: Colors.grey.shade900,
      color: Theme.of(context).brightness == Brightness.light
          ? Colors.black.withOpacity(0.8)
          : Colors.white.withOpacity(0.7),
    );
  }

  showBottomSheetForChangeMobileNumber(
      PaymentMandatoryViewModel model, String mobileNumber) async {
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
                                  if (value.trim().isEmpty) {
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
      PaymentMandatoryViewModel model, String email) async {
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
                                  if (value.toString().trim().isEmpty) {
                                    return "Please enter email address";
                                  } else if (!emailRegEx
                                      .hasMatch(value.toString().trim())) {
                                    return "Please enter valid email address";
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
    try {
      super.dispose();
      _userNameTextController.dispose();
      _mobileTextEditingController.dispose();
      _emailTextEditingController.dispose();
    } catch (e) {
      print(e);
    }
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
