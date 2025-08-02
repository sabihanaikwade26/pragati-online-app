// To parse this JSON data, do
//
//     final bookCartModel = bookCartModelFromJson(jsonString);

import 'dart:convert';

BookCartModel bookCartModelFromJson (str) => BookCartModel.fromJson(json.decode(str));

String bookCartModelToJson(BookCartModel data) => json.encode(data.toJson());

class BookCartModel {
  BookCartModel({
    this.output,
  });

  Output output;

  BookCartModel copyWith({
    Output output,
  }) =>
      BookCartModel(
        output: output ?? this.output,
      );

  factory BookCartModel.fromJson(Map<String, dynamic> json) => BookCartModel(
    output: Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output.toJson(),
  };
}

class Output {
  Output({
    this.result,
  });

  Result result;

  Output copyWith({
    Result result,
  }) =>
      Output(
        result: result ?? this.result,
      );

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    result: Result.fromJson(json["Result"]),
  );

  Map<String, dynamic> toJson() => {
    "Result": result.toJson(),
  };
}

class Result {
  Result({
    this.status,
    this.totalPrice,
    this.totalGst,
    this.totalPayment,
    this.walletAmt,
    this.ulektzPublisherId,
    this.cartInfo,
  });

  String status;
  double totalPrice;
  double totalGst;
  int totalPayment;
  String walletAmt;
  String ulektzPublisherId;
  List<CartInfo> cartInfo;

  Result copyWith({
    String status,
    double totalPrice,
    double totalGst,
    int totalPayment,
    String walletAmt,
    String ulektzPublisherId,
    List<CartInfo> cartInfo,
  }) =>
      Result(
        status: status ?? this.status,
        totalPrice: totalPrice ?? this.totalPrice,
        totalGst: totalGst ?? this.totalGst,
        totalPayment: totalPayment ?? this.totalPayment,
        walletAmt: walletAmt ?? this.walletAmt,
        ulektzPublisherId: ulektzPublisherId ?? this.ulektzPublisherId,
        cartInfo: cartInfo ?? this.cartInfo,
      );

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    status: json["status"],
    totalPrice: json["total_price"].toDouble(),
    totalGst: json["total_gst"].toDouble(),
    totalPayment: json["total_payment"],
    walletAmt: json["walletAmt"],
    ulektzPublisherId: json["ulektzPublisherId"],
    cartInfo: List<CartInfo>.from(json["CartInfo"].map((x) => CartInfo.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "total_price": totalPrice,
    "total_gst": totalGst,
    "total_payment": totalPayment,
    "walletAmt": walletAmt,
    "ulektzPublisherId": ulektzPublisherId,
    "CartInfo": List<dynamic>.from(cartInfo.map((x) => x.toJson())),
  };
}

class CartInfo {
  CartInfo({
    this.publisherId,
    this.imagePath,
    this.image,
    this.price,
    this.discountAmt,
    this.discountPrice,
    this.discountPercent,
    this.contentCode,
    this.name,
    this.id,
    this.type,
    this.publisherName,
    this.couponStaus,
    this.couponCode,
    this.couponId,
    this.ulektzPublisherId,
    this.originalPrice,
    this.sellingPrice,
    this.gstAmt,
    this.netPrice,
    this.fixedGst,
  });

  String publisherId;
  String imagePath;
  String image;
  String price;
  String discountAmt;
  String discountPrice;
  String discountPercent;
  String contentCode;
  String name;
  String id;
  Type type;
  String publisherName;
  CouponStaus couponStaus;
  String couponCode;
  String couponId;
  String ulektzPublisherId;
  double originalPrice;
  double sellingPrice;
  double gstAmt;
  String netPrice;
  int fixedGst;

