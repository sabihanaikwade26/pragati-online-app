import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/common.dart';

import '../../base_widget.dart';

// ignore: must_be_immutable
class AddOrModifyProfileSpecialisationsView extends StatefulWidget {
  List<String> specialisationList = [];

  AddOrModifyProfileSpecialisationsView({this.specialisationList});

  @override
  _AddOrModifyProfileSpecialisationsViewState createState() =>
      _AddOrModifyProfileSpecialisationsViewState();
}

class _AddOrModifyProfileSpecialisationsViewState
    extends State<AddOrModifyProfileSpecialisationsView> {
  final GlobalKey<FormState> _profileKey = GlobalKey<FormState>();

  var specialisationTextController = TextEditingController();

  List<String> specialisation = [];
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    specialisation = widget.specialisationList;
    showLog("specialisation${specialisation.length}");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return BaseWidget<MyProfileViewModel>(
      model: MyProfileViewModel(
          context: context,
          ulektzApis: Provider.of<UlektzApis>(context, listen: false),
          apiHandler: Provider.of<ApiHandler>(context, listen: false)),
      onModelReady: (model) => {},
      builder: (context, model, child) => Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          titleSpacing: 10,
          title: Text('Specialisation',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black
                      : Colors.white)),
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context, false),
          ),
          actions: <Widget>[
            FlatButton(
                onPressed: () async {
                  try {
                    if (dataConnectionStatus ==
                        DataConnectionStatus.connected) {
                      if (specialisation.length > 0 ||
                          _profileKey.currentState.validate()) {
                        String specialisationStr = '';
                        if (specialisation.length > 0) {
                          specialisationStr = specialisation.join(',');
                        }
                        /*specialisation.forEach((element) {
                        specialisationStr =
                            specialisationStr + element + (', ');
                      });*/
                        showLog(
                            "specialisationStr :: ${specialisationStr.substring(0, specialisationStr.length - 1)}");
                        await model.editProfileSpecialisations(
                            context, specialisationStr);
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
                        } else {
                          showOfflineSnackBarUsingScaffoldKey(
                              context, scaffoldKey);
                        }
                      }
                    }
                  } catch (e) {
                    print(e);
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
              color: Theme.of(context).backgroundColor,
              child: Padding(
                padding:
                    const EdgeInsets.only(left: 28.0, right: 24.0, top: 20.0),
                child: Form(
                  key: _profileKey,
                  child: ListView(
                    children: <Widget>[
                      TextFormField(
                        controller: specialisationTextController,
                        autofocus: true,
                        style: TextStyle(fontWeight: FontWeight.w400),
                        keyboardType: TextInputType.text,
                        validator: (String value) {
                          if (value.trim().isEmpty) {
                            return 'Field cannot Empty';
                          } else {
                            return null;
                          }
                        },
                        decoration:
                            CustomAppTheme.textFieldDecoration(context, "Title")
                                .copyWith(
                          suffix: InkWell(
                            onTap: () {
                              setState(() {
                                if (specialisationTextController.text
                                    .trim()
                                    .isNotEmpty) {
                                  specialisation.add(
                                      specialisationTextController.text.trim());
                                  specialisationTextController.text = '';
                                  var specialisationStr = '';
                                  if (specialisation.length > 0) {
                                    specialisationStr =
                                        specialisation.join(',');
                                  }
                                  /*specialisation.forEach((element) {
                                    if (element.isNotEmpty)
                                      specialisationStr =
                                          specialisationStr + element + (', ');
                                  });*/
                                  showLog(
                                      "specialisationStr :: ${specialisationStr.substring(0, specialisationStr.length - 1)}");
                                }
                              });
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Opacity(
                                  opacity: 0.6,
                                  child: Icon(
                                    Icons.add_circle,
                                    size: 20,
                                    //color: Colors.black.withOpacity(0.6),
                                  ),
                                ),
                                SizedBox(
                                  width: 6.0,
                                ),
                                Text("Add"),
                              ],
                            ),
                          ),
                        ),
                        onChanged: (String value) {},
                      ),
                      SizedBox(
                        height: 7.0,
                      ),
                      Wrap(
                        spacing: 12.0,
                        children: specialisation
                            .map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness ==
                                            Brightness.light
                                        ? Colors.grey.withOpacity(0.3)
                                        : Colors.blue.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(20.0),
                                  ),
                                  child: Padding(
                                    /*padding: const EdgeInsets.only(
                                        top: 7.0,
                                        bottom: 7.0,
                                        left: 14.0,
                                        right: 10.0),*/
                                    padding: const EdgeInsets.only(
                                        top: 0.0,
                                        bottom: 0.0,
                                        left: 12.0,
                                        right: 0.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "$e",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14.5),
                                        ),
                                        //SizedBox(width: 8.0),
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              specialisation.remove(e);
                                            });
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Icon(Icons.close, size: 17),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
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
    specialisationTextController.dispose();
  }
}
