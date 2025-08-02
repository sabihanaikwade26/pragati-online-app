import 'package:flutter/material.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/account_settings/model/privacy_settings_model.dart';

class AccountSettingsViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;

  bool isShowProgressInSaveButton = false;
  String appSignature = '';

  String email = '';
  String mobileNumber = '';

  List<SettingDetail> settingDetailList = [];

  AccountSettingsViewModel({this.context, this.ulektzApis}) {
    SmsAutoFill().getAppSignature.then((value) {
      appSignature = value;
      showLog("AccountSettingsViewModel :: appSignature => $appSignature");
    });
  }

  initData() async {
    email = await PreferenceHelper.getString(PreferenceConst.userEmail);
    mobileNumber =
        await PreferenceHelper.getString(PreferenceConst.userMobileNumber);
    setState(ViewState.IDLE);
  }

  privacySettings({bool isShowProgress = true}) async {
    if (isShowProgress) setState(ViewState.BUSY);
    var response = await ulektzApis.callPrivacySettings(context);
    if (response.statusmsg == 'success') {
      settingDetailList = [];
      settingDetailList.add(response.privacy.connectionRequest);
      settingDetailList.add(response.privacy.likeRequest);
      settingDetailList.add(response.privacy.messageRequest);
      settingDetailList.add(response.privacy.contactDetails);
      settingDetailList.add(response.privacy.personalDetails);
      settingDetailList.add(response.privacy.photo);
    }
    setState(ViewState.IDLE);
  }

  Future<bool> savePrivacySetting(
      String requestType, String requestTypeValue) async {
    isShowProgressInSaveButton = true;
    setState(ViewState.IDLE);
    var statusMsg = await ulektzApis.callSavePrivacySetting(
        context, requestType, requestTypeValue);
    isShowProgressInSaveButton = false;
    setState(ViewState.IDLE);
    if (statusMsg.toLowerCase() == 'Updated successfully'.toLowerCase()) {
      return true;
    }
    return false;
  }

  Future<String> changeEmailOrMobileNumber(
      String email, String mobileNumber) async {
    var statusMsg = await ulektzApis.callChangeEmailOrMobileNumberSendOtp(
        context, email, mobileNumber);
    /*if (statusMsg.toLowerCase() == 'Updated successfully'.toLowerCase()) {
      return true;
    }*/
    return statusMsg;
  }

  Future<String> changeEmailOrMobileNumberVerifyOtp(
      String email, String mobileNumber, String otp) async {
    var statusMsg = await ulektzApis.callChangeEmailOrMobileNumberVerifyOtp(
        context, email, mobileNumber, otp);
    /*if (statusMsg.toLowerCase() == 'Updated successfully'.toLowerCase()) {
      return true;
    }*/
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

  Future<String> changePassword(String oldPassword, String newPassword) async {
    setState(ViewState.BUSY);
    var statusMsg =
        await ulektzApis.callChangePassword(context, oldPassword, newPassword);
    setState(ViewState.IDLE);
    return statusMsg;
  }
}
