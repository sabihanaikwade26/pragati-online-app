// To parse this JSON data, do
//
//     final searchCoursesModel = searchCoursesModelFromJson(jsonString);

import 'dart:convert';

SearchCoursesModel searchCoursesModelFromJson(str) => SearchCoursesModel.fromJson(json.decode(str));

String searchCoursesModelToJson(SearchCoursesModel data) => json.encode(data.toJson());

class SearchCoursesModel {
  SearchCoursesModel({
    this.responseHeader,
    this.response,
  });

  ResponseHeader responseHeader;
  Response response;

  factory SearchCoursesModel.fromJson(Map<String, dynamic> json) => SearchCoursesModel(
    responseHeader: json["responseHeader"] == null ? null : ResponseHeader.fromJson(json["responseHeader"]),
    response: json["response"] == null ? null : Response.fromJson(json["response"]),
  );

  Map<String, dynamic> toJson() => {
    "responseHeader": responseHeader == null ? null : responseHeader.toJson(),
    "response": response == null ? null : response.toJson(),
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
  List<SearchCourse> docs;

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    numFound: json["numFound"] == null ? null : json["numFound"],
    start: json["start"] == null ? null : json["start"],
    docs: json["docs"] == null ? null : List<SearchCourse>.from(json["docs"].map((x) => SearchCourse.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "numFound": numFound == null ? null : numFound,
    "start": start == null ? null : start,
    "docs": docs == null ? null : List<dynamic>.from(docs.map((x) => x.toJson())),
  };
}

class SearchCourse {
  SearchCourse({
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
    this.endDate,
    this.certDiscountRs,
    this.udemyUrlS,
    this.certDiscountPrice,
    this.registrationEndDate,
    this.certDiscountPercent,
    this.version,
    this.imageS
  });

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
  String endDate;
  String certDiscountRs;
  String udemyUrlS;
  String certDiscountPrice;
  String registrationEndDate;
  String certDiscountPercent;
  double version;
  String imageS;

  factory SearchCourse.fromJson(Map<String, dynamic> json) => SearchCourse(
    certGstPrice: json["cert_gst_price"] == null ? null : json["cert_gst_price"],
    discountPrice: json["discount_price"] == null ? null : json["discount_price"],
    description: json["description"] == null ? null : json["description"],
    //openPeriod: json["open_period"] == null ? null : openPeriodValues.map[json["open_period"]],
    openPeriod: json["open_period"] == null ? null : json["open_period"],
    certifiedBy: json["certified_by"] == null ? null : json["certified_by"],
    ltype: json["ltype"] == null ? null : json["ltype"],
    duration: json["duration"] == null ? null : json["duration"],
    openDuration: json["open_duration"] == null ? null : json["open_duration"],
    courseType: json["course_type"] == null ? null : json["course_type"],
    categoryId: json["category_id"] == null ? null : json["category_id"],
    finalPrice: json["final_price"] == null ? null : json["final_price"],
    certPrice: json["cert_price"] == null ? null : json["cert_price"],
    udemyCourseIdS: json["udemy_course_id_s"] == null ? null : json["udemy_course_id_s"],
    registrationOpenDate: json["registration_open_date"] == null ? null : json["registration_open_date"],
    price: json["price"] == null ? null : json["price"],
    learningHours: json["learning_hours"] == null ? null : json["learning_hours"],
    id: json["id"] == null ? null : json["id"],
    udemyCourseS: json["udemy_course_s"] == null ? null : json["udemy_course_s"],
    firstName: json["first_name"] == null ? null : json["first_name"],
    startDate: json["start_date"] == null ? null : json["start_date"],
    catName: json["cat_name"] == null ? null : json["cat_name"],
    author: json["author"] == null ? null : json["author"],
    gstPrice: json["gst_price"] == null ? null : json["gst_price"],
    discountType: json["discount_type"] == null ? null : json["discount_type"],
    certDiscountType: json["cert_discount_type"] == null ? null : json["cert_discount_type"],
    proctored: json["proctored"] == null ? null : json["proctored"],
    ctype: json["ctype"] == null ? null : json["ctype"],
    userId: json["user_id"] == null ? null : json["user_id"],
    imagePath: json["image_path"] == null ? null : json["image_path"],
    name: json["name"] == null ? null : json["name"],
    priceType: json["price_type"] == null ? null : json["price_type"],
    discountRs: json["discount_rs"] == null ? null : json["discount_rs"],
    certFinalPrice: json["cert_final_price"] == null ? null : json["cert_final_price"],
    createdDate: json["created_date"] == null ? null : json["created_date"],
    discountPercent: json["discount_percent"] == null ? null : json["discount_percent"],
    status: json["status"] == null ? null : json["status"],
    endDate: json["end_date"] == null ? null : json["end_date"],
    certDiscountRs: json["cert_discount_rs"] == null ? null : json["cert_discount_rs"],
    udemyUrlS: json["udemy_url_s"] == null ? null : json["udemy_url_s"],
    certDiscountPrice: json["cert_discount_price"] == null ? null : json["cert_discount_price"],
    registrationEndDate: json["registration_end_date"] == null ? null : json["registration_end_date"],
    certDiscountPercent: json["cert_discount_percent"] == null ? null : json["cert_discount_percent"],
    version: json["_version_"] == null ? null : json["_version_"].toDouble(),
    imageS: json["image_s"] == null ? null : json["image_s"],
  );

  Map<String, dynamic> toJson() => {
    "cert_gst_price": certGstPrice == null ? null : certGstPrice,
    "discount_price": discountPrice == null ? null : discountPrice,
    "description": description == null ? null : description,
    "open_period": openPeriod == null ? null : openPeriodValues.reverse[openPeriod],
    "certified_by": certifiedBy == null ? null : certifiedBy,
    "ltype": ltype == null ? null : ltype,
    "duration": duration == null ? null : duration,
    "open_duration": openDuration == null ? null : openDuration,
    "course_type": courseType == null ? null : courseTypeValues.reverse[courseType],
    "category_id": categoryId == null ? null : categoryId,
    "final_price": finalPrice == null ? null : finalPrice,
    "cert_price": certPrice == null ? null : certPrice,
    "udemy_course_id_s": udemyCourseIdS == null ? null : udemyCourseIdS,
    //"registration_open_date": registrationOpenDate == null ? null : "${registrationOpenDate.year.toString().padLeft(4, '0')}-${registrationOpenDate.month.toString().padLeft(2, '0')}-${registrationOpenDate.day.toString().padLeft(2, '0')}",
    "price": price == null ? null : price,
    "learning_hours": learningHours == null ? null : learningHours,
    "id": id == null ? null : id,
    "udemy_course_s": udemyCourseS == null ? null : udemyCourseS,
    "first_name": firstName == null ? null : authorValues.reverse[firstName],
    //"start_date": startDate == null ? null : "${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
    "cat_name": catName == null ? null : catName,
    "author": author == null ? null : authorValues.reverse[author],
    "gst_price": gstPrice == null ? null : gstPrice,
    "discount_type": discountType == null ? null : discountType,
    "cert_discount_type": certDiscountType == null ? null : certDiscountType,
    "proctored": proctored == null ? null : proctored,
    "ctype": ctype == null ? null : ctype,
    "user_id": userId == null ? null : userId,
    "image_path": imagePath == null ? null : imagePath,
    "name": name == null ? null : name,
    "price_type": priceType == null ? null : priceType,
    "discount_rs": discountRs == null ? null : discountRs,
    "cert_final_price": certFinalPrice == null ? null : certFinalPrice,
    //"created_date": createdDate == null ? null : createdDate.toIso8601String(),
    "discount_percent": discountPercent == null ? null : discountPercent,
    "status": status == null ? null : status,
    "end_date": endDate == null ? null : endDate,
    "cert_discount_rs": certDiscountRs == null ? null : certDiscountRs,
    "udemy_url_s": udemyUrlS == null ? null : udemyUrlS,
    "cert_discount_price": certDiscountPrice == null ? null : certDiscountPrice,
    "registration_end_date": registrationEndDate == null ? null : registrationEndDate,
    "cert_discount_percent": certDiscountPercent == null ? null : certDiscountPercent,
    "_version_": version == null ? null : version,
  };
}

enum Author { NITTTR_CHANDIGARH, U_LEKTZ_LEARNING_SOLUTIONS, NITTTR_CHANDIGARH_MINISTRY_OF_HUMAN_RESOURCES_DEVELOPMENT }

final authorValues = EnumValues({
  "NITTTR Chandigarh": Author.NITTTR_CHANDIGARH,
  "NITTTR Chandigarh, Ministry of Human Resources Development": Author.NITTTR_CHANDIGARH_MINISTRY_OF_HUMAN_RESOURCES_DEVELOPMENT,
  "uLektz Learning Solutions": Author.U_LEKTZ_LEARNING_SOLUTIONS
});

enum CourseType { ONLINE }

final courseTypeValues = EnumValues({
  "online": CourseType.ONLINE
});

enum OpenPeriod { MONTH }

final openPeriodValues = EnumValues({
  "month": OpenPeriod.MONTH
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
  });

  String q;

  factory Params.fromJson(Map<String, dynamic> json) => Params(
    q: json["q"] == null ? null : json["q"],
  );

  Map<String, dynamic> toJson() => {
    "q": q == null ? null : q,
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
