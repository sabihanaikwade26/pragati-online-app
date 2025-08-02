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

class ModifyProfileSummaryView extends StatefulWidget {
  final String summary;

  ModifyProfileSummaryView({this.summary});

  @override
  _ModifyProfileSummaryViewState createState() =>
      _ModifyProfileSummaryViewState();
}

class _ModifyProfileSummaryViewState extends State<ModifyProfileSummaryView> {
  String profileSummaryStr = "";
  final GlobalKey<FormState> _profileKey = GlobalKey<FormState>();
  var mySummaryController = TextEditingController();

  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    mySummaryController.text = widget.summary;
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
          title: Text('Profile Summary',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Colors.white)),
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () {
              Navigator.pop(context, false);
            },
          ),
          actions: <Widget>[
            FlatButton(
                onPressed: () async {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    if (_profileKey.currentState.validate()) {
                      await model.editProfileSummary(
                          context, mySummaryController.text.toString().trim());
                      if (model.state == ViewState.IDLE) {
                        if (model.profileUpdateStatus.contains('success')) {
                          Navigator.pop(context, true);
                        } else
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
        body: Form(
          key: _profileKey,
          child: Container(
            color: Theme.of(context).dividerColor,
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Container(
                height: double.infinity,
                color: Theme.of(context).backgroundColor,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: TextFormField(
                    style: TextStyle(fontWeight: FontWeight.w500),
                    maxLines: null,
                    controller: mySummaryController,
                    validator: (String value) {
                      if (value.isEmpty) {
                        return 'Profile summary should not be blank';
                      } else {
                        return null;
                      }
                    },
                    onSaved: (value) => profileSummaryStr = value,
                    keyboardType: TextInputType.text,
                    decoration: CustomAppTheme.textFieldDecoration(
                        context, "Profile Summary"),
                    onChanged: (String value) {},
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
    mySummaryController.dispose();
  }
}
