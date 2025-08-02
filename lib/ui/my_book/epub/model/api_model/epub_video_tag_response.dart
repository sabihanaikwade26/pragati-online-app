// To parse this JSON data, do
//
//     final epubVideoTagResponse = epubVideoTagResponseFromJson(jsonString);

import 'dart:convert';

EpubVideoTagResponse epubVideoTagResponseFromJson(str) => EpubVideoTagResponse.fromJson(json.decode(str));

String epubVideoTagResponseToJson(EpubVideoTagResponse data) => json.encode(data.toJson());

class EpubVideoTagResponse {
  EpubVideoTagResponse({
    this.output,
  });

  Output output;

  factory EpubVideoTagResponse.fromJson(Map<String, dynamic> json) => EpubVideoTagResponse(
    output: json["output"] == null ? null : Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output == null ? null : output.toJson(),
  };
}

class Output {
  Output({
    this.status,
    this.oer,
  });

  String status;
  List<VideoTag> oer;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    status: json["status"] == null ? null : json["status"],
    oer: json["oer"] == null ? null : List<VideoTag>.from(json["oer"].map((x) => VideoTag.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status == null ? null : status,
    "oer": oer == null ? null : List<dynamic>.from(oer.map((x) => x.toJson())),
  };
}

class VideoTag {
  VideoTag({
    this.id,
    this.subjectCode,
    this.cntId,
    this.fileName,
    this.topicId,
    this.title,
    this.urlLink,
    this.imageUrl,
  });

  String id;
  String subjectCode;
  String cntId;
  String fileName;
  String topicId;
  String title;
  String urlLink;
  String imageUrl;

  factory VideoTag.fromJson(Map<String, dynamic> json) => VideoTag(
    id: json["id"] == null ? null : json["id"],
    //subjectCode: json["subject_code"] == null ? null : subjectCodeValues.map[json["subject_code"]],
    subjectCode: json["subject_code"] == null ? null : json["subject_code"],
    cntId: json["cntId"] == null ? null : json["cntId"],
    fileName: json["file_name"] == null ? null : json["file_name"],
    topicId: json["topic_id"] == null ? null : json["topic_id"],
    title: json["title"] == null ? null : json["title"],
    urlLink: json["url_link"] == null ? null : json["url_link"],
    imageUrl: json["image_url"] == null ? null : json["image_url"],
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    //"subject_code": subjectCode == null ? null : subjectCodeValues.reverse[subjectCode],
    "subject_code": subjectCode == null ? null : subjectCode,
    "cntId": cntId == null ? null : cntId,
    "file_name": fileName == null ? null : fileName,
    "topic_id": topicId == null ? null : topicId,
    "title": title == null ? null : title,
    "url_link": urlLink == null ? null : urlLink,
    "image_url": imageUrl == null ? null : imageUrl,
  };
}

enum SubjectCode { MA6151 }

final subjectCodeValues = EnumValues({
  "MA6151": SubjectCode.MA6151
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
