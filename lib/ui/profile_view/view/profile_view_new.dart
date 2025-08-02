import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/profile_view/model/profile_model.dart';
import 'package:ulektz/ui/profile_view/view/profile_update_view_new.dart';
import 'package:ulektz/ui/profile_view/view_model/profile_view_model.dart';
import 'package:ulektz/widgets/bottomSheet.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/container_transition.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';

import '../../../core/constants/shared_preference_const.dart';
import '../../../core/services/database/db_helper.dart';
import '../../../core/services/shared_preference_helper.dart';
import '../../../core/services/storage/storage_utils.dart';

class ProfileViewNew extends StatefulWidget {
  final bool isBackArrow;
  final CustomerDetailArguments arguments;

  ProfileViewNew({this.arguments, this.isBackArrow});
  @override
  ProfileViewState createState() => ProfileViewState();
}

const avatarSize = 80.0;
const minAvatarSize = 40.0;
const extraSpace = 70.0;
bool userLogin = false;
class ProfileViewState extends State<ProfileViewNew> {
  final _formkey = GlobalKey<FormState>();

  List<String> _genderDropDownOptionsList = ['Male', 'Female', 'Transgender'];
  MiddleWare middleWare = MiddleWare();
  final backgroundColor = Color(0xFF191719);

  bool mAllowEditForUser = false;
  var _firstNameTextEditingController = TextEditingController();
  var _userNameTextEditingController = TextEditingController();
  var _lastNameTextEditingController = TextEditingController();
  var _mobileTextEditingController = TextEditingController();
  var _emailTextEditingController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _passwordTextController1 = TextEditingController();

  var _passwordTextController2 = TextEditingController();

  //ProfileDetailViewModel model;
  bool passwordVisible = false;
  bool confirmPasswordVisible = false;
  bool passwordVisible1 = false;
  bool confirmPasswordVisible1 = false;
  bool passwordVisible2 = false;
  bool confirmPasswordVisible2 = false;
  var result;
  var username;

  var _validationKey;
  var userid = "";
  var profileavatar;
  String userName = "",
      userEmail = "",
      userLastName = "",
      userMobile = "",
      userPassword = "",
      userFirstName = "";

