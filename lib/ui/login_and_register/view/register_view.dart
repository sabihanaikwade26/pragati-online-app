import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import 'package:ulektz/widgets/app_drawer.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';

import '../../base_widget.dart';
import 'otp_verify_view.dart';

class RegisterView extends StatefulWidget {
  @override
  _RegisterViewState createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  var _nameTextController = TextEditingController();
  var _emailAddressTextController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _crfmpasswordTextController = TextEditingController();
  var _mobilenumberTextController= TextEditingController();

  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();
  bool passwordHide = false,conformpasswordHide = false;
  wooComApiHandler Woocomapihelper=wooComApiHandler();

  bool newLoginLoder=false;

  @override
  void initState() {
    super.initState();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back_ios,
            )),
      ),
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<RegisterViewModel>(
          model: RegisterViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            context: context1,
          ),
          //onModelReady: (model) => model.showNetworkStatus(),
          onModelReady: (model) async => true,
          isOffline: true,
          builder: (context, model, child) => Container(
              color: Theme.of(context).backgroundColor,
              height: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                child: ListView(
                  shrinkWrap: true,
                  physics: ClampingScrollPhysics(),
                  children: <Widget>[

                    Container(
                      height: 50,
                      //width: 100,
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage(middleWare.strAppDrawerLogo,
                              ),
                              fit: BoxFit.fitHeight
                          )
                      ),
                    ), SizedBox(height: 30),
                    Text("Create an account to continue!",
                        style: TextStyle(
                            fontSize: 20,
                            color: Color(0xff292D32),
                            fontWeight: FontWeight.w500)),

                    SizedBox(height: 20),

                    _registerForm(model, context1),
                  ],
                ),
              )),
        );
      }),
    );
  }

  _registerForm(RegisterViewModel model, BuildContext context1) {
    return Form(
      key: _key,
      child: Container(
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          children: <Widget>[
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _nameTextController,

              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
                labelText: 'User name',
                isDense: true,
              ),
              //  CustomAppTheme.boxTextFieldDecoration('user name'),
              validator: (String value) {
                if (value.toString().trim().isEmpty) {
                  return "Please enter user name";
                } else if (value.toString().trim().length < 3) {
                  return "Name must be of atleast 3 characters";
                }
                return null;
              },
            ),
            SizedBox(
              height: 30.0,
            ),

            TextFormField(
              keyboardType: TextInputType.emailAddress,
              controller: _emailAddressTextController,
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
                labelText: 'Email address',
                isDense: true,
              ),
              //CustomAppTheme.boxTextFieldDecoration('email address'),
              validator: (String value) {
                if (value.trim().isEmpty) {
                  return "Please enter email";
                } else if (!emailRegEx.hasMatch(value.trim()) &&
                    !mobileRegEx.hasMatch(value.trim())) {
                  return "Please enter valid email";
                }
                return null;
              },
            ),

            SizedBox(
              height: 30.0,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _passwordTextController,
              obscureText: !passwordHide,
              decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
                  labelText: 'Password',
                  isDense: true,
                  suffixIcon: IconButton(
                      icon: Icon(
                        passwordHide ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          passwordHide = !passwordHide;
                        });
                      })),


              inputFormatters: [new LengthLimitingTextInputFormatter(20)],
              validator: (String value) {
                if (value.toString().trim().isEmpty) {
                  return "please enter password";
                }

                return null;
              },
            ),
            SizedBox(
              height: 30.0,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _crfmpasswordTextController,
              obscureText: !conformpasswordHide,
              decoration: InputDecoration(
                  contentPadding:
                      EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
                  labelText: 'Confirm password',
                  isDense: true,
                  suffixIcon: IconButton(
                      icon: Icon(
                        conformpasswordHide ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          conformpasswordHide = !conformpasswordHide;
                        });
                      })),
              //   CustomAppTheme.boxTextFieldDecoration('confirm password'),
              // .copyWith(prefix: Text('+91 ')),
              inputFormatters: [new LengthLimitingTextInputFormatter(20)],
              validator: (String value) {
                if (value.toString().trim().isEmpty) {
                      return "Please enter a password";
                       }
                  if (value != _passwordTextController.text){
                   return "Must match both password";
                   }
                return null;
              },
            ),

            SizedBox(
              height: 30.0,
            ),
            GestureDetector(
              onTap: () async {
                //   print('email${googleSignInAccount.email}');
                try {
                  //   if (model.state == ViewState.IDLE) {
                  if (_key.currentState.validate()) {
                    FocusScope.of(context).unfocus();
                    setState(() {
                      newLoginLoder = true;
                    });
                    var result=await Woocomapihelper.createwoocustomer(context,
                      _nameTextController.text.trim(),
                      _passwordTextController.text.trim(),
                      _emailAddressTextController.text.trim(),


                    );
                    if (result) {
                      setState(() {
                        newLoginLoder = false;
                      });

                      print("result value$result");
                      //Navigator.pop(context);
                      //Navigator.pushReplacementNamed(context, RoutePaths.Login);
                      _showMyDialog();

                    }else {
                      print(result);
                      setState(() {
                        newLoginLoder = false;
                      });
                      print("result value $result");
                      showSnackBar(context1, content: Text("Username/Email ID already registered"));
                    }
                  }
                  // }
                } catch (e) {
                  print(e);
                }
              },
              child:  Container(
                height: 50,
                width: double.infinity,
                decoration: BoxDecoration(
                  color:  Color(0xff265AE8),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Continue",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w400),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Visibility(
                      visible: newLoginLoder,
                      child: SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,color: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),

            SizedBox(
              height: 10.0,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Already have a account?',
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w400),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: (){
                      Navigator.pushReplacementNamed(context, RoutePaths.Login);
                    },

                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Sign In",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xff265AE8),
                            fontSize: 18,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ),
              ],
            ),


          ],
        ),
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
            shape: RoundedRectangleBorder(
                borderRadius:BorderRadius.circular(5)),
            //shape: BoxDecoration(),
            content:Container(
              height: 220,
              width:double.infinity,

              //color: Colors.grey,
              child: Column(
                //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [

                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      //  color: Colors.greenAccent,
                      image: DecorationImage
                        (image: AssetImage('assets/images/pragatiBanner.png',),fit: BoxFit.fill

                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 50),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child:    Text('Registered successfully',style: TextStyle(
                            fontSize:18 ,
                            fontWeight: FontWeight.w400
                        )),

                      ),
                    ),
                  ),



                  TextButton(

                    style: TextButton.styleFrom(
                      //backgroundColor: buttoncolor,
                      side: BorderSide(width: 1,color:buttoncolor),
                      primary:buttoncolor,),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30,left: 30),
                      child: Text('Ok'),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacementNamed(context, RoutePaths.Login);
                      },
                  )

                ],
              ),
            )

        );
      },
    );
  }
}
