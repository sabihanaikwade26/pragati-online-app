import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import 'package:ulektz/widgets/common.dart';

import '../../base_widget.dart';

class SetPasswordView extends StatefulWidget {
  final SetPasswordViewArguments arguments;

  SetPasswordView({this.arguments});

  @override
  _SetPasswordViewState createState() => _SetPasswordViewState();
}

class _SetPasswordViewState extends State<SetPasswordView> {
  var _passwordTextController = TextEditingController();
  var _confirmPasswordTextController = TextEditingController();
  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<RegisterViewModel>(
          model: RegisterViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false),
              context: context1),
          //onModelReady: (model) => model.showNetworkStatus(),
          onModelReady: (model) async => true,
          builder: (context, model, child) => Container(
            color: Theme.of(context).backgroundColor,
            height: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
              child: ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: Container(
                        //color: Colors.red,
                        child: Text(
                      'Reset your password',
                      style: TextStyle(
                          fontSize: 20,
                          color: Color(0xff292D32),
                          fontWeight: FontWeight.w500),
                    )
                        // Image.asset(
                        //   middleWare.strAppLoginLogo,
                        //   height: 75,
                        //   width: MediaQuery.of(context).size.width * 0.5,
                        // ),
                        ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  _passwordForm(model, context1),
                  SizedBox(height: 30.0),
                ],
              ),
            ),
          ),
        );
      }),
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
              controller: _passwordTextController,
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 8, left: 14, right: 14),
                labelText: "Enter new Password",
              ).copyWith(suffixIcon: Icon(Icons.remove_red_eye)),
              //CustomAppTheme.boxTextFieldDecoration(
              // 'Enter new Password'),
              validator: (String value) {
                if (value.isEmpty) {
                  return "Must contain 8 character";
                }
//                  else if (!emailRegEx.hasMatch(value)) {
//                    return "Please enter valid email address";
//                  }
                return null;
              },
            ),
            SizedBox(
              height: 30.0,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _confirmPasswordTextController,
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 8, left: 14, right: 14),
                labelText: "Confirm Password",
              ).copyWith(suffixIcon: Icon(Icons.remove_red_eye)),
              //CustomAppTheme.boxTextFieldDecoration('Confirm Password'),
              validator: (String value) {
                if (value.isEmpty) {
                  return "Must match both password";
                }
                return null;
              },
            ),
            SizedBox(
              height: 50.0,
            ),
            Container(
              height: 48,
              child: CustomButtonWithProgress(
                textStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w500),
                text: 'Continue',
                buttonColor: Color(0xffF58634),
                isShowProgress: model.state == ViewState.BUSY,
                onPressed: () async {
                  if (model.state == ViewState.IDLE) {
                    String result;
                    if (_key.currentState.validate()) {
                      if (_passwordTextController.text ==
                          _confirmPasswordTextController.text) {
                        FocusScope.of(context).unfocus();
                        if (widget.arguments.forRegister) {
                          /*result = await model.setPassword(
                              widget.arguments.name,
                              widget.arguments.mobileNumber,
                              widget.arguments.email,
                              widget.arguments.otpValue,
                              _passwordTextController.text);*/
                          result = await model.setPasswordForSignUp(
                              widget.arguments.name,
                              widget.arguments.email,
                              widget.arguments.mobileNumber,
                              _confirmPasswordTextController.text);
                        } else {
                          /*result = await model.setNewPassword1(
                              widget.arguments.inputType,
                              widget.arguments.inputText,
                              _passwordTextController.text);*/
                          result = await model.resetPasswordForForgotPassword(
                              widget.arguments.inputText,
                              _passwordTextController.text,
                              _confirmPasswordTextController.text);
                        }
                        if (widget.arguments.forRegister) {
                          if (result.toLowerCase() ==
                              'User Added Successfully'.toLowerCase()) {
                            Navigator.of(context).popUntil(
                                ModalRoute.withName(RoutePaths.Login));
                            Navigator.pushNamed(
                                context, RoutePaths.RegisterComplete,
                                arguments: widget.arguments.forRegister);
                          } else {
                            showSnackBar(model.context, content: Text(result));
                          }
                        } else {
                          if (result.toLowerCase() ==
                              'Password changed successfully'.toLowerCase()) {
                            Navigator.of(context).popUntil(
                                ModalRoute.withName(RoutePaths.Login));
                            Navigator.pushNamed(
                                context, RoutePaths.RegisterComplete,
                                arguments: widget.arguments.forRegister);
                          } else {
                            showSnackBar(model.context, content: Text(result));
                          }
                        }
                      } else {
                        showSnackBar(model.context,
                            content: Text("Password doesn't match.."));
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
}

class SetPasswordViewArguments {
  bool forRegister;
  String inputType;
  String inputText;
  String otpValue;
  String name;
  String email;
  String mobileNumber;

  SetPasswordViewArguments({
    this.forRegister,
    this.inputType,
    this.inputText,
    this.name,
    this.email,
    this.mobileNumber,
    this.otpValue,
  });
}
