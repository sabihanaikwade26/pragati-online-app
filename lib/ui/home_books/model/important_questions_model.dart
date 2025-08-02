// To parse this JSON data, do
//
//     final privacySettingsModel = privacySettingsModelFromJson(jsonString);

import 'dart:convert';

ImportantQuestionsModel importantQuestionsModelFromJson(str) =>
    ImportantQuestionsModel.fromJson(json.decode(str));

String importantQuestionsToJson(ImportantQuestionsModel data) =>
    json.encode(data.toJson());

class ImportantQuestionsModel {
  Output output;

  ImportantQuestionsModel({this.output});

  ImportantQuestionsModel.fromJson(Map<String, dynamic> json) {
    try {
      output =
          json['output'] != null ? new Output.fromJson(json['output']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.output != null) {
        data['output'] = this.output.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Output {
  Result result;

  Output({this.result});

  Output.fromJson(Map<String, dynamic> json) {
    try {
      result =
          json['Result'] != null ? new Result.fromJson(json['Result']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.result != null) {
        data['Result'] = this.result.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Result {
  List<Books> books;

  Result({this.books});

  Result.fromJson(Map<String, dynamic> json) {
    try {
      if (json['Books'] != null) {
        books = new List<Books>();
        json['Books'].forEach((v) {
          books.add(new Books.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.books != null) {
        data['Books'] = this.books.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Books {
  String id;
  String imagePath;
  String name;
  String code;
  String universityName;
  String price;
  var crossPrice;
  String discount;
  bool buyStatus;
  bool libraryStatus;
  bool isBuyNowProcess;

  Books(
      {this.id,
      this.imagePath,
      this.name,
      this.code,
      this.universityName,
      this.price,
      this.crossPrice,
      this.discount,
      this.buyStatus,
      this.isBuyNowProcess = false,
      this.libraryStatus});

  Books.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      imagePath = json['image_path'];
      name = json['name'];
      code = json['code'];
      universityName = json['universityName'];
      price = json['price'];
      crossPrice = json['crossPrice'];
      discount = json['discount'];
      buyStatus = json['buyStatus'];
      libraryStatus = json['libraryStatus'];
      isBuyNowProcess = false;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['image_path'] = this.imagePath;
      data['name'] = this.name;
      data['code'] = this.code;
      data['universityName'] = this.universityName;
      data['price'] = this.price;
      data['crossPrice'] = this.crossPrice;
      data['discount'] = this.discount;
      data['buyStatus'] = this.buyStatus;
      data['libraryStatus'] = this.libraryStatus;
    } catch (e) {
      print(e);
    }

    return data;
  }
}
