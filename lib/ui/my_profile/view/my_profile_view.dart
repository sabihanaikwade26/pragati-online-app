import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_browser/flutter_web_browser.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jiffy/jiffy.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_profile/model/get_profile_model.dart';
import 'package:ulektz/ui/my_profile/view/add_or_modify_profile_experience_view.dart';
import 'package:ulektz/ui/my_profile/view_model/my_profile_view_model.dart';
import 'package:ulektz/widgets/bottomSheet.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:ulektz/widgets/expandable_text.dart';
import 'package:ulektz/widgets/rounded_image.dart';
import '../../base_widget.dart';
import 'dart:async' show StreamController;
import 'package:sms_autofill/sms_autofill.dart';
import 'package:data_connection_checker/data_connection_checker.dart';

import 'add_or_modify_profile_education_view.dart';
import 'modify_profile_headline_view.dart';
import 'package:ulektz/core/middleware.dart';

class MyProfileView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return MyProfileViewState();
  }
}

class MyProfileViewState extends State<MyProfileView> {
  bool isProfileVisibleToRecruiters = false;
  File profileImageFile;
  File bannerImageFile;
  MyAppDataModel _myAppDataModel;
  MiddleWare middleWare = MiddleWare();
  String _code = '';
  MyProfileViewModel myProfileViewModel;


  var _changeMobileNumberFormKey = GlobalKey<FormState>();
  var _changeEmailFormKey = GlobalKey<FormState>();
  var _mobileNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();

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

  /*List<String> _monthShortList = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];*/

