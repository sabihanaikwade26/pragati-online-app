// To parse this JSON data, do
//
//     final privacySettingsModel = privacySettingsModelFromJson(jsonString);

import 'dart:convert';

HomeBooksModel homeBooksModelFromJson(str) =>
    HomeBooksModel.fromJson(json.decode(str));

String homeBooksModelToJson(HomeBooksModel data) => json.encode(data.toJson());

class HomeBooksModel {
  Output output;

  HomeBooksModel({this.output});

  HomeBooksModel.fromJson(Map<String, dynamic> json) {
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
  Books books;

  Result({this.books});

  Result.fromJson(Map<String, dynamic> json) {
    try {
      books = json['Books'] != null ? new Books.fromJson(json['Books']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.books != null) {
        data['Books'] = this.books.toJson();
      }
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class Books {
  List<NewArrival> newArrival;
  List<TopSelling> topSelling;
  List<TopSelling> syllabus;
  List<TopSelling> eBook;
  List<TopSelling> notes;
  List<TopSelling> importantQuestions;
  List<Videos> videos;
  bool inAppUpdate;

  Books(
      {this.newArrival,
      this.topSelling,
      this.syllabus,
      this.eBook,
      this.notes,
      this.importantQuestions,
      this.videos,
      this.inAppUpdate});

  Books.fromJson(Map<String, dynamic> json) {
    try {
      if (json['new_arrival'] != null) {
        newArrival = new List<NewArrival>();
        json['new_arrival'].forEach((v) {
          newArrival.add(new NewArrival.fromJson(v));
        });
      }
      if (json['top_selling'] != null) {
        topSelling = new List<TopSelling>();
        json['top_selling'].forEach((v) {
          topSelling.add(new TopSelling.fromJson(v));
        });
      }
      if (json['syllabus'] != null) {
        syllabus = new List<TopSelling>();
        json['syllabus'].forEach((v) {
          syllabus.add(new TopSelling.fromJson(v));
        });
      }
      if (json['eBook'] != null) {
        eBook = new List<TopSelling>();
        json['eBook'].forEach((v) {
          eBook.add(new TopSelling.fromJson(v));
        });
      }
      if (json['notes'] != null) {
        notes = new List<TopSelling>();
        json['notes'].forEach((v) {
          notes.add(new TopSelling.fromJson(v));
        });
      }
      if (json['important_questions'] != null) {
        importantQuestions = new List<TopSelling>();
        json['important_questions'].forEach((v) {
          importantQuestions.add(new TopSelling.fromJson(v));
        });
      }
      if (json['videos'] != null) {
        videos = new List<Videos>();
        json['videos'].forEach((v) {
          videos.add(new Videos.fromJson(v));
        });
      }
      inAppUpdate = json['inAppUpdate'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.newArrival != null) {
        data['new_arrival'] = this.newArrival.map((v) => v.toJson()).toList();
      }
      if (this.topSelling != null) {
        data['top_selling'] = this.topSelling.map((v) => v.toJson()).toList();
      }
      if (this.syllabus != null) {
        data['syllabus'] = this.syllabus.map((v) => v.toJson()).toList();
      }
      if (this.eBook != null) {
        data['eBook'] = this.eBook.map((v) => v.toJson()).toList();
      }
      if (this.notes != null) {
        data['notes'] = this.notes.map((v) => v.toJson()).toList();
      }
      if (this.importantQuestions != null) {
        data['important_questions'] =
            this.importantQuestions.map((v) => v.toJson()).toList();
      }
      if (this.videos != null) {
        data['videos'] = this.videos.map((v) => v.toJson()).toList();
      }
      data['inAppUpdate'] = this.inAppUpdate;
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class NewArrival {
  String id;
  String imagePath;
  String name;
  String code;
  String universityName;
  var price;
  var crossPrice;
  var discount;
  bool buyStatus;
  bool libraryStatus;
  bool isBuyNowProcess;

  NewArrival(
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

  NewArrival.fromJson(Map<String, dynamic> json) {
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

class TopSelling {
  String id;
  String imagePath;
  String name;
  String code;
  String universityName;
  var price;
  var crossPrice;
  var discount;
  bool buyStatus;
  bool libraryStatus;
  bool isBuyNowProcess;

  TopSelling(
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

  TopSelling.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      imagePath = json['image_path'];
      name = json['name'];
      code = json['code'];
      universityName = json['universityName'];
      price = json['price'];
      crossPrice = json['crossPrice'].toString();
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

class Videos {
  String id;
  String title;
  String author;
  String url;
  String imagePath;
  bool isAddMyVideosProcess;
  String myVideoStatus;

  Videos({
    this.id,
    this.title,
    this.author,
    this.url,
    this.imagePath,
    this.myVideoStatus,
    this.isAddMyVideosProcess = false,
  });

  Videos.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      title = json['title'];
      author = json['author'];
      url = json['url'];
      imagePath = json['image_path'];
      isAddMyVideosProcess = false;
      myVideoStatus = json['myVideoStatus'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['title'] = this.title;
      data['author'] = this.author;
      data['url'] = this.url;
      data['image_path'] = this.imagePath;
      data['myVideoStatus'] = this.myVideoStatus;
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class CategoryItems {
  String categoryName;
  String categoryImage;
  bool isSelected;

  CategoryItems(this.categoryName, this.categoryImage, this.isSelected);
}
