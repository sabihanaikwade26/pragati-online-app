// To parse this JSON data, do
//
//     final highlightTable = highlightTableFromJson(jsonString);

import 'dart:convert';

import 'package:ulektz/core/services/database/db_statics.dart';

HighlightTable highlightTableFromJson(String str) => HighlightTable.fromMap(json.decode(str));

String highlightTableToJson(HighlightTable data) => json.encode(data.toMap());

class HighlightTable {
  HighlightTable({
    this.highlightId,
    this.chapterId,
    this.startPos,
    this.endPos,
    this.selectedText,
    this.bookId,
    this.timestamp,
    this.type,
    this.noteText,
    this.syncId,
    this.colorCode,
    this.mediaType,
    this.mediaId,
    this.mediaUrl,
    this.pageNo,
  });

  int highlightId;
  int chapterId;
  int startPos;
  int endPos;
  String selectedText;
  String bookId;
  String timestamp;
  String type;
  String noteText;
  String syncId;
  String colorCode;
  String mediaType;
  String mediaId;
  String mediaUrl;
  String pageNo;

  factory HighlightTable.fromMap(Map<String, dynamic> json) => HighlightTable(
    highlightId: json[DbStatics.highLightId] == null ? null : json[DbStatics.highLightId],
    chapterId: json[DbStatics.highLightChapterId] == null ? null : json[DbStatics.highLightChapterId],
    startPos: json[DbStatics.highLightStartPos] == null ? null : json[DbStatics.highLightStartPos],
    endPos: json[DbStatics.highLightEndPos] == null ? null : json[DbStatics.highLightEndPos],
    selectedText: json[DbStatics.highLightSelectedText] == null ? null : json[DbStatics.highLightSelectedText],
    bookId: json[DbStatics.highLightBookId] == null ? null : json[DbStatics.highLightBookId],
    timestamp: json[DbStatics.highLightTimeStamp] == null ? null : json[DbStatics.highLightTimeStamp],
    type: json[DbStatics.highLightType] == null ? null : json[DbStatics.highLightType],
    noteText: json[DbStatics.highLightNoteText] == null ? null : json[DbStatics.highLightNoteText],
    syncId: json[DbStatics.highLightSyncId] == null ? null : json[DbStatics.highLightSyncId],
    colorCode: json[DbStatics.highLightColorCode] == null ? null : json[DbStatics.highLightColorCode],
    mediaType: json[DbStatics.highLightMediaType] == null ? null : json[DbStatics.highLightMediaType],
    mediaId: json[DbStatics.highLightMediaId] == null ? null : json[DbStatics.highLightMediaId],
    mediaUrl: json[DbStatics.highLightMediaUrl] == null ? null : json[DbStatics.highLightMediaUrl],
    pageNo: json[DbStatics.highLightPageNo] == null ? null : json[DbStatics.highLightPageNo],
  );

  Map<String, dynamic> toMap(){
    var map = {
      //DbStatics.highLightId: highlightId == null ? null : highlightId,
      DbStatics.highLightChapterId: chapterId == null ? null : chapterId,
      DbStatics.highLightStartPos: startPos == null ? null : startPos,
      DbStatics.highLightEndPos: endPos == null ? null : endPos,
      DbStatics.highLightSelectedText: selectedText == null ? null : selectedText,
      DbStatics.highLightBookId: bookId == null ? null : bookId,
      DbStatics.highLightTimeStamp: timestamp == null ? null : timestamp,
      DbStatics.highLightType: type == null ? null : type,
      DbStatics.highLightNoteText: noteText == null ? null : noteText,
      DbStatics.highLightSyncId: syncId == null ? null : syncId,
      DbStatics.highLightColorCode: colorCode == null ? null : colorCode,
      DbStatics.highLightMediaType: mediaType == null ? null : mediaType,
      DbStatics.highLightMediaId: mediaId == null ? null : mediaId,
      DbStatics.highLightMediaUrl: mediaUrl == null ? null : mediaUrl,
      DbStatics.highLightPageNo: pageNo == null ? null : pageNo,
    };
    if(DbStatics.highLightId != null){
      map[DbStatics.highLightId] = highlightId;
    }
    return map;
  }
}
