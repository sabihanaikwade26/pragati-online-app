// To parse this JSON data, do
//
//     final woocommloginmodel = woocommloginmodelFromJson(jsonString);

import 'dart:convert';

Woocommloginmodel woocommloginmodelFromJson( str) => Woocommloginmodel.fromJson(json.decode(str));

String woocommloginmodelToJson(Woocommloginmodel data) => json.encode(data.toJson());

class Woocommloginmodel {
  Woocommloginmodel({
    this.success,
    this.message,
    this.userData,
  });

  int success;
  String message;
  UserData userData;

  factory Woocommloginmodel.fromJson(Map<String, dynamic> json) => Woocommloginmodel(
    success: json["success"],
    message: json["message"],
    userData: json["userData"]==null?null:UserData.fromJson(json["userData"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "userData": userData.toJson(),
  };
}

class UserData {
  UserData({
    this.id,
    this.email,
    this.name,
  });

  int id;
  String email;
  String name;

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    id: json["id"],
    email: json["email"],
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "email": email,
    "name": name,
  };
}
