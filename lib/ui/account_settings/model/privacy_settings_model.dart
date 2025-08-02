// To parse this JSON data, do
//
//     final privacySettingsModel = privacySettingsModelFromJson(jsonString);

import 'dart:convert';

PrivacySettingsModel privacySettingsModelFromJson(str) =>
    PrivacySettingsModel.fromJson(json.decode(str));

String privacySettingsModelToJson(PrivacySettingsModel data) =>
    json.encode(data.toJson());

class PrivacySettingsModel {
  PrivacySettingsModel({
    this.statusmsg,
    this.privacy,
  });

  String statusmsg;
  Privacy privacy;

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) =>
      PrivacySettingsModel(
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
        privacy:
            json["privacy"] == null ? null : Privacy.fromJson(json["privacy"]),
      );

  Map<String, dynamic> toJson() => {
        "statusmsg": statusmsg == null ? null : statusmsg,
        "privacy": privacy == null ? null : privacy.toJson(),
      };
}

class Privacy {
  Privacy({
    this.connectionRequest,
    this.likeRequest,
    this.messageRequest,
    this.contactDetails,
    this.personalDetails,
    this.photo,
  });

  SettingDetail connectionRequest;
  SettingDetail likeRequest;
  SettingDetail messageRequest;
  SettingDetail contactDetails;
  SettingDetail personalDetails;
  SettingDetail photo;

  factory Privacy.fromJson(Map<String, dynamic> json) => Privacy(
        connectionRequest: json["connection_request"] == null
            ? null
            : SettingDetail.fromJson(
                json["connection_request"], 'connection_request'),
        likeRequest: json["like_request"] == null
            ? null
            : SettingDetail.fromJson(json["like_request"], 'like_request'),
        messageRequest: json["message_request"] == null
            ? null
            : SettingDetail.fromJson(
                json["message_request"], 'message_request'),
        contactDetails: json["contact_details"] == null
            ? null
            : SettingDetail.fromJson(
                json["contact_details"], 'contact_details'),
        personalDetails: json["personal_details"] == null
            ? null
            : SettingDetail.fromJson(
                json["personal_details"], 'personal_details'),
        photo: json["photo"] == null
            ? null
            : SettingDetail.fromJson(json["photo"], 'photo'),
      );

  Map<String, dynamic> toJson() => {
        "connection_request":
            connectionRequest == null ? null : connectionRequest.toJson(),
        "like_request": likeRequest == null ? null : likeRequest.toJson(),
        "message_request":
            messageRequest == null ? null : messageRequest.toJson(),
        "contact_details":
            contactDetails == null ? null : contactDetails.toJson(),
        "personal_details":
            personalDetails == null ? null : personalDetails.toJson(),
        "photo": photo == null ? null : photo.toJson(),
      };
}

class SettingDetail {
  SettingDetail({this.question, this.answers, this.checked, this.requestType});

  String question;
  Answers answers;
  String checked;
  String requestType;

  factory SettingDetail.fromJson(
          Map<String, dynamic> json, String requestType) =>
      SettingDetail(
          question: json["question"] == null ? null : json["question"],
          answers: json["answers"] == null
              ? null
              : Answers.fromJson(json["answers"]),
          checked: json["checked"] == null ? null : json["checked"],
          requestType: requestType);

  Map<String, dynamic> toJson() => {
        "question": question == null ? null : question,
        "answers": answers == null ? null : answers.toJson(),
        "checked": checked == null ? null : checked,
      };
}

class Answers {
  Answers({
    this.all,
    this.student,
    this.academician,
    this.no,
  });

  String all;
  String student;
  String academician;
  String no;

  factory Answers.fromJson(Map<String, dynamic> json) => Answers(
        all: json["all"] == null ? null : json["all"],
        student: json["student"] == null ? null : json["student"],
        academician: json["academician"] == null ? null : json["academician"],
        no: json["no"] == null ? null : json["no"],
      );

  Map<String, dynamic> toJson() => {
        "all": all == null ? null : all,
        "student": student == null ? null : student,
        "academician": academician == null ? null : academician,
        "no": no == null ? null : no,
      };
}
