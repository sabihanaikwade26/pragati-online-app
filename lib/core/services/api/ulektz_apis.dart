import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/Addresse_page/model/countryList_model.dart';
import 'package:ulektz/ui/Addresse_page/model/stateList_model.dart';
import 'package:ulektz/ui/account_settings/model/privacy_settings_model.dart';
import 'package:ulektz/ui/checkout/model/my_checkout_model.dart';
import 'package:ulektz/ui/home_books/model/ebook_model.dart';
import 'package:ulektz/ui/home_books/model/home_books_model.dart';
import 'package:ulektz/ui/home_books/model/important_questions_model.dart';
import 'package:ulektz/ui/home_books/model/lecture_notes_model.dart';
import 'package:ulektz/ui/home_books/model/new_release_model.dart';
import 'package:ulektz/ui/home_books/model/syllabus_model.dart';
import 'package:ulektz/ui/home_books/model/top_selling_model.dart';
import 'package:ulektz/ui/home_books/model/videos_model.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';
import 'package:ulektz/ui/home_search/model/search_ebooks_model.dart';
import 'package:ulektz/ui/login_and_register/model/forgot_password_model.dart';
import 'package:ulektz/ui/login_and_register/model/send_otp_model.dart';
import 'package:ulektz/ui/my_book/epub/model/api_model/epub_video_tag_response.dart';
import 'package:ulektz/ui/my_book/model/book_details_model.dart';
import 'package:ulektz/ui/my_book/model/get_my_book_model.dart';
import 'package:ulektz/ui/my_cart/model/my_cart_model.dart';
import 'package:ulektz/ui/my_orders/model/my_orders_detail_model.dart';
import 'package:ulektz/ui/my_orders/model/my_orders_model.dart';
import 'package:ulektz/ui/my_profile/model/get_profile_model.dart';
import 'package:ulektz/ui/payment/model/payment_model.dart';
import 'package:ulektz/ui/payment/model/payment_status_model.dart';
import 'package:ulektz/ui/profile_view/model/profile_model.dart';
import 'package:ulektz/wooComm_ApiHandler/Social_Login/wooSocial_Login_Model.dart';
import 'package:ulektz/wooComm_ApiHandler/relatted_Books/relatted_Book_Model.dart';
import '../../../ui/my_book/model/woocommMyLibraryModel.dart';
import '../../../wooComm_ApiHandler/woocomLogin/wooComloginModel.dart';
import '../../middleware.dart';
import '../shared_preference_helper.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/constants/api_key_const.dart';
import 'package:ulektz/core/constants/api_url_const.dart';
import 'package:ulektz/core/models/api_models/connections_detail_model.dart';

class UlektzApis {
  ApiHandler apiHandler;

  UlektzApis({this.apiHandler});

  Future<String> get userId async =>
      await PreferenceHelper.getString(PreferenceConst.userId);

  Future<String> get userEmail async =>
      await PreferenceHelper.getString(PreferenceConst.userEmail);

  Future<String> get userPassword async =>
      await PreferenceHelper.getString(PreferenceConst.userPassword);

  Future<String> get currentInstId async =>
      await PreferenceHelper.getString(PreferenceConst.currentUserInstId);

  Future<String> get token async =>
      await PreferenceHelper.getString(PreferenceConst.token);

  MiddleWare middleWare = MiddleWare();

  Future<Woocommloginmodel> callLogin(
      BuildContext context, String email, String password) async {
    var map = {
      userNameKey: email,
      passwordKey: password,
    };
    var result = await apiHandler.requestRestApi(context, map,
        nameSpace: pragatinamespace);
    return compute(woocommloginmodelFromJson, result);
  }

  Future<WooSocialloginModel> wooSocialLogin(
      {BuildContext context,
      String type,
      String socialId,
      String email,
      String name,
      String profileImage}) async {
    var map = {
      logintype: type,
      woosocialId: socialId,
      wooemail: email,
      wooname: name,
      wooprofileImage: profileImage,
    };
    var result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/social-login");
    return compute(wooSocialloginModelFromJson, result);
  }

