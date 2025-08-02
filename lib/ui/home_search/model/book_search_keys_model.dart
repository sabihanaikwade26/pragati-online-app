// To parse this JSON data, do
//
//     final booksKeysModel = booksKeysModelFromJson(jsonString);

import 'dart:convert';

BooksKeysModel booksKeysModelFromJson(str) => BooksKeysModel.fromJson(json.decode(str));

String booksKeysModelToJson(BooksKeysModel data) => json.encode(data.toJson());

class BooksKeysModel {
  BooksKeysModel({
    this.categories,
    this.publisher,
    this.universities,
    this.fileType,
  });

  List<BookKey> categories;
  List<BookKey> publisher;
  List<BookKey> universities;
  List<BookKey> fileType;

  factory BooksKeysModel.fromJson(Map<String, dynamic> json) => BooksKeysModel(
    categories: json["Categories"] == null ? null : List<BookKey>.from(json["Categories"].map((x) => BookKey.fromJson(x))),
    publisher: json["Publisher"] == null ? null : List<BookKey>.from(json["Publisher"].map((x) => BookKey.fromJson(x))),
    universities: json["universities"] == null ? null : List<BookKey>.from(json["universities"].map((x) => BookKey.fromJson(x))),
    fileType: json["fileType"] == null ? null : List<BookKey>.from(json["fileType"].map((x) => BookKey.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "Categories": categories == null ? null : List<dynamic>.from(categories.map((x) => x.toJson())),
    "Publisher": publisher == null ? null : List<dynamic>.from(publisher.map((x) => x.toJson())),
    "universities": universities == null ? null : List<dynamic>.from(universities.map((x) => x.toJson())),
    "fileType": fileType == null ? null : List<dynamic>.from(fileType.map((x) => x.toJson())),
  };
}

class BookKey {
  BookKey({
    this.id,
    this.name,
    this.isChecked = false
  });

  String id;
  String name;
  bool isChecked;

  factory BookKey.fromJson(Map<String, dynamic> json) => BookKey(
    id: json["id"] == null ? null : json["id"],
    name: json["name"] == null ? null : json["name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    "name": name == null ? null : name,
  };
}
