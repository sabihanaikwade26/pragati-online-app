import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/filter/view_model/filter_view_model.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';

import '../../base_widget.dart';

class FilterView extends StatefulWidget {
  @override
  _FilterViewState createState() => _FilterViewState();
}

class _FilterViewState extends State<FilterView> {
  FilterViewModel model;
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Filter",
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: BaseWidget<FilterViewModel>(
        model: FilterViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getFilterData(context);
          return true;
        },
        builder: (context, model, child) => Container(
          child: model.state == ViewState.BUSY
              ? Center(
                  child: middleWare.circularProgressIndicator(
                    "Loading,Please Wait...",
                    middleWare.uiPacificBlueColor,
                    middleWare.uiNordicColor,
                  ),
                )
              : Container(
                  color: Theme.of(context).backgroundColor,
                  height: double.infinity,
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _divider(10.00, Theme.of(context).dividerColor),
                            getLabels("Sort"),
                            getDropDown(),
                            middleWare.putSizedBoxHeight(5.0),
                            getDivider(),
                            middleWare.putSizedBoxHeight(5.0),
                            getLabels("Category"),
                            getCheckBox("All", true),
                            getCheckBox("Electronics & Communication", false),
                            getCheckBox("Electrical & Electronics", false),
                            getCheckBox("Mechanical", false),
                            getCheckBox("Civil", false),
                            getCheckBox("Computer Science", false),
                            middleWare.putSizedBoxHeight(5.0),
                            getDivider(),
                            middleWare.putSizedBoxHeight(5.0),
                            getLabels("Universities"),
                            getCheckBox("All", true),
                            getCheckBox("Anna University, Tamil Nadu", false),
                            getCheckBox(
                                "Bharath University, Tamil Nadu (BU)", false),
                            getCheckBox("JNTU Kakinada", false),
                            getCheckBox("TPGIT, Tamil Nadu", false),
                            middleWare.putSizedBoxHeight(5.0),
                            getDivider(),
                            middleWare.putSizedBoxHeight(5.0),
                            getLabels("Type / File Formats"),
                            getCheckBox("All", true),
                            getCheckBox("eBook (PDF)", false),
                            getCheckBox("eBook (ePUB)", false),
                            getCheckBox("Syllabus", false),
                            getCheckBox("Notes", false),
                            getCheckBox("Important Questions", false),
                            middleWare.putSizedBoxHeight(20.00),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: _btnsView(model),
                        ),
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  _btnsView(FilterViewModel model) {
    return Container(
      height: 55.00,
      decoration: BoxDecoration(
        color: Theme.of(context).backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 4,
          )
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: middleWare.minimumPadding * 2,
          right: middleWare.minimumPadding * 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            Container(
              width: CustomAppTheme.fullWidth(context) * 0.40,
              height: 40,
              child: CustomRaisedButton(
                text: "Reset".toUpperCase(),
                textColor: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                buttonColor: Colors.blue,
                onPressed: () {
                  //TODO
                },
              ),
            ),
            Container(
              width: CustomAppTheme.fullWidth(context) * 0.40,
              height: 40,
              child: CustomRaisedButton(
                text: "Apply".toUpperCase(),
                textColor: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                buttonColor: Colors.blue,
                onPressed: () {
                  //TODO
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            /*bottom: middleWare.minimumPadding,*/
          ),
          child: middleWare.putDivider(1.5, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getLabels(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 3.5,
          right: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  15.00, Colors.black, "Roboto", true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getDropDown() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
          bottom: middleWare.minimumPadding * 2,
        ),
        child: ListTile(
          title: Text(
            "Popularity",
            style: TextStyle(fontSize: 15.4),
          ),
          trailing: Icon(
            Icons.arrow_drop_down,
            color: Colors.black,
            size: 24,
          ),
        ),
        decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey,
              width: 1.5,
            ),
            borderRadius: BorderRadius.all(Radius.circular(3.0))),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _divider(double height, Color color) {
    return Container(
      color: color,
      height: height,
    );
  }

  Container getCheckBox(String strText, bool isChecked) {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding * 2,
            left: middleWare.minimumPadding * 3,
            right: middleWare.minimumPadding * 2,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 25,
                height: 25,
                //color: Colors.red,
                child: Checkbox(
                  value: isChecked,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    setState(() {
                      //TODO
                    });
                  },
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                strText,
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 13.00),
              )
            ],
          ));
    } catch (e) {
      print(e);
    }
    return null;
  }
}
