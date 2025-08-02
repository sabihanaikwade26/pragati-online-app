import 'package:flutter/material.dart';
//import 'package:social_login_3/social_login_3.dart';
import 'package:ulektz/core/common_providers/connectivity_service.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/login_and_register/model/login_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';
import 'package:woocommerce/utilities/local_db.dart';

import '../../../wooComm_ApiHandler/woocomLogin/wooComloginModel.dart';

class LoginViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ConnectivityService connectivityService;
  wooComApiHandler wooComApihandler=wooComApiHandler();
  MiddleWare middleWare = MiddleWare();
  WooCustomer customer = WooCustomer();
  LocalDatabaseService _localDbService = LocalDatabaseService();
  LoginViewModel({this.ulektzApis});

  showNetworkStatus(BuildContext context1) {
    try {
      connectivityService =
          ConnectivityService(context: context1, isCurrent: true);
      connectivityService.connectionStatusController.stream
          .listen((event) async {});
    } catch (e) {
      print(e);
    }
  }

  Future<bool> login(
      BuildContext context, String email, String password) async {
    setState(ViewState.BUSY);
    var result =
    await ulektzApis.callLogin(context, email, password);
    if (result.userData != null) {
      UserData userInfo = result.userData;
      //Institution institutions = result.institution[0];
      await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
      await PreferenceHelper.setString(
          PreferenceConst.userId, middleWare.validString(userInfo.id.toString()));
      await PreferenceHelper.setString(
          PreferenceConst.userName, middleWare.validString(userInfo.name));
      // await PreferenceHelper.setString(
      //     PreferenceConst.professionalTitle, middleWare.validString(""));
      // await PreferenceHelper.setString(PreferenceConst.profileImage,
      //     middleWare.validString(userInfo.profileImage));
      // await PreferenceHelper.setString(
      //     PreferenceConst.token, middleWare.validString(""));
      await PreferenceHelper.setString(
          PreferenceConst.userEmail, middleWare.validString(userInfo.email));
      // await PreferenceHelper.setString(PreferenceConst.userMobileNumber,
      //     middleWare.validString(userInfo.mobileNo));
      // await PreferenceHelper.setString(
      //     PreferenceConst.userColorCode, middleWare.validString(""));
      // await PreferenceHelper.setString(PreferenceConst.currentUserInstId,
      //     middleWare.validString(institutions.id));
      await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, true);
      setState(ViewState.IDLE);
      return true;
    } else {
      setState(ViewState.IDLE);
      showSnackBar(context, content: Text(result.message));
      return false;
    }
  }



  Future<bool> woosocialLogin({
    BuildContext context,
    String wooType,
    String wooSocialId,
    String wooEmail,
    String wooName,
    String wooProfileImage,

  }) async {
    try{
      //setState(ViewState.BUSY);
      var result=  await ulektzApis.wooSocialLogin(context: context,type:wooType,
          socialId:wooSocialId,email:wooEmail,name:wooName,
          profileImage:wooProfileImage);
      print('image$wooProfileImage');
     print('token${result.data.token}');
      if(result.message=="Success"){
        _localDbService.updateSecurityToken(result.data.token);
        var userid= await wooComApihandler.wooCommerce.fetchLoggedInUserId();
        print('profile url1${customer.avatarUrl}');
        customer= await wooComApihandler.wooCommerce.getCustomerById(id: userid);
     // await wooComApihandler.wooCommerce.updateCustomer(id: userid,data: {
     //   "avatar_url" : wooProfileImage
     // });
        print('profile url2${customer.avatarUrl}');

        if (userid != null) {
          String sToken = await _localDbService.getSecurityToken();
          await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
          await PreferenceHelper.setString(
              PreferenceConst.userId, middleWare.validString(userid.toString()));
          await PreferenceHelper.setString(
              PreferenceConst.token, middleWare.validString(sToken));
          await PreferenceHelper.setString(
              PreferenceConst.userName, middleWare.validString(customer.firstName));
          await PreferenceHelper.setString( 
              PreferenceConst.userEmail, middleWare.validString(customer.email));
          await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, true);
          print("token $sToken");
         // setState(ViewState.IDLE);
          return true;
      }else{
        //  setState(ViewState.IDLE);
          showSnackBar(context, content: Text('user not found'));
          return false;
        }

      }else{
        setState(ViewState.IDLE);
        showSnackBar(context, content: Text(result.message));
        return false;
      }

    } catch(e){
     // setState(ViewState.IDLE);
      showSnackBar(context, content: Text('Invalid username and password'));
      return false;
    }


    // if (response is String){
    //   int id = await wooComApihandler.wooCommerce.fetchLoggedInUserId();
    //   customer = await wooComApihandler.wooCommerce.getCustomerById(id: id);
    // }
    // var userid= await  wooComApihandler.wooCommerce.fetchLoggedInUserId();
   // print('email${userid}');

  }

  Future<bool> userLogin(BuildContext context,String username, String password)async  {
    try{
      setState(ViewState.BUSY);
      WooCustomer login = await wooComApihandler.wooCommerce.loginCustomer(
          username: username, password: password);
      print('login responce $login');
      if (login.id != null) {
        String sToken = await _localDbService.getSecurityToken();
        await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
        await PreferenceHelper.setString(
            PreferenceConst.userId, middleWare.validString(login.id.toString()));
        await PreferenceHelper.setString(
            PreferenceConst.token, middleWare.validString(sToken));
        await PreferenceHelper.setString(
            PreferenceConst.userName, middleWare.validString(login.firstName));
        await PreferenceHelper.setString(
            PreferenceConst.userEmail, middleWare.validString(login.email));
        await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, true);
        var response =
        (await ulektzApis.getPurchasedBooks(context));
        if(response.length>0){
          await PreferenceHelper.setString(
              PreferenceConst.purchasedBooks,
              middleWare.validString(response.toString()));
        }
        //print("token $sToken");
        setState(ViewState.IDLE);
        return true;
      }

    }catch(e){
      setState(ViewState.IDLE);
      showSnackBar(context, content: Text('Invalid username and password'));
      return false;
      //print("exception $e");
    }

    //   try{
    //     setState(ViewState.BUSY);
    //    await wooComApihandler.userLogin(context, username, password);
    //     print('login responce $login');
    //     setState(ViewState.IDLE);
    // return true;
    //
    //   }catch(e){
    //     setState(ViewState.IDLE);
    //     showSnackBar(context, content: Text('Invalid username and password'));
    //     return false;
    //     //print("exception $e");
    //   }



    //  bool isLoggedIn = await wooCommerce.isCustomerLoggedIn();
    //  print("isLoggedIn $isLoggedIn");

// List<WooCustomer> cutomerList = await wooCommerce.getCustomers(perPage: 10);
//print('cutomerce list$cutomerList');
    //   List<WooCartItem> location = await wooCommerce.getMyCartItems();
    //  print('WooShippingMethod $location');

    //  // await wooCommerce.logUserOut();
    //   bool isLoggedInafter = await wooCommerce.isCustomerLoggedIn();
    //   print("isLoggedIn $isLoggedInafter");

    // final customer =
    //     await wooCommerce.loginCustomer(username: "vijay", password: "12345");
    // print("user login ${customer}");
  }


}
