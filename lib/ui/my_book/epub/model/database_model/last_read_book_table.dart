// To parse this JSON data, do
//
//     final lastReadBookTable = lastReadBookTableFromJson(jsonString);

import 'dart:convert';

LastReadBookTable lastReadBookTableFromJson(String str) => LastReadBookTable.fromJson(json.decode(str));

String lastReadBookTableToJson(LastReadBookTable data) => json.encode(data.toJson());

class LastReadBookTable {
  LastReadBookTable({
    this.id,
    this.name,
    this.userId,
    this.orientation,
    this.chapterId,
    this.pageNumber,
    this.highestPageNumber,
    this.totalPageNumber,
    this.dateTime,
  });

  int id;
  String name;
  int userId;
  String orientation;
  int chapterId;
  int pageNumber;
  int highestPageNumber;
  int totalPageNumber;
  String dateTime;

  factory LastReadBookTable.fromJson(Map<String, dynamic> json) => LastReadBookTable(
    id: json["id"] == null ? null : json["id"],
    name: json["name"] == null ? null : json["name"],
    userId: json["user_id"] == null ? null : json["user_id"],
    orientation: json["orientation"] == null ? null : json["orientation"],
    chapterId: json["chapter_id"] == null ? null : json["chapter_id"],
    pageNumber: json["page_number"] == null ? null : json["page_number"],
    highestPageNumber: json["highest_page_number"] == null ? null : json["highest_page_number"],
    totalPageNumber: json["total_page_number"] == null ? null : json["total_page_number"],
    dateTime: json["date_time"] == null ? null : json["date_time"],
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    "name": name == null ? null : name,
    "user_id": userId == null ? null : userId,
    "orientation": orientation == null ? null : orientation,
    "chapter_id": chapterId == null ? null : chapterId,
    "page_number": pageNumber == null ? null : pageNumber,
    "highest_page_number": highestPageNumber == null ? null : highestPageNumber,
    "total_page_number": totalPageNumber == null ? null : totalPageNumber,
    "date_time": dateTime == null ? null : dateTime,
  };
}