  wooComApiHandler WooComApiHandler = wooComApiHandler();
  WooCustomer customer = WooCustomer();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
          backgroundColor: Colors.white,
          body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
              model: wooComApiHandler(),
              onModelReady: (model) async {
                var response = await model.getcustomerbyid();
                userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
                setState(() {
                  customer = response;
                  userEmail = customer.email;
                  userName = customer.username;
                  profileavatar = customer.avatarUrl;
                  _emailTextEditingController.text = customer.email;
                  _firstNameTextEditingController.text = customer.firstName;
                  _lastNameTextEditingController.text = customer.lastName;
                  _mobileTextEditingController.text = customer.billing.phone;
                  _passwordTextController.text = customer.password;
                });
                return true;
              },
              builder: (context, model, child) {
                WooComApiHandler = model;
                return Container(
                    color: Theme.of(context).backgroundColor,
                    child: model.state == ViewState.BUSY
                        //&& customer.billing.phone != null
                        ? Container(
                            child: Center(
                              child:  showShimmerLoader(),
                            ),
                          )
                        : Container(
                            color: Colors.white,
                            //Theme.of(context).dividerColor,
                            child: model.state == ViewState.IDLE
                                ? customer != null
                                    ? Stack(
                                        children: [BodyModel(customer)],
                                      )
                                    : showShimmerLoader()
                                : Center(
                                    child: Center(
                                        child: showShimmerLoader())),
                          ));
              })),
    );
  }

  BodyModel(WooCustomer model) {
    return Container(
        color: Theme.of(context).backgroundColor,
        child:
            /*model.state == ViewState.BUSY
                        ? Container(
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : model.profileModel != null
                            ? model.profileModel.statusmsg != null
                                ? Center(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 26.0),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Image.asset(
                                            'assets/images/server_error.png',
                                            width: 163,
                                            height: 163,
                                          ),
                                          Text(
                                            "Something went wrong...please try after some time",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: 18.6,
                                                fontWeight: FontWeight.w400,
                                                color: Colors.black
                                                    .withOpacity(0.45)),
                                          )
                                        ],
                                      ),
                                    ),
                                  )
                                :*/
            Material(
          color: Colors.white,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverPersistentHeader(
                  delegate: MyHeaderDelegate(
                      kToolbarHeight + avatarSize + extraSpace + 35,
                      userName,
                      userEmail,
                      profileavatar,
                      widget.isBackArrow),
                  pinned: true,
                ),
              ];
            },
            body: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverList(
                        delegate: SliverChildListDelegate(
                          <Widget>[
                            Container(
                              child: Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(60.0),
                                          topRight: Radius.circular(60.0))),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        top: 10.0, bottom: 20.0),
                                    child: Center(
                                      child: Form(
                                        key: _formkey,
                                        child: Container(
                                          color:
                                              Theme.of(context).backgroundColor,
                                          child: SingleChildScrollView(
                                            child: Column(
                                              children: <Widget>[
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 15,
                                                          right: 15,
                                                          top: 15,
                                                          bottom: 0),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: <Widget>[
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8),
                                                        child: Text(
                                                            "First Name *",
                                                            style: TextStyle(
                                                                fontSize: 14.0,
                                                                color: primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                      ),
                                                      Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  bottom: 24),
                                                          child: TextFormField(
                                                            enabled: true,
                                                            controller:
                                                                _firstNameTextEditingController,
                                                            decoration: CustomAppTheme
                                                                .textProfileFieldDecoration(
                                                                    context,
                                                                    "Enter First Name"),
                                                            validator:
                                                                (String value) {
                                                              if (value
                                                                  .toString()
                                                                  .trim()
                                                                  .isEmpty) {
                                                                return "please enter a first name";
                                                              } else {
                                                                return null;
                                                              }
                                                            },
                                                            keyboardType:
                                                                TextInputType
                                                                    .name,
                                                          )),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8),
                                                        child: GestureDetector(
                                                          onTap: () {},
                                                          child: Text(
                                                              "Last Name *",
                                                              style: TextStyle(
                                                                  fontSize:
                                                                      14.0,
                                                                  color:
                                                                      primary,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500)),
                                                        ),
                                                      ),
                                                      Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  bottom: 24),
                                                          child: AbsorbPointer(
                                                            absorbing:
                                                                mAllowEditForUser,
                                                            child:
                                                                TextFormField(
                                                              enabled: true,
                                                              controller:
                                                                  _lastNameTextEditingController,
                                                              decoration: CustomAppTheme
                                                                  .textProfileFieldDecoration(
                                                                      context,
                                                                      "Enter Last Name"),
                                                              validator:
                                                                  (value) {
                                                                if (value
                                                                    .isEmpty) {
                                                                  return 'Please enter the last name';
                                                                }
                                                                return null;
                                                              },
                                                              keyboardType:
                                                                  TextInputType
                                                                      .name,
                                                            ),
                                                          )),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8),
                                                        child: Text(
                                                            "Mobile Number *",
                                                            style: TextStyle(
                                                                fontSize: 14.0,
                                                                color: primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                      ),
                                                      Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  bottom: 24),
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {},
                                                            child:
                                                                TextFormField(
                                                              enabled: true,
                                                              controller:
                                                                  _mobileTextEditingController,
                                                              inputFormatters: [
                                                                new LengthLimitingTextInputFormatter(
                                                                    10)
                                                              ],
                                                              validator:
                                                                  (value) {
                                                                if (value
                                                                    .isEmpty) {
                                                                  return 'Please enter the Mobile Number';
                                                                }
                                                                return null;
                                                              },
                                                              keyboardType:
                                                                  TextInputType
                                                                      .phone,
                                                              decoration: CustomAppTheme
                                                                  .textProfileFieldDecoration(
                                                                      context,
                                                                      'Enter Mobile Number'),
                                                            ),
                                                          )),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8),
                                                        child: Text(
                                                            "Email Address *",
                                                            style: TextStyle(
                                                                fontSize: 14.0,
                                                                color: primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                      ),
                                                      Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  bottom: 24),
                                                          child: AbsorbPointer(
                                                            // absorbing:
                                                            //     mAllowEditForUser,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () {},
                                                              child:
                                                                  TextFormField(
                                                                enabled: true,
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                        context,
                                                                        'Enter Email Address'),
                                                                controller:
                                                                    _emailTextEditingController,
                                                                validator:
                                                                    (value) {
                                                                  if (value
                                                                      .isEmpty) {
                                                                    return 'Please enter the email';
                                                                  }
                                                                  return null;
                                                                },
                                                                keyboardType:
                                                                    TextInputType
                                                                        .emailAddress,
                                                              ),
                                                            ),
                                                          )),
                                                      /*Padding(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        bottom:
                                                                            8),
                                                                    child: Text(
                                                                        "Gender",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                14.0,
                                                                            color:
                                                                                primary,
                                                                            fontWeight:
                                                                                FontWeight.w500)),
                                                                  ),
                                                                  Padding(
                                                                      padding: EdgeInsets.only(
                                                                          bottom:
                                                                              24),
                                                                      child:
                                                                          AbsorbPointer(
                                                                        absorbing:
                                                                            mAllowEditForUser,
                                                                        child: DropdownButtonFormField<String>(
                                                                          //value: model.genderInfo,


                                                                          decoration:
                                                                              CustomAppTheme.textProfileFieldDecoration(context, "Select Gender").copyWith(floatingLabelBehavior: FloatingLabelBehavior.never),
                                                                          items:
                                                                              _genderDropDownOptionsList.map((genderType) {
                                                                            return DropdownMenuItem(

                                                                              value: genderType.toString().trim(),
                                                                              child: Opacity(
                                                                                opacity: 0.8,
                                                                                child: Text(
                                                                                  genderType.toString().trim(),
                                                                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                                ),
                                                                              ),
                                                                            );
                                                                          }).toList(),
                                                                          validator:
                                                                              (value) {
                                                                            if (value.isEmpty) {
                                                                              return 'Please fill this field';
                                                                            }

                                                                            return null;
                                                                          },
                                                                          onChanged:null
                                                                              // (value) {
                                                                              //
                                                                              // },
                                                                        ),
                                                                      )),
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        bottom:
                                                                            8),
                                                                    child: Text(
                                                                        "Language",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                14.0,
                                                                            color:
                                                                                primary,
                                                                            fontWeight:
                                                                                FontWeight.w500)),
                                                                  ),
                                                                  Padding(
                                                                      padding: EdgeInsets.only(
                                                                          bottom:
                                                                              24),
                                                                      child:
                                                                          AbsorbPointer(
                                                                        absorbing:
                                                                            mAllowEditForUser,
                                                                        child: DropdownButtonFormField<
                                                                            String>(
                                                                          decoration:
                                                                              CustomAppTheme.textProfileFieldDecoration(context, "Select Language").copyWith(floatingLabelBehavior: FloatingLabelBehavior.never),
                                                                          // value: model.languageInfo,
                                                                          // items: model.profileModel.languages
                                                                          //     .map(
                                                                          //       (e) => DropdownMenuItem(
                                                                          //         value: e.name.toString().trim().toLowerCase(),
                                                                          //         child: Opacity(
                                                                          //           opacity: 0.8,
                                                                          //           child: Text(
                                                                          //             e.name.toString().trim(),
                                                                          //             maxLines: 1,
                                                                          //             overflow: TextOverflow.ellipsis,
                                                                          //             style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                          //           ),
                                                                          //         ),
                                                                          //       ),
                                                                          //     )
                                                                          //     .toList(),
                                                                          validator:
                                                                              (value) {
                                                                            if (value.isEmpty) {
                                                                              return 'Please fill this field';
                                                                            }

                                                                            return null;
                                                                          },
                                                                          onChanged:
                                                                              (value) {},
                                                                        ),
                                                                      )),
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        bottom:
                                                                            8),
                                                                    child: Text(
                                                                        "Currency",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                14.0,
                                                                            color:
                                                                                primary,
                                                                            fontWeight:
                                                                                FontWeight.w500)),
                                                                  ),
                                                                  Padding(
                                                                      padding: EdgeInsets.only(
                                                                          bottom:
                                                                              24),
                                                                      child:
                                                                          AbsorbPointer(
                                                                        absorbing:
                                                                            mAllowEditForUser,
                                                                        child: DropdownButtonFormField<
                                                                            String>(
                                                                          decoration:
                                                                              CustomAppTheme.textProfileFieldDecoration(context, "Select Currency").copyWith(
                                                                            floatingLabelBehavior:
                                                                                FloatingLabelBehavior.never,
                                                                          ),
                                                                          */
                                                      /*value: model.currencyIfo,
                                                                                        items: model.profileModel.currencies
                                                                                            .map(
                                                                                              (e) => DropdownMenuItem(
                                                                                                value: e.name.toString().trim().toLowerCase(),
                                                                                                child: Opacity(
                                                                                                  opacity: 0.8,
                                                                                                  child: Container(
                                                                                                    width: CustomAppTheme.fullWidth(context) * 0.75,
                                                                                                    child: Text(
                                                                                                      e.name.toString().trim(),
                                                                                                      maxLines: 1,
                                                                                                      overflow: TextOverflow.ellipsis,
                                                                                                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            )
                                                                                            .toList(),*/
                                                      /*
                                                                          onChanged:
                                                                              (value) {},
                                                                        ),
                                                                      )),
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        bottom:
                                                                            8),
                                                                    child: Text(
                                                                        "Time Zone",
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                14.0,
                                                                            color:
                                                                                primary,
                                                                            fontWeight:
                                                                                FontWeight.w500)),
                                                                  ),
                                                                  Padding(
                                                                      padding: EdgeInsets.only(
                                                                          bottom:
                                                                              24),
                                                                      child:
                                                                          Container(
                                                                        width: double
                                                                            .infinity,
                                                                        child:
                                                                            AbsorbPointer(
                                                                          absorbing:
                                                                              mAllowEditForUser,
                                                                          child:
                                                                              DropdownButtonFormField<String>(
                                                                            decoration:
                                                                                CustomAppTheme.textProfileFieldDecoration(context, "Select Time Zone").copyWith(
                                                                              floatingLabelBehavior: FloatingLabelBehavior.never,
                                                                            ),
                                                                            */
                                                      /* value: model.timeZoneInfo,
                                                                                          items: model.profileModel.timezones
                                                                                              .map(
                                                                                                (e) => DropdownMenuItem(
                                                                                                  value: e.id.toString().trim().toLowerCase(),
                                                                                                  child: Opacity(
                                                                                                    opacity: 0.8,
                                                                                                    child: Container(
                                                                                                      width: CustomAppTheme.fullWidth(context) * 0.75,
                                                                                                      child: Text(
                                                                                                        e.name.toString().trim(),
                                                                                                        maxLines: 1,
                                                                                                        overflow: TextOverflow.ellipsis,
                                                                                                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              )
                                                                                              .toList(),*/
                                                      /*
                                                                            onChanged:
                                                                                (value) {},
                                                                          ),
                                                                        ),
                                                                      )),*/

                                                      ///changes country

                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8.0),
                                                        child: Text(
                                                            "New Password",
                                                            style: TextStyle(
                                                                fontSize: 14.0,
                                                                color: primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                bottom: 8),
                                                        child: AbsorbPointer(
                                                          absorbing:
                                                              mAllowEditForUser,
                                                          child: TextFormField(
                                                            enabled: true,
                                                            keyboardType:
                                                                TextInputType
                                                                    .text,
                                                            controller:
                                                                _passwordTextController1,
                                                            obscureText:
                                                                !passwordVisible1,
                                                            decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                        context,
                                                                        'Enter New Password')
                                                                .copyWith(
                                                              suffixIcon:
                                                                  IconButton(
                                                                color:
                                                                    Colors.grey,
                                                                icon: Icon(
                                                                  passwordVisible1
                                                                      ? Icons
                                                                          .visibility
                                                                      : Icons
                                                                          .visibility_off,
                                                                ),
                                                                onPressed: () {
                                                                  setState(() {
                                                                    passwordVisible1 =
                                                                        !passwordVisible1;
                                                                  });
                                                                },
                                                              ),
                                                            ),
                                                            // validator:
                                                            //     (String value) {
                                                            //   if (value
                                                            //       .toString()
                                                            //       .trim()
                                                            //       .isEmpty) {
                                                            //     return "Please enter a New password";
                                                            //   }
                                                            //   if (value !=
                                                            //       _passwordTextController2
                                                            //           .text) {
                                                            //     return "Must match both password";
                                                            //   }
                                                            //   return null;
                                                            // },
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(height: 20.0),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                bottom: 8.0),
                                                        child: Text(
                                                            "Confirm New Password",
                                                            style: TextStyle(
                                                                fontSize: 14.0,
                                                                color: primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                bottom: 8),
                                                        child: AbsorbPointer(
                                                          absorbing:
                                                              mAllowEditForUser,
                                                          child: TextFormField(
                                                            enabled: true,
                                                            keyboardType:
                                                                TextInputType
                                                                    .text,
                                                            controller:
                                                                _passwordTextController2,
                                                            obscureText:
                                                                !passwordVisible2,
                                                            decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                        context,
                                                                        'Confirm New Password')
                                                                .copyWith(
                                                              suffixIcon:
                                                                  IconButton(
                                                                color:
                                                                    Colors.grey,
                                                                icon: Icon(
                                                                  passwordVisible2
                                                                      ? Icons
                                                                          .visibility
                                                                      : Icons
                                                                          .visibility_off,
                                                                ),
                                                                onPressed: () {
                                                                  setState(() {
                                                                    passwordVisible2 =
                                                                        !passwordVisible2;
                                                                  });
                                                                },
                                                              ),
                                                            ),
                                                            // validator:
                                                            //     (String value) {
                                                            //   if (value
                                                            //       .toString()
                                                            //       .trim()
                                                            //       .isEmpty) {
                                                            //     return "Please enter a Confirm New password";
                                                            //   }
                                                            //   if (value !=
                                                            //       _passwordTextController1
                                                            //           .text) {
                                                            //     return "Must match both password";
                                                            //   }
                                                            //   return null;
                                                            // },
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )),
                            ),

                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                color: Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(
                                              color: Colors.orange, width: 1),
                                          shape: BoxShape.rectangle),
                                      child: RaisedButton(
                                        onPressed: () async {
                                          if (_formkey.currentState
                                              .validate()) {
                                            customer = await WooComApiHandler
                                                .updateCustomer(
                                                    context,
                                                    _firstNameTextEditingController
                                                        .text,
                                                    _lastNameTextEditingController
                                                        .text,
                                                    _emailTextEditingController
                                                        .text,
                                                    _mobileTextEditingController
                                                        .text,
                                                    _passwordTextController1
                                                        .text);
                                            if (customer != null) {
                                              showSnackBar(context,
                                                  content: Text(
                                                      "Profile Update Sucessfully"));
                                              // Navigator.pushReplacementNamed(context, RoutePaths.Login);
                                            } else {
                                              showSnackBar(context,
                                                  content:
                                                      Text("User not found"));
                                            }
                                          }
                                        },
                                        color: buttoncolor,
                                        padding: EdgeInsets.symmetric(
                                            vertical: 15, horizontal: 30),
                                        child: Text("Confirm",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white)),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                         

                            // Row(
                            //   mainAxisSize: MainAxisSize.max,
                            //   mainAxisAlignment: MainAxisAlignment.start,
                            //   children: <Widget>[
                            //     Expanded(
                            //       child: Padding(
                            //         padding: EdgeInsets.only(
                            //             right: 10.0, left: 10.0),
                            //         child: Container(
                            //             child: new RaisedButton(
                            //               hoverColor: Colors.orange,
                            //               color: Colors.white,
                            //               focusColor: Colors.orange,
                            //               elevation: 10,
                            //               child: new Text("Cancel"),
                            //               textColor: Colors.orange,
                            //               onPressed: () {
                            //                 setState(() {
                            //                   //_status = true;
                            //                   FocusScope.of(context)
                            //                       .requestFocus(new FocusNode());
                            //                 });
                            //               },
                            //               shape: new RoundedRectangleBorder(
                            //                   borderRadius:
                            //                   new BorderRadius.circular(20.0)),
                            //             )),
                            //       ),
                            //       flex: 2,
                            //     ),
                            //     Expanded(
                            //       child: Padding(
                            //         padding: EdgeInsets.only(
                            //             left: 10.0, right: 10.0),
                            //         child: Container(
                            //             child: new RaisedButton(
                            //               child: new Text("Confirm"),
                            //               textColor: Colors.white,
                            //               color: Colors.orange,
                            //               onPressed: () {
                            //                 setState(() {
                            //                   // _status = true;
                            //                   FocusScope.of(context)
                            //                       .requestFocus(new FocusNode());
                            //                 });
                            //               },
                            //               shape: new RoundedRectangleBorder(
                            //                   borderRadius:
                            //                   new BorderRadius.circular(20.0)),
                            //             )),
                            //       ),
                            //       flex: 2,
                            //     ),
                            //   ],
                            // )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // BottomWidget(),
              ],
            ),
          ),
        ) /*: Container()*/);
  }
  showShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10,top: 20),
      child: Shimmer.fromColors(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Column(
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 20,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 20,
                        width: MediaQuery.of(context).size.width*0.7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          Container(
                            height: 35,
                            width: MediaQuery.of(context).size.width*0.4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Container(
                            height: 35,
                            width: MediaQuery.of(context).size.width*0.4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(
                        height: 40,
                      ),
                    ],
                  )
              ),

              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),

              SizedBox(
                height: 10,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),

              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),

              SizedBox(
                height: 20,
              ),

              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),

              SizedBox(
                height: 20,
              ),

              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),

              SizedBox(
                height: 20,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                height: 20,
                width: MediaQuery.of(context).size.width*0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),


              Center(
                child:    Container(
                  height: 50,
                  width: MediaQuery.of(context).size.width*0.3,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
        enabled: true,
        baseColor: Colors.grey[300],
        highlightColor: Colors.grey[100],
      ),
    );
  }

  Future<void> _showMyDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
            contentPadding: EdgeInsets.zero,
            //shape: BoxDecoration(),
            content: Container(
              height: 205,
              width: double.infinity,
              //color: Colors.grey,
              child: Column(
                //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [
                  Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      //  color: Colors.greenAccent,
                      image: DecorationImage(
                          image: AssetImage(
                            'assets/images/pragatiBanner.png',
                          ),
                          fit: BoxFit.fill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text('Profile Update Success',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

                  //   Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 30,),

                  Padding(
                    padding: const EdgeInsets.only(left: 25, right: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        '',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 18,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      //backgroundColor: buttoncolor,
                      side: BorderSide(width: 1, color: buttoncolor),
                      primary: buttoncolor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30, left: 30),
                      child: Text('OK'),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  )
                ],
              ),
            ));
      },
    );
  }

  @override
  void dispose() {
    try {
      _firstNameTextEditingController.dispose();
      _lastNameTextEditingController.dispose();
      _mobileTextEditingController.dispose();
      _emailTextEditingController.dispose();
      _validationKey = null;
      super.dispose();
    } catch (e) {
      print(e);
    }
  }
}

