// To parse this JSON data, do
//
//     final bookmarkTable = bookmarkTableFromJson(jsonString);

import 'dart:convert';

BookmarkTable bookmarkTableFromJson(String str) => BookmarkTable.fromMap(json.decode(str));

String bookmarkTableToJson(BookmarkTable data) => json.encode(data.toMap());

class BookmarkTable {
  BookmarkTable({
    this.chapterId,
    this.bookId,
    this.pageNumber,
    this.dateTime,
    this.chapterTitle,
  });

  int chapterId;
  int bookId;
  int pageNumber;
  String dateTime;
  String chapterTitle;

  factory BookmarkTable.fromMap(Map<String, dynamic> json) => BookmarkTable(
    chapterId: json["chapter_id"] == null ? null : json["chapter_id"],
    bookId: json["book_id"] == null ? null : json["book_id"],
    pageNumber: json["page_number"] == null ? null : json["page_number"],
    dateTime: json["date_time"] == null ? null : json["date_time"],
    chapterTitle: json["chapter_title"] == null ? null : json["chapter_title"],
  );

  Map<String, dynamic> toMap() => {
    "chapter_id": chapterId == null ? null : chapterId,
    "book_id": bookId == null ? null : bookId,
    "page_number": pageNumber == null ? null : pageNumber,
    "date_time": dateTime == null ? null : dateTime,
    "chapter_title": chapterTitle == null ? null : chapterTitle,
  };
}
