import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/login_and_register/view_model/login_view_model.dart';

import '../../base_widget.dart';
import 'login_view.dart';

class RegisterCompleteView extends StatefulWidget {
  final bool forRegister;

  RegisterCompleteView({this.forRegister});

  @override
  _RegisterCompleteViewState createState() => _RegisterCompleteViewState();
}

class _RegisterCompleteViewState extends State<RegisterCompleteView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (BuildContext context1) => BaseWidget<LoginViewModel>(
          model: LoginViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
          onModelReady: (model) => model.showNetworkStatus(context1),
          builder: (context, model, child) => Container(
            color: Theme.of(context).backgroundColor,
            height: double.infinity,
            child: Center(
              child: ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: <Widget>[
                  SizedBox(
                    height: 30.0,
                  ),
                  _completeView(model, context1),
                  SizedBox(
                    height: 30.0,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _completeView(LoginViewModel model, BuildContext context1) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(35.0),
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          children: <Widget>[
            CircleAvatar(
              backgroundColor: Colors.green.withOpacity(0.8),
              child: Icon(
                Icons.check,
                color: Colors.white,
              ),
            ),
            SizedBox(
              height: 15.0,
            ),
            Text(
              widget.forRegister
                  ? "Your account has been created successfully!"
                  : "Your password has been changed successfully!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17.8),
            ),
            SizedBox(
              height: 30.0,
            ),
            Container(
              height: 48,
              child: RaisedButton(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                color: Color(0xff0077E3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      "Continue to login",
                      style: TextStyle(fontSize: 17.2, color: Colors.white),
                    ),
                    SizedBox(
                      width: 8,
                    ),
                    model.state == ViewState.BUSY
                        ? Container(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(
                              valueColor: new AlwaysStoppedAnimation<Color>(
                                  Colors.white),
                            ),
                          )
                        : Container()
                  ],
                ),
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          settings: RouteSettings(name: RoutePaths.Login),
                          builder: (context) => LoginView()),
                      (Route<dynamic> route) => false);
                  //Navigator.pushNamed(context, RoutePaths.Login);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
