// To parse this JSON data, do
//
//     final connectionDetailModel = connectionDetailModelFromJson(jsonString);

import 'dart:convert';

ConnectionDetailModel connectionDetailModelFromJson(str) => ConnectionDetailModel.fromJson(json.decode(str));

String connectionDetailModelToJson(ConnectionDetailModel data) => json.encode(data.toJson());

class ConnectionDetailModel {
  ConnectionDetailModel({
    this.output,
  });

  Output output;

  factory ConnectionDetailModel.fromJson(Map<String, dynamic> json) => ConnectionDetailModel(
    output: json["output"] == null ? null : Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output == null ? null : output.toJson(),
  };
}

class Output {
  Output({
    this.result,
  });

  Result result;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    result: json["Result"] == null ? null : Result.fromJson(json["Result"]),
  );

  Map<String, dynamic> toJson() => {
    "Result": result == null ? null : result.toJson(),
  };
}

class Result {
  Result({
    this.id,
    this.settingProfileS,
    this.likeCount,
    this.likedUserId,
    this.viewCount,
    this.viewedUserId,
    this.connectionCount,
    this.connectedUserId,
    this.pendingCount,
    this.pendingUserId,
    this.likeDashBoardImg,
    this.viewDashBoardImg,
    this.ucash,
    this.todayUcash,
  });

  String id;
  SettingProfileS settingProfileS;
  int likeCount;
  String likedUserId;
  int viewCount;
  String viewedUserId;
  int connectionCount;
  String connectedUserId;
  int pendingCount;
  String pendingUserId;
  List<DashBoardImg> likeDashBoardImg;
  List<DashBoardImg> viewDashBoardImg;
  int ucash;
  int todayUcash;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"] == null ? null : json["id"],
    settingProfileS: json["setting_profile_s"] == null ? null : SettingProfileS.fromJson(json["setting_profile_s"]),
    likeCount: json["likeCount"] == null ? null : json["likeCount"],
    likedUserId: json["likedUserId"] == null ? null : json["likedUserId"],
    viewCount: json["viewCount"] == null ? null : json["viewCount"],
    viewedUserId: json["viewedUserId"] == null ? null : json["viewedUserId"],
    connectionCount: json["connectionCount"] == null ? null : json["connectionCount"],
    connectedUserId: json["connectedUserId"] == null ? null : json["connectedUserId"],
    pendingCount: json["pendingCount"] == null ? null : json["pendingCount"],
    pendingUserId: json["pendingUserId"] == null ? null : json["pendingUserId"],
    likeDashBoardImg: json["likeDashBoardImg"] == null ? null : List<DashBoardImg>.from(json["likeDashBoardImg"].map((x) => DashBoardImg.fromJson(x))),
    viewDashBoardImg: json["viewDashBoardImg"] == null ? null : List<DashBoardImg>.from(json["viewDashBoardImg"].map((x) => DashBoardImg.fromJson(x))),
    ucash: json["ucash"] == null ? null : json["ucash"],
    todayUcash: json["todayUcash"] == null ? null : json["todayUcash"],
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    "setting_profile_s": settingProfileS == null ? null : settingProfileS.toJson(),
    "likeCount": likeCount == null ? null : likeCount,
    "likedUserId": likedUserId == null ? null : likedUserId,
    "viewCount": viewCount == null ? null : viewCount,
    "viewedUserId": viewedUserId == null ? null : viewedUserId,
    "connectionCount": connectionCount == null ? null : connectionCount,
    "connectedUserId": connectedUserId == null ? null : connectedUserId,
    "pendingCount": pendingCount == null ? null : pendingCount,
    "pendingUserId": pendingUserId == null ? null : pendingUserId,
    "likeDashBoardImg": likeDashBoardImg == null ? null : List<dynamic>.from(likeDashBoardImg.map((x) => x.toJson())),
    "viewDashBoardImg": viewDashBoardImg == null ? null : List<dynamic>.from(viewDashBoardImg.map((x) => x.toJson())),
    "ucash": ucash == null ? null : ucash,
    "todayUcash": todayUcash == null ? null : todayUcash,
  };
}

class DashBoardImg {
  DashBoardImg({
    this.profileImage,
    this.firstName,
  });

  String profileImage;
  String firstName;

  factory DashBoardImg.fromJson(Map<String, dynamic> json) => DashBoardImg(
    profileImage: json["profile_image"] == null ? null : json["profile_image"],
    firstName: json["first_name"] == null ? null : json["first_name"],
  );

  Map<String, dynamic> toJson() => {
    "profile_image": profileImage == null ? null : profileImage,
    "first_name": firstName == null ? null : firstName,
  };
}

class SettingProfileS {
  SettingProfileS({
    this.connectionRequest,
    this.likeRequest,
    this.messageRequest,
    this.contactDetails,
    this.personalDetails,
    this.photo,
  });

  String connectionRequest;
  String likeRequest;
  String messageRequest;
  String contactDetails;
  String personalDetails;
  String photo;

  factory SettingProfileS.fromJson(Map<String, dynamic> json) => SettingProfileS(
    connectionRequest: json["connection_request"] == null ? null : json["connection_request"],
    likeRequest: json["like_request"] == null ? null : json["like_request"],
    messageRequest: json["message_request"] == null ? null : json["message_request"],
    contactDetails: json["contact_details"] == null ? null : json["contact_details"],
    personalDetails: json["personal_details"] == null ? null : json["personal_details"],
    photo: json["photo"] == null ? null : json["photo"],
  );

  Map<String, dynamic> toJson() => {
    "connection_request": connectionRequest == null ? null : connectionRequest,
    "like_request": likeRequest == null ? null : likeRequest,
    "message_request": messageRequest == null ? null : messageRequest,
    "contact_details": contactDetails == null ? null : contactDetails,
    "personal_details": personalDetails == null ? null : personalDetails,
    "photo": photo == null ? null : photo,
  };
}
