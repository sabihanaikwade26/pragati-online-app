// To parse this JSON data, do
//
//     final appNotificationContentModel = appNotificationContentModelFromJson(jsonString);

import 'dart:convert';

AppNotificationContentModel appNotificationContentModelFromJson(str) => AppNotificationContentModel.fromJson(json.decode(str));

String appNotificationContentModelToJson(AppNotificationContentModel data) => json.encode(data.toJson());

class AppNotificationContentModel {
  AppNotificationContentModel({
    this.output,
  });

  Output output;

  factory AppNotificationContentModel.fromJson(Map<String, dynamic> json) => AppNotificationContentModel(
    output: json["output"] == null ? null : Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output == null ? null : output.toJson(),
  };
}

class Output {
  Output({
    this.title,
    this.content,
    this.buttonText,
    this.pageValues,
    this.page,
  });

  String title;
  Content content;
  String buttonText;
  List<String> pageValues;
  String page;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    title: json["title"] == null ? null : json["title"],
    content: json["content"] == null ? null : Content.fromJson(json["content"]),
    buttonText: json["button_text"] == null ? null : json["button_text"],
    pageValues: json["page_values"] == null ? null : List<String>.from(json["page_values"].map((x) => x)),
    page: json["page"] == null ? null : json["page"],
  );

  Map<String, dynamic> toJson() => {
    "title": title == null ? null : title,
    "content": content == null ? null : content.toJson(),
    "button_text": buttonText == null ? null : buttonText,
    "page_values": pageValues == null ? null : List<dynamic>.from(pageValues.map((x) => x)),
    "page": page == null ? null : page,
  };
}

class Content {
  Content({
    this.type,
    this.value,
  });

  NotificationContentType type;
  String value;

  factory Content.fromJson(Map<String, dynamic> json) => Content(
    type: json["type"] == null ? null : notificationContentTypeValues.map[json["type"]],
    value: json["value"] == null ? null : json["value"],
  );

  Map<String, dynamic> toJson() => {
    "type": type == null ? null : type,
    "value": value == null ? null : value,
  };
}

enum NotificationContentType {WebUrl, HtmlData, Image}

final notificationContentTypeValues = EnumValues({
  "web_url": NotificationContentType.WebUrl,
  "html": NotificationContentType.HtmlData,
  "image": NotificationContentType.Image,
});

class EnumValues<T> {
  Map<String, T> map;
  Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    if (reverseMap == null) {
      reverseMap = map.map((k, v) => new MapEntry(v, k));
    }
    return reverseMap;
  }
}
