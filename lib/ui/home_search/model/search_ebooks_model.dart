// To parse this JSON data, do
//
//     final searchEbooksModel = searchEbooksModelFromJson(jsonString);

import 'dart:convert';

SearchEbooksModel searchEbooksModelFromJson(str) =>
    SearchEbooksModel.fromJson(json.decode(str));

String searchEbooksModelToJson(SearchEbooksModel data) =>
    json.encode(data.toJson());

class SearchEbooksModel {
  SearchEbooksModel({
    this.responseHeader,
    this.response,
    this.statusmsg,
  });

  ResponseHeader responseHeader;
  Response response;
  String statusmsg;

  factory SearchEbooksModel.fromJson(Map<String, dynamic> json) =>
      SearchEbooksModel(
        responseHeader: json["responseHeader"] == null
            ? null
            : ResponseHeader.fromJson(json["responseHeader"]),
        response: json["response"] == null
            ? null
            : Response.fromJson(json["response"]),
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
      );

  Map<String, dynamic> toJson() => {
        "responseHeader":
            responseHeader == null ? null : responseHeader.toJson(),
        "response": response == null ? null : response.toJson(),
        "statusmsg": statusmsg == null ? null : statusmsg,
      };
}

class Response {
  Response({
    this.numFound,
    this.start,
    this.docs,
  });

  int numFound;
  int start;
  List<SearchBook> docs;

