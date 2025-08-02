
// To parse this JSON data, do
//
//     final totalPageCount = totalPageCountFromJson(jsonString);

import 'dart:convert';

TotalPageCount totalPageCountFromJson(String str) => TotalPageCount.fromJson(json.decode(str));

String totalPageCountToJson(TotalPageCount data) => json.encode(data.toJson());

class TotalPageCount {
  TotalPageCount({
    this.bookId,
    this.chapterPageCount,
    this.totalPageCount,
    this.orientation,
  });

  String bookId;
  String chapterPageCount;
  String totalPageCount;
  String orientation;

  factory TotalPageCount.fromJson(Map<String, dynamic> json) => TotalPageCount(
    bookId: json["book_id"] == null ? null : json["book_id"],
    chapterPageCount: json["chapter_page_count"] == null ? null : json["chapter_page_count"],
    totalPageCount: json["total_page_count"] == null ? null : json["total_page_count"],
    orientation: json["orientation"] == null ? null : json["orientation"],
  );

  Map<String, dynamic> toJson() => {
    "book_id": bookId == null ? null : bookId,
    "chapter_page_count": chapterPageCount == null ? null : chapterPageCount,
    "total_page_count": totalPageCount == null ? null : totalPageCount,
    "orientation": orientation == null ? null : orientation,
  };
}
