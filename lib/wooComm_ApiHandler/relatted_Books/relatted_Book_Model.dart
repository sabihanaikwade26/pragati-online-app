// To parse this JSON data, do
//
//     final relattedBookModel = relattedBookModelFromJson(jsonString);

import 'dart:convert';

RelattedBookModel relattedBookModelFromJson(str) => RelattedBookModel.fromJson(json.decode(str));

String relattedBookModelToJson(RelattedBookModel data) => json.encode(data.toJson());

class RelattedBookModel {
  RelattedBookModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  List<Datum> data;

  factory RelattedBookModel.fromJson(Map<String, dynamic> json) => RelattedBookModel(
    success: json["success"],
    message: json["message"],
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Datum {
  Datum({
    this.id,
    this.authorName,
    this.bookTitle,
    this.imageUrl,
    this.bookType,
    this.sku,
    this.stockStatus,
    this.price,
    this.regularPrice,
    this.salePrice,
    this.metaData,
  });

  int id;
  String authorName;
  String bookTitle;
  String imageUrl;
  String bookType;
  String sku;
  String stockStatus;
  String price;
  String regularPrice;
  String salePrice;
  List<MetaDatum> metaData;

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    authorName: json["authorName"],
    bookTitle: json["bookTitle"],
    imageUrl: json["imageURL"],
    bookType: json["bookType"],
    sku: json["sku"],
    stockStatus: json["stock_status"],
    price: json["price"],
    regularPrice: json["regular_price"],
    salePrice: json["sale_price"],
    metaData: List<MetaDatum>.from(json["meta_data"].map((x) => MetaDatum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "authorName": authorName,
    "bookTitle": bookTitle,
    "imageURL": imageUrl,
    "bookType": bookType,
    "sku": sku,
    "stock_status": stockStatus,
    "price": price,
    "regular_price": regularPrice,
    "sale_price": salePrice,
    "meta_data": List<dynamic>.from(metaData.map((x) => x.toJson())),
  };
}

class MetaDatum {
  MetaDatum({
    this.id,
    this.key,
    this.value,
  });

  int id;
  String key;
  dynamic value;

  factory MetaDatum.fromJson(Map<String, dynamic> json) => MetaDatum(
    id: json["id"],
    key: json["key"],
    value: json["value"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value,
  };
}

class ValueElement {
  ValueElement({
    this.bubbleNew,
    this.bubbleText,
    this.customTabTitle,
    this.customTab,
    this.productVideo,
    this.productVideoSize,
    this.productVideoPlacement,
    this.topContent,
    this.bottomContent,
  });

  String bubbleNew;
  String bubbleText;
  String customTabTitle;
  String customTab;
  String productVideo;
  String productVideoSize;
  String productVideoPlacement;
  String topContent;
  String bottomContent;

  factory ValueElement.fromJson(Map<String, dynamic> json) => ValueElement(
    bubbleNew: json["_bubble_new"],
    bubbleText: json["_bubble_text"],
    customTabTitle: json["_custom_tab_title"],
    customTab: json["_custom_tab"],
    productVideo: json["_product_video"],
    productVideoSize: json["_product_video_size"],
    productVideoPlacement: json["_product_video_placement"],
    topContent: json["_top_content"],
    bottomContent: json["_bottom_content"],
  );

  Map<String, dynamic> toJson() => {
    "_bubble_new": bubbleNew,
    "_bubble_text": bubbleText,
    "_custom_tab_title": customTabTitle,
    "_custom_tab": customTab,
    "_product_video": productVideo,
    "_product_video_size": productVideoSize,
    "_product_video_placement": productVideoPlacement,
    "_top_content": topContent,
    "_bottom_content": bottomContent,
  };
}