  Future<RelattedBookModel> relattedBooks(
      {BuildContext context, String bookId, String perpage}) async {
    var map = {wooBookId: bookId, wooPerPage: perpage};
    var result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/related-books");
    return compute(relattedBookModelFromJson, result);
  }

  Future<ForgotPassword> forgetPassword(
      BuildContext context, String email) async {
    var map = {
      pragatiForget: email,
    };
    var result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/forget-password");
    return compute(forgotPasswordFromJson, result);
  }

  Future<List> getPurchasedBooks(BuildContext context) async {
    var map = {
      userIdKey: await userId,
    };
    var result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/purchashed-ebooks");
    List bookIds = json.decode(result)["data"]["book_ids"];
    print("bookIds $bookIds");
    return bookIds;
  }
  Future<String> callSetProfileSummary(
      BuildContext context, String summary) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: "summary",
      summaryKey: summary,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
  }

  Future<String> callSetPersonalProfileDetails(
      BuildContext context,
      String userName,
      String userCity,
      String country,
      String headline,
      String profileUrl) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: "profile_headline",
      nameKey: userName,
      headlineProfileKey: headline,
      cityProfileKey: userCity,
      countryProfileKey: country,
      profileUrlProfileKey: profileUrl,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // Add => "status_msg": "success"
  }

  Future<String> callSetProfileSpecialisations(
      BuildContext context, String specialisations) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: "specialisations",
      methodProfileSpecialisationUpdate: specialisations,
    };

    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // Add => "status_msg": "success"
  }

  Future<ProfileModel> callMyProfileDetails(
      BuildContext context, String userId) async {
    var map = {functionNameKey: methodMyprofile, userIdKey_Soap: userId};
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(profileModelFromJson, result);
  }

  Future<HomeBooksModel> callHomeBooks(
      BuildContext context, String userId) async {
    var map = {
      functionNameKey: methodBooksHomepage,
      userIdKey_Soap: userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(homeBooksModelFromJson, result);
  }

  Future<SendOtpModel> callUserRegister(BuildContext context,
      String mobileNumber, String email, String appSignature) async {
    var params = {
      countryCodeKey: '91',
      mobileKey: mobileNumber,
      emailKey: email,
      typeKey: 'signup',
      institutionIdKey: '17',
      confirmCodeKey: '',
      appSignatureKey: appSignature
    };
    String result =
        await apiHandler.requestSoapApi(context, methodSendOtpVersion5, params);
    return compute(sendOtpModelFromJson, result);
  }

  Future<SendOtpModel> callForgotPassword1(
      BuildContext context, String mobileNumber, String email) async {
    var params = {
      countryCodeKey: '91',
      mobileKey: mobileNumber,
      emailKey: email,
      typeKey: 'forgot',
      institutionIdKey: '17',
      //confirmCodeKey: ''
    };
    String result =
        await apiHandler.requestSoapApi(context, methodSendOtpVersion3, params);
    return compute(sendOtpModelFromJson, result);
  }

  Future<SendOtpModel> callSetPassword(BuildContext context, String name,
      String mobileNumber, String email, String otp, String password) async {
    var deviceDetails = await getDeviceDetails();
    var params = {
      emailKey: email,
      userNameKey: name,
      countryCodeKey: '91',
      mobileKey: mobileNumber,
      confirmCodeKey: '', // ref_code
      deviceIdKey: '${deviceDetails['deviceId']}',
      otpKey: otp,
      versionKey: 'Android',
      deviceTypeKey: 'Android',
      passwordKey: password,
      roleKey: '15'
    };
    String result =
        await apiHandler.requestSoapApi(context, methodPersonalSignUp, params);
    return compute(sendOtpModelFromJson, result);
  }

  Future<SendOtpModel> callSetNewPassword(BuildContext context,
      String inputType, String inputText, String password) async {
    var params = {
      valueKey: inputText,
      typeKey: inputType,
      passwordKey: password
    };
    String result = await apiHandler.requestSoapApi(
        context, methodForgotPasswordVersion2, params);
    return compute(sendOtpModelFromJson, result);
  }

  callAppConfig(BuildContext context) async {
    var result = await apiHandler.requestSoapApi(context, methodAppConfig, {},
        isForeground: false);
    CommonConst.awsPath =
        json.decode(result)["output"]["Result"]["awsBasePath"];
    await PreferenceHelper.setString(PreferenceConst.awsPath,
        json.decode(result)["output"]["Result"]["awsBasePath"]);
  }

  callUserConnectionDetail(BuildContext context) async {
    var map = {
      userIdKey_Soap:
          int.parse(await PreferenceHelper.getString(PreferenceConst.userId)),
      pageKey: "1",
      typeKey: "connectionDetail"
    };
    var responseInJson = await apiHandler
        .requestSoapApi(context, methodConnection, map, isForeground: false);
    var result = await compute(connectionDetailModelFromJson, responseInJson);
    PreferenceHelper.setString(
        PreferenceConst.connectedUserId, result.output.result.connectedUserId);
  }

  Future<String> callConnectRequest(
      [String receiverId, BuildContext context]) async {
    var map = {
      targetFuncKey: methodSendConnectionRequest,
      senderIdKey: await userId,
      receiverIdKey: receiverId,
      requestTypeKey: 'connect'
    };
    String result = await apiHandler.requestRestApi(context, map);
    return json
        .decode(result)['status_msg']; //Connection request sent Successfully
  }

  Future<String> callAcceptOrRejectConnectRequest(
      BuildContext context, String acceptId, int status) async {
    var map = {
      targetFuncKey: methodAcceptConnectRequest,
      userIdKey_Soap: await userId,
      acceptIdKey: acceptId,
      statusKey: '$status'
    };
    String result = await apiHandler.requestRestApi(context, map);
    return json.decode(result)['status_msg']; //Request Accepted Successfully
  }

  Future<String> callAddOrUpdateEducation(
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
      String editId) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: 'education',
      fromDateKey: fromYear,
      toDateKey: toYear,
      precentageKey: score,
      degreeKey: degree,
      universityKey: collegeName,
      streamKey: branch,
      percentageTypeKey: grade,
      locationKey: location,
      descriptionKey: description,
      idKey: editId
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // Add => "status_msg": "Added successfully"
    // Modify => "status_msg": "Updated successfully"
  }

  Future<String> callAddOrUpdateExperience(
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
    String editId,
  ) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: 'experience',
      titleKey: title,
      companyKey: companyName,
      locationKey: location,
      fromMonthKey: fromMonth,
      fromYearKey: fromYear,
      toMonthKey: toMonth,
      toYearKey: toYear,
      currentlyWorkingKey: typeWorking,
      descriptionKey: description,
      idKey: editId
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // Add => "status_msg": "Added successfully"
    // Modify => "status_msg": "Updated successfully"
  }

  Future<bool> callPublicProfileLike(
      BuildContext context, String publicUserId) async {
    var map = {
      targetFuncKey: methodLikeUserStatus,
      userIdKey_Soap: await userId,
      publicUserIdKey: publicUserId
    };
    var result = await apiHandler.requestRestApi(context, map);
    return json.decode(result)['like_status']; // "like_status": false
  }

  Future<String> callDeleteProfileEducation(
      BuildContext context, String id) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: deleteEducationTypeKey,
      idKey: id
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json
        .decode(result)['statusmsg']; // "status_msg": "Deleted successfully"
  }

  Future<String> callDeleteProfileExperience(
      BuildContext context, String id) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: deleteExperienceTypeKey,
      idKey: id
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json
        .decode(result)['statusmsg']; // "status_msg": "Deleted successfully"
  }

  Future<String> callChangePassword(
      BuildContext context, String oldPassword, String newPassword) async {
    var map = {
      functionNameKey: methodChangePassword,
      userIdKey_Soap: await userId,
      oldPasswordKey: oldPassword,
      newPasswordKey: newPassword
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Password changed successfully"
  }

  Future<String> callForgotPasswordAndSendOtp(BuildContext context,
      String emailOrMobileNumber, String appSignature) async {
    var map = {
      functionNameKey: methodForgotPasswordSendOtp,
      userNameKey: emailOrMobileNumber,
      appSignatureKey: appSignature
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // "statusmsg": "Otp Sent Successfully"
  }

  Future<String> callForgotPasswordVerifyOtp(
      BuildContext context, String userName, String otp) async {
    var map = {
      functionNameKey: methodForgotPasswordVerifyOtp,
      userNameKey: userName,
      otpKey: otp
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
  }

  Future<String> callResetPassword(BuildContext context, String userName,
      String password, String confirmPassword) async {
    var map = {
      functionNameKey: methodResetPassword,
      userNameKey: userName,
      passwordKey: password,
      confirmPasswordKey: confirmPassword
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Password changed successfully"
  }

  Future<String> callSendOtpForSignUp(BuildContext context, String email,
      String mobileNumber, String appSignature) async {
    var map = {
      functionNameKey: methodSignUpSendOtp,
      emailKey: email,
      mobileNumberKey: mobileNumber,
      appSignatureKey: appSignature
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Otp Sent Successfully"
  }

  Future<String> callVerifyOtpForSignUp(BuildContext context, String email,
      String mobileNumber, String otp) async {
    var map = {
      functionNameKey: methodSignUpVerifyOtp,
      emailKey: email,
      mobileNumberKey: mobileNumber,
      otpKey: otp
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Otp Sent Successfully"
  }

  Future<String> callSetPasswordForSignUp(BuildContext context, String name,
      String email, String mobileNumber, String password) async {
    var map = {
      functionNameKey: methodSignUp,
      nameKey: name,
      emailKey: email,
      mobileNumberKey: mobileNumber,
      passwordKey: password
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg":"User Added Successfully"
  }

  Future<String> callSavePrivacySetting(
      BuildContext context, String requestType, String value) async {
    var map = {
      functionNameKey: methodPrivacySetting,
      userIdKey_Soap: await userId,
      typeKey: 'save',
      requestType: value
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // "statusmsg": "Updated successfully"
  }

  callChangeEmailOrMobileNumberSendOtp(
      BuildContext context, String email, String mobileNumber) async {
    var map = email.isNotEmpty
        ? {
            functionNameKey: methodChangeEmailOrMobileNoOtp,
            userIdKey_Soap: await userId,
            emailKey: email
          }
        : {
            functionNameKey: methodChangeEmailOrMobileNoOtp,
            userIdKey_Soap: await userId,
            mobileNumberKey: mobileNumber
          };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // "statusmsg":"Otp Sent Successfully"
  }

  Future<String> callChangeEmailOrMobileNumberVerifyOtp(BuildContext context,
      String email, String mobileNumber, String otp) async {
    var map = email.isNotEmpty
        ? {
            targetFuncKey: methodUpdateLoginInfo,
            userIdKey_Soap: await userId,
            emailKey: email,
            otpKey: otp
          }
        : {
            targetFuncKey: methodUpdateLoginInfo,
            userIdKey_Soap: await userId,
            mobileNumberKey: mobileNumber,
            otpKey: otp
          };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg']; // "status_msg": "success"
  }

  Future<String> callCourseEnroll(
      BuildContext context, String courseId, String proctored) async {
    var map = {
      functionNameKey: methodCourseEnroll,
      userIdKey_Soap: await userId,
      courseIdKey: courseId,
      proctoredKey: proctored
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // "statusmsg": "success"
  }

  Future<String> callAddCourseToCart(
      BuildContext context, String skillId, String buyNow) async {
    var map = {
      functionNameKey: methodAddSkillCart,
      userIdKey_Soap: await userId,
      skillIdKey: skillId,
      contentTypeKey: '6',
      buyTypeKey: buyNow
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //  "statusmsg": "Added Successfully"
  }

  Future<String> callUpdateBookOrVideoWatchingStatus(BuildContext context,
      {String fileId,
      String courseId,
      String status,
      String runTime,
      String totalTime,
      String page,
      String totalPage,
      String uploadType,
      String proctored}) async {
    var map = {
      functionNameKey: methodUpdateVideoTimeStatus,
      userIdKey_Soap: await userId,
      //userIdKey_Soap: '192277',
      fileIdKey: fileId,
      courseIdKey: '$courseId',
      statusKey: status,
      runTimeKey: runTime,
      totalTimeKey: totalTime,
      pageKey: page,
      totalPageKey: totalPage,
      typeKey: uploadType,
      proctoredKey: proctored
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    showLog("UlektzApis :: callUpdateBookOrVideoWatchingStatus() :: $result");
    return json.decode(result)['statusmsg'];
    // "statusmsg": "success"
  }

  Future callSendUserImageDuringAssessmentTest(BuildContext context,
      {String courseId, String fileId, String imageData}) async {
    var jsonMap = {
      userIdKey: await userId,
      courseIdKey1: courseId,
      imageExtensionKey: 'png',
      imageTypeKey: 'image',
      fileIdKey1: fileId,
      imageDataKey: imageData
    };
    var map = {functionNameKey: methodSaveWebCam, "jsondata": jsonMap};
    var result = await ApiHandler()
        .requestRestApi(context, map, nameSpace: nameSpaceBook);
    //return compute(startCourseModelFromJson, result);
  }

  Future<String> callSendUserProfileForCertificate(BuildContext context,
      {String courseId,
      String fileId,
      String imageData,
      String imageExtension}) async {
    var jsonMap = {
      userIdKey: await userId,
      courseIdKey1: courseId,
      imageExtensionKey: imageExtension,
      imageTypeKey: 'image',
      imageDataKey: imageData,
      //fileIdKey1: fileId,
    };
    var map = {
      functionNameKey: methodUploadCertificatePhoto,
      userIdKey_Soap: await userId,
      "jsondata": jsonMap,
    };
    var result = await ApiHandler()
        .requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg":"success"
  }

  Future<String> callApplyJob(BuildContext context, int jobId) async {
    var map = {
      functionNameKey: methodApplyJob,
      userIdKey_Soap: await userId,
      jobIdKey: jobId.toString(),
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Job applied Successfully"
  }

  Future<String> callAddToMyEvents(BuildContext context, int eventId) async {
    var map = {
      functionNameKey: methodAddToMyEvents,
      userIdKey_Soap: await userId, //192277
      eventIdKey: eventId.toString()
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    //"statusmsg": "Added successfully"
  }

  Future<String> callRemoveFromCart(
      BuildContext context, String id, String cartType) async {
    var map = {
      functionNameKey: methodRemoveFromCart,
      userIdKey_Soap: await userId,
      bookIdKey: id,
      typeKey: cartType
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // "statusmsg": "Deleted successfully"
  }

  Future<PrivacySettingsModel> callPrivacySettings(BuildContext context) async {
    var map = {
      functionNameKey: methodPrivacySetting,
      userIdKey_Soap: await userId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(privacySettingsModelFromJson, result);
  }

  Future<BookDetailsModel> callBookDetail(
      BuildContext context, String bookId) async {
    var map = {
      functionNameKey: methodBookDetail,
      bookIdKey: bookId,
      userIdKey_Soap: await userId,
    };
    /*String result =
        await apiHandler.requestSoapApi(context, methodBookDetail, map);*/
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(bookDetailsModelFromJson, result);
  }

  Future<MyBookDetailModel> getMyBookDetails(
      BuildContext context, String searchText) async {
    var map = {
      functionNameKey: methodMyBook,
      userIdKey_Soap: "192277",
      instituteIdKey: "50",
      searchTextKey: searchText
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(myBookDetailModelFromJson, result);
  }

  Future<MyLibraryModel> getMyLibrarydetailWC(
      BuildContext context, String searchText) async {
    var map = {
      userIdKey: await userId,
      search_strKey: searchText,
      page_noKey: "",
      per_pageKey: ""
    };
    String result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/my-library");
    print("ressult $result");
    return compute(myLibraryModelFromJson, result);
  }

  Future<CountryListModel> getCountryList(BuildContext context) async {
    print('hlo');
   Map<String,dynamic> map = {};
    String result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/get-country-list",);
    print("ressultvalue $result");
    return compute(countryListModelFromJson, result);
  }

  Future<StateStateModel> getStateListData(BuildContext context,String countryCodeValue) async {
    print('value123');
    var map = {
      countryCode: countryCodeValue,
    };
    print('map value$map');
    String result = await apiHandler.requestRestApi(context, map,
        nameSpace: "$pragatinamespace/get-state-list");
    print("ressult $result");
    return compute(countryStateModelFromJson, result);
  }



  Future<MyCart> callMyCartDetails(
      BuildContext context, String isChecked) async {
    var map = {
      functionNameKey: methodMyCart,
      userIdKey_Soap: await userId,
      walletApplyStatusKey: isChecked,
    };
    try {
      String result = await apiHandler.requestRestApi(context, map,
          nameSpace: nameSpaceBook);
      return compute(myCartFromJson, result);
    } catch (e) {
      showLog("message::$e");
      return MyCart(output: null, statusmsg: "Error");
    }
  }

  Future<MyOrdersModel> callMyOrders(BuildContext context) async {
    var map = {
      functionNameKey: methodMyOrders,
      userIdKey_Soap: await userId,
    };
    try {
      var result = await apiHandler.requestRestApi(context, map,
          nameSpace: nameSpaceBook);
      return compute(myOrdersModelFromJson, result);
    } catch (e) {
      showLog("message::$e");
      return MyOrdersModel(result: null, statusmsg: "Error");
    }
  }

  Future<LectureNotesModel> callLectureNotes(
      BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'notes',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(lectureNotesModelFromJson, result);
  }

  Future<TopSellingModel> callTopSelling(
      BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'top_selling',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(topSellingModelFromJson, result);
  }

  Future<NewReleaseModel> callNewRelease(
      BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'new_arrival',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(newReleaseModelFromJson, result);
  }

  Future<SyllabusModel> callSyllabus(
      BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'syllabus',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(syllabusModelFromJson, result);
  }

  Future<EBookModel> callEBook(BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'eBook',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(eBookModelFromJson, result);
  }

  Future<ImportantQuestionsModel> callImportantQuestions(
      BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'important_questions',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(importantQuestionsModelFromJson, result);
  }

  Future<VideosModel> callVideos(BuildContext context, int currentPage) async {
    var map = {
      targetFuncKey: methodSearchContent,
      typeKey: 'videos',
      pageKey: '$currentPage',
      userIdKey_Soap: await userId,
      pubIdKey: middleWare.strPubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(videosModelFromJson, result);
  }

  Future<MyOrdersDetailModel> callMyOrderDetails(
      BuildContext context, String paymentId) async {
    var map = {
      functionNameKey: methodOrderDetails,
      paymentIdKey: paymentId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(myOrderDetailsModelFromJson, result);
  }

  Future<String> callSendUserProfileImages(BuildContext context,
      {String imageData, String imageExtension}) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: 'profile_image',
      imageExtensionKey: imageExtension,
      imageDataKey: imageData,
    };
    var result = await ApiHandler()
        .requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
  }

  Future<String> callApplyCoupon(BuildContext context, String couponCode,
      String bookId, String type, String pubId) async {
    var map = {
      functionNameKey: methodApplyCoupon,
      userIdKey_Soap: await userId,
      bookIdKey: bookId,
      codeKey: couponCode,
      typeKey: type,
      pubIdKey: pubId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg']; // "status_msg": "success"
  }

  Future<String> callRemoveCoupon(BuildContext context, String couponId) async {
    var map = {
      functionNameKey: methodRemoveCoupon,
      userIdKey_Soap: await userId,
      couponIdKey: couponId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg']; // "status_msg": "success"
  }

  Future<PaymentApiModel> getPayment(
      BuildContext context,
      String walletApplyStatus,
      String totalAmount,
      String walletAppiledAmt) async {
    var map = {
      functionNameKey: methodInitiateOrder,
      userIdKey_Soap: await userId,
      walletApplyStatusKey: walletApplyStatus,
      walletAppiledAmtKey: walletAppiledAmt,
      totalKey: totalAmount,
      paymentFromTypeKey: MiddleWare.APP_NAME,
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    showLog("UPDATE $result");
    return compute(paymentApiModelFromJson, result);
  }

  Future<PaymentStatusApiModel> getPaymentStatus(
      BuildContext context, String orderID) async {
    var map = {
      functionNameKey: methodPaymentStatus,
      orderIdKey: orderID,
    };
    String result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    showLog("payment status $result");
    return compute(paymentStatusFromJson, result);
  }

  Future<CheckoutApiModel> getWalletApplyStatusCheckoutDetails(
      BuildContext context, String isChecked) async {
    var map = {
      functionNameKey: methodMyCart,
      userIdKey_Soap: await userId,
      walletApplyStatusKey: isChecked,
    };
    try {
      String result = await apiHandler.requestRestApi(context, map,
          nameSpace: nameSpaceBook);
      return compute(checkoutModelFromJson, result);
    } catch (e) {
      showLog("message::$e");
      return CheckoutApiModel(output: null, statusmsg: "Error");
    }
  }

  Future<String> callAddToMyVideos(BuildContext context, String videoId) async {
    var map = {
      functionNameKey: methodAddToMyVideo,
      userIdKey_Soap: await userId,
      videoIdKey: videoId,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg']; // "status_msg": "success"
  }

  Future<String> callSetProfileImage(
      BuildContext context, String imageExtension, String imageData) async {
    var map = {
      functionNameKey: methodProfileUpdate,
      userIdKey_Soap: await userId,
      typeKey: profileImageTypeKey,
      imageExtensionKey: imageExtension,
      imageDataKey: imageData,
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
  }

  Future<String> callUpdateProfileDetail(
      BuildContext context,
      String firstName,
      String lastName,
      String mobileNumber,
      String emailAddress,
      String occupation,
      String working,
      String department,
      String experience,
      String address,
      String city,
      String password,
      String oldPassword,
      String aadharNo,
      String state,
      String genderValue,
      String languageValue,
      String currencyValue,
      String timeZoneValue,
      String countryValue,
      profileImage) async {
    var map = {
      functionNameKey: methodUpdateMyTnProfile,
      userIdKey_Soap: await userId,
      "firstname": firstName,
      "lastname": lastName,
      "email": emailAddress,
      "occupation": occupation,
      "aadhar_no": aadharNo,
      "mobile_no": mobileNumber,
      "gender": genderValue,
      "currency": currencyValue,
      "timezone": timeZoneValue,
      "country": countryValue,
      "language": languageValue,
      "currentwork": working,
      "password": password,
      "oldpassword": oldPassword,
      "imageExt": "jpg",
      "imageData": profileImage,
      "imageType": "image",
      "department": department,
      "experience": experience,
      "address": address,
      "city": city,
      "state": state,
      "adimageExt": "jpg",
      "adimageType": "image",
      "adimageData": '',
      "emimageExt": "jpg",
      "emimageType": "image",
      "emimageData": '',
      "edimageExt": "jpg",
      "edimageType": "image",
      "edimageData": '',
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusMsg'];
  }

  Future<String> callSetRegistrationDetail(
    BuildContext context,
    String firstName,
    String lastName,
    String mobileNumber,
    String emailAddress,
    String occupation,
    String working,
    String department,
    String experience,
    String address,
    String city,
    String state,
    profileImage,
  ) async {
    var map = {
      functionNameKey: methodUpdateMyTnProfile,
      userIdKey_Soap: await userId,
      "firstname": firstName,
      "lastname": lastName,
      "email": emailAddress,
      "occupation": occupation,
      "aadhar_no": "",
      "mobile_no": mobileNumber,
      "gender": "",
      "currency": "",
      "timezone": "",
      "country": "",
      "language": "",
      "currentwork": working,
      "password": "",
      "oldpassword": "",
      "imageExt": "jpg",
      "imageData": profileImage,
      "imageType": "image",
      "department": department,
      "experience": experience,
      "address": address,
      "city": city,
      "state": state,
      "adimageExt": "jpg",
      "adimageType": "image",
      "adimageData": '',
      "emimageExt": "jpg",
      "emimageType": "image",
      "emimageData": '',
      "edimageExt": "jpg",
      "edimageType": "image",
      "edimageData": '',
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusMsg'];
  }

  Future<ProfileDetailModel> callProfileDetail(BuildContext context) async {
    var map = {
      functionNameKey: methodMySkillProfile,
      userIdKey_Soap: await userId,
    };
    try {
      String result = await apiHandler.requestRestApi(context, map,
          nameSpace: nameSpaceBook);
      return compute(profileDetailModelFromJson, result);
    } catch (e) {
      showLog("message::$e");
      return ProfileDetailModel(
          userInfo: null,
          languages: null,
          countries: null,
          currencies: null,
          timezones: null,
          statusmsg: 'Error');
    }
  }

  Future<String> updateMySkillProfile(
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
      String imageExtension,
      String profileImage) async {
    var map = {
      functionNameKey: methodUpdateMySkillProfile,
      userIdKey_Soap: await userId,
      profileFirstNameKey: firstName,
      profileLastNameKey: lastName,
      emailProfileKey: emailAddress,
      mobileNumberKey: mobileNumber,
      profileGenderKey: genderValue,
      profileCurrencyKey: currencyValue,
      profileTimezoneKey: timeZoneValue,
      profileCountryKey: countryValue,
      profileLanguageKey: languageValue,
      profileOldPasswordKey: oldPassword,
      profilePasswordKey: password,
      imageExtensionKey: imageExtension,
      imageDataKey: profileImage,
      imageTypeKey: profileImageUpdateKey,
    };
    showLog("MAAAAPPP$map");
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusMsg'];
    // => "statusMsg": "update Success"
    // => {"statusMsg":"error","passworderror":"old password mismatch"}
    // {"functionName":"updateMySkillProfile","userId":"192277","firstname":"Test","lastname":"ulektz","email":"ulektztester1@gmail.com","mobile_no":"7200540840","gender":"Female","currency":"Indian Rupee","timezone":"(GMT+05:30) Chennai ","country":"India","language":"Tamil","oldpassword":"12345","password":"123456","imageExt":"","imageData":"","imageType":"image"}
  }

  Future<String> callAddBookToCart(BuildContext context, String bookId) async {
    var map = {
      functionNameKey: methodAddToCart,
      userIdKey_Soap: await userId,
      bookIdKey: bookId
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
  }

  Future<SearchEbooksModel> callSearchEbooks(String query, int currentPage,
      {BuildContext context}) async {
    try {
      var result = await apiHandler.requestRestApi(context, {},
          methodType: MethodType.GET,
          nameSpace:
              'http://ulektz.com:8983/solr/ulektzbooks/select?q=$query&wt=json&rows=15&start=${currentPage * 15}');
      return compute(searchEbooksModelFromJson, result);
    } catch (e) {
      showLog("message::$e");
      return SearchEbooksModel(
          responseHeader: null, response: null, statusmsg: "Error");
    }
  }

  Future<BooksKeysModel> callBookSearchKeysInfo(BuildContext context) async {
    var map = {
      functionNameKey: methodBookSearchKeysInfo,
    };
    var result = await ApiHandler()
        .requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(booksKeysModelFromJson, result);
  }

  Future<EpubVideoTagResponse> callEpubVideoTagDetails(
      BuildContext context, String contentId) async {
    var map = {
      functionNameKey: methodReaderVideoTag,
      epubContentIdKey: contentId
    };
    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return compute(epubVideoTagResponseFromJson, result);
  }

  Future<String> updatePaymentField(BuildContext context, String emailAddress,
      String mobileNumber, String state) async {
    var map = {
      functionNameKey: methodUpdatePaymentMandateInfo,
      userIdKey_Soap: await userId,
      emailKey: emailAddress,
      mobileNumberKey: mobileNumber,
      stateKey: state,
    };
    showLog("UPDATE$map");

    var result =
        await apiHandler.requestRestApi(context, map, nameSpace: nameSpaceBook);
    return json.decode(result)['statusmsg'];
    // => {"statusmsg":"Details updated successfully"}
  }
}
