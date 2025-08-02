// To parse this JSON data, do
//
//     final myLibraryModel = myLibraryModelFromJson(jsonString);
///before validity
/*
import 'dart:convert';

MyLibraryModel myLibraryModelFromJson(String str) => MyLibraryModel.fromJson(json.decode(str));

String myLibraryModelToJson(MyLibraryModel data) => json.encode(data.toJson());

class MyLibraryModel {
  MyLibraryModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  Data data;

  factory MyLibraryModel.fromJson(Map<String, dynamic> json) => MyLibraryModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  Data({
    this.totalBooks,
    this.totalPages,
    this.ebooks,
  });

  String totalBooks;
  String totalPages;
  List<Ebook> ebooks;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    totalBooks: json["total_books"],
    totalPages: json["total_pages"],
    ebooks: List<Ebook>.from(json["ebooks"].map((x) => Ebook.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "total_books": totalBooks,
    "total_pages": totalPages,
    "ebooks": List<dynamic>.from(ebooks.map((x) => x.toJson())),
  };
}

class Ebook {
  Ebook({
    this.id,
    this.orderStatus,
    this.bookType,
    this.bookId,
    this.bookName,
    this.bookImage,
    this.bookCategory,
    this.bookAuthor,
    this.publishedOn,
    this.contents,
  });

  String id;
  String orderStatus;
  String bookType;
  String bookId;
  String bookName;
  String bookImage;
  String bookCategory;
  String bookAuthor;
  String publishedOn;
  List<Content> contents;

  factory Ebook.fromJson(Map<String, dynamic> json) => Ebook(
    id: json["id"],
    orderStatus: json["orderStatus"],
    bookType: json["bookType"],
    bookId: json["bookID"],
    bookName: json["bookName"],
    bookImage: json["bookImage"],
    bookCategory: json["bookCategory"],
    bookAuthor: json["bookAuthor"],
    publishedOn: json["publishedOn"],
    contents: List<Content>.from(json["contents"].map((x) => Content.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "orderStatus": orderStatus,
    "bookType": bookType,
    "bookID": bookId,
    "bookName": bookName,
    "bookImage": bookImage,
    "bookCategory": bookCategory,
    "bookAuthor": bookAuthor,
    "publishedOn": publishedOn,
    "contents": List<dynamic>.from(contents.map((x) => x.toJson())),
  };
}

class Content {
  Content({
    this.id,
    this.fileName,
    this.filePath,
  });

  String id;
  String fileName;
  String filePath;

  factory Content.fromJson(Map<String, dynamic> json) => Content(
    id: json["id"],
    fileName: json["fileName"],
    filePath: json["filePath"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "fileName": fileName,
    "filePath": filePath,
  };
}
*/

import 'dart:convert';

MyLibraryModel myLibraryModelFromJson(String str) => MyLibraryModel.fromJson(json.decode(str));

String myLibraryModelToJson(MyLibraryModel data) => json.encode(data.toJson());

class MyLibraryModel {
  MyLibraryModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  Data data;

  factory MyLibraryModel.fromJson(Map<String, dynamic> json) => MyLibraryModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  Data({
    this.totalBooks,
    this.totalPages,
    this.ebooks,
  });

  String totalBooks;
  String totalPages;
  List<Ebook> ebooks;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    totalBooks: json["total_books"],
    totalPages: json["total_pages"],
    ebooks: List<Ebook>.from(json["ebooks"].map((x) => Ebook.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "total_books": totalBooks,
    "total_pages": totalPages,
    "ebooks": List<dynamic>.from(ebooks.map((x) => x.toJson())),
  };
}

class Ebook {
  Ebook({
    this.id,
    this.orderStatus,
    this.bookType,
    this.bookId,
    this.bookName,
    this.bookImage,
    this.bookCategory,
    this.bookAuthor,
    this.publishedOn,
    this.lifetimeValidity,
    this.expiresMsg,
    this.buyAgain,
    this.contents,
  });

  String id;
  String orderStatus;
  String bookType;
  String bookId;
  String bookName;
  String bookImage;
  String bookCategory;
  String bookAuthor;
  String publishedOn;
  String lifetimeValidity;
  dynamic expiresMsg;
  bool buyAgain;
  List<Content> contents;

  factory Ebook.fromJson(Map<String, dynamic> json) => Ebook(
    id: json["id"],
    orderStatus: json["orderStatus"],
    bookType: json["bookType"],
    bookId: json["bookID"],
    bookName: json["bookName"],
    bookImage: json["bookImage"],
    bookCategory: json["bookCategory"],
    bookAuthor: json["bookAuthor"],
    publishedOn: json["publishedOn"],
    lifetimeValidity: json["lifetimeValidity"],
    expiresMsg: json["expiresMsg"],
    buyAgain: json["buyAgain"],
    contents: List<Content>.from(json["contents"].map((x) => Content.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "orderStatus": orderStatus,
    "bookType": bookType,
    "bookID": bookId,
    "bookName": bookName,
    "bookImage": bookImage,
    "bookCategory": bookCategory,
    "bookAuthor": bookAuthor,
    "publishedOn": publishedOn,
    "lifetimeValidity": lifetimeValidity,
    "expiresMsg": expiresMsg,
    "buyAgain": buyAgain,
    "contents": List<dynamic>.from(contents.map((x) => x.toJson())),
  };
}

class Content {
  Content({
    this.id,
    this.contentId,
    this.fileName,
    this.filePath,
  });

  String id;
  String contentId;
  String fileName;
  String filePath;

  factory Content.fromJson(Map<String, dynamic> json) => Content(
    id: json["id"],
    contentId: json["content_id"],
    fileName: json["fileName"],
    filePath: json["filePath"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "content_id": contentId,
    "fileName": fileName,
    "filePath": filePath,
  };
}