class AlbumWidget extends StatelessWidget {
  const AlbumWidget({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(60.0),
                  topRight: Radius.circular(60.0))),
          child: Row(
            children: [
              Image.network(
                'https://clanfmok.com/wp-content/uploads/2019/12/unnamed.png',
                height: 90,
              ),
              const SizedBox(
                width: 12,
              ),
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60.0),
                        topRight: Radius.circular(60.0))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BottomWidget extends StatefulWidget {
  const BottomWidget({
    Key key,
  }) : super(key: key);

  @override
  _BottomWidgetState createState() => _BottomWidgetState();
}

class _BottomWidgetState extends State<BottomWidget> {
  wooComApiHandler WooComApiHandler = wooComApiHandler();
  String userEmail = '',
      userName = '',
      lastName = '',
      FirstName = '',
      phone = '';
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Divider(
                      height: 0.0,
                      thickness: 1.0,
                      color: Colors.black38.withOpacity(0.2),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          SizedBox(
                            height: 50,
                            width: 150,
                            child: RaisedButton(
                              onPressed: () async {
                                //WooComApiHandler.updateCustomer(context,FirstName,lastName,userEmail,phone);
                              },
                              color: buttoncolor,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              child: Text("Confirm",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white)),
                            ),
                          ),
                          // SizedBox(
                          //   height: 50,
                          //   width: 150,
                          //   child: Expanded(
                          //     child: RaisedButton(
                          //
                          //       onPressed:
                          //           () async {
                          //         // WoocomApihandler.updateCustomer(context,FirstName,lastName,userEmail,phone);
                          //
                          //       },
                          //       color:
                          //       buttoncolor,
                          //       padding: EdgeInsets.symmetric(vertical: 15),
                          //       child: Text(
                          //           "Confirm",
                          //           textAlign:
                          //           TextAlign
                          //               .center,
                          //           style: TextStyle(
                          //               fontSize:
                          //               16.0,
                          //               fontWeight:
                          //               FontWeight
                          //                   .w500,
                          //               color: Colors
                          //                   .white)),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
    // Row(
    //   mainAxisSize: MainAxisSize.max,
    //   mainAxisAlignment: MainAxisAlignment.start,
    //   children: <Widget>[
    //     Expanded(
    //       child: Padding(
    //         padding: EdgeInsets.only(right: 10.0,left: 10.0),
    //         child: Container(
    //             child: new RaisedButton(
    //               hoverColor: Colors.orange,
    //               color: Colors.white,
    //               focusColor: Colors.orange,
    //               elevation: 10,
    //               child: new Text("Cancel"),
    //               textColor: Colors.orange,
    //
    //               onPressed: () {
    //                 setState(() {
    //                   //_status = true;
    //                   FocusScope.of(context).requestFocus(new FocusNode());
    //                 });
    //               },
    //               shape: new RoundedRectangleBorder(
    //                   borderRadius: new BorderRadius.circular(20.0)),
    //             )),
    //       ),
    //       flex: 2,
    //     ),
    //     Expanded(
    //       child: Padding(
    //         padding: EdgeInsets.only(left: 10.0,right: 10.0),
    //         child: Container(
    //             child: new RaisedButton(
    //               child: new Text("Confirm"),
    //               textColor: Colors.white,
    //               color: Colors.orange,
    //               onPressed: () {
    //                 setState(() {
    //                  // _status = true;
    //                   FocusScope.of(context).requestFocus(new FocusNode());
    //                 });
    //               },
    //               shape: new RoundedRectangleBorder(
    //                   borderRadius: new BorderRadius.circular(20.0)),
    //             )),
    //       ),
    //       flex: 2,
    //     ),
    //   ],
    // );
  }
}

