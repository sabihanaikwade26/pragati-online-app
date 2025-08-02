import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_profile/model/get_profile_model.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/core/middleware.dart';

class AddOrModifyProfileEducationView extends StatefulWidget {
  final AddOrModifyEducationViewArguments arguments;

  AddOrModifyProfileEducationView({this.arguments});

  @override
  _AddOrModifyProfileEducationViewState createState() =>
      _AddOrModifyProfileEducationViewState();
}

class _AddOrModifyProfileEducationViewState
    extends State<AddOrModifyProfileEducationView> {
  var _formKey = GlobalKey<FormState>();

  var _degreeTextController = TextEditingController();
  var _branchTextController = TextEditingController();
  var _scoreTextController = TextEditingController();
  var _collegeNameTextController = TextEditingController();
  var _locationTextController = TextEditingController();
  var _descriptionTextController = TextEditingController();

  String _gradeValue = 'Percentage';
  String _fromYearValue;
  String _toYearValue;

  String _errorText = 'Please fill this field';
  bool _isFromYearFormError = false;
  bool _isToYearFormError = false;

  List<String> _gradeDropDownOptionsList = ['CGPA', 'Percentage'];
  List<String> _fromYearDropDownOptionsList = [];
  List<String> _toYearDropDownOptionsList = [];

  MyProfileViewModel myProfileViewModel;
  DataConnectionStatus dataConnectionStatus;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  MiddleWare middleWare = MiddleWare();

  @override
  void initState() {
    var currentYear = DateTime.now().year;
    for (int i = 1986; i <= currentYear; i++) {
      _fromYearDropDownOptionsList.add("$i");
    }
    for (int i = 1986; i <= currentYear + 3; i++) {
      _toYearDropDownOptionsList.add("$i");
    }
    if (widget.arguments.forEdit) {
      _degreeTextController.text = widget.arguments.userAcademic.type;
      _branchTextController.text = widget.arguments.userAcademic.stream;
      if (widget.arguments.userAcademic.percentageType == 'percentage') {
        _gradeValue = 'Percentage';
      } else if (widget.arguments.userAcademic.percentageType == 'cgpa') {
        _gradeValue = 'CGPA';
      }
      _scoreTextController.text = widget.arguments.userAcademic.precentage;
      _collegeNameTextController.text =
          widget.arguments.userAcademic.university;
      _locationTextController.text = widget.arguments.userAcademic.location;
      _fromYearValue = widget.arguments.userAcademic.fromDate;
      _toYearValue = widget.arguments.userAcademic.toDate;
      _descriptionTextController.text =
          widget.arguments.userAcademic.description;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        titleSpacing: 10,
        title: Text('Education',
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
                if (_formKey.currentState.validate() &&
                    _fromYearValue.isNotEmpty &&
                    _toYearValue.isNotEmpty) {
                  setState(() {
                    _isFromYearFormError = false;
                    _isToYearFormError = false;
                  });
                  var editId = widget.arguments.forEdit
                      ? widget.arguments.userAcademic.id
                      : "0";
                  var isSuccess =
                      await myProfileViewModel.addOrUpdateEducationDetail(
                          context,
                          _degreeTextController.text.trim(),
                          _branchTextController.text.trim(),
                          _gradeValue.trim(),
                          _scoreTextController.text.trim(),
                          _collegeNameTextController.text.trim(),
                          _locationTextController.text.trim(),
                          _fromYearValue.trim(),
                          _toYearValue.trim(),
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
                              scaffoldKey.currentState.hideCurrentSnackBar();
                            })));
                  }
                } else {
                  setState(() {
                    if (_fromYearValue.isEmpty)
                      _isFromYearFormError = true;
                    else
                      _isFromYearFormError = false;
                    if (_toYearValue.isEmpty)
                      _isToYearFormError = true;
                    else
                      _isToYearFormError = false;
                  });
                }
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            },
            child: Text(
              widget.arguments.forEdit ? "Save" : "Add",
              style: TextStyle(color: primaryColor, fontSize: 21),
            ),
          )
        ],
      ),
      body: BaseWidget<MyProfileViewModel>(
          model: MyProfileViewModel(ulektzApis: Provider.of(context)),
          builder: (context, model, child) {
            myProfileViewModel = model;
            return Form(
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
                            controller: _degreeTextController,
                            style: TextStyle(fontWeight: FontWeight.w400),
                            keyboardType: TextInputType.text,
                            decoration: CustomAppTheme.textFieldDecoration(
                                context, "Degree / Class"),
                            validator: (String value) {
                              if (value.isEmpty) {
                                return "Please fill this field";
                              }
                              return null;
                            },
                            onChanged: (String value) {},
                          ),
                          SizedBox(
                            height: 25,
                          ),
                          TextFormField(
                            controller: _branchTextController,
                            style: TextStyle(fontWeight: FontWeight.w400),
                            keyboardType: TextInputType.text,
                            decoration: CustomAppTheme.textFieldDecoration(
                                context, "Branch / Field / Stream of Study"),
                            validator: (String value) {
                              if (value.isEmpty) {
                                return "Please fill this field";
                              }
                              return null;
                            },
                            onChanged: (String value) {},
                          ),
                          SizedBox(
                            height: 28,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Flexible(
                                child: Container(
                                  width: double.infinity,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      /*Text(
                                    "Grade",
                                    style: TextStyle(
                                        fontSize: 12.3,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500),
                                  ),*/
                                      /*SizedBox(
                                    height: 7,
                                  ),*/
                                      Container(
                                        width: double.infinity,
                                        /*height: 57,*/
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButtonFormField(
                                            decoration: CustomAppTheme
                                                .textFieldDecoration(
                                                    context, "Grade"),
                                            //elevation: 1,
                                            isDense: true,
                                            value: _gradeValue,
                                            elevation: 1,
                                            //dropdownColor: Colors.white,
                                            //itemHeight: 40,
                                            items: _gradeDropDownOptionsList
                                                .map(
                                                  (e) => DropdownMenuItem(
                                                    value: e,
                                                    child: Opacity(
                                                      opacity: 0.8,
                                                      child: Text(
                                                        e,
                                                        style: TextStyle(
//                                                          color: Colors.black
//                                                              .withOpacity(0.8),
                                                            fontSize: 17,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w400),
                                                      ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (value) {
                                              setState(() {
                                                _gradeValue = value;
                                              });
                                            },
                                            validator: (String value) {
                                              if (value.isEmpty) {
                                                return "Please fill this field";
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                      /*SizedBox(
                                    height: 8,
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 1,
                                    color: Colors.grey,
                                  )*/
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 20,
                              ),
                              Flexible(
                                child: TextFormField(
                                  controller: _scoreTextController,
                                  style: TextStyle(fontWeight: FontWeight.w400),
                                  keyboardType: TextInputType.number,
                                  decoration:
                                      CustomAppTheme.textFieldDecoration(
                                          context, "Score"),
                                  validator: (String value) {
                                    if (value.isEmpty) {
                                      return "Please fill this field";
                                    }
                                    return null;
                                  },
                                  onChanged: (String value) {},
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 25,
                          ),
                          TextFormField(
                            controller: _collegeNameTextController,
                            style: TextStyle(fontWeight: FontWeight.w400),
                            keyboardType: TextInputType.text,
                            decoration: CustomAppTheme.textFieldDecoration(
                                context, "School / College / University"),
                            validator: (String value) {
                              if (value.isEmpty) {
                                return "Please fill this field";
                              }
                              return null;
                            },
                            onChanged: (String value) {},
                          ),
                          SizedBox(
                            height: 25,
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
                            height: 28,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Flexible(
                                child: Container(
                                  width: double.infinity,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      /*Text(
                                    "From",
                                    style: TextStyle(
                                        fontSize: 12.3,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500),
                                  ),*/
                                      Container(
                                        width: double.infinity,
                                        /*height: 57,*/
                                        margin: EdgeInsets.all(
                                            middleWare.minimumPadding),
                                        child: DropdownButtonFormField(
                                          //elevation: 1,
                                          isDense: true,
                                          decoration: CustomAppTheme
                                                  .textFieldDecoration(
                                                      context, "From")
                                              .copyWith(
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                          ),
                                          //value: 'Percentage',
                                          value: _fromYearValue,
                                          hint: Opacity(
                                            opacity: 0.8,
                                            child: Text(
                                              "Select Year",
                                              style: TextStyle(
                                                //color:
                                                //  Colors.black.withOpacity(0.8),
                                                fontSize: 17,
                                              ),
                                            ),
                                          ),
                                          elevation: 1,
                                          //underline: ,
                                          //dropdownColor: Colors.white,
                                          //itemHeight: 40,
                                          items: _fromYearDropDownOptionsList
                                              .map(
                                                (e) => DropdownMenuItem(
                                                  value: e,
                                                  child: Opacity(
                                                    opacity: 0.8,
                                                    child: Text(
                                                      e,
                                                      style: TextStyle(
                                                          //color: Colors.black
                                                          //  .withOpacity(0.8),
                                                          fontSize: 17,
                                                          fontWeight:
                                                              FontWeight.w400),
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              _fromYearValue = value;
                                            });
                                          },
                                          /*validator: (String value){
                                            showLog("AddOrModifyProfileEducationView :: Select Year => $value");
                                            if(value == null){
                                              return "Please fill this field";
                                            }
                                            return null;
                                          },*/
                                        ),
                                      ),
                                      /* SizedBox(
                                    height: 4,
                                  ),*/
                                      /*Container(
                                    width: double.infinity,
                                    height: 1,
                                    color: Colors.grey,
                                  )*/
                                      _isFromYearFormError
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 8.0, top: 5.0),
                                              child: Text(
                                                _errorText,
                                                style: TextStyle(
                                                    color: Colors.red[700],
                                                    fontSize: 12.5),
                                              ),
                                            )
                                          : Container()
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 20,
                              ),
                              Flexible(
                                child: Container(
                                  width: double.infinity,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      /*Text(
                                    "To",
                                    style: TextStyle(
                                        fontSize: 12.3,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w400),
                                  ),
                                  SizedBox(
                                    height: 0,
                                  ),*/
                                      Container(
                                        width: double.infinity,
                                        /*height: 57,*/
                                        //color: Colors.red,
                                        child: DropdownButtonFormField(
                                          //elevation: 1,
                                          isDense: true,
                                          decoration: CustomAppTheme
                                                  .textFieldDecoration(
                                                      context, "To")
                                              .copyWith(
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                          ),
                                          value: _toYearValue,
                                          elevation: 1,
                                          hint: Opacity(
                                            opacity: 0.8,
                                            child: Text(
                                              "Select Year",
                                              style: TextStyle(
                                                // color:
                                                //   Colors.black.withOpacity(0.8),
                                                fontSize: 17,
                                              ),
                                            ),
                                          ),
                                          //underline: ,
                                          //dropdownColor: Colors.white,
                                          //itemHeight: 40,
                                          items: _toYearDropDownOptionsList
                                              .map(
                                                (e) => DropdownMenuItem(
                                                  value: e,
                                                  child: Opacity(
                                                    opacity: 0.8,
                                                    child: Text(
                                                      e,
                                                      style: TextStyle(
                                                          //color: Colors.black
                                                          //  .withOpacity(0.8),
                                                          fontSize: 17,
                                                          fontWeight:
                                                              FontWeight.w400),
                                                    ),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              _toYearValue = value;
                                            });
                                          },
                                          /*validator: (String value){
                                            if(value == null){
                                              return "Please fill this field";
                                            }
                                            return null;
                                          },*/
                                        ),
                                      ),
                                      /*SizedBox(
                                        height: 4,
                                      ),*/
                                      _isToYearFormError
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 8.0, top: 5.0),
                                              child: Text(
                                                _errorText,
                                                style: TextStyle(
                                                    color: Colors.red[700],
                                                    fontSize: 12.5),
                                              ),
                                            )
                                          : Container()
                                      /*Container(
                                    width: double.infinity,
                                    height: 1,
                                    color: Colors.grey,
                                  )*/
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 25.0,
                          ),
                          TextFormField(
                            controller: _descriptionTextController,
                            style: TextStyle(fontWeight: FontWeight.w400),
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
                          SizedBox(
                            height: 60.0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
    );
  }
}

class AddOrModifyEducationViewArguments {
  bool forEdit;
  Education userAcademic;

  AddOrModifyEducationViewArguments({this.forEdit, this.userAcademic});
}
