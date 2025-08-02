import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/payment/model/payment_model.dart';
import 'package:ulektz/ui/profile_view/model/profile_model.dart';

class PaymentMandatoryViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  BuildContext context;

  PaymentMandatoryViewModel({this.ulektzApis, this.apiHandler});

  String profileUpdateStatus = '';

  bool isShowProgressInSaveButton = false, mAllowEditForUser = false;
  String email = '';
  String mobileNumber = '';
  ProfileDetailModel profileModel;
  UserInfo profileInfo;
  MiddleWare middleWare = MiddleWare();
  PaymentApiModel paymentApiModel;

  Future<String> changeEmailOrMobileNumber(
      String email, String mobileNumber) async {
    var statusMsg = await ulektzApis.callChangeEmailOrMobileNumberSendOtp(
        context, email, mobileNumber);
    return statusMsg;
  }

  Future<String> changeEmailOrMobileNumberVerifyOtp(
      String email, String mobileNumber, String otp) async {
    var statusMsg = await ulektzApis.callChangeEmailOrMobileNumberVerifyOtp(
        context, email, mobileNumber, otp);
    return statusMsg;
  }

  updateEmailPreference(String email) async {
    await PreferenceHelper.setString(PreferenceConst.userEmail, email);
    this.email = email;
    setState(ViewState.IDLE);
  }

  updateMobileNumberPreference(String mobileNumber) async {
    await PreferenceHelper.setString(
        PreferenceConst.userMobileNumber, mobileNumber);
    this.mobileNumber = mobileNumber;
    setState(ViewState.IDLE);
  }

  updatePaymentField(BuildContext context, String emailAddress,
      String mobileNumber, String state) async {
    try {
      setState(ViewState.BUSY);
      profileUpdateStatus = await ulektzApis.updatePaymentField(
          context, emailAddress, mobileNumber, state);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<bool> getPaymentDetails(bool walletApplyStatus, String totalAmount,
      String walletAppiledAmt) async {
    {
      setState(ViewState.PROCESS);
      paymentApiModel = await ulektzApis.getPayment(
          context,
          middleWare.validString(walletApplyStatus.toString()),
          totalAmount,
          walletAppiledAmt);
      setState(ViewState.IDLE);
      return true;
    }
  }
}
