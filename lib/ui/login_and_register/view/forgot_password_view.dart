import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/widgets/common.dart';
import '../../base_widget.dart';
import 'emailverify_view.dart';
import 'otp_verify_view.dart';

class ForgotPasswordView extends StatefulWidget {
  @override
  _ForgotPasswordViewState createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  var _userNameTextController = TextEditingController();
  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  String inputType;

  @override
  Widget build(BuildContext context1) {
    return Scaffold(
      appBar: AppBar(
//        backgroundColor: Colors.transparent,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios)),
        elevation: 0,
      ),
      body: Builder(
        builder: (BuildContext context1) {
          return BaseWidgetWithNetworkConnectivity<RegisterViewModel>(
            model: RegisterViewModel(
                ulektzApis: Provider.of<UlektzApis>(context, listen: false),
                context: context1),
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
                      ),
                      SizedBox(
                        height: 30.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Container(
                          //color: Colors.red,
                            child: Text(
                              "Forgot Password",
                              style: TextStyle(
                                  fontSize: 20,
                                  color: Color(0xff292D32),
                                  fontWeight: FontWeight.w500),
                            )),
                      ),
                      SizedBox(
                        height: 10.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Container(
                          //color: Colors.red,
                            child: Text(
                              "Please enter your username or email address. You will receive a link to create a new password via email.",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xff292D32),),
                            )),
                      ),
                      SizedBox(
                        height: 20.0,
                      ),
                      _passwordForm(model, context1),
                      SizedBox(
                        height: 30.0,
                      ),
                    ],
                  ),
                )),
          );
        },
      ),
    );
  }

  _passwordForm(RegisterViewModel model, BuildContext context1) {
    return Form(
      key: _key,
      child: Container(
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          children: <Widget>[
            SizedBox(
              height: 5,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _userNameTextController,
              decoration: InputDecoration(
                contentPadding:
                EdgeInsets.only(top: 8, bottom: 8, left: 14, right: 14),
                labelText: "Username or Email",
                isDense: true,
              ),

              validator: (String value) {
                if (value.trim().isEmpty) {
                  return "Please enter user name or Email";
                } else if (!emailRegEx.hasMatch(value.trim()) &&
                    !mobileRegEx.hasMatch(value.trim()) && value.length<=3) {
                  return "Please enter valid user name or Email";
                }

                return null;
              },
            ),
            SizedBox(
              height: 50.0,
            ),
            Container(
              height: 50,
              child: CustomButtonWithProgress(
                text: 'Send email',
                buttonColor: Color(0xffF58634),
                isShowProgress: model.state == ViewState.BUSY,
                onPressed: () async {

                  if (model.state == ViewState.IDLE) {
                    if (_key.currentState.validate()) {
                      FocusScope.of(context).unfocus();
                      var responce= await model.forgetPassword(_userNameTextController.text);
                      print('responce$responce');
                      if (responce) {
                        _showMyDialog();
                        // Navigator.pushReplacementNamed(context, RoutePaths.Login);
                      }
                      else {
                        showSnackBar(context1, content: Text("User not found"));
                      }
                    }
                  }
                },
              ),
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
             //shape: BoxDecoration(),
            content:Container(
              height: 205,
              width:double.infinity,
              //color: Colors.grey,
              child: Column(
           //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [

                  Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      //  color: Colors.greenAccent,
                      image: DecorationImage
                        (image: AssetImage('assets/images/pragatiBanner.png',),fit: BoxFit.fill

                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Align(
                        alignment: Alignment.center,
                          child:    Text('Mail Sent',style: TextStyle(
                              fontSize:20 ,
                              fontWeight: FontWeight.bold
                          )),

                          ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 25,right: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text('Password reset link has been sent to your registered email',
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.black54,
                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18,),
                  TextButton(

                    style: TextButton.styleFrom(
                      //backgroundColor: buttoncolor,
                      side: BorderSide(width: 1,color:buttoncolor),
                      primary:buttoncolor,),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30,left: 30),
                      child: Text('Go To Login'),
                    ),
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, RoutePaths.Login);},
                  )

                ],
              ),
            )

        );
      },
    );
  }
}
