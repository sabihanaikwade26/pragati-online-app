import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import '../../base_widget.dart';

class EmailVerifyView extends StatefulWidget {
  @override
  _EmailVerifyViewState createState() => _EmailVerifyViewState();
}

class _EmailVerifyViewState extends State<EmailVerifyView> {
  var _userNameTextController = TextEditingController();
  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context1) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back_ios),
        ),
        elevation: 0,
      ),
      body: Builder(
        builder: (BuildContext context1) {
          return BaseWidgetWithNetworkConnectivity<RegisterViewModel>(
            model: RegisterViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false),
              context: context1,
            ),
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
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(middleWare.strAppDrawerLogo),
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.0),
                    Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Container(
                        child: Text(
                          "Please enter your email address. You will receive a link to login via email.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xff292D32),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    _emailForm(),
                    SizedBox(height: 30.0),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _emailForm() {
    return Form(
      key: _key,
      child: Container(
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          children: <Widget>[
            SizedBox(height: 5),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              controller: _userNameTextController,
              decoration: InputDecoration(
                contentPadding:
                EdgeInsets.only(top: 8, bottom: 8, left: 14, right: 14),
                labelText: "Email",
                isDense: true,
              ),
              validator: (String value) {
                if (value.trim().isEmpty) {
                  return "Please enter an email address";
                }
                // Regular expression for email validation
                String pattern =
                    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
                RegExp regex = RegExp(pattern);
                if (!regex.hasMatch(value)) {
                  return "Please enter a valid email address";
                }
                return null;
              },
            ),
            SizedBox(height: 50.0),
            Container(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  primary: Color(0xffF58634),
                ),
                onPressed: () {
                  if (_key.currentState.validate()) {
                    FocusScope.of(context).unfocus();
                    Navigator.pushNamed(context, RoutePaths.Home);
                  } else {
                    // Show Snackbar for validation error
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Please enter a valid email address"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: Text(
                  'Send email',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _showEmailSentDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Container(
            height: 205,
            width: double.infinity,
            child: Column(
              children: [
                Container(
                  height: 80,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/pragatiBanner.png'),
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Mail Sent',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 25, right: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      'A link has been sent to your registered email.',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 18),
              ],
            ),
          ),
        );
      },
    );
  }
}