  CartInfo copyWith({
    String publisherId,
    String imagePath,
    String image,
    String price,
    String discountAmt,
    String discountPrice,
    String discountPercent,
    String contentCode,
    String name,
    String id,
    Type type,
    String publisherName,
    CouponStaus couponStaus,
    String couponCode,
    String couponId,
    String ulektzPublisherId,
    double originalPrice,
    double sellingPrice,
    double gstAmt,
    String netPrice,
    int fixedGst,
  }) =>
      CartInfo(
        publisherId: publisherId ?? this.publisherId,
        imagePath: imagePath ?? this.imagePath,
        image: image ?? this.image,
        price: price ?? this.price,
        discountAmt: discountAmt ?? this.discountAmt,
        discountPrice: discountPrice ?? this.discountPrice,
        discountPercent: discountPercent ?? this.discountPercent,
        contentCode: contentCode ?? this.contentCode,
        name: name ?? this.name,
        id: id ?? this.id,
        type: type ?? this.type,
        publisherName: publisherName ?? this.publisherName,
        couponStaus: couponStaus ?? this.couponStaus,
        couponCode: couponCode ?? this.couponCode,
        couponId: couponId ?? this.couponId,
        ulektzPublisherId: ulektzPublisherId ?? this.ulektzPublisherId,
        originalPrice: originalPrice ?? this.originalPrice,
        sellingPrice: sellingPrice ?? this.sellingPrice,
        gstAmt: gstAmt ?? this.gstAmt,
        netPrice: netPrice ?? this.netPrice,
        fixedGst: fixedGst ?? this.fixedGst,
      );

  factory CartInfo.fromJson(Map<String, dynamic> json) => CartInfo(
    publisherId: json["publisher_id"],
    imagePath: json["image_path"],
    image: json["image"],
    price: json["price"],
    discountAmt: json["discountAmt"],
    discountPrice: json["discount_price"],
    discountPercent: json["discount_percent"],
    contentCode: json["content_code"],
    name: json["name"],
    id: json["id"],
    type: typeValues.map[json["type"]],
    publisherName: json["publisherName"],
    couponStaus: couponStausValues.map[json["couponStaus"]],
    couponCode: json["couponCode"],
    couponId: json["couponId"],
    ulektzPublisherId: json["ulektzPublisherId"],
    originalPrice: double.parse(json["OriginalPrice"]),
    sellingPrice: double.parse(json["sellingPrice"]),
    gstAmt: double.parse(json["gstAmt"]),
    netPrice: json["netPrice"],
    fixedGst: json["fixedGst"],
  );

  Map<String, dynamic> toJson() => {
    "publisher_id": publisherId,
    "image_path": imagePath,
    "image": image,
    "price": price,
    "discountAmt": discountAmt,
    "discount_price": discountPrice,
    "discount_percent": discountPercent,
    "content_code": contentCode,
    "name": name,
    "id": id,
    "type": typeValues.reverse[type],
    "publisherName": publisherNameValues.reverse[publisherName],
    "couponStaus": couponStausValues.reverse[couponStaus],
    "couponCode": couponCode,
    "couponId": couponId,
    "ulektzPublisherId": ulektzPublisherId,
    "OriginalPrice": originalPrice,
    "sellingPrice": sellingPrice,
    "gstAmt": gstAmt,
    "netPrice": netPrice,
    "fixedGst": fixedGst,
  };
}

enum CouponStaus { NOT_APPLIED }

final couponStausValues = EnumValues({
  "Not Applied": CouponStaus.NOT_APPLIED
});

enum PublisherName { SIA_PUBLISHERS_AND_DISTRIBUTORS_P_LTD, LEARNTECH_PRESS, SHAKESPEARE_PUBLICATIONS }

final publisherNameValues = EnumValues({
  "LearntechPress": PublisherName.LEARNTECH_PRESS,
  "Shakespeare Publications": PublisherName.SHAKESPEARE_PUBLICATIONS,
  "SIA Publishers and Distributors (P) Ltd.": PublisherName.SIA_PUBLISHERS_AND_DISTRIBUTORS_P_LTD
});

enum Type { BOOK }

final typeValues = EnumValues({
  "book": Type.BOOK
});

class EnumValues<T> {
  Map<String, T> map;
  Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    if (reverseMap == null) {
      reverseMap = map.map((k, v) => new MapEntry(v, k));
    }
    return reverseMap;
  }
}
