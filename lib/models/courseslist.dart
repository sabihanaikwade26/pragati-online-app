import 'dart:core';

class CoursesList {
  ResponseHeader responseHeader;
  Response response;

  CoursesList({this.responseHeader, this.response});

  CoursesList.fromJson(Map<String, dynamic> json) {
    try {
      responseHeader = json['responseHeader'] != null
          ? new ResponseHeader.fromJson(json['responseHeader'])
          : null;
      response = json['response'] != null
          ? new Response.fromJson(json['response'])
          : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.responseHeader != null) {
        data['responseHeader'] = this.responseHeader.toJson();
      }
      if (this.response != null) {
        data['response'] = this.response.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class ResponseHeader {
  int status;
  int qTime;
  Params params;

  ResponseHeader({this.status, this.qTime, this.params});

  ResponseHeader.fromJson(Map<String, dynamic> json) {
    try {
      status = json['status'];
      qTime = json['QTime'];
      params =
          json['params'] != null ? new Params.fromJson(json['params']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['status'] = this.status;
      data['QTime'] = this.qTime;
      if (this.params != null) {
        data['params'] = this.params.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Params {
  String q;

  Params({this.q});

  Params.fromJson(Map<String, dynamic> json) {
    try {
      q = json['q'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['q'] = this.q;
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class Response {
  int numFound;
  int start;
  List<Docs> docs;

  Response({this.numFound, this.start, this.docs});

  Response.fromJson(Map<String, dynamic> json) {
    try {
      numFound = json['numFound'];
      start = json['start'];
      if (json['docs'] != null) {
        docs = new List<Docs>();
        json['docs'].forEach((v) {
          docs.add(new Docs.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['numFound'] = this.numFound;
      data['start'] = this.start;
      if (this.docs != null) {
        data['docs'] = this.docs.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Docs {
  String endDate;
  int certGstPrice;
  String discountPrice;
  String description;
  String openPeriod;
  String certifiedBy;
  int ltype;
  String duration;
  String openDuration;
  String courseType;
  int categoryId;
  int finalPrice;
  String certPrice;
  int udemyCourseIdS;
  String registrationOpenDate;
  int price;
  String learningHours;
  String id;
  int udemyCourseS;
  String firstName;
  String startDate;
  String catName;
  String author;
  int gstPrice;
  int discountType;
  int certDiscountType;
  int proctored;
  String registrationEndDate;
  int ctype;
  int userId;
  String imagePath;
  String name;
  int priceType;
  String discountRs;
  int certFinalPrice;
  String createdDate;
  String discountPercent;
  int status;
  String certDiscountRs;
  String udemyUrlS;
  String certDiscountPrice;
  String certDiscountPercent;
  int iVersion;

  Docs(
      {this.endDate,
      this.certGstPrice,
      this.discountPrice,
      this.description,
      this.openPeriod,
      this.certifiedBy,
      this.ltype,
      this.duration,
      this.openDuration,
      this.courseType,
      this.categoryId,
      this.finalPrice,
      this.certPrice,
      this.udemyCourseIdS,
      this.registrationOpenDate,
      this.price,
      this.learningHours,
      this.id,
      this.udemyCourseS,
      this.firstName,
      this.startDate,
      this.catName,
      this.author,
      this.gstPrice,
      this.discountType,
      this.certDiscountType,
      this.proctored,
      this.registrationEndDate,
      this.ctype,
      this.userId,
      this.imagePath,
      this.name,
      this.priceType,
      this.discountRs,
      this.certFinalPrice,
      this.createdDate,
      this.discountPercent,
      this.status,
      this.certDiscountRs,
      this.udemyUrlS,
      this.certDiscountPrice,
      this.certDiscountPercent,
      this.iVersion});

  Docs.fromJson(Map<String, dynamic> json) {
    try {
      endDate = json['end_date'];
      certGstPrice = json['cert_gst_price'];
      discountPrice = json['discount_price'];
      description = json['description'];
      openPeriod = json['open_period'];
      certifiedBy = json['certified_by'];
      ltype = json['ltype'];
      duration = json['duration'];
      openDuration = json['open_duration'];
      courseType = json['course_type'];
      categoryId = json['category_id'];
      finalPrice = json['final_price'];
      certPrice = json['cert_price'];
      udemyCourseIdS = json['udemy_course_id_s'];
      registrationOpenDate = json['registration_open_date'];
      price = json['price'];
      learningHours = json['learning_hours'];
      id = json['id'];
      udemyCourseS = json['udemy_course_s'];
      firstName = json['first_name'];
      startDate = json['start_date'];
      catName = json['cat_name'];
      author = json['author'];
      gstPrice = json['gst_price'];
      discountType = json['discount_type'];
      certDiscountType = json['cert_discount_type'];
      proctored = json['proctored'];
      registrationEndDate = json['registration_end_date'];
      ctype = json['ctype'];
      userId = json['user_id'];
      imagePath = json['image_path'];
      name = json['name'];
      priceType = json['price_type'];
      discountRs = json['discount_rs'];
      certFinalPrice = json['cert_final_price'];
      createdDate = json['created_date'];
      discountPercent = json['discount_percent'];
      status = json['status'];
      certDiscountRs = json['cert_discount_rs'];
      udemyUrlS = json['udemy_url_s'];
      certDiscountPrice = json['cert_discount_price'];
      certDiscountPercent = json['cert_discount_percent'];
      iVersion = json['_version_'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['end_date'] = this.endDate;
      data['cert_gst_price'] = this.certGstPrice;
      data['discount_price'] = this.discountPrice;
      data['description'] = this.description;
      data['open_period'] = this.openPeriod;
      data['certified_by'] = this.certifiedBy;
      data['ltype'] = this.ltype;
      data['duration'] = this.duration;
      data['open_duration'] = this.openDuration;
      data['course_type'] = this.courseType;
      data['category_id'] = this.categoryId;
      data['final_price'] = this.finalPrice;
      data['cert_price'] = this.certPrice;
      data['udemy_course_id_s'] = this.udemyCourseIdS;
      data['registration_open_date'] = this.registrationOpenDate;
      data['price'] = this.price;
      data['learning_hours'] = this.learningHours;
      data['id'] = this.id;
      data['udemy_course_s'] = this.udemyCourseS;
      data['first_name'] = this.firstName;
      data['start_date'] = this.startDate;
      data['cat_name'] = this.catName;
      data['author'] = this.author;
      data['gst_price'] = this.gstPrice;
      data['discount_type'] = this.discountType;
      data['cert_discount_type'] = this.certDiscountType;
      data['proctored'] = this.proctored;
      data['registration_end_date'] = this.registrationEndDate;
      data['ctype'] = this.ctype;
      data['user_id'] = this.userId;
      data['image_path'] = this.imagePath;
      data['name'] = this.name;
      data['price_type'] = this.priceType;
      data['discount_rs'] = this.discountRs;
      data['cert_final_price'] = this.certFinalPrice;
      data['created_date'] = this.createdDate;
      data['discount_percent'] = this.discountPercent;
      data['status'] = this.status;
      data['cert_discount_rs'] = this.certDiscountRs;
      data['udemy_url_s'] = this.udemyUrlS;
      data['cert_discount_price'] = this.certDiscountPrice;
      data['cert_discount_percent'] = this.certDiscountPercent;
      data['_version_'] = this.iVersion;
    } catch (e) {
      print(e);
    }
    return data;
  }
}