  @override
  void dispose() {
    try {
      super.dispose();
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    try {
      _myAppDataModel = MyAppDataModel();
      _myAppDataModel.inputClickState.add([]);
      super.initState();
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(this.context);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = new GlobalKey<ScaffoldState>();
    return Scaffold(
      key: key,
      appBar: AppBar(
        title: Text("My Profile",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
      ),
      body: BaseWidget<MyProfileViewModel>(
        model: MyProfileViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getProfileData(context);
          myProfileViewModel = model;
          return true;
        },
        builder: (context, model, child) => Container(
          color: Theme.of(context).backgroundColor,
          child: model.state == ViewState.BUSY
              ? Container(
                  child: Center(
                    child: middleWare.circularProgressIndicator(
                      "Loading,Please Wait...",
                      middleWare.uiPacificBlueColor,
                      middleWare.uiNordicColor,
                    ),
                  ),
                )
              : Container(
                  //color: Theme.of(context).dividerColor,
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        _basicDetails(model, key, context),
                        //_timelineView(model),
                        _profileSummaryView(model),
                        _specialisationsView(model),
                        _experienceView(model),
                        _educationView(model)
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  _educationView(MyProfileViewModel model) {
    return Container(
      //color: Colors.white,
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 17.0),
                child: Text(
                  "Education",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    try {
                      var isSuccess = await Navigator.pushNamed(
                          this.context, RoutePaths.AddOrModifyProfileEducation,
                          arguments: AddOrModifyEducationViewArguments(
                              forEdit: false));
                      isSuccess
                          ? model.getProfileData(this.context)
                          : SizedBox();
                    } catch (e) {
                      print(e);
                    }
                  },
                  child: Container(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.control_point,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
          _divider(),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0, left: 2),
            child: model.profileDetailModel.profile.education.length == 0
                ? SizedBox()
                : ListView.separated(
                    shrinkWrap: true,
                    physics: ClampingScrollPhysics(),
                    itemCount:
                        model.profileDetailModel.profile.education.length,
                    itemBuilder: (context, index) {
                      final Education userAcademics =
                          model.profileDetailModel.profile.education[index];
                      return middleWare
                              .validString(userAcademics.stream)
                              .isNotEmpty
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(top: 8.0, bottom: 8.0),
                              child: Column(
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.only(left: 17),
                                    title: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Flexible(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              middleWare
                                                          .validString(
                                                              userAcademics
                                                                  .type)
                                                          .trim()
                                                          .isNotEmpty &&
                                                      middleWare
                                                          .validString(
                                                              userAcademics
                                                                  .stream)
                                                          .trim()
                                                          .isNotEmpty
                                                  ? dateContentVisible(
                                                      userAcademics.type,
                                                      userAcademics.stream,
                                                      index,
                                                      " | ")
                                                  : SizedBox(),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 3.0),
                                                child: middleWare
                                                            .validString(
                                                                userAcademics
                                                                    .university)
                                                            .trim()
                                                            .isNotEmpty &&
                                                        middleWare
                                                            .validString(
                                                                userAcademics
                                                                    .location)
                                                            .trim()
                                                            .isNotEmpty
                                                    ? dateContentVisible(
                                                        userAcademics
                                                            .university,
                                                        userAcademics.location,
                                                        index,
                                                        " , ")
                                                    : SizedBox(),
                                              ),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 5.0),
                                                  child: middleWare
                                                              .validString(
                                                                  userAcademics
                                                                      .fromDate)
                                                              .trim()
                                                              .isNotEmpty &&
                                                          middleWare
                                                              .validString(
                                                                  userAcademics
                                                                      .toDate)
                                                              .trim()
                                                              .isNotEmpty
                                                      ? dateContentVisible(
                                                          userAcademics
                                                              .fromDate,
                                                          userAcademics.toDate,
                                                          index,
                                                          " - ")
                                                      : SizedBox()),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 6.0),
                                          child: Material(
                                            color: Colors.transparent,
                                            shape: CircleBorder(),
                                            child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(45),
                                              onTap: () =>
                                                  showBottomSheetEditAndDelete(
                                                context,
                                                onEdit: () async {
                                                  try {
                                                    Navigator.pop(context);
                                                    var isSuccess = await Navigator.pushNamed(
                                                        context,
                                                        RoutePaths
                                                            .AddOrModifyProfileEducation,
                                                        arguments:
                                                            AddOrModifyEducationViewArguments(
                                                                forEdit: true,
                                                                userAcademic:
                                                                    userAcademics));
                                                    isSuccess
                                                        ? model.getProfileData(
                                                            context)
                                                        : SizedBox();
                                                  } catch (e) {
                                                    print(e);
                                                  }
                                                },
                                                onDelete: () async {
                                                  if (await model
                                                      .deleteEducation(context,
                                                          userAcademics.id))
                                                    model.getProfileData(
                                                        context,
                                                        isShowProgress: false);
                                                  Navigator.pop(context);
                                                },
                                              ),
                                              splashColor:
                                                  Colors.grey.withOpacity(0.3),
                                              child: Container(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      11.0),
                                                  child: Opacity(
                                                    opacity: 0.55,
                                                    child:
                                                        Icon(Icons.more_vert),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  middleWare
                                          .validString(
                                              userAcademics.description)
                                          .trim()
                                          .isNotEmpty
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              left: 16.0,
                                              top: 8.0,
                                              right: 16.0,
                                              bottom: 4.0),
                                          child: Opacity(
                                            opacity: 0.9,
                                            child: ExpandableText(
                                              middleWare.validString(
                                                  userAcademics.description),
                                              style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w400,
                                                  color: Theme.of(this.context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? Colors.black
                                                          .withOpacity(0.85)
                                                      : Colors.white
                                                          .withOpacity(0.85)),
                                              trimLines: 3,
                                            ),
                                          ),
                                        )
                                      : Container()
                                ],
                              ),
                            )
                          : SizedBox();
                    },
                    separatorBuilder: (context, index) {
                      return Container(
                        height: 1,
                        color: Colors.grey.withOpacity(0.2),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }

  _experienceView(MyProfileViewModel model) {
    return Container(
      //color: Colors.white,
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 18.0),
                child: Text(
                  "Experience",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    try {
                      var isSuccess = await Navigator.pushNamed(
                          this.context, RoutePaths.AddOrModifyProfileExperience,
                          arguments: AddOrModifyExperienceViewArguments(
                              forEdit: false));
                      isSuccess
                          ? model.getProfileData(this.context)
                          : SizedBox();
                    } catch (e) {
                      print(e);
                    }
                  },
                  child: Container(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.control_point,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
          _divider(),
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0, left: 2.0),
            child: model.profileDetailModel.profile.experience.length == 0
                ? SizedBox()
                : ListView.separated(
                    shrinkWrap: true,
                    physics: ClampingScrollPhysics(),
                    itemCount:
                        model.profileDetailModel.profile.experience.length,
                    itemBuilder: (context, index) {
                      final Experience userExperiences =
                          model.profileDetailModel.profile.experience[index];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Column(
                          children: <Widget>[
                            ListTile(
                              contentPadding: EdgeInsets.only(left: 17.0),
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Flexible(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                            middleWare.validString(
                                                userExperiences.title),
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600)),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 1.0),
                                          child: middleWare
                                                      .validString(
                                                          userExperiences
                                                              .company)
                                                      .trim()
                                                      .isNotEmpty &&
                                                  middleWare
                                                      .validString(
                                                          userExperiences
                                                              .location)
                                                      .trim()
                                                      .isNotEmpty
                                              ? dateContentVisible(
                                                  userExperiences.company,
                                                  userExperiences.location,
                                                  index,
                                                  " , ")
                                              : SizedBox(),
                                        ),
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4.0),
                                            child: dateExperienceContentVisible(
                                                userExperiences,
                                                "${userExperiences.fromMonth.substring(0, 3)}" +
                                                    " " +
                                                    userExperiences.fromYear,
                                                userExperiences.currentlyWorking
                                                        .contains("yes")
                                                    ? "Present"
                                                    : "${userExperiences.toMonth.substring(0, 3)}" +
                                                        " " +
                                                        userExperiences.toYear,
                                                index,
                                                " - ")),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6.0),
                                    child: Material(
                                      color: Colors.transparent,
                                      shape: CircleBorder(),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(45),
                                        onTap: () =>
                                            showBottomSheetEditAndDelete(
                                                context, onEdit: () async {
                                          try {
                                            Navigator.pop(context);
                                            var isSuccess = await Navigator.pushNamed(
                                                context,
                                                RoutePaths
                                                    .AddOrModifyProfileExperience,
                                                arguments:
                                                    AddOrModifyExperienceViewArguments(
                                                        forEdit: true,
                                                        userExperience:
                                                            userExperiences));
                                            isSuccess
                                                ? model.getProfileData(context)
                                                : SizedBox();
                                          } catch (e) {
                                            print(e);
                                          }
                                        }, onDelete: () async {
                                          if (await model.deleteExperience(
                                              context, userExperiences.id))
                                            model.getProfileData(context,
                                                isShowProgress: false);
                                          Navigator.pop(context);
                                        }),
                                        splashColor:
                                            Colors.grey.withOpacity(0.3),
                                        child: Container(
                                          child: Padding(
                                            padding: const EdgeInsets.all(11.0),
                                            child: Opacity(
                                              opacity: 0.55,
                                              child: Icon(
                                                Icons.more_vert,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            middleWare
                                    .validString(userExperiences.description)
                                    .trim()
                                    .isNotEmpty
                                ? Padding(
                                    padding: const EdgeInsets.only(
                                        left: 16.0,
                                        top: 8.0,
                                        right: 16.0,
                                        bottom: 4.0),
                                    child: Opacity(
                                      opacity: 0.9,
                                      child: ExpandableText(
                                        middleWare.validString(
                                            userExperiences.description),
                                        style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w400,
                                            color: Theme.of(this.context)
                                                        .brightness ==
                                                    Brightness.light
                                                ? Colors.black.withOpacity(0.85)
                                                : Colors.white
                                                    .withOpacity(0.85)),
                                        trimLines: 3,
                                      ),
                                    ),
                                  )
                                : Container()
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return Container(
                        height: 1,
                        color: Colors.grey.withOpacity(0.2),
                      );
                    },
                  ),
          ),
          Container(
            color: Theme.of(this.context).dividerColor,
            height: 10,
          )
        ],
      ),
    );
  }

  _specialisationsView(MyProfileViewModel model) {
    List<String> specialisationList = [];
    String keySkill = middleWare
        .validString(model.profileDetailModel.profile.specialisations)
        .replaceAll(new RegExp(r"\s+"), "");
    if (keySkill != null && keySkill.trim().isNotEmpty) {
      specialisationList = keySkill.split(',');
      specialisationList.removeWhere((element) => element.trim().isEmpty);
      if (specialisationList.length > 0) {
        keySkill = specialisationList.join(', ');
      }
    }
    showLog("specialisationList$specialisationList");
    return Container(
      //color: Colors.white,
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Text(
                  "Specialisations",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    var iFSuccess = await Navigator.pushNamed(this.context,
                        RoutePaths.AddOrModifyProfileSpecialisations,
                        arguments: specialisationList);
                    iFSuccess ? model.getProfileData(this.context) : SizedBox();
                  },
                  child: Container(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.control_point,
                        size: 23,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
          _divider(),
          keySkill.trim().isNotEmpty
              ? Padding(
                  padding: EdgeInsets.only(
                    left: 16.0,
                    top: 10,
                    bottom: 6.0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(keySkill,
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ))
              : SizedBox(),
          Container(
            color: Theme.of(this.context).dividerColor,
            height: 10,
          )
        ],
      ),
    );
  }

  _profileSummaryView(MyProfileViewModel model) {
    return Container(
      //color: Colors.white,
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 14.0),
                child: Text(
                  "Profile Summary",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    var iFSuccess = await Navigator.pushNamed(
                        this.context, RoutePaths.ModifyProfileSummary,
                        arguments: model.profileDetailModel.profile.summary);
                    iFSuccess ? model.getProfileData(this.context) : SizedBox();
                  },
                  child: Container(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Icon(
                        Icons.edit,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
          _divider(),
          Padding(
            padding: const EdgeInsets.only(
                left: 14.0, top: 10, right: 14.0, bottom: 18),
            child: model.profileDetailModel.profile.summary != null
                ? Opacity(
                    opacity: 0.8,
                    child: ExpandableText(
                      model.profileDetailModel.profile.summary,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        //color: Colors.black.withOpacity(0.8),
                      ),
                      trimLines: 4,
                    ),
                  )
                : SizedBox(),
          ),
          Container(
            color: Theme.of(this.context).dividerColor,
            height: 10,
          )
        ],
      ),
    );
  }

  _timelineView(MyProfileViewModel model) {
    List<TimelineItem> timelineList = [];
    timelineList.add(TimelineItem(
        url: dummyPostImageUrl,
        title:
            "AICTE-NEAT recomments ulektz campus to all colleges nad universities for",
        date: "15 May"));
    timelineList.add(TimelineItem(
        url: dummyPostImageUrl,
        title:
            "AICTE-NEAT recomments ulektz campus to all colleges nad universities for",
        date: "15 May"));

    return Container(
      color: Theme.of(this.context).backgroundColor,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(0.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 14.0),
                  child: Text(
                    "Timeline",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
                FlatButton(
                  onPressed: () {
                    /*Navigator.pushNamed(context, RoutePaths.MyTimeline,
                        arguments: MyTimelineArguments(
                          name: model.profileDetailModel.firstName,
                          professionalTitle: model.profileDetailModel.professionalTitle,
                          profileImage: model.profileDetailModel.profileImage,
                          bannerImage: model.profileDetailModel.bannerImage,
                          connectionsCount: model.profileDetailModel.connectedcount,
                          viewsCount: model.profileDetailModel.viewUsrCount,
                          likesCount: model.profileDetailModel.likeUsrCount,
                        ));*/
                  },
                  child: Text(
                    "View all",
                    style: TextStyle(
                        fontSize: 16.6,
                        fontWeight: FontWeight.w500,
                        color: primaryColor),
                  ),
                ),
              ],
            ),
          ),
          _divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
            child: ListView.builder(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                itemCount: timelineList.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Container(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Color(0xffE5F6FE)
                          : Colors.blue.withOpacity(0.25),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: <Widget>[
                            Image.network(
                              timelineList[index].url,
                              width: 77,
                              height: 77,
                              fit: BoxFit.cover,
                            ),
                            Flexible(
                              fit: FlexFit.loose,
                              child: Container(
                                height: 77,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Column(
                                    //mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Flexible(
                                          child: Text(
                                        timelineList[index].title,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15.2),
                                      )),
                                      Text(timelineList[index].date)
                                    ],
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                }),
          ),
          Container(
            color: Theme.of(this.context).dividerColor,
            height: 10,
          )
        ],
      ),
    );
  }

  _divider() {
    return Container(
      height: 1,
      color: Colors.grey.withOpacity(0.35),
    );
  }

  _basicDetails(MyProfileViewModel model, GlobalKey<ScaffoldState> key,
      BuildContext context) {
    return Container(
      color: Theme.of(this.context).backgroundColor,
      child: Stack(
        clipBehavior: Clip.none, children: <Widget>[
          /*Column(
            children: <Widget>[
              bannerImageFile != null
                  ? Image.file(bannerImageFile,
                      height: 124, width: double.infinity, fit: BoxFit.cover)
                  : CachedNetworkImage(
                      imageUrl: middleWare.validString(""),

                     height: 124,
                      width: double.infinity,
                      placeholder: (context, url) => Container(),
                      errorWidget: (context, url, error) => Container(),
                      fit: BoxFit.cover,
                    ),
            ],
          ),*/
          /*Opacity(
            opacity: 0.5,
            child: Container(
              height: 124,
              color: Colors.black,
            ),
          ),*/
          /*Container(
            padding: EdgeInsets.only(top: 80),
            width: double.infinity,
            child: Align(
              alignment: Alignment.bottomRight,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  onPressed: () async {
                    var iFSuccess = await Navigator.pushNamed(
                        this.context, RoutePaths.ModifyProfileHeadline,
                        arguments: ModifyHeadLineViewArguments(
                            forEdit: true,
                            userName: middleWare.validString(
                                model.profileDetailModel.profile.name),
                            userProfileHeadline: middleWare.validString(model
                                .profileDetailModel.profile.professionalTitle),
                            userLocation: middleWare.validString(
                                model.profileDetailModel.profile.city),
                            userProfileUrl: middleWare.validString(
                                model.profileDetailModel.profile.profileUrl),
                            userCountry: middleWare.validString(
                                model.profileDetailModel.profile.country)));
                    iFSuccess == true
                        ? model.getProfileData(this.context)
                        : Container();
                  },
                  icon: Icon(
                    Icons.edit,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),*/
          /*Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: InkWell(
                  onTap: () async {
                    await showBottomSheetForProfileImage(
                        this.context, 'isBanner', model, key);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        color: Color(0xff777885), shape: BoxShape.circle),
                    child: Padding(
                      padding: const EdgeInsets.all(9.0),
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),*/
          Container(
            padding: EdgeInsets.only(top: 20),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 136,
                  height: 136,
                  child: Stack(
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.4),
                              blurRadius: 3.0, // soften the shadow
                              spreadRadius: 0.0, //extend the shadow
                              offset: Offset(
                                0.0, // Move to right 10  horizontally
                                3.0, // Move to bottom 10 Vertically
                              ),
                            )
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: profileImageFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(60.0),
                                  child: Image.file(profileImageFile,
                                      height: 136,
                                      width: 136,
                                      fit: BoxFit.cover))
                              : RoundedImage(
                                  middleWare.validString(model
                                      .profileDetailModel.profile.profileImage),
                                  width: 136,
                                  height: 136,
                                  previewWidget: Icon(
                                    Icons.person,
                                    size: 85,
                                    color: Colors.grey.withOpacity(0.3),
                                  ),
                                ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 7.0, top: 4.0),
                          child: InkWell(
                            onTap: () async {
                              await showBottomSheetForProfileImage(
                                  this.context, 'isProfile', model, key);
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              child: Stack(
                                children: <Widget>[
                                  Opacity(
                                    opacity: 0.5,
                                    child: Container(
                                      decoration: BoxDecoration(
                                          //color: Color(0xff777885),
                                          color: Colors.black,
                                          shape: BoxShape.circle),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Icon(
                                        Icons.camera_alt,
                                        color: Colors.white,
                                        size: 21,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: Text(
                          middleWare.validString(
                              model.profileDetailModel.profile.name),
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.w400),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: IconButton(
                            onPressed: () async {
                              var iFSuccess = await Navigator.pushNamed(
                                  this.context, RoutePaths.ModifyProfileHeadline,
                                  arguments: ModifyHeadLineViewArguments(
                                      forEdit: true,
                                      userName: middleWare.validString(model
                                          .profileDetailModel.profile.name),
                                      userProfileHeadline: middleWare.validString(model
                                          .profileDetailModel
                                          .profile
                                          .professionalTitle),
                                      userLocation: middleWare.validString(model
                                          .profileDetailModel.profile.city),
                                      userProfileUrl:
                                          middleWare.validString(model.profileDetailModel.profile.profileUrl),
                                      userCountry: middleWare.validString(model.profileDetailModel.profile.country)));
                              iFSuccess == true
                                  ? model.getProfileData(this.context)
                                  : Container();
                            },
                            icon: Icon(
                              Icons.edit,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(top: 4.0, right: 10.0, left: 10.0),
                  child:
                      model.profileDetailModel.profile.professionalTitle != null
                          ? Opacity(
                              opacity: 0.7,
                              child: Text(
                                middleWare.validString(model.profileDetailModel
                                    .profile.professionalTitle),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    //color: Colors.black.withOpacity(0.7),
                                    fontSize: 16),
                              ),
                            )
                          : SizedBox(),
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(top: 6.0, right: 10.0, left: 10.0),
                  child: model.profileDetailModel.profile.city != null
                      ? Text(
                          middleWare.validString(
                              model.profileDetailModel.profile.city),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w300),
                        )
                      : SizedBox(),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20.0),
                  child: Container(
                    height: 1,
                    color: Colors.grey.withOpacity(0.35),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Container(
                        width: 48,
                        height: 48,
                        child: CircleAvatar(
                          child: Icon(
                            Icons.phone,
                            color: Color(0xff0178E3),
                          ),
                          backgroundColor: Color(0xffE3F2FF),
                        ),
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Opacity(
                                opacity: 0.8,
                                child: Text(
                                  middleWare.validString(model
                                      .profileDetailModel.profile.mobileNo),
                                  style: TextStyle(
                                      fontSize: 17,
                                      //color: Colors.black.withOpacity(0.8),
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Opacity(
                                  opacity: 0.7,
                                  child: Text(
                                    "Mobile",
                                    style: TextStyle(
                                        //color: Colors.black.withOpacity(0.7),
                                        fontSize: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          //shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(45)),
                          color: Colors.transparent,
                          child: IconButton(
                            onPressed: () {
                              showBottomSheetForChangeMobileNumber(
                                  model,
                                  middleWare.validString(model
                                      .profileDetailModel.profile.mobileNo));
                            },
                            icon: Icon(
                              Icons.edit,
                              size: 18,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 11.0, left: 80.0),
                  child: Container(
                    width: double.infinity,
                    height: 1,
                    color: Colors.grey.withOpacity(0.35),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 9.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(0),
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Container(
                        width: 48,
                        height: 48,
                        child: CircleAvatar(
                          child: Icon(
                            Icons.mail,
                            color: Color(0xff2F982F),
                            size: 21.0,
                          ),
                          backgroundColor: Color(0xffD0F5D0),
                        ),
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 0.0),
                                child: Opacity(
                                  opacity: 0.8,
                                  child: Text(
                                    middleWare.validString(
                                        model.profileDetailModel.profile.email),
                                    style: TextStyle(
                                        fontSize: 17,
                                        //color: Colors.black.withOpacity(0.8),
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Opacity(
                                  opacity: 0.7,
                                  child: Text(
                                    "Email Address",
                                    style: TextStyle(
                                        //color: Colors.black.withOpacity(0.7),
                                        fontSize: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: IconButton(
                            onPressed: () {
                              showBottomSheetForChangeEmailAddress(
                                model,
                                middleWare.validString(
                                    model.profileDetailModel.profile.email),
                              );
                            },
                            icon: Icon(
                              Icons.edit,
                              size: 18,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, left: 80.0),
                  child: Container(
                    width: double.infinity,
                    height: 1,
                    color: Colors.grey.withOpacity(0.35),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 9.0),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      child: CircleAvatar(
                        child: Icon(
                          Icons.person,
                          color: Color(0xffFF421B),
                        ),
                        backgroundColor: Color(0xffFFD3CA),
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Flexible(
                              flex: 75,
                              child: Container(
                                height: 15,
                                child: Slider(
                                  value: model.profileDetailModel.profile
                                      .profileCompletion
                                      .toDouble(),
                                  min: 1,
                                  max: 100,
                                  divisions: 100,
                                  activeColor: Colors.blue,
                                  inactiveColor: Colors.grey.withOpacity(0.4),
                                  //label: '${valueHolder.round()}',
                                  onChanged: (double newValue) {},
                                ),
                              ),
                            ),
                            Flexible(
                              flex: 20,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: double.infinity,
                                  //color: Colors.red,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 5.0),
                                    child: Text(
                                      middleWare.validString(model
                                              .profileDetailModel
                                              .profile
                                              .profileCompletion
                                              .toString()) +
                                          "%",
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                          color: primaryColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Opacity(
                            opacity: 0.7,
                            child: Text(
                              "Profile Strength",
                              style: TextStyle(
                                  //color: Colors.black.withOpacity(0.7),
                                  fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, left: 80.0),
                  child: Container(
                    width: double.infinity,
                    height: 1,
                    color: Colors.grey.withOpacity(0.35),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      child: CircleAvatar(
                        child: Icon(
                          Icons.language,
                          color: Color(0xff9556DC),
                        ),
                        backgroundColor: Color(0xffECDEFC),
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        InkWell(
                          onTap: () async {
                            if (Provider.of<DataConnectionStatus>(this.context,
                                    listen: false) ==
                                DataConnectionStatus.connected) {
                              await openWebBrowser(context,
                                  'https://www.ulektz.com/in/${middleWare.validString(model.profileDetailModel.profile.profileUrl)}');
                            } else {
                              showSnackBar(this.context,
                                  content: Text("You are Offline"));
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(top: 0.0),
                            child: Text(
                              'https://www.ulektz.com/in/${middleWare.validString(model.profileDetailModel.profile.profileUrl)}',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: primaryColor,
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.w400),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Opacity(
                            opacity: 0.7,
                            child: Text(
                              "Profile URL",
                              style: TextStyle(
                                  //color: Colors.black.withOpacity(0.7),
                                  fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Container(
                    height: 10,
                    color: Theme.of(this.context).dividerColor,
                  ),
                ),
                Container(
                  child: Padding(
                    padding: const EdgeInsets.only(
                        top: 20.0, left: 24.0, right: 24.0, bottom: 0.0),
                    child: Column(
                      children: <Widget>[
                        Text(
                          "Your profile is visible to recruiters for internship and job opportunities",
                          style: TextStyle(fontSize: 16.8),
                          textAlign: TextAlign.center,
                        ),
                        FlatButton(
                          onPressed: () {
                            showBottomSheetForProfileVisibleToRecruiters(
                                this.context);
                          },
                          child: Text(
                            "Edit Settings",
                            style: TextStyle(
                                color: Colors.blue,
                                fontSize: 15.4,
                                fontWeight: FontWeight.w400,
                                decoration: TextDecoration.underline),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Container(
                    height: 10,
                    color: Theme.of(this.context).dividerColor,
                  ),
                ),
                /*Container(
                  //padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                  height: 60,
                  child: Row(
                    //mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Flexible(
                        flex: 2,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(
                                this.context, RoutePaths.ProfileViewsAndLikes,
                                arguments: ViewType.CONNECTIONS),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 35,
                                  height: 35,
                                  child: CircleAvatar(
                                    backgroundColor: Color(0xffECF2FF),
                                    child: Icon(
                                      Icons.group,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Opacity(
                                          opacity: 0.8,
                                          child: Text(
                                            middleWare.validString(model
                                                .profileDetailModel
                                                .profile
                                                .connectedcount),
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        Opacity(
                                          opacity: 0.7,
                                          child: Text(
                                            "Connections",
                                            style: TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        color: Colors.grey.withOpacity(0.4),
                        height: 60,
                      ),
                      Flexible(
                        flex: 2,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(
                                this.context, RoutePaths.ProfileViewsAndLikes,
                                arguments: ViewType.PROFILE_VIEWS),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 35,
                                  height: 35,
                                  child: CircleAvatar(
                                    backgroundColor: Color(0xffFFF0F2),
                                    child: Icon(
                                      Icons.visibility,
                                      size: 18,
                                      color: Color(0xffFF4154),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 11.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Opacity(
                                        opacity: 0.8,
                                        child: Text(
                                          middleWare.validString(model
                                              .profileDetailModel
                                              .profile
                                              .viewUsrCount),
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      Opacity(
                                        opacity: 0.7,
                                        child: Text(
                                          "Views",
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        color: Colors.grey.withOpacity(0.4),
                        height: 60,
                      ),
                      Flexible(
                        flex: 2,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(
                                this.context, RoutePaths.ProfileViewsAndLikes,
                                arguments: ViewType.PROFILE_LIKES),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 35,
                                  height: 35,
                                  child: CircleAvatar(
                                    backgroundColor: Color(0xffFFF7E0),
                                    child: Icon(
                                      Icons.thumb_up,
                                      size: 15,
                                      color: Color(0xffFFC721),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 11.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Opacity(
                                        opacity: 0.8,
                                        child: Text(
                                          middleWare.validString(model
                                              .profileDetailModel
                                              .profile
                                              .likeUsrCount),
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      Opacity(
                                        opacity: 0.7,
                                        child: Text(
                                          "Likes",
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  height: 10,
                  color: Theme.of(this.context).dividerColor,
                )*/
              ],
            ),
          )
        ],
      ),
    );
  }

  showBottomSheetForProfileVisibleToRecruiters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      builder: (BuildContext bc) {
        return Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            //color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                /*_bottomSheetOptionItem(Icons.highlight_off, 'Hide this post',
                    'See fewer posts like this'),
                _bottomSheetOptionItem(Icons.do_not_disturb, 'Unfollow',
                    'Stop seeing posts but stay in connect'),
                _bottomSheetOptionItem(Icons.announcement, 'Report this post',
                    'This post is inappropriate'),*/
                Padding(
                  padding: const EdgeInsets.only(
                      left: 24.0, top: 4.0, bottom: 9.0, right: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text("Your Profile is visible to recruiters",
                            style: TextStyle(
                                fontSize: 16.1, fontWeight: FontWeight.w500)),
                      ),
                      BottomSheetSwitch(
                        switchValue: isProfileVisibleToRecruiters,
                        valueChanged: (value) {
                          isProfileVisibleToRecruiters = value;
                        },
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  String profileTitle(String instName, String role, String professionalTitle) {
    if (professionalTitle.isNotEmpty) {
      return professionalTitle;
    } else if (instName.isEmpty) {
      return role;
    } else {
      return role + " at " + instName;
    }
  }

  String calculateExperienceDuration(
      String fromYear, String toYear, String fromMonth, String toMonth) {
    String year = "";
    String months = "";

    try {
      int fromMonthCount = _monthList.indexOf(fromMonth) + 1;
      int toMonthCount = _monthList.indexOf(toMonth) + 1;

      int difference = Jiffy([int.parse(fromYear), fromMonthCount, 11])
          .diff(Jiffy([int.parse(toYear), toMonthCount, 11]), Units.MONTH);

      int years = difference ~/ 12;
      years = int.parse(years.toString().replaceAll("-", ""));
      int remainingMonths = difference.remainder(12);
      remainingMonths =
          int.parse(remainingMonths.toString().replaceAll("-", ""));

      if (years == 1) {
        year = "$years year";
      } else if (years > 1) {
        year = "$years years";
      }

      if (remainingMonths == 1) {
        months = " $remainingMonths month";
      } else if (remainingMonths > 1) {
        months = " $remainingMonths months";
      }
    } catch (e) {
      print(e);
    }
    return year + months;
  }

  dateContentVisible(
      String primaryString, String secondaryString, int index, String symbol) {
    if ((!primaryString.contains("") || primaryString.isNotEmpty) &&
        (!secondaryString.contains("") || secondaryString.isNotEmpty)) {
      return Text(
        primaryString + symbol + secondaryString,
        style: TextStyle(
            fontSize: (symbol.contains(" , ")
                ? 13.5
                : symbol.contains(" | ")
                    ? 15.5
                    : 12),
            fontWeight:
                symbol.contains(" | ") ? FontWeight.w600 : FontWeight.w400,
            color: symbol.contains(" | ")
                ? Theme.of(this.context).brightness == Brightness.light
                    ? Colors.black /*.withOpacity(0.8)*/
                    : Colors.white /*.withOpacity(0.8)*/
                : symbol.contains(" , ")
                    ? Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.85)
                        : Colors.white.withOpacity(0.85)
                    : Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.5)
                        : Colors.white.withOpacity(0.5)),
      );
    } else if ((!primaryString.contains("") || primaryString != null) &&
        (secondaryString.contains("") || secondaryString == null)) {
      return Text(
        primaryString,
        style: TextStyle(
            fontSize: (symbol.contains(" , ")
                ? 13.5
                : symbol.contains(" | ")
                    ? 15.5
                    : 12),
            fontWeight:
                symbol.contains(" | ") ? FontWeight.w600 : FontWeight.w400,
            color: symbol.contains(" | ")
                ? Theme.of(this.context).brightness == Brightness.light
                    ? Colors.black /*.withOpacity(0.8)*/
                    : Colors.white /*.withOpacity(0.8)*/
                : symbol.contains(" , ")
                    ? Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.85)
                        : Colors.white.withOpacity(0.85)
                    : Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.5)
                        : Colors.white.withOpacity(0.5)),
      );
    }
  }

  dateExperienceContentVisible(Experience userExperiences, String primaryString,
      String secondaryString, int index, String symbol) {
    String toMonth = "";
    String toYear = "";
    String strDuration = "";
    if (userExperiences.currentlyWorking.contains("yes")) {
      var now = new DateTime.now();
      toMonth = now.month.toString();
      toYear = now.year.toString();
      print("toYear $toYear");
      print("toMonth $toMonth");
    } else {
      toYear = userExperiences.toYear;
      toMonth = userExperiences.toMonth;
    }
    strDuration = calculateExperienceDuration(userExperiences.fromYear, toYear,
                userExperiences.fromMonth, toMonth)
            .trim()
            .isNotEmpty
        ? " | " +
            calculateExperienceDuration(userExperiences.fromYear, toYear,
                userExperiences.fromMonth, toMonth)
        : "";
    if ((!primaryString.contains("") || primaryString.isNotEmpty) &&
        (!secondaryString.contains("") || secondaryString.isNotEmpty)) {
      return Text(
        primaryString + symbol + secondaryString + strDuration,
        style: TextStyle(
            fontSize: (symbol.contains(" , ")
                ? 13.5
                : symbol.contains(" | ")
                    ? 15.5
                    : 12),
            fontWeight:
                symbol.contains(" | ") ? FontWeight.w600 : FontWeight.w400,
            color: symbol.contains(" | ")
                ? Theme.of(this.context).brightness == Brightness.light
                    ? Colors.black /*.withOpacity(0.8)*/
                    : Colors.white /*.withOpacity(0.8)*/
                : symbol.contains(" , ")
                    ? Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.85)
                        : Colors.white.withOpacity(0.85)
                    : Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.5)
                        : Colors.white.withOpacity(0.5)),
      );
    } else if ((!primaryString.contains("") || primaryString != null) &&
        (secondaryString.contains("") || secondaryString == null)) {
      return Text(
        primaryString + strDuration,
        style: TextStyle(
            fontSize: (symbol.contains(" , ")
                ? 13.5
                : symbol.contains(" | ")
                    ? 15.5
                    : 12),
            fontWeight:
                symbol.contains(" | ") ? FontWeight.w600 : FontWeight.w400,
            color: symbol.contains(" | ")
                ? Theme.of(this.context).brightness == Brightness.light
                    ? Colors.black /*.withOpacity(0.8)*/
                    : Colors.white /*.withOpacity(0.8)*/
                : symbol.contains(" , ")
                    ? Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.85)
                        : Colors.white.withOpacity(0.85)
                    : Theme.of(this.context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.5)
                        : Colors.white.withOpacity(0.5)),
      );
    }
  }

  showBottomSheetForChangeMobileNumber(
      MyProfileViewModel model, String mobileNo) async {
    String statusMsg = '';
    bool isError;
    bool isOtpScreen = false;
    bool isBusy = false;
    _mobileNumberTextController.text = mobileNo;
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: this.context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
//padding: MediaQuery.of(context).viewInsets,
            child: Container(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 4,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Change Mobile number",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    AnimatedCrossFade(
                      duration: Duration(milliseconds: 800),
                      firstChild: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Form(
                          key: _changeMobileNumberFormKey,
                          child: Column(
                            children: [
                              TextFormField(
                                keyboardType: TextInputType.number,
                                controller: _mobileNumberTextController,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                        'Enter Mobile number'),
                                validator: (String value) {
                                  if (value.trim().isEmpty) {
                                    return "Please enter mobile number";
                                  } else if (!mobileRegEx.hasMatch(value)) {
                                    return "Please enter valid mobile number";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Container(
                                width: double.infinity,
                                height: 45,
                                child: CustomBottomSheetButtonWithProgress(
                                  text: 'Continue',
                                  isShowProgress: isBusy,
                                  onNetworkError: () {
                                    state(() {
                                      isBusy = false;
                                      isOtpScreen = false;
                                      isError = true;
                                      statusMsg = 'You are Offline';
                                    });
                                  },
                                  onPressed: () async {
                                    if (!isBusy) {
                                      FocusScope.of(context).unfocus();
                                      if (_changeMobileNumberFormKey
                                          .currentState
                                          .validate()) {
                                        state(() {
                                          isBusy = true;
                                        });
                                        var status = await model
                                            .changeEmailOrMobileNumber(
                                                '',
                                                _mobileNumberTextController.text
                                                    .trim());
                                        state(() {
                                          isBusy = false;
                                        });
                                        if (status.toLowerCase() ==
                                            'Otp Sent Successfully'
                                                .toLowerCase()) {
                                          state(() {
                                            isOtpScreen = true;
                                            isError = null;
                                            statusMsg = '';
                                          });
                                        } else {
                                          state(() {
                                            isOtpScreen = false;
                                            isError = true;
                                            statusMsg = status;
                                          });
                                        }
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      secondChild: isOtpScreen
                          ? Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                children: [
                                  TextFieldPinAutoFill(
                                    //autofocus: true,
                                    decoration:
                                        CustomAppTheme.boxTextFieldDecoration(
                                            'Enter OTP'),
                                    currentCode: _code,
                                    onCodeChanged: (code) {
                                      state(() {
                                        _code = code;
                                      });
                                      if (code.length == 5) {
                                        FocusScope.of(context).unfocus();
                                      }
                                    },
                                    codeLength: 5,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 45,
                                    child: CustomBottomSheetButtonWithProgress(
                                      text: 'Continue',
                                      isShowProgress: isBusy,
                                      onNetworkError: () {
                                        state(() {
                                          isBusy = false;
                                          isOtpScreen = false;
                                          isError = true;
                                          statusMsg = 'You are Offline';
                                        });
                                      },
                                      onPressed: () async {
                                        if (!isBusy) {
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumberVerifyOtp(
                                                  '',
                                                  _mobileNumberTextController
                                                      .text
                                                      .trim(),
                                                  _code);
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.contains("success")) {
                                            try {
                                              await model
                                                  .updateMobileNumberPreference(
                                                      _mobileNumberTextController
                                                          .text);
                                              state(() {
                                                isOtpScreen = false;
                                                isError = false;
                                                statusMsg =
                                                    'Mobile number changed successfully';
                                              });
                                            } catch (e) {
                                              print(e);
                                            }
                                          } else {
                                            state(() {
                                              isOtpScreen = false;
                                              isError = true;
                                              statusMsg = status;
                                            });
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                isError != null
                                    ? CircleAvatar(
                                        backgroundColor: isError
                                            ? Colors.red.withOpacity(0.9)
                                            : Colors.green.withOpacity(0.9),
                                        radius: 35,
                                        child: Icon(
                                          isError
                                              ? Icons.error_outline
                                              : Icons.check,
                                          color: Colors.white,
                                          size: 40,
                                        ),
                                      )
                                    : Container(
                                        height: 60,
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                Text(statusMsg,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500)),
                                SizedBox(
                                  height: 30,
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 45,
                                  child: CustomRaisedButton(
                                    buttonColor: Color(0xff0077E3),
                                    text: isError != null
                                        ? isError
                                            ? 'Try Again'
                                            : 'OK'
                                        : 'OK',
                                    onPressed: () {
                                      if (isError) {
                                        state(() {
                                          isError = null;
                                          statusMsg = '';
                                        });
                                      } else {
                                        Navigator.pop(context, true);
                                      }
                                    },
                                  ),
                                )
                              ],
                            ),
                      crossFadeState: isError == null && !isOtpScreen
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    _mobileNumberTextController.text = '';
    model.getProfileData(this.context, isShowProgress: false);
  }

  showBottomSheetForChangeEmailAddress(
      MyProfileViewModel model, String email) async {
    String statusMsg = '';
    bool isError;
    bool isOtpScreen = false;
    bool isBusy = false;
    _emailTextController.text = email;
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: this.context,
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 4,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Change Email address",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    AnimatedCrossFade(
                      duration: Duration(milliseconds: 800),
                      firstChild: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Form(
                          key: _changeEmailFormKey,
                          child: Column(
                            children: [
                              TextFormField(
                                keyboardType: TextInputType.emailAddress,
                                controller: _emailTextController,
                                decoration:
                                    CustomAppTheme.boxTextFieldDecoration(
                                        'Enter Email address'),
                                validator: (String value) {
                                  if (value.trim().isEmpty) {
                                    return "Please enter email address";
                                  } else if (!emailRegEx.hasMatch(value)) {
                                    return "Please enter valid email addess";
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Container(
                                width: double.infinity,
                                height: 45,
                                child: CustomBottomSheetButtonWithProgress(
                                  text: 'Continue',
                                  isShowProgress: isBusy,
                                  onNetworkError: () {
                                    state(() {
                                      isBusy = false;
                                      isOtpScreen = false;
                                      isError = true;
                                      statusMsg = 'You are Offline';
                                    });
                                  },
                                  onPressed: () async {
                                    FocusScope.of(context).unfocus();
                                    if (!isBusy) {
                                      if (_changeEmailFormKey.currentState
                                          .validate()) {
                                        state(() {
                                          isBusy = true;
                                        });
                                        var status = await model
                                            .changeEmailOrMobileNumber(
                                                _emailTextController.text
                                                    .trim(),
                                                '');
                                        state(() {
                                          isBusy = false;
                                        });
                                        if (status.toLowerCase() ==
                                            'Otp Sent Successfully'
                                                .toLowerCase()) {
                                          state(() {
                                            isOtpScreen = true;
                                            isError = null;
                                            statusMsg = '';
                                          });
                                        } else {
                                          state(() {
                                            isOtpScreen = false;
                                            isError = true;
                                            statusMsg = status;
                                          });
                                        }
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      secondChild: isOtpScreen
                          ? Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                children: [
                                  TextFieldPinAutoFill(
                                    decoration:
                                        CustomAppTheme.boxTextFieldDecoration(
                                            'Enter OTP'),
                                    currentCode: _code,
                                    onCodeChanged: (code) {
                                      setState(() {
                                        _code = code;
                                      });
                                      if (code.length == 5) {
                                        FocusScope.of(context).unfocus();
                                      }
                                    },
                                    codeLength: 5,
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 45,
                                    child: CustomBottomSheetButtonWithProgress(
                                      text: 'Continue',
                                      isShowProgress: isBusy,
                                      onNetworkError: () {
                                        state(() {
                                          isBusy = false;
                                          isOtpScreen = false;
                                          isError = true;
                                          statusMsg = 'You are Offline';
                                        });
                                      },
                                      onPressed: () async {
                                        if (!isBusy) {
                                          state(() {
                                            isBusy = true;
                                          });
                                          var status = await model
                                              .changeEmailOrMobileNumberVerifyOtp(
                                                  _emailTextController.text
                                                      .trim(),
                                                  '',
                                                  _code);
                                          state(() {
                                            isBusy = false;
                                          });
                                          if (status.contains("success")) {
                                            try {
                                              await model.updateEmailPreference(
                                                  _emailTextController.text
                                                      .trim());
                                              state(() {
                                                isOtpScreen = false;
                                                isError = false;
                                                statusMsg =
                                                    'Email changed successfully';
                                              });
                                            } catch (e) {
                                              print(e);
                                            }
                                          } else {
                                            state(() {
                                              isOtpScreen = false;
                                              isError = true;
                                              statusMsg = status;
                                            });
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                isError != null
                                    ? CircleAvatar(
                                        backgroundColor: isError
                                            ? Colors.red.withOpacity(0.9)
                                            : Colors.green.withOpacity(0.9),
                                        radius: 35,
                                        child: Icon(
                                          isError
                                              ? Icons.error_outline
                                              : Icons.check,
                                          color: Colors.white,
                                          size: 40,
                                        ),
                                      )
                                    : Container(
                                        height: 60,
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                Text(statusMsg,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500)),
                                SizedBox(
                                  height: 30,
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 45,
                                  child: CustomRaisedButton(
                                    buttonColor: Color(0xff0077E3),
                                    text: isError != null
                                        ? isError
                                            ? 'Try Again'
                                            : 'OK'
                                        : 'OK',
                                    onPressed: () {
                                      if (isError) {
                                        state(() {
                                          isOtpScreen = false;
                                          isError = null;
                                          statusMsg = '';
                                        });
                                      } else {
                                        Navigator.pop(context, true);
                                      }
                                    },
                                  ),
                                )
                              ],
                            ),
                      crossFadeState: isError == null && !isOtpScreen
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    _emailTextController.text = '';
    model.getProfileData(this.context, isShowProgress: false);
  }

  showBottomSheetForProfileImage(BuildContext context, String whereFrom,
      MyProfileViewModel model, GlobalKey<ScaffoldState> key) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      builder: (BuildContext bc) {
        return Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                BottomSheetOption(
                  icon: Icons.photo_camera,
                  title: 'Take Photo',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), whereFrom, model,
                            context, key);
                      }
                     /* PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.camera,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), whereFrom, model,
                            context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                    //permissionHandler(context, whereFrom, model, key);
                  },
                ),
                BottomSheetOption(
                  icon: Icons.image,
                  title: 'Choose From Gallery',
                  onPressed: () async {
                    try {
                      Navigator.pop(context);
                      final ImagePicker _picker = ImagePicker();
                      XFile file = await _picker.pickImage(
                        source: ImageSource.camera, // or ImageSource.gallery
                        maxWidth: 600,
                      );
                      if (file != null) {
                        cropImage(File(file.path), whereFrom, model,
                            context, key);
                      }
                     /* PickedFile pickedFile;
                      pickedFile = await imagePicker.getImage(
                          source: ImageSource.gallery,
                          imageQuality: middleWare.compressImage);
                      File image = File(pickedFile.path);
                      if (image != null) {
                        cropImage(File(pickedFile.path), whereFrom, model,
                            context, key);
                      }*/
                    } catch (e) {
                      print(e);
                    }
                    /*var file = await FilePicker.getFile(type: FileType.image);
                    if (file != null) {
                      cropImage(file, whereFrom, model, context, key);
                      showLog("filePath ====>>>$file");
                    } else {
                      Navigator.pop(context);
                    }*/
                  },
                ),
                BottomSheetOption(
                  icon: Icons.cancel,
                  title: 'Cancel',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future cropImage(File image, String whereFrom, MyProfileViewModel model,
      BuildContext context, GlobalKey<ScaffoldState> key) async {
    File croppedFile = await ImageCropper.cropImage(
        sourcePath: image.path,
        aspectRatioPresets: Platform.isAndroid
            ? [
                CropAspectRatioPreset.square,
                CropAspectRatioPreset.ratio3x2,
                CropAspectRatioPreset.original,
                CropAspectRatioPreset.ratio4x3,
                CropAspectRatioPreset.ratio16x9
              ]
            : [
                CropAspectRatioPreset.original,
                CropAspectRatioPreset.square,
                CropAspectRatioPreset.ratio3x2,
                CropAspectRatioPreset.ratio4x3,
                CropAspectRatioPreset.ratio5x3,
                CropAspectRatioPreset.ratio5x4,
                CropAspectRatioPreset.ratio7x5,
                CropAspectRatioPreset.ratio16x9
              ],
        /*maxWidth: 512,
      maxHeight: 512,*/
        androidUiSettings: AndroidUiSettings(
            toolbarTitle: 'Edit Photo',
            toolbarColor: Colors.white,
            toolbarWidgetColor: Colors.black,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false),
        iosUiSettings: IOSUiSettings(
          title: 'Edit Photo',
        ));

    if (croppedFile != null) {
      /*var result = await model.callProfileImageUpload(
          context, 'image', whereFrom,
          file: croppedFile);*/

      final bytes = croppedFile.readAsBytesSync();
      String imageBase64 = base64Encode(bytes);
      var result = await model.uploadUserProfile(
          context,
          imageBase64,
          (extension(croppedFile.path)
              .substring(1, extension(croppedFile.path).length)));

      setState(() {
        whereFrom.contains('isBanner')
            ? bannerImageFile = croppedFile
            : profileImageFile = croppedFile;
      });
      if (result && whereFrom.contains('isBanner')) {
        //Navigator.pop(context);
        Fluttertoast.showToast(
            msg: "Banner Image Updated Successfully",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            timeInSecForIosWeb: 1,
            backgroundColor: Colors.black54,
            textColor: Colors.white,
            fontSize: 16.0);
      } else {
        //Navigator.pop(context);
        key.currentState.showSnackBar(new SnackBar(
          content: new Text('Profile Image Updated Successfully'),
        ));
      }
    }
    /*else {
      Navigator.pop(context);
    }*/
  }
}

class TimelineItem {
  String url;
  String title;
  String date;

  TimelineItem({this.url, this.title, this.date});
}

class ExperienceItem {
  String name;
  String place;
  String duration;
  String description;

  ExperienceItem({this.name, this.place, this.duration, this.description});
}

class EducationItem {
  String name;
  String place;
  String duration;

  EducationItem({this.name, this.place, this.duration});
}

class BottomSheetSwitch extends StatefulWidget {
  BottomSheetSwitch({@required this.switchValue, @required this.valueChanged});

  final bool switchValue;
  final ValueChanged valueChanged;

  @override
  _BottomSheetSwitch createState() => _BottomSheetSwitch();
}

class _BottomSheetSwitch extends State<BottomSheetSwitch> {
  bool _switchValue;

  @override
  void initState() {
    try {
      _switchValue = widget.switchValue;
      super.initState();
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Switch(
          value: _switchValue,
          activeColor: primaryColor,
          onChanged: (bool value) {
            setState(() {
              _switchValue = value;
              widget.valueChanged(value);
            });
          }),
    );
  }
}

class MyAppDataModel {
  StreamController<List<String>> _streamController =
      StreamController<List<String>>.broadcast();

  Sink<List<String>> get inputClickState => _streamController;

  Stream<List<String>> get outputResult =>
      _streamController.stream.map((data) => data);

  dispose() => _streamController.close();
}
