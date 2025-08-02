import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/common.dart';

import '../../base_widget.dart';

class ModifyProfileHeadlineView extends StatefulWidget {
  final ModifyHeadLineViewArguments arguments;

  ModifyProfileHeadlineView({this.arguments});

  @override
  _ModifyProfileHeadlineViewState createState() =>
      _ModifyProfileHeadlineViewState();
}

class _ModifyProfileHeadlineViewState extends State<ModifyProfileHeadlineView> {
  var _profileUrlTextEditingController = TextEditingController();
  var _nameTextEditingController = TextEditingController();
  var _countryTextEditingController = TextEditingController();
  var _headlineTextEditingController = TextEditingController();
  var _locationTextEditingController = TextEditingController();

  final GlobalKey<FormState> _profileKey = GlobalKey<FormState>();
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    if (widget.arguments.forEdit) {
      _nameTextEditingController.text = widget.arguments.userName;
      _headlineTextEditingController.text =
          widget.arguments.userProfileHeadline;
      _locationTextEditingController.text = widget.arguments.userLocation;
      _countryTextEditingController.text = widget.arguments.userCountry;
      _profileUrlTextEditingController.text = widget.arguments.userProfileUrl;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return BaseWidget<MyProfileViewModel>(
      model: MyProfileViewModel(
          ulektzApis: Provider.of<UlektzApis>(context, listen: false),
          apiHandler: Provider.of<ApiHandler>(context, listen: false)),
      onModelReady: (model) => {},
      builder: (context, model, child) => Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          titleSpacing: 10,
          title: Text('Profile Headline',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Colors.white)),
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          actions: <Widget>[
            FlatButton(
                onPressed: () async {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    if (_profileKey.currentState.validate()) {
                      await model.editPersonalProfileDetail(
                          context,
                          _nameTextEditingController.text.toString().trim(),
                          _locationTextEditingController.text.toString().trim(),
                          _countryTextEditingController.text.toString().trim(),
                          _headlineTextEditingController.text.toString().trim(),
                          _profileUrlTextEditingController.text
                              .toString()
                              .trim());
                      if (model.state == ViewState.IDLE) {
                        if (model.profileUpdateStatus.contains('success'))
                          Navigator.pop(context, true);
                        else
                          scaffoldKey.currentState.showSnackBar(SnackBar(
                              content: Text("Error while updating profile"),
                              action: SnackBarAction(
                                  label: 'Dismiss',
                                  onPressed: () {
                                    scaffoldKey.currentState
                                        .hideCurrentSnackBar();
                                  })));
                      }
                    }
                  } else {
                    showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
                  }
                },
                child: Text(
                  "Save",
                  style: TextStyle(color: primaryColor, fontSize: 21),
                ))
          ],
        ),
        body: Container(
          color: Theme.of(context).dividerColor,
          child: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Container(
              width: double.infinity,
              color: Theme.of(context).backgroundColor,
              child: Padding(
                padding:
                    const EdgeInsets.only(left: 20.0, right: 20.0, top: 20.0),
                child: Form(
                  key: _profileKey,
                  child: ListView(
                    children: <Widget>[
                      TextFormField(
                        style: TextStyle(fontWeight: FontWeight.w500),
                        keyboardType: TextInputType.text,
                        controller: _nameTextEditingController,
                        validator: (String value) {
                          if (value.isEmpty) {
                            return 'Name should not be blank';
                          } else {
                            return null;
                          }
                        },
                        decoration:
                            CustomAppTheme.textFieldDecoration(context, "Name"),
                        onChanged: (String value) {},
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        style: TextStyle(fontWeight: FontWeight.w500),
                        keyboardType: TextInputType.text,
                        controller: _headlineTextEditingController,
                        validator: (String value) {
                          if (value.isEmpty) {
                            return 'Professional Headline should not be blank';
                          } else {
                            return null;
                          }
                        },
                        maxLines: null,
                        decoration: CustomAppTheme.textFieldDecoration(
                            context, "Professional Headline"),
                        onChanged: (String value) {},
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        style: TextStyle(fontWeight: FontWeight.w500),
                        keyboardType: TextInputType.text,
                        controller: _locationTextEditingController,
                        validator: (String value) {
                          if (value.isEmpty) {
                            return 'Location should not be blank';
                          } else {
                            return null;
                          }
                        },
                        decoration: CustomAppTheme.textFieldDecoration(
                            context, "Location"),
                        onChanged: (String value) {},
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        style: TextStyle(fontWeight: FontWeight.w500),
                        keyboardType: TextInputType.text,
                        controller: _countryTextEditingController,
                        validator: (String value) {
                          if (value.isEmpty) {
                            return 'Country should not be blank';
                          } else {
                            return null;
                          }
                        },
                        decoration: CustomAppTheme.textFieldDecoration(
                            context, "Country"),
                        onChanged: (String value) {},
                      ),
                      SizedBox(height: 20),
                      TextFormField(
                        style: TextStyle(fontWeight: FontWeight.w500),
                        keyboardType: TextInputType.text,
                        controller: _profileUrlTextEditingController,
                        validator: (String value) {
                          if (value.isEmpty) {
                            return 'Profile URL summary should not be blank';
                          } else {
                            return null;
                          }
                        },
                        decoration: CustomAppTheme.textFieldDecoration(
                                context, "Profile URL")
                            .copyWith(
                          prefixText: "https://www.ulektz.com/in/",
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                        ),
                        onChanged: (String value) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _profileUrlTextEditingController.dispose();
    _locationTextEditingController.dispose();
    _countryTextEditingController.dispose();
    _headlineTextEditingController.dispose();
    _nameTextEditingController.dispose();
  }
}

class ModifyHeadLineViewArguments {
  bool forEdit;
  String userName;
  String userProfileHeadline;
  String userLocation;
  String userProfileUrl;
  String userCountry;

  ModifyHeadLineViewArguments(
      {this.forEdit,
      this.userName,
      this.userProfileHeadline,
      this.userLocation,
      this.userProfileUrl,
      this.userCountry});
}
