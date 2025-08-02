// To parse this JSON data, do
//
//     final myBookDetailModel = myBookDetailModelFromJson(jsonString);

import 'dart:convert';

MyBookDetailModel myBookDetailModelFromJson(str) => MyBookDetailModel.fromJson(json.decode(str));

String myBookDetailModelToJson(MyBookDetailModel data) =>
    json.encode(data.toJson());

class MyBookDetailModel {
  MyBookDetailModel({
    this.output,
    this.statusmsg,
  });

  Output output;
  String statusmsg;

  factory MyBookDetailModel.fromJson(Map<String, dynamic> json) => MyBookDetailModel(
        output: json["output"] == null ? null :  Output.fromJson(json["output"]),
       statusmsg: json["statusmsg"] == null ? null : json["statusmsg"]);

  Map<String, dynamic> toJson() => {

    "statusmsg": statusmsg == null ? null : statusmsg,
    "output": output == null ? null : output.toJson(),
      };
}

class Output {
  Output({
    this.personal,
    this.institution,
  });

  Personal personal;
  Institution institution;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    personal: json["Personal"] == null ? null :  Personal.fromJson(json["Personal"]),
    institution: json["Institution"] == null ? null :  Institution.fromJson(json["Institution"]),);

  Map<String, dynamic> toJson() =>
      {
        "Personal": personal == null ? null : personal.toJson(),
        "Institution": institution == null ? null : institution.toJson(),
      };
}

class Institution {
  Institution({
    this.bookInfo,
  });

  List<BookInfo> bookInfo;

  factory Institution.fromJson(Map<String, dynamic> json) => Institution(
    bookInfo: json["BookInfo"] == null ? null : List<BookInfo>.from(json["BookInfo"].map((x) => BookInfo.fromJson(x))),

  );

  Map<String, dynamic> toJson() =>
      {
        "BookInfo": bookInfo == null ? null : List<dynamic>.from(bookInfo.map((x) => x.toJson())),
      };
}

class BookInfo {
  BookInfo({
    this.subjectId,
    this.subjectCode,
    this.subjectName,
    this.content,
  });

  String subjectId;
  String subjectCode;
  String subjectName;
  List<ElibraryBookElement> content;

  factory BookInfo.fromJson(Map<String, dynamic> json) => BookInfo(
        subjectId: json["subjectId"],
        subjectCode: json["subjectCode"],
        subjectName: json["subjectName"],
        content: List<ElibraryBookElement>.from(json["Content"].map((x) => ElibraryBookElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "subjectId": subjectId,
        "subjectCode": subjectCode,
        "subjectName": subjectName,
        "Content": List<dynamic>.from(content.map((x) => x.toJson())),
      };
}

class ElibraryBookElement {
  ElibraryBookElement({
    this.id,
    this.contentCode,
    this.name,
    this.imagePath,
    this.expiryStatus,
    this.institutionName,
    this.bookDiff,
    this.collection,
    this.authorName,
    this.price,
  });

  String id;
  String contentCode;
  String name;
  String imagePath;
  int expiryStatus;
  String institutionName;
  String bookDiff;
  List<Collection> collection;
  String authorName;
  String price;

  factory ElibraryBookElement.fromJson(Map<String, dynamic> json) =>
      ElibraryBookElement(
        id: json["id"] == null ? null : json["id"],
        contentCode: json["content_code"] == null ? null : json["content_code"],
        name: json["name"] == null ? null : json["name"],
        imagePath: json["image_path"] == null ? null : json["image_path"],
        expiryStatus: json["expiry_status"] == null
            ? null
            : json["expiry_status"] == true
                ? 1
                : 0,
        institutionName:
            json["institutionName"] == null ? null : json["institutionName"],
        bookDiff: json["book_diff"] == null ? null : json["book_diff"],
        collection: List<Collection>.from(
            json["collection"].map((x) => Collection.fromJson(x))),
        authorName: json["author_name"] == null ? null : json["author_name"],
        price: json["price"] == null ? null : json["price"],
      );

  Map<String, dynamic> toJson() => {
        "id": id == null ? null : id,
        "content_code": contentCode == null ? null : contentCode,
        "name": name == null ? null : name,
        "image_path": imagePath == null ? null : imagePath,
        "expiry_status": expiryStatus == null
            ? null
            : expiryStatus == true
                ? 1
                : 0,
        "institutionName": institutionName == null ? null : institutionName,
        "book_diff": bookDiff == null ? null : bookDiff,
        "collection": List<dynamic>.from(collection.map((x) => x.toJson())),
        "author_name": authorName == null ? null : authorName,
        "price": price == null ? null : price,
      };
}

class Collection {
  Collection({
    this.id,
    this.contentId,
    this.name,
    this.fileDesc,
    this.bookpath,
    this.fileType,
    this.encryptionType,
  });

  String id;
  String contentId;
  String name;
  String fileDesc;
  String bookpath;
  String fileType;
  String encryptionType;

  factory Collection.fromJson(Map<String, dynamic> json) => Collection(
        id: json["id"],
        contentId: json["content_id"],
        name: json["name"],
        fileDesc: json["file_desc"],
        bookpath: json["bookpath"],
        fileType: json["file_type"],
      encryptionType: json["encryption"],);

  Map<String, dynamic> toJson() => {
        "id": id,
        "content_id": contentId,
        "name": name,
        "file_desc": fileDesc,
        "bookpath": bookpath,
        "file_type": fileType,
        "encryption": encryptionType,
      };
}

class Personal {
  Personal({
    this.bookInfo,
    this.elibraryBook,
  });

  List<ElibraryBookElement> bookInfo;
  List<ElibraryBookElement> elibraryBook;

  factory Personal.fromJson(Map<String, dynamic> json) => Personal(
        bookInfo: List<ElibraryBookElement>.from(
            json["BookInfo"].map((x) => ElibraryBookElement.fromJson(x))),
        elibraryBook: List<ElibraryBookElement>.from(
            json["elibraryBook"].map((x) => ElibraryBookElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "BookInfo": List<dynamic>.from(bookInfo.map((x) => x.toJson())),
        "elibraryBook": List<dynamic>.from(elibraryBook.map((x) => x.toJson())),
      };
}
