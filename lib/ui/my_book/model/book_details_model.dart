// To parse this JSON data, do
//
//     final bookDetailsModel = bookDetailsModelFromJson(jsonString);

import 'dart:convert';

BookDetailsModel bookDetailsModelFromJson(str) =>
    BookDetailsModel.fromJson(json.decode(str));

String bookDetailsModelToJson(BookDetailsModel data) =>
    json.encode(data.toJson());

class BookDetailsModel {
  PublisherDetails publisherDetails;
  BookDetailInfo bookInfo;
  List<RelatedBooks> relatedBooks;

  BookDetailsModel({this.publisherDetails, this.bookInfo, this.relatedBooks});

  BookDetailsModel.fromJson(Map<String, dynamic> json) {
    try {
      publisherDetails = json['publisherDetails'] != null
          ? new PublisherDetails.fromJson(json['publisherDetails'])
          : null;
      bookInfo = json['bookInfo'] != null
          ? new BookDetailInfo.fromJson(json['bookInfo'])
          : null;
      if (json['relatedBooks'] != null) {
        relatedBooks = new List<RelatedBooks>();
        json['relatedBooks'].forEach((v) {
          relatedBooks.add(new RelatedBooks.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.publisherDetails != null) {
        data['publisherDetails'] = this.publisherDetails.toJson();
      }
      if (this.bookInfo != null) {
        data['bookInfo'] = this.bookInfo.toJson();
      }
      if (this.relatedBooks != null) {
        data['relatedBooks'] =
            this.relatedBooks.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}


class BookDetailInfo {
  BookDetailInfo({
    this.id,
    this.name,
    this.publisherId,
    this.pubCatId,
    this.universityName,
    this.courseCode,
    this.authorName,
    this.regulation,
    this.categories,
    this.contentDesc,
    this.imagePath,
    this.originalPrice,
    this.price,
    this.buyStatus,
    this.libraryStatus,
    this.cart,
  });

  String id;
  String name;
  String publisherId;
  String pubCatId;
  String universityName;
  String courseCode;
  String authorName;
  String regulation;
  String categories;
  String contentDesc;
  String imagePath;
  String originalPrice;
  String price;
  bool buyStatus;
  bool libraryStatus;
  String cart;

  factory BookDetailInfo.fromJson(Map<String, dynamic> json) => BookDetailInfo(
        id: json["id"] == null ? null : json["id"],
        name: json["name"] == null ? null : json["name"],
        publisherId: json["publisher_id"] == null ? null : json["publisher_id"],
        pubCatId: json["pub_cat_id"] == null ? null : json["pub_cat_id"],
        universityName: json["universityName"] == null ? null : json["universityName"],
        courseCode: json["courseCode"] == null ? null : json["courseCode"],
        authorName: json["author_name"] == null ? null : json["author_name"],
        regulation: json["regulation"] == null ? null : json["regulation"],
        categories: json["categories"] == null ? null : json["categories"],
        contentDesc: json["content_desc"] == null ? null : json["content_desc"],
        imagePath: json["image_path"] == null ? null : json["image_path"],
        originalPrice: json["originalPrice"] == null ? null : json["originalPrice"],
        price: json["price"] == null ? null : json["price"],
        buyStatus: json["buyStatus"] == null ? null : json["buyStatus"],
        libraryStatus: json["libraryStatus"] == null ? null : json["libraryStatus"],
        cart: json["cart"] == null ? null : json["cart"],
      );

  Map<String, dynamic> toJson() => {
        "id": id == null ? null : id,
        "name": name == null ? null : name,
        "publisher_id": publisherId == null ? null : publisherId,
        "pub_cat_id": pubCatId == null ? null : pubCatId,
        "universityName": universityName == null ? null : universityName,
        "courseCode": courseCode == null ? null : courseCode,
        "author_name": authorName == null ? null : authorName,
        "regulation": regulation == null ? null : regulation,
        "categories": categories == null ? null : categories,
        "content_desc": contentDesc == null ? null : contentDesc,
        "image_path": imagePath == null ? null : imagePath,
        "originalPrice": originalPrice == null ? null : originalPrice,
        "price": price == null ? null : price,
        "buyStatus": buyStatus == null ? null : buyStatus,
        "libraryStatus": libraryStatus == null ? null : libraryStatus,
        "cart": cart == null ? null : cart,
      };
}

class PublisherDetails {
  PublisherDetails({
    this.name,
    this.email,
    this.address,
    this.url,
  });

  String name;
  String email;
  String address;
  String url;

  factory PublisherDetails.fromJson(Map<String, dynamic> json) =>
      PublisherDetails(
        name: json["name"] == null ? null : json["name"],
        email: json["email"] == null ? null : json["email"],
        address: json["address"] == null ? null : json["address"],
        url: json["url"] == null ? null : json["url"],
      );

  Map<String, dynamic> toJson() => {
        "name": name == null ? null : name,
        "email": email == null ? null : email,
        "address": address == null ? null : address,
        "url": url == null ? null : url,
      };
}

class RelatedBooks {
  String id;
  String contentCode;
  String name;
  String imagePath;
  String originalPrice;
  String price;
  String publisherName;

  RelatedBooks(
      {this.id,
      this.contentCode,
      this.name,
      this.imagePath,
      this.originalPrice,
      this.price,
      this.publisherName});

  RelatedBooks.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      contentCode = json['content_code'];
      name = json['name'];
      imagePath = json['image_path'];
      originalPrice = json['originalPrice'];
      price = json['price'];
      publisherName = json['publisherName'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['content_code'] = this.contentCode;
      data['name'] = this.name;
      data['image_path'] = this.imagePath;
      data['originalPrice'] = this.originalPrice;
      data['price'] = this.price;
      data['publisherName'] = this.publisherName;
    } catch (e) {
      print(e);
    }
    return data;
  }
}








