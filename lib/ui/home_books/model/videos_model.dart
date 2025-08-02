// To parse this JSON data, do
//
//     final privacySettingsModel = privacySettingsModelFromJson(jsonString);

import 'dart:convert';

import 'package:ulektz/ui/home_books/model/home_books_model.dart';

VideosModel videosModelFromJson(str) => VideosModel.fromJson(json.decode(str));

String videosToJson(VideosModel data) => json.encode(data.toJson());

class VideosModel {
  Output output;

  VideosModel({this.output});

  VideosModel.fromJson(Map<String, dynamic> json) {
    try {
      output =
          json['output'] != null ? new Output.fromJson(json['output']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.output != null) {
        data['output'] = this.output.toJson();
      }
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class Output {
  Result result;

  Output({this.result});

  Output.fromJson(Map<String, dynamic> json) {
    try {
      result =
          json['Result'] != null ? new Result.fromJson(json['Result']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.result != null) {
        data['Result'] = this.result.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Result {
  List<Videos> videos;

  Result({this.videos});

  Result.fromJson(Map<String, dynamic> json) {
    try {
      if (json['videos'] != null) {
        videos = new List<Videos>();
        json['videos'].forEach((v) {
          videos.add(new Videos.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.videos != null) {
        data['videos'] = this.videos.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

/*class Videos {
  String id;
  String title;
  String author;
  String url;
  String imagePath;
  bool isAddMyVideosProcess;
  String myVideoStatus;

  Videos({
    this.id,
    this.title,
    this.author,
    this.url,
    this.imagePath,
    this.myVideoStatus,
    this.isAddMyVideosProcess = false,
  });

  Videos.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      title = json['title'];
      author = json['author'];
      url = json['url'];
      imagePath = json['image_path'];
      isAddMyVideosProcess = false;
      myVideoStatus = json['myVideoStatus'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['title'] = this.title;
      data['author'] = this.author;
      data['url'] = this.url;
      data['image_path'] = this.imagePath;
      data['myVideoStatus'] = this.myVideoStatus;
    } catch (e) {
      print(e);
    }
    return data;
  }
}*/
