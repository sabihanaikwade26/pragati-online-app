import 'package:flutter/material.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/common_providers/connectivity_service.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/widgets/common.dart';

class RegisterViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ConnectivityService connectivityService;
  BuildContext context;

  String otpValue;
  String appSignature = '';
  bool isShowProgress = false;

  RegisterViewModel({this.ulektzApis, this.context, this.otpValue}) {
    SmsAutoFill().getAppSignature.then((value) {
      appSignature = value;
      showLog("RegisterViewModel :: appSignature => $appSignature");
    });
  }

  showNetworkStatus() {
    connectivityService =
        ConnectivityService(context: context, isCurrent: true);
    connectivityService.connectionStatusController.stream
        .listen((event) async {});
  }

  Future<bool> sendOtp1(String mobileNumber, String email) async {
    isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callUserRegister(
        context, mobileNumber, email, appSignature);
    isShowProgress = false;
    setState(ViewState.IDLE);
    if (response.output.result.status.toLowerCase() == 'success') {
      otpValue = response.output.result.otp;
      return true;
    } else if (response.output.result.status.toLowerCase() == 'error') {
      showSnackBar(context, content: Text(response.output.result.errorMessage));
    } else {
      showSnackBar(context,
          content: Text("Sorry! Unable to connect with server"));
    }
    return false;
  }

  Future<bool> setPassword(String name, String mobileNumber, String email,
      String otp, String password) async {
    setState(ViewState.BUSY);
    var response = await ulektzApis.callSetPassword(
        context, name, mobileNumber, email, otp, password);
    setState(ViewState.IDLE);
    if (response.output.result.status.toLowerCase() == 'success') {
      return true;
    }
    return false;
  }

  Future<bool> setNewPassword1(
      String inputType, String inputText, String password) async {
    setState(ViewState.BUSY);
    var response = await ulektzApis.callSetNewPassword(
        context, inputType, inputText, password);
    setState(ViewState.IDLE);
    if (response.output.result.status.toLowerCase() == 'success') {
      return true;
    }
    return false;
  }

  // Future<bool> forgetPassword(BuildContext context,String email)async{
  //   print('entered email$email');
  //   setState(ViewState.BUSY);
  //   var resultvalue=await ulektzApis.forgetPassword(context,email);
  //   print('entered email${resultvalue.message}');
  //   try{
  //     if(resultvalue.success==1){
  //       print('message${resultvalue.message}');
  //       showSnackBar(context, content: Text(resultvalue.message));
  //       setState(ViewState.IDLE);
  //       return true;
  //     }
  //  }
  //   catch(e)
  //   {
  //     setState(ViewState.IDLE);
  //     showSnackBar(context, content: Text('Invalid username and password'));
  //
  //   // showSnackBar(context, content: Text(resultvalue.message));
  //     return false;
  //   }
  // }
  Future<bool> forgetPassword(String email) async {
    setState(ViewState.BUSY);
    var response = await ulektzApis.forgetPassword(context,email);

    setState(ViewState.IDLE);
    if (response.success == 1) {
      return true;
    }
    return false;
  }


  Future<bool> sendOtpForForgotPassword1(
      String mobileNumber, String email) async {
    isShowProgress = true;
    setState(ViewState.BUSY);
    var response =
    await ulektzApis.callForgotPassword1(context, mobileNumber, email);
    isShowProgress = false;
    setState(ViewState.IDLE);
    if (response.output.result.status.toLowerCase() == 'success') {
      otpValue = response.output.result.otp;
      return true;
    } else if (response.output.result.status.toLowerCase() == 'error') {
      showSnackBar(context, content: Text(response.output.result.errorMessage));
    } else {
      showSnackBar(context,
          content: Text("Sorry! Unable to connect with server"));
    }
    return false;
  }

  Future<String> sendOtpForForgotPassword(String emailOrMobileNumber) async {
    isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callForgotPasswordAndSendOtp(
        context, emailOrMobileNumber, appSignature);
    isShowProgress = false;
    setState(ViewState.IDLE);
    /*if (response.toLowerCase() == 'otp sent successfully') {
      return true;
    }*/
    return response;
  }

  // For Forgot password
  Future<String> verifyOtpForForgotPassword(
      String emailOrMobileNumber, String otp) async {
    //isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callForgotPasswordVerifyOtp(
        context, emailOrMobileNumber, otp);
    //isShowProgress = false;
    setState(ViewState.IDLE);
    /*if (response.toLowerCase() == 'otp sent successfully') {
      return true;
    }
    return false;*/
    return response;
  }

  Future<String> resetPasswordForForgotPassword(
      String inputText, String password, String confirmPassword) async {
    setState(ViewState.BUSY);
    var response = await ulektzApis.callResetPassword(
        context, inputText, password, confirmPassword);
    setState(ViewState.IDLE);
    /*if (response.toLowerCase() == 'success') {
      return response;
    }*/
    return response;
  }

  Future<String> sendOtpForSignUp(String mobileNumber, String email) async {
    isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callSendOtpForSignUp(
        context, email, mobileNumber, appSignature);
    isShowProgress = false;
    setState(ViewState.IDLE);
    /*if (response.output.result.status.toLowerCase() == 'success') {
      otpValue = response.output.result.otp;
      return true;
    } else if (response.output.result.status.toLowerCase() == 'error') {
      showSnackBar(context, content: Text(response.output.result.errorMessage));
    } else {
      showSnackBar(context,
          content: Text("Sorry! Unable to connect with server"));
    }*/
    return response;
  }

  Future<String> verifyOtpForSignUp(
      String email, String mobileNumber, String otp) async {
    //isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callVerifyOtpForSignUp(
        context, email, mobileNumber, otp);
    //isShowProgress = false;
    setState(ViewState.IDLE);
    return response;
  }

  Future<String> setPasswordForSignUp(
      String name, String email, String mobileNumber, String password) async {
    isShowProgress = true;
    setState(ViewState.BUSY);
    var response = await ulektzApis.callSetPasswordForSignUp(
        context, name, email, mobileNumber, password);
    isShowProgress = false;
    setState(ViewState.IDLE);
    return response;
  }
}
