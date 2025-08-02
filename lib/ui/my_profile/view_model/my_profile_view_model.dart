import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/api_key_const.dart';
import 'package:ulektz/core/constants/api_url_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_profile/model/get_profile_model.dart';

class MyProfileViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;

  ProfileModel profileDetailModel;
  String profileUpdateStatus = '';
  double uploadProgressValue = 0;
  BuildContext context;
  bool userLogin = false;

  String userName = '';
  String userEmail = '';
  String userProfileImage = '';

  MyProfileViewModel({this.context, this.ulektzApis, this.apiHandler});

  getInitialData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      if
      (isShowProgress) setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      if (userLogin)
      {
        userProfileImage = await PreferenceHelper.getString(PreferenceConst.profileImage);
        userName = await PreferenceHelper.getString(PreferenceConst.userName);
        userEmail = await PreferenceHelper.getString(PreferenceConst.userEmail);
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getProfileData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      if (userLogin) {
        profileDetailModel = await ulektzApis.callMyProfileDetails(
            context, await ulektzApis.userId);
        await PreferenceHelper.setString(PreferenceConst.profileImage,
            profileDetailModel.profile.profileImage);
        await PreferenceHelper.setString(
            PreferenceConst.userEmail, profileDetailModel.profile.email);
        await PreferenceHelper.setInt(PreferenceConst.userProfileCompletion,
            profileDetailModel.profile.profileCompletion);
        showLog("profileViewModel :: ${profileDetailModel.profile.education}");
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  editPersonalProfileDetail(
      BuildContext context,
      String userName,
      String userCity,
      String country,
      String headline,
      String profileUrl) async {
    try {
      setState(ViewState.BUSY);
      profileUpdateStatus = await ulektzApis.callSetPersonalProfileDetails(
          context, userName, userCity, country, headline, profileUrl);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  editProfileSummary(BuildContext context, String summary) async {
    try {
      setState(ViewState.BUSY);
      profileUpdateStatus =
          await ulektzApis.callSetProfileSummary(context, summary);
      showLog("setProfileSummary :: $profileUpdateStatus");
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  editProfileSpecialisations(
      BuildContext context, String specialisations) async {
    try {
      setState(ViewState.BUSY);
      profileUpdateStatus = await ulektzApis.callSetProfileSpecialisations(
          context, specialisations);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<bool> addOrUpdateEducationDetail(
      BuildContext context,
      String degree,
      String branch,
      String grade,
      String score,
      String collegeName,
      String location,
      String fromYear,
      String toYear,
      String description,
      [String editId = '0']) async {
    setState(ViewState.BUSY);
    String statusMsg = await ulektzApis.callAddOrUpdateEducation(
        context,
        degree,
        branch,
        grade,
        score,
        collegeName,
        location,
        fromYear,
        toYear,
        description,
        editId);
    return _handleStatusMessage(editId, statusMsg);
  }

  addOrUpdateExperienceDetail(
      BuildContext context,
      String title,
      String companyName,
      String location,
      String fromMonth,
      String fromYear,
      String toMonth,
      String toYear,
      String typeWorking,
      String description,
      [String editId = '0']) async {
    setState(ViewState.BUSY);
    String statusMsg = await ulektzApis.callAddOrUpdateExperience(
        context,
        title,
        companyName,
        location,
        fromMonth,
        fromYear,
        toMonth,
        toYear,
        typeWorking,
        description,
        editId);
    return _handleStatusMessage(editId, statusMsg);
  }

  Future<bool> deleteEducation(BuildContext context, String id) async {
    var statusMsg = await ulektzApis.callDeleteProfileEducation(context, id);
    //if (statusMsg.toLowerCase() == "deleted successfully")
    if (statusMsg.contains("success")) {
      profileDetailModel.profile.education
          .removeWhere((element) => element.id == id);
      return true;
    } else
      return false;
  }

  Future<bool> deleteExperience(BuildContext context, String id) async {
    var statusMsg = await ulektzApis.callDeleteProfileExperience(context, id);
    //if (statusMsg.toLowerCase() == "deleted successfully")
    if (statusMsg.contains("success")) {
      profileDetailModel.profile.experience
          .removeWhere((element) => element.id == id);
      return true;
    } else
      return false;
  }

  bool _handleStatusMessage(String editId, String statusMsg) {
    if (editId == '0') {
      //if (statusMsg.toLowerCase() == 'added successfully')
      if (statusMsg.contains("success"))
        return true;
      else
        return false;
    } else {
      //if (statusMsg.toLowerCase() == 'updated successfully')
      if (statusMsg.contains("success"))
        return true;
      else
        return false;
    }
  }

  Future<bool> uploadUserProfile(
      BuildContext context, String imageBase64, String imageExtension) async {
    setState(ViewState.BUSY);
    var statusMessage = await ulektzApis.callSendUserProfileImages(context,
        imageData: imageBase64, imageExtension: imageExtension);
    setState(ViewState.IDLE);
    //if (statusMessage == 'updated successfully')
    if (statusMessage.contains("success")) {
      saveProfileData(context);
      return true;
    }
    return false;
  }

  Future<bool> callProfileImageUpload(
      BuildContext context, String mediaType, String whereFrom,
      {File file, String youtubeUrl = ''}) async {
    ApiHandler apiHandler = ApiHandler();
    var userId = await PreferenceHelper.getString(PreferenceConst.userId);

    var mapForProfile = {
      targetFuncKey: methodSaveUserImage,
      userIdKey: userId,
      mediaKey: youtubeUrl,
    };

    var mapForBanner = {
      targetFuncKey: methodSaveUserBanner,
      userIdKey: userId,
      mediaKey: youtubeUrl,
    };

    var result = await apiHandler.uploadImage(
        file,
        whereFrom.contains('isProfile') ? mapForProfile : mapForBanner,
        _setUploadProgress);
    showLog("PostNewContentViewModel :: postData() :: $result");
    uploadProgressValue = 0;
    setState(ViewState.IDLE);
    //FileUploadService.fileUpload(file: file, formData: map);
    showLog('StatusMessage${json.decode(result)['status_msg']}');
    if (json.decode(result)['status_msg'] == "User Image Saved" ||
        json.decode(result)['status_msg'] == "User Banner Image Saved") {
      saveProfileData(context);
      return true;
    } else {
      return false;
    }
  }

  _setUploadProgress(int sentBytes, int totalBytes) {
    try {
      double _progressValue =
          remap(sentBytes.toDouble(), 0, totalBytes.toDouble(), 0, 1);

      _progressValue = double.parse(_progressValue.toStringAsFixed(2));

      if (_progressValue != uploadProgressValue)
        uploadProgressValue = _progressValue;
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  double remap(double value, double originalMinValue, double originalMaxValue,
      double translatedMinValue, double translatedMaxValue) {
    if (originalMaxValue - originalMinValue == 0) return 0;

    return (value - originalMinValue) /
            (originalMaxValue - originalMinValue) *
            (translatedMaxValue - translatedMinValue) +
        translatedMinValue;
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
    try {
      await PreferenceHelper.setString(PreferenceConst.userEmail, email);
    } catch (e) {
      print(e);
    }
  }

  updateMobileNumberPreference(String mobileNumber) async {
    try {
      await PreferenceHelper.setString(
          PreferenceConst.userMobileNumber, mobileNumber);
    } catch (e) {
      print(e);
    }
  }

  saveProfileData(BuildContext context) async {
    try {
      ProfileModel profileViewModel = await ulektzApis.callMyProfileDetails(
          context, await ulektzApis.userId);
      profileDetailModel = profileViewModel;
      await PreferenceHelper.setString(PreferenceConst.profileImage,
          profileDetailModel.profile.profileImage);
      await PreferenceHelper.setString(
          PreferenceConst.userEmail, profileDetailModel.profile.email);
      await PreferenceHelper.setInt(PreferenceConst.userProfileCompletion,
          profileDetailModel.profile.profileCompletion);
    } catch (e) {
      print(e);
    }
  }
}