class HeaderWidget extends StatelessWidget {
  final String imagePath;
  final String nameStr;
  const HeaderWidget({this.imagePath, this.nameStr});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      leading: BackButton(
        color: Colors.white,
      ),
      expandedHeight: 300,
      stretch: true,
      backgroundColor: Color(0xFF0B0B14),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: [
          StretchMode.zoomBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.network(
                'https://pbs.twimg.com/media/DbQDvwGXkAgkh5f.jpg',
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nameStr,
                      style: Theme.of(context).textTheme.headline6.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    InkWell(
                      onTap: () {},
                      child: CircleAvatar(
                        backgroundColor: Colors.pinkAccent,
                        child: Icon(
                          Icons.edit,
                          color: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double extendedHeight;
  //ProfileDetailViewModel model;
  MiddleWare middleWare = MiddleWare();
  MyProfileViewArguments myProfileViewArguments;
  ProfileDetailViewModel profileDetailViewModel;
  wooComApiHandler wooComApihandler = wooComApiHandler();
  var scaffoldKey = GlobalKey<ScaffoldState>();
  bool isAppBar = false;
  String userEmail = '', userName = '', lastName = '', profileavatar = '';
  WooCustomer customer;
  bool isBackArrow;
  MyHeaderDelegate(this.extendedHeight, this.userName, this.userEmail,
      this.profileavatar, this.isBackArrow);
  wooComApiHandler WoocomApihandler = wooComApiHandler();

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    double newSize = maxExtent - shrinkOffset;
    double newSizePercent = avatarSize + extraSpace - shrinkOffset;
    double newAvatarSize = avatarSize - shrinkOffset;
    double newAvatarSpace = avatarSize - shrinkOffset;

    if (newSize < minExtent) {
      newSize = minExtent;
      isAppBar = true;
    } else {
      isAppBar = false;
    }

    if (newAvatarSize < minAvatarSize) {
      newAvatarSize = minAvatarSize;
    }
    if (newAvatarSpace < 0) {
      newAvatarSpace = 0;
    }
    final percent = (newSizePercent >= 0 ? newSizePercent : 0) /
        (avatarSize + extraSpace).abs();
    double avatarXPosition = max(
        ((MediaQuery.of(context).size.width / 2) - newAvatarSize / 2) * percent,
        15);

    double actionsXPosition = 50 * (1 - percent);

    return Container(
      decoration: BoxDecoration(
        color: Color(0XFFBAD7FC),
        image: DecorationImage(
            image: AssetImage("assets/images/pragatiappBanner.png"),
            fit: BoxFit.cover),
      ),
      child: Column(
        //mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: kToolbarHeight + newAvatarSpace,
            child: Stack(
              children: [
                AppBar(
                  iconTheme: IconThemeData(
                    color: Colors.white,
                    //change your color here
                  ),
                  leading: isBackArrow
                      ? InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(
                            Icons.arrow_back_ios_outlined,
                            size: 25,
                          ))
                      : null,
                  automaticallyImplyLeading: isBackArrow,
                  backgroundColor: isAppBar ? Colors.white : Colors.transparent,
                  title: Text(""),
                  // leading: IconButton(
                  //   icon: Icon(
                  //     Icons.arrow_back_ios_outlined,
                  //     color: Colors.white,
                  //     size: 24,
                  //   ),
                  //   onPressed: () => Navigator.pop(context),
                  // ),
                  centerTitle: false,
                  elevation: 0.0,
                  actions: [
                    Container(
                      width: 200,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Positioned(
                          //   top: 0,
                          //   right: actionsXPosition,
                          //   child: Row(
                          //     mainAxisSize: MainAxisSize.min,
                          //     children: [
                          //       IconButton(
                          //         icon: Image.asset(
                          //             'assets/images/editicon.png',
                          //             height: 30,
                          //             width: 31,
                          //             color: isAppBar
                          //                 ? Colors.black54
                          //                 : Colors.white,
                          //             fit: BoxFit.contain),
                          //         onPressed: () async {
                          //           //WoocomApihandler.updateCustomer(context,FirstName,lastName,userEmail,phone);
                          //
                          //
                          //
                          //           /*var iFSuccess = await Navigator.pushNamed(
                          //               context, RoutePaths.UpdateProfileView,
                          //               arguments: EditMyProfileViewArguments(
                          //                   languages:
                          //                       model.profileModel.languages,
                          //                   currencies:
                          //                       model.profileModel.currencies,
                          //                   timezones:
                          //                       model.profileModel.timezones,
                          //                   countries:
                          //                       model.profileModel.countries,
                          //                   userInfo: model.profileInfo));
                          //           iFSuccess
                          //               ? model.callMyProfileDetail(context)
                          //               : SizedBox();*/
                          //         },
                          //       ),
                          //       SizedBox(
                          //         width: 20,
                          //       )
                          //     ],
                          //   ),
                          // )
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  bottom: minAvatarSize / 4,
                  right: avatarXPosition,
                  child: Center(
                    child: profileavatar != null
                        ? InkWell(
                            onTap: () {},
                            // async {
                            //   await showBottomSheetForProfileImage(
                            //       context, profileDetailViewModel, scaffoldKey);
                            //   // var iFSuccess = await Navigator.pushNamed(
                            //   //     context, RoutePaths.UpdateProfileView,
                            //   //     arguments: EditMyProfileViewArguments(
                            //   //         languages:
                            //   //         model.profileModel.languages,
                            //   //         currencies:
                            //   //         model.profileModel.currencies,
                            //   //         timezones:
                            //   //         model.profileModel.timezones,
                            //   //         countries:
                            //   //         model.profileModel.countries,
                            //   //         userInfo: model.profileInfo));
                            //   // iFSuccess
                            //   //     ? model.callMyProfileDetail(context)
                            //   //     : SizedBox();
                            // },
                            child: SizedBox(
                              height: newAvatarSize,
                              width: newAvatarSize,
                              child: Stack(
                                clipBehavior: Clip.none,
                                fit: StackFit.expand,
                                children: [
                                  CircleAvatar(
                                    backgroundImage:
                                        NetworkImage(profileavatar),
                                    radius: newAvatarSize,
                                  ),
                                  // isAppBar
                                  // ? Container()
                                  // : Positioned(
                                  //     bottom: -5,
                                  //     right: -5,
                                  //     child: Container(
                                  //       height: newAvatarSize / 2.5,
                                  //       width: newAvatarSize / 2.5,
                                  //       child: RawMaterialButton(
                                  //         onPressed: () async{
                                  //           await showBottomSheetForProfileImage(
                                  //               context, profileDetailViewModel, scaffoldKey);
                                  //
                                  //
                                  //         },
                                  //         elevation: 2.0,
                                  //         fillColor: Color(0xFFF5F6F9),
                                  //         child: Icon(
                                  //           Icons.camera_alt_outlined,
                                  //           color: Colors.black26,
                                  //         ),
                                  //         shape: CircleBorder(),
                                  //       ),
                                  //     )),
                                ],
                              ),
                            ),
                          )
                        // ?CircleAvatar(
                        //     backgroundImage:
                        //         NetworkImage(model.profileImageInfo),
                        //     radius: newAvatarSize / 2,
                        //     backgroundColor: Colors.white,
                        //   )
                        //:
                        : CircleAvatar(
                            radius: newAvatarSize / 2,
                            backgroundColor: Colors.grey[100],
                            child: Icon(
                              Icons.person,
                              size: newAvatarSize / 2,
                              color: Colors.grey,
                            )),
                  ),
                )
              ],
            ),
          ),
          userName == "" && userEmail == ""
              ? Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "User name",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 18.5,
                          fontWeight: FontWeight.w400,
                          color: Colors.white),
                    ),
                  ),
                )
              : Expanded(
                  child: Opacity(
                    opacity: percent,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                              child: Text(userName,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 20,
                                      color: Colors.white))),
                          Expanded(
                            child: Text(userEmail,
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                    color: Colors.white)),
                          )
                        ]),
                  ),
                ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: InkWell(
                    onTap: () {
                      middleWare
                          .launchURL("https://pragationline.shiprocket.co/");
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.white),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 10.0, right: 15, top: 8, bottom: 8),
                        child: Row(
                          children: [
                            Image.asset('assets/images/track_icon.png',
                                height: 20,
                                width: 25,
                                color: Colors.orange,
                                fit: BoxFit.contain),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              "Track Order",
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () async {
                      if (userLogin) {
                        print("if login state");
                        await PreferenceHelper.clearPreference();
                        await wooComApihandler.wooCommerce.logUserOut();
                        Navigator.pushReplacementNamed(
                            context, RoutePaths.Login);
                        await StorageUtils().deleteAllFolderBeforeLogin();
                        await DataBaseHelper().cleanDatabase();
                        //await DataBaseHelper().deleteMyBook();
                      } else {
                        print("else login state");
                        Navigator.pushReplacementNamed(
                            context, RoutePaths.Login);
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.white),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 15.0, right: 15, top: 8, bottom: 8),
                        child: Row(
                          children: [
                            Image.asset('assets/images/logout_icon.png',
                                height: 20,
                                width: 25,
                                color: Colors.orange,
                                fit: BoxFit.contain),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Log Out",
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  showBottomSheetForProfileImage(BuildContext context,
      ProfileDetailViewModel model, GlobalKey<ScaffoldState> key) {
    showCustomBottomSheet(
        context: context,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                BottomSheetOption(
                  // icon: Icons.photo_camera,
                  image: "assets/images/cameraicon.png",
                  title: 'Take Photo',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), model, context, key);
                      }
                      /*PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.camera,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), model, context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                  },
                ),
                BottomSheetOption(
                  //icon: Icons.image,
                  image: "assets/images/galleryicon.png",
                  title: 'Choose From Gallery',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), model, context, key);
                      }
                      /*PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.gallery,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), model, context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                  },
                ),
                BottomSheetOption(
                  image: "assets/images/cancelicon.png",
                  // icon: Icons.cancel,
                  title: 'Cancel',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ));
  }

  Future cropImage(File image, ProfileDetailViewModel model,
      BuildContext context, GlobalKey<ScaffoldState> key) async {
    File croppedFile = await ImageCropper.cropImage(
      sourcePath: image.path,
      aspectRatioPresets: [
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.ratio3x2,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio16x9,
        CropAspectRatioPreset.square
      ],
      maxWidth: 512,
      maxHeight: 512,
    );

    if (croppedFile != null) {
      final bytes = croppedFile.readAsBytesSync();
      String imageBase64 = base64Encode(bytes);
      var result = await profileDetailViewModel.uploadUserProfile(
          context, imageBase64, croppedFile);
      if (result) {
        profileDetailViewModel.callMyProfileDetail(context);
      } else {
        key.currentState.showSnackBar(new SnackBar(
          content: new Text('Profile image upload fails'),
        ));
      }
    }
  }

  @override
  double get maxExtent => extendedHeight;

  @override
  double get minExtent => kToolbarHeight;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) => true;
}

class EditMyProfileViewArguments {
  List<Language> languages;
  List<Currency> currencies;
  List<Timezone> timezones;
  List<Country> countries;
  UserInfo userInfo;

  EditMyProfileViewArguments(
      {this.languages,
      this.currencies,
      this.timezones,
      this.countries,
      this.userInfo});
}

class CustomerDetailArguments {
  WooCustomer customer;
  CustomerDetailArguments({
    this.customer,
  });
}
