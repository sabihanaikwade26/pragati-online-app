import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/profile_view/model/profile_model.dart';
import 'package:woocommerce/models/customer.dart';

class ProfileDetailViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  BuildContext context;
 // WooCustomer wooCustomer;

  ProfileDetailViewModel({this.ulektzApis, this.apiHandler, });

  String profileUpdateStatus = '',
      firstNameInfo = '',
      lastNameInfo = '',
      emailInfo = '',
      mobileInfo = '',
      genderInfo = '',
      passwordInfo = '',
      profileImageInfo = '',
      currencyIfo = '',
      timeZoneInfo = '',
      countryInfo = '',
      languageInfo = '';

  bool isShowProgressInSaveButton = false, mAllowEditForUser = false;
  String email = '';
  String mobileNumber = '';
  ProfileDetailModel profileModel;
  UserInfo profileInfo;
  MiddleWare middleWare = MiddleWare();

  callMyProfileDetail(BuildContext context) async {
    setState(ViewState.BUSY);
    profileModel = await ulektzApis.callProfileDetail(context);
    profileInfo = profileModel.userInfo;
    firstNameInfo = profileInfo.firstname;
    lastNameInfo = profileInfo.lastname;
    mobileInfo = profileInfo.mobileNo;
    emailInfo = profileInfo.email;
    if (middleWare.validateSpinnerString(profileInfo.gender) != null) {
      genderInfo = middleWare.capitalizeFirstLetter(profileInfo.gender);
    } else {
      genderInfo = middleWare.validateSpinnerString(profileInfo.gender);
    }
    print("genderInfo $genderInfo");
    //genderInfo = middleWare.validateSpinnerString(profileInfo.gender);
    languageInfo = middleWare.validateSpinnerString(profileInfo.language);
    currencyIfo = middleWare.validateSpinnerString(profileInfo.currency);
    timeZoneInfo = middleWare.validateSpinnerString(profileInfo.timezone);
    countryInfo = middleWare.validateSpinnerString(profileInfo.country);
    profileImageInfo = profileInfo.profileImage;
    passwordInfo = profileInfo.password;
    await PreferenceHelper.setString(
        PreferenceConst.profileImage, profileImageInfo);
    await PreferenceHelper.setString(PreferenceConst.userEmail, emailInfo);
    mAllowEditForUser = true;
    setState(ViewState.IDLE);
  }

  updateMySkillProfile(
      BuildContext context,
      String firstName,
      String lastName,
      String emailAddress,
      String mobileNumber,
      String genderValue,
      String currencyValue,
      String timeZoneValue,
      String countryValue,
      String languageValue,
      String oldPassword,
      String password,
      File croppedFile,
      String profileImage) async {
    setState(ViewState.BUSY);
    String imageExtension = '';
    if (croppedFile != null) {
      imageExtension = (extension(croppedFile.path)
          .substring(1, extension(croppedFile.path).length));
    }
    profileUpdateStatus = await ulektzApis.updateMySkillProfile(
        context,
        firstName,
        lastName,
        emailAddress,
        mobileNumber,
        genderValue,
        currencyValue,
        timeZoneValue,
        countryValue,
        languageValue,
        oldPassword,
        password,
        imageExtension,
        profileImage);
    setState(ViewState.IDLE);
  }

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

  callProfileImageUpload(
      BuildContext context, File croppedFile, String imageData) async {
    setState(ViewState.BUSY);
    String imageExtension = (extension(croppedFile.path)
        .substring(1, extension(croppedFile.path).length));
    profileUpdateStatus = await ulektzApis.callSetProfileImage(
        context, imageExtension, imageData);
    showLog("setProfileSummary :: $profileUpdateStatus");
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

  Future<bool> uploadUserProfile(
      BuildContext context, String imageBase64, File croppedFile) async {
    setState(ViewState.BUSY);
    String imageExtension = (extension(croppedFile.path)
        .substring(1, extension(croppedFile.path).length));
    var statusMessage = await ulektzApis.callSendUserProfileImages(context,
        imageData: imageBase64, imageExtension: imageExtension);
    setState(ViewState.IDLE);
    if (statusMessage.contains("success")) {
      return true;
    }
    return false;
  }
}
