// To parse this JSON data, do
//
//     final wooSocialloginModel = wooSocialloginModelFromJson(jsonString);

import 'dart:convert';

WooSocialloginModel wooSocialloginModelFromJson(str) => WooSocialloginModel.fromJson(json.decode(str));

String wooSocialloginModelToJson(WooSocialloginModel data) => json.encode(data.toJson());

class WooSocialloginModel {
  WooSocialloginModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  Data data;

  factory WooSocialloginModel.fromJson(Map<String, dynamic> json) => WooSocialloginModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  Data({
    this.token,
    this.userEmail,
    this.userNicename,
    this.userDisplayName,
  });

  String token;
  String userEmail;
  String userNicename;
  String userDisplayName;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    token: json["token"],
    userEmail: json["user_email"],
    userNicename: json["user_nicename"],
    userDisplayName: json["user_display_name"],
  );

  Map<String, dynamic> toJson() => {
    "token": token,
    "user_email": userEmail,
    "user_nicename": userNicename,
    "user_display_name": userDisplayName,
  };
}
