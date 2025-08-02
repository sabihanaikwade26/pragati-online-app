// To parse this JSON data, do
//
//     final courseKeysModel = courseKeysModelFromJson(jsonString);

import 'dart:convert';

CourseSearchKeysModel courseKeysModelFromJson(str) => CourseSearchKeysModel.fromJson(json.decode(str));

String courseKeysModelToJson(CourseSearchKeysModel data) => json.encode(data.toJson());

class CourseSearchKeysModel {
  CourseSearchKeysModel({
    this.catInfo,
    this.pubInfo,
  });

  List<CourseCategoryInfo> catInfo;
  List<CourseProviderInfo> pubInfo;

  factory CourseSearchKeysModel.fromJson(Map<String, dynamic> json) => CourseSearchKeysModel(
    catInfo: json["catInfo"] == null ? null : List<CourseCategoryInfo>.from(json["catInfo"].map((x) => CourseCategoryInfo.fromJson(x))),
    pubInfo: json["pubInfo"] == null ? null : List<CourseProviderInfo>.from(json["pubInfo"].map((x) => CourseProviderInfo.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "catInfo": catInfo == null ? null : List<dynamic>.from(catInfo.map((x) => x.toJson())),
    "pubInfo": pubInfo == null ? null : List<dynamic>.from(pubInfo.map((x) => x.toJson())),
  };
}

class CourseCategoryInfo {
  CourseCategoryInfo({
    this.id,
    this.name,
    this.path,
    this.userId,
    this.status,
  });

  String id;
  String name;
  String path;
  String userId;
  String status;

  factory CourseCategoryInfo.fromJson(Map<String, dynamic> json) => CourseCategoryInfo(
    id: json["id"] == null ? null : json["id"],
    name: json["name"] == null ? null : json["name"],
    path: json["path"] == null ? null : json["path"],
    userId: json["user_id"] == null ? null : json["user_id"],
    status: json["status"] == null ? null : json["status"],
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    "name": name == null ? null : name,
    "path": path == null ? null : path,
    "user_id": userId == null ? null : userId,
    "status": status == null ? null : status,
  };
}

class CourseProviderInfo {
  CourseProviderInfo({
    this.userId,
    this.firstName,
    this.isChecked = false
  });

  String userId;
  String firstName;
  bool isChecked;

  factory CourseProviderInfo.fromJson(Map<String, dynamic> json) => CourseProviderInfo(
    userId: json["user_id"] == null ? null : json["user_id"],
    firstName: json["first_name"] == null ? null : json["first_name"],
  );

  Map<String, dynamic> toJson() => {
    "user_id": userId == null ? null : userId,
    "first_name": firstName == null ? null : firstName,
  };
}
