// To parse this JSON data, do
//
//     final bookStoreDetail = bookStoreDetailFromJson(jsonString);

import 'dart:convert';

BookStoreDetail bookStoreDetailFromJson(str) => BookStoreDetail.fromJson(json.decode(str));

String bookStoreDetailToJson(BookStoreDetail data) => json.encode(data.toJson());

class BookStoreDetail {
  BookStoreDetail({
    this.output,
  });

  Output output;

  BookStoreDetail copyWith({
    Output output,
  }) =>
      BookStoreDetail(
        output: output ?? this.output,
      );

  factory BookStoreDetail.fromJson(Map<String, dynamic> json) => BookStoreDetail(
    output: Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output.toJson(),
  };
}

class Output {
  Output({
    this.result,
    this.bookInfo,
  });

  Result result;
  BookInfo bookInfo;

  Output copyWith({
    Result result,
    BookInfo bookInfo,
  }) =>
      Output(
        result: result ?? this.result,
        bookInfo: bookInfo ?? this.bookInfo,
      );

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    result: Result.fromJson(json["Result"]),
    bookInfo: BookInfo.fromJson(json["BookInfo"]),
  );

  Map<String, dynamic> toJson() => {
    "Result": result.toJson(),
    "BookInfo": bookInfo.toJson(),
  };
}

class BookInfo {
  BookInfo({
    this.buyStatus,
    this.expiryStatus,
    this.cntType,
    this.cntId,
    this.cntCode,
    this.cntName,
    this.cntCatName,
    this.cntUnivName,
    this.cntAuthorName,
    this.cntPrice,
    this.discountInPrice,
    this.discountInPercentage,
    this.discountTotal,
    this.cntDesc,
    this.thumbImage,
    this.fileType,
    this.tocList,
  });

  bool buyStatus;
  String expiryStatus;
  String cntType;
  String cntId;
  String cntCode;
  String cntName;
  String cntCatName;
  String cntUnivName;
  String cntAuthorName;
  String cntPrice;
  String discountInPrice;
  String discountInPercentage;
  String discountTotal;
  String cntDesc;
  String thumbImage;
  String fileType;
  List<dynamic> tocList;

  BookInfo copyWith({
    bool buyStatus,
    String expiryStatus,
    String cntType,
    String cntId,
    String cntCode,
    String cntName,
    String cntCatName,
    String cntUnivName,
    String cntAuthorName,
    String cntPrice,
    String discountInPrice,
    String discountInPercentage,
    String discountTotal,
    String cntDesc,
    String thumbImage,
    String fileType,
    List<dynamic> tocList,
  }) =>
      BookInfo(
        buyStatus: buyStatus ?? this.buyStatus,
        expiryStatus: expiryStatus ?? this.expiryStatus,
        cntType: cntType ?? this.cntType,
        cntId: cntId ?? this.cntId,
        cntCode: cntCode ?? this.cntCode,
        cntName: cntName ?? this.cntName,
        cntCatName: cntCatName ?? this.cntCatName,
        cntUnivName: cntUnivName ?? this.cntUnivName,
        cntAuthorName: cntAuthorName ?? this.cntAuthorName,
        cntPrice: cntPrice ?? this.cntPrice,
        discountInPrice: discountInPrice ?? this.discountInPrice,
        discountInPercentage: discountInPercentage ?? this.discountInPercentage,
        discountTotal: discountTotal ?? this.discountTotal,
        cntDesc: cntDesc ?? this.cntDesc,
        thumbImage: thumbImage ?? this.thumbImage,
        fileType: fileType ?? this.fileType,
        tocList: tocList ?? this.tocList,
      );

  factory BookInfo.fromJson(Map<String, dynamic> json) => BookInfo(
    buyStatus: json["buyStatus"],
    expiryStatus: json["Expiry_status"],
    cntType: json["cntType"],
    cntId: json["cntId"],
    cntCode: json["cntCode"],
    cntName: json["cntName"],
    cntCatName: json["cntCatName"],
    cntUnivName: json["cntUnivName"],
    cntAuthorName: json["cntAuthorName"],
    cntPrice: json["cntPrice"],
    discountInPrice: json["discountInPrice"],
    discountInPercentage: json["discountInPercentage"],
    discountTotal: json["DiscountTotal"],
    cntDesc : json["cntDesc"],
    thumbImage: json["ThumbImage"],
    fileType: json["file_type"],
    tocList: List<dynamic>.from(json["tocList"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "buyStatus": buyStatus,
    "Expiry_status": expiryStatus,
    "cntType": cntType,
    "cntId": cntId,
    "cntCode": cntCode,
    "cntName": cntName,
    "cntCatName": cntCatName,
    "cntUnivName": cntUnivName,
    "cntAuthorName": cntAuthorName,
    "cntPrice": cntPrice,
    "discountInPrice": discountInPrice,
    "discountInPercentage": discountInPercentage,
    "DiscountTotal": discountTotal,
    "cntDesc": cntDesc,
    "ThumbImage": thumbImage,
    "file_type": fileType,
    "tocList": List<dynamic>.from(tocList.map((x) => x)),
  };

}

class Result {
  Result({
    this.status,
  });

  String status;

  Result copyWith({
    String status,
  }) =>
      Result(
        status: status ?? this.status,
      );

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
  };



}
