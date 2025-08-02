// To parse this JSON data, do
//
//     final lastReadBookTable = lastReadBookTableFromJson(jsonString);

import 'dart:convert';

LastReadBookTable lastReadBookTableFromJson(String str) => LastReadBookTable.fromMap(json.decode(str));

String lastReadBookTableToJson(LastReadBookTable data) => json.encode(data.toMap());

class LastReadBookTable {
  LastReadBookTable({
    this.id,
    this.name,
    this.userId,
    this.orientation,
    this.chapterId,
    this.pageNumber,
    this.highestReadPageNumber,
    this.totalPageNumber,
    this.totalPageCountForFreeFlow,
    this.dateTime,
  });

  int id;
  String name;
  int userId;
  String orientation;
  int chapterId;
  int pageNumber;
  int highestReadPageNumber;
  int totalPageNumber;
  String totalPageCountForFreeFlow;
  String dateTime;

  factory LastReadBookTable.fromMap(Map<String, dynamic> json) => LastReadBookTable(
    id: json["id"] == null ? null : json["id"],
    name: json["name"] == null ? null : json["name"],
    userId: json["user_id"] == null ? null : json["user_id"],
    orientation: json["orientation"] == null ? null : json["orientation"],
    chapterId: json["chapter_id"] == null ? null : json["chapter_id"],
    pageNumber: json["page_number"] == null ? null : json["page_number"],
    highestReadPageNumber: json["highest_read_page_number"] == null ? null : json["highest_read_page_number"],
    totalPageNumber: json["total_page_number"] == null ? null : json["total_page_number"],
    totalPageCountForFreeFlow: json["total_page_count_for_free_flow"] == null ? null : json["total_page_count_for_free_flow"],
    dateTime: json["date_time"] == null ? null : json["date_time"],
  );

  Map<String, dynamic> toMap() => {
    "id": id == null ? null : id,
    "name": name == null ? null : name,
    "user_id": userId == null ? null : userId,
    "orientation": orientation == null ? null : orientation,
    "chapter_id": chapterId == null ? null : chapterId,
    "page_number": pageNumber == null ? null : pageNumber,
    "highest_read_page_number": highestReadPageNumber == null ? null : highestReadPageNumber,
    "total_page_number": totalPageNumber == null ? null : totalPageNumber,
    "total_page_count_for_free_flow":totalPageCountForFreeFlow == null ? null : totalPageCountForFreeFlow,
    "date_time": dateTime == null ? null : dateTime,
  };
}
