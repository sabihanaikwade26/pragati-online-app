// To parse this JSON data, do
//
//     final lastReadBookDetails = lastReadBookDetailsFromJson(jsonString);

import 'dart:convert';

LastReadBookDetails lastReadBookDetailsFromJson(String str) => LastReadBookDetails.fromJson(json.decode(str));

String lastReadBookDetailsToJson(LastReadBookDetails data) => json.encode(data.toJson());

class LastReadBookDetails {
  LastReadBookDetails({
    this.fileId,
    this.fileName,
    this.userId,
    this.filetype,
    this.chapterIndex,
    this.pageNo,
    this.highestPageNumber,
    this.dateTime,
  });

  String fileId;
  String fileName;
  String userId;
  String filetype;
  int chapterIndex;
  int pageNo;
  int highestPageNumber;
  String dateTime;

  factory LastReadBookDetails.fromJson(Map<String, dynamic> json) => LastReadBookDetails(
    fileId: json["file_id"] == null ? null : json["file_id"],
    fileName: json["file_name"] == null ? null : json["file_name"],
    userId: json["user_id"] == null ? null : json["user_id"],
    filetype: json["filetype"] == null ? null : json["filetype"],
    chapterIndex: json["chapter_index"] == null ? null : json["chapter_index"],
    pageNo: json["page_no"] == null ? null : json["page_no"],
    highestPageNumber: json["highest_page_number"] == null ? null : json["highest_page_number"],
    dateTime: json["date_time"] == null ? null : json["date_time"],
  );

  Map<String, dynamic> toJson() => {
    "file_id": fileId == null ? null : fileId,
    "file_name": fileName == null ? null : fileName,
    "user_id": userId == null ? null : userId,
    "filetype": filetype == null ? null : filetype,
    "chapter_index": chapterIndex == null ? null : chapterIndex,
    "page_no": pageNo == null ? null : pageNo,
    "highest_page_number": highestPageNumber == null ? null : highestPageNumber,
    "date_time": dateTime == null ? null : dateTime,
  };
}
