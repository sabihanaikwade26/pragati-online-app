// To parse this JSON data, do
//
//     final bookUplodeTypeModel = bookUplodeTypeModelFromJson(jsonString);

import 'dart:convert';

BookUplodeTypeModel bookUplodeTypeModelFromJson(str) => BookUplodeTypeModel.fromJson(json.decode(str));

String bookUplodeTypeModelToJson(BookUplodeTypeModel data) => json.encode(data.toJson());

class BookUplodeTypeModel {
  BookUplodeTypeModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  List<Datum> data;

  factory BookUplodeTypeModel.fromJson(Map<String, dynamic> json) => BookUplodeTypeModel(
    success: json["success"],
    message: json["message"],
    data: json["data"]==null?null:List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data==null?null:List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  Datum({
    this.key,
    this.productId,
    this.quantity,
    this.type,
    this.displayType,
  });

  String key;
  var productId;
  var quantity;
  String type;
  String displayType;

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    key: json["key"],
    productId: json["product_id"],
    quantity: json["quantity"],
    type: json["type"],
    displayType: json["display_type"],
  );

  Map<String, dynamic> toJson() => {
    "key": key,
    "product_id": productId,
    "quantity": quantity,
    "type": type,
    "display_type": displayType,
  };
}
