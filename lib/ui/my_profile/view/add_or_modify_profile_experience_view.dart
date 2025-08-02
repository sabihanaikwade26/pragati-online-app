import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
// import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_profile/model/get_profile_model.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/common.dart';

import '../../base_widget.dart';

class AddOrModifyProfileExperienceView extends StatefulWidget {
  final AddOrModifyExperienceViewArguments arguments;

  AddOrModifyProfileExperienceView({this.arguments});

  @override
  _AddOrModifyProfileExperienceViewState createState() =>
      _AddOrModifyProfileExperienceViewState();
}

class _AddOrModifyProfileExperienceViewState
    extends State<AddOrModifyProfileExperienceView> {
  List<String> _monthList = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December'
  ];

  var _titleTextController = TextEditingController();
  var _companyNameTextController = TextEditingController();
  var _locationTextController = TextEditingController();
  var _descriptionTextController = TextEditingController();
  var _fromMonthTextController = TextEditingController();
  var _fromYearTextController = TextEditingController();
  var _toMonthTextController = TextEditingController();
  var _toYearTextController = TextEditingController();

  bool _isCurrentlyWorking = false;
  var _formKey = GlobalKey<FormState>();

  DateTime _selectedFromDate;
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    if (widget.arguments.forEdit) {
      _titleTextController.text = widget.arguments.userExperience.title;
      _companyNameTextController.text = widget.arguments.userExperience.company;
      _locationTextController.text = widget.arguments.userExperience.location;
      _fromMonthTextController.text = widget.arguments.userExperience.fromMonth;
      _fromYearTextController.text = widget.arguments.userExperience.fromYear;
      _toMonthTextController.text = widget.arguments.userExperience.toMonth;
      _toYearTextController.text = widget.arguments.userExperience.toYear;
      if (widget.arguments.userExperience.currentlyWorking == 'yes') {
        _isCurrentlyWorking = true;
      } else if (widget.arguments.userExperience.currentlyWorking == 'no') {
        _isCurrentlyWorking = false;
      }
      _descriptionTextController.text =
          widget.arguments.userExperience.description;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return BaseWidget<MyProfileViewModel>(
      model: MyProfileViewModel(ulektzApis: Provider.of(context)),
      builder: (context, model, child) {
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            titleSpacing: 10,
            title: Text('Experience',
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
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    if (_formKey.currentState.validate()) {
                      String currentlyWorking = '';
                      if (_isCurrentlyWorking)
                        currentlyWorking = 'yes';
                      else
                        currentlyWorking = 'no';
                      var editId = widget.arguments.forEdit
                          ? widget.arguments.userExperience.id
                          : "0";
                      var isSuccess = await model.addOrUpdateExperienceDetail(
                          context,
                          _titleTextController.text.trim(),
                          _companyNameTextController.text.trim(),
                          _locationTextController.text.trim(),
                          _fromMonthTextController.text.trim(),
                          _fromYearTextController.text.trim(),
                          _toMonthTextController.text.trim(),
                          _toYearTextController.text.trim(),
                          currentlyWorking.trim(),
                          _descriptionTextController.text.trim(),
                          editId.trim());
                      if (isSuccess) {
                        Navigator.pop(context, true);
                      } else {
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
                  widget.arguments.forEdit ? "Save" : "Add",
                  style: TextStyle(color: primaryColor, fontSize: 21),
                ),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: Container(
              color: Theme.of(context).dividerColor,
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  color: Theme.of(context).backgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 20.0, right: 20.0, top: 16.0),
                    child: ListView(
                      children: <Widget>[
                        TextFormField(
                          controller: _titleTextController,
                          style: TextStyle(fontWeight: FontWeight.w400),
                          keyboardType: TextInputType.text,
                          decoration: CustomAppTheme.textFieldDecoration(
                              context, "Title"),
                          validator: (String value) {
                            if (value.isEmpty) {
                              return "Please fill this field";
                            }
                            return null;
                          },
                          onChanged: (String value) {},
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        TextFormField(
                          controller: _companyNameTextController,
                          style: TextStyle(fontWeight: FontWeight.w400),
                          keyboardType: TextInputType.text,
                          decoration: CustomAppTheme.textFieldDecoration(
                              context, "Company Name"),
                          validator: (String value) {
                            if (value.isEmpty) {
                              return "Please fill this field";
                            }
                            return null;
                          },
                          onChanged: (String value) {},
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        TextFormField(
                          controller: _locationTextController,
                          style: TextStyle(fontWeight: FontWeight.w400),
                          keyboardType: TextInputType.text,
                          decoration: CustomAppTheme.textFieldDecoration(
                              context, "Location"),
                          validator: (String value) {
                            if (value.isEmpty) {
                              return "Please fill this field";
                            }
                            return null;
                          },
                          onChanged: (String value) {},
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            Flexible(
                              child: GestureDetector(
                                // onTap: () => _showFromDatePicker(),
                                child: AbsorbPointer(
                                  absorbing: true,
                                  child: TextFormField(
                                    controller: _fromMonthTextController,
                                    style:
                                        TextStyle(fontWeight: FontWeight.w400),
                                    keyboardType: TextInputType.text,
                                    decoration:
                                        CustomAppTheme.textFieldDecoration(
                                            context, "From Month"),
                                    onChanged: (String value) {},
                                    validator: (String value) {
                                      if (value.isEmpty) {
                                        return "Please fill this field";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            Flexible(
                              child: GestureDetector(
                                // onTap: () => _showFromDatePicker(),
                                child: AbsorbPointer(
                                  absorbing: true,
                                  child: TextFormField(
                                    controller: _fromYearTextController,
                                    style:
                                        TextStyle(fontWeight: FontWeight.w400),
                                    keyboardType: TextInputType.text,
                                    decoration:
                                        CustomAppTheme.textFieldDecoration(
                                            context, "From Year"),
                                    onChanged: (String value) {},
                                    validator: (String value) {
                                      if (value.isEmpty) {
                                        return "Please fill this field";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            Flexible(
                              child: GestureDetector(
                                // onTap: () => _showToDatePicker(),
                                child: AbsorbPointer(
                                  absorbing: true,
                                  child: TextFormField(
                                    controller: _toMonthTextController,
                                    style:
                                        TextStyle(fontWeight: FontWeight.w400),
                                    keyboardType: TextInputType.text,
                                    decoration:
                                        CustomAppTheme.textFieldDecoration(
                                            context, "To Month"),
                                    onChanged: (String value) {},
                                    validator: (String value) {
                                      if (value.isEmpty &&
                                          !_isCurrentlyWorking) {
                                        return "Please fill this field";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            Flexible(
                              child: GestureDetector(
                                // onTap: () => _showToDatePicker(),
                                child: AbsorbPointer(
                                  absorbing: true,
                                  child: TextFormField(
                                    controller: _toYearTextController,
                                    style:
                                        TextStyle(fontWeight: FontWeight.w400),
                                    keyboardType: TextInputType.text,
                                    decoration:
                                        CustomAppTheme.textFieldDecoration(
                                            context, "To Year (or expected)"),
                                    onChanged: (String value) {},
                                    validator: (String value) {
                                      if (value.isEmpty &&
                                          !_isCurrentlyWorking) {
                                        return "Please fill this field";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 20,
                                height: 20,
                                //color: Colors.red,
                                child: Checkbox(
                                  value: _isCurrentlyWorking,
                                  activeColor: primaryColor,
                                  onChanged: (value) {
                                    setState(() {
                                      _isCurrentlyWorking =
                                          !_isCurrentlyWorking;
                                    });
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 14,
                              ),
                              Text(
                                "I currently work here",
                                style: TextStyle(
                                    fontWeight: FontWeight.w400, fontSize: 16),
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 20.0,
                        ),
                        TextFormField(
                          controller: _descriptionTextController,
                          style: TextStyle(
                              fontWeight: FontWeight.w400, height: 1.3),
                          maxLines: null,
                          keyboardType: TextInputType.text,
                          decoration: CustomAppTheme.textFieldDecoration(
                              context, "Description"),
                          validator: (String value) {
                            if (value.isEmpty) {
                              return "Please fill this field";
                            }
                            return null;
                          },
                          onChanged: (String value) {},
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // _showFromDatePicker() {
  //   showMonthPicker(
  //     context: context,
  //     firstDate: DateTime(1986),
  //     lastDate: DateTime(DateTime.now().year),
  //     initialDate: _selectedFromDate ?? DateTime.now(),
  //     //initialDate: DateTime.now(),
  //     locale: Locale("en"),
  //   ).then((date) {
  //     if (date != null) {
  //       setState(() {
  //         _selectedFromDate = date;
  //         _fromMonthTextController.text =
  //             "${_monthList[_selectedFromDate.month - 1]}";
  //         _fromYearTextController.text = "${_selectedFromDate.year}";
  //       });
  //     }
  //   });
  // }
  //
  // _showToDatePicker() {
  //   showMonthPicker(
  //     context: context,
  //     firstDate: DateTime(1986),
  //     lastDate: DateTime(DateTime.now().year + 3),
  //     initialDate: _selectedFromDate ?? DateTime.now(),
  //     //initialDate: DateTime.now(),
  //     locale: Locale("en"),
  //   ).then((date) {
  //     if (date != null) {
  //       setState(() {
  //         _selectedFromDate = date;
  //         _toMonthTextController.text =
  //             "${_monthList[_selectedFromDate.month - 1]}";
  //         _toYearTextController.text = "${_selectedFromDate.year}";
  //       });
  //     }
  //   });
  // }
}

class AddOrModifyExperienceViewArguments {
  bool forEdit;
  Experience userExperience;

  AddOrModifyExperienceViewArguments({this.forEdit, this.userExperience});
}