  factory Response.fromJson(Map<String, dynamic> json) => Response(
        numFound: json["numFound"] == null ? null : json["numFound"],
        start: json["start"] == null ? null : json["start"],
        docs: json["docs"] == null
            ? null
            : List<SearchBook>.from(
                json["docs"].map((x) => SearchBook.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "numFound": numFound == null ? null : numFound,
        "start": start == null ? null : start,
        "docs": docs == null
            ? null
            : List<dynamic>.from(docs.map((x) => x.toJson())),
      };
}

class SearchBook {
  SearchBook({
    this.id,
    this.contentCode,
    this.name,
    this.imagePath,
    this.imageS,
    this.price,
    this.publisherId,
    this.catId,
    this.authorName,
    this.univId,
    this.purchaseType,
    this.discountPrice,
    this.discountPercent,
    this.totalAmt,
    this.cntType,
    this.catName,
    this.univName,
    this.publisherName,
    this.fileType,
    this.publisherCatS,
    this.regulationS,
    this.version,
  });

  String id;
  List<String> contentCode;
  String name;
  List<String> imagePath;
  String imageS;
  var price;
  List<String> publisherId;
  List<String> catId;
  List<String> authorName;
  List<String> univId;
  List<String> purchaseType;
  List<int> discountPrice;
  List<int> discountPercent;
  List<int> totalAmt;
  List<String> cntType;
  List<String> catName;
  List<String> univName;
  List<String> publisherName;
  List<String> fileType;
  String publisherCatS;
  String regulationS;
  double version;

  factory SearchBook.fromJson(Map<String, dynamic> json) => SearchBook(
        id: json["id"] == null ? null : json["id"],
        contentCode: json["content_code"] == null
            ? null
            : List<String>.from(json["content_code"].map((x) => x)),
        name: json["name"] == null ? null : json["name"],
        imagePath: json["image_path"] == null
            ? null
            : List<String>.from(json["image_path"].map((x) => x)),
        imageS: json["image_s"] == null ? null : json["image_s"],
        price:
            json["price"].toString() == null ? null : json["price"].toString(),
        publisherId: json["publisher_id"] == null
            ? null
            : List<String>.from(json["publisher_id"].map((x) => x)),
        catId: json["catId"] == null
            ? null
            : List<String>.from(json["catId"].map((x) => x)),
        authorName: json["authorName"] == null
            ? null
            : List<String>.from(json["authorName"].map((x) => x)),
        univId: json["univId"] == null
            ? null
            : List<String>.from(json["univId"].map((x) => x)),
        purchaseType: json["purchase_type"] == null
            ? null
            : List<String>.from(json["purchase_type"].map((x) => x)),
        discountPrice: json["discount_price"] == null
            ? null
            : List<int>.from(json["discount_price"].map((x) => x)),
        discountPercent: json["discount_percent"] == null
            ? null
            : List<int>.from(json["discount_percent"].map((x) => x)),
        totalAmt: json["total_amt"] == null
            ? null
            : List<int>.from(json["total_amt"].map((x) => x)),
        cntType: json["cntType"] == null
            ? null
            : List<String>.from(json["cntType"].map((x) => x)),
        catName: json["catName"] == null
            ? null
            : List<String>.from(json["catName"].map((x) => x)),
        univName: json["univName"] == null
            ? null
            : List<String>.from(json["univName"].map((x) => x)),
        publisherName: json["publisherName"] == null
            ? null
            : List<String>.from(json["publisherName"].map((x) => x)),
        fileType: json["fileType"] == null
            ? null
            : List<String>.from(json["fileType"].map((x) => x)),
        publisherCatS:
            json["publisherCat_s"] == null ? null : json["publisherCat_s"],
        regulationS: json["regulation_s"] == null ? null : json["regulation_s"],
        version:
            json["_version_"] == null ? null : json["_version_"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id == null ? null : id,
        "content_code": contentCode == null
            ? null
            : List<dynamic>.from(contentCode.map((x) => x)),
        "name": name == null ? null : name,
        "image_path": imagePath == null
            ? null
            : List<dynamic>.from(imagePath.map((x) => x)),
        "image_s": imageS == null ? null : imageS,
        "price": price.toString() == null ? null : price.toString(),
        "publisher_id": publisherId == null
            ? null
            : List<dynamic>.from(publisherId.map((x) => x)),
        "catId": catId == null ? null : List<dynamic>.from(catId.map((x) => x)),
        "authorName": authorName == null
            ? null
            : List<dynamic>.from(
                authorName.map((x) => authorNameValues.reverse[x])),
        "univId":
            univId == null ? null : List<dynamic>.from(univId.map((x) => x)),
        "purchase_type": purchaseType == null
            ? null
            : List<dynamic>.from(purchaseType.map((x) => x)),
        "discount_price": discountPrice == null
            ? null
            : List<dynamic>.from(discountPrice.map((x) => x)),
        "discount_percent": discountPercent == null
            ? null
            : List<dynamic>.from(discountPercent.map((x) => x)),
        "total_amt": totalAmt == null
            ? null
            : List<dynamic>.from(totalAmt.map((x) => x)),
        "cntType":
            cntType == null ? null : List<dynamic>.from(cntType.map((x) => x)),
        "catName": catName == null
            ? null
            : List<dynamic>.from(catName.map((x) => catNameValues.reverse[x])),
        "univName": univName == null
            ? null
            : List<dynamic>.from(
                univName.map((x) => univNameValues.reverse[x])),
        "publisherName": publisherName == null
            ? null
            : List<dynamic>.from(
                publisherName.map((x) => publisherNameValues.reverse[x])),
        "fileType": fileType == null
            ? null
            : List<dynamic>.from(fileType.map((x) => x)),
        "publisherCat_s": publisherCatS == null ? null : publisherCatS,
        "regulation_s": regulationS == null ? null : regulationS,
        "_version_": version == null ? null : version,
      };
}

enum AuthorName { SIA_PUBLISHERS, AUTHOR_NAME_SIA_PUBLISHERS }

final authorNameValues = EnumValues({
  "SIA PUBLISHERS": AuthorName.AUTHOR_NAME_SIA_PUBLISHERS,
  "SIA Publishers": AuthorName.SIA_PUBLISHERS
});

enum CatName { COMPUTER_SCIENCE }

final catNameValues =
    EnumValues({"Computer Science  ": CatName.COMPUTER_SCIENCE});

enum PublisherName { SIA_PUBLISHERS_AND_DISTRIBUTORS_P_LTD }

final publisherNameValues = EnumValues({
  "SIA Publishers and Distributors (P) Ltd.":
      PublisherName.SIA_PUBLISHERS_AND_DISTRIBUTORS_P_LTD
});

enum UnivName {
  JAWAHARLAL_NEHRU_TECHNOLOGICAL_UNIVERSITY_ANANTAPUR_JNTUA,
  JAWAHARLAL_NEHRU_TECHNOLOGICAL_UNIVERSITY_HYDERABAD_JNTUH,
  JNTU_KAKINADA
}

final univNameValues = EnumValues({
  "Jawaharlal Nehru Technological University, Anantapur (JNTUA)":
      UnivName.JAWAHARLAL_NEHRU_TECHNOLOGICAL_UNIVERSITY_ANANTAPUR_JNTUA,
  "Jawaharlal Nehru Technological University, Hyderabad (JNTUH)":
      UnivName.JAWAHARLAL_NEHRU_TECHNOLOGICAL_UNIVERSITY_HYDERABAD_JNTUH,
  "JNTU Kakinada": UnivName.JNTU_KAKINADA
});

class ResponseHeader {
  ResponseHeader({
    this.status,
    this.qTime,
    this.params,
  });

  int status;
  int qTime;
  Params params;

  factory ResponseHeader.fromJson(Map<String, dynamic> json) => ResponseHeader(
        status: json["status"] == null ? null : json["status"],
        qTime: json["QTime"] == null ? null : json["QTime"],
        params: json["params"] == null ? null : Params.fromJson(json["params"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status == null ? null : status,
        "QTime": qTime == null ? null : qTime,
        "params": params == null ? null : params.toJson(),
      };
}

class Params {
  Params({
    this.q,
    this.start,
    this.rows,
    this.wt,
  });

  String q;
  String start;
  String rows;
  String wt;

  factory Params.fromJson(Map<String, dynamic> json) => Params(
        q: json["q"] == null ? null : json["q"],
        start: json["start"] == null ? null : json["start"],
        rows: json["rows"] == null ? null : json["rows"],
        wt: json["wt"] == null ? null : json["wt"],
      );

  Map<String, dynamic> toJson() => {
        "q": q == null ? null : q,
        "start": start == null ? null : start,
        "rows": rows == null ? null : rows,
        "wt": wt == null ? null : wt,
      };
}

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
