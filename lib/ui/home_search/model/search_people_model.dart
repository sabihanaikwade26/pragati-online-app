// To parse this JSON data, do
//
//     final searchModel = searchModelFromJson(jsonString);

import 'dart:convert';

SearchPeopleModel searchPeopleModelFromJson(str) => SearchPeopleModel.fromJson(json.decode(str));

String searchPeopleModelToJson(SearchPeopleModel data) => json.encode(data.toJson());

class SearchPeopleModel {
  SearchPeopleModel({
    this.responseHeader,
    this.response,
  });

  ResponseHeader responseHeader;
  Response response;

  factory SearchPeopleModel.fromJson(Map<String, dynamic> json) => SearchPeopleModel(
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
  List<SearchPeople> docs;

  factory Response.fromJson(Map<String, dynamic> json) => Response(
    numFound: json["numFound"] == null ? null : json["numFound"],
    start: json["start"] == null ? null : json["start"],
    docs: json["docs"] == null ? null : List<SearchPeople>.from(json["docs"].map((x) => SearchPeople.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "numFound": numFound == null ? null : numFound,
    "start": start == null ? null : start,
    "docs": docs == null ? null : List<dynamic>.from(docs.map((x) => x.toJson())),
  };
}

class SearchPeople {
  SearchPeople({
    this.id,
    this.name,
    this.email,
    this.mobileNo,
    this.profileImage,
    this.city,
    this.country,
    this.professionalTitle,
    this.profileUrl,
    this.summary,
    this.specialization,
    this.colorCode,
    this.dob,
    this.connectedCount,
    this.connectedUsr,
    this.pendingCount,
    this.pendingUsr,
    this.rejectedCount,
    this.likedCount,
    this.likedUsr,
    this.viewedCount,
    this.viewedUsr,
    this.version,
    this.rejectedUsr,
    this.isLoadingProgress = false,
  });

  String id;
  String name;
  String email;
  String mobileNo;
  String profileImage;
  String city;
  String country;
  String professionalTitle;
  String profileUrl;
  String summary;
  List<String> specialization;
  String colorCode;
  List<DateTime> dob;
  String connectedCount;
  List<String> connectedUsr;
  String pendingCount;
  List<String> pendingUsr;
  String rejectedCount;
  String likedCount;
  List<String> likedUsr;
  String viewedCount;
  List<String> viewedUsr;
  double version;
  List<String> rejectedUsr;
  bool isLoadingProgress;

  factory SearchPeople.fromJson(Map<String, dynamic> json) => SearchPeople(
    id: json["id"] == null ? null : json["id"],
    name: json["name"] == null ? null : json["name"],
    email: json["email"] == null ? null : json["email"],
    mobileNo: json["mobile_no"] == null ? null : json["mobile_no"],
    profileImage: json["profile_image"] == null ? null : json["profile_image"],
    city: json["city"] == null ? null : json["city"],
    country: json["country"] == null ? null : json["country"],
    professionalTitle: json["professional_title"] == null ? null : json["professional_title"],
    profileUrl: json["profile_url"] == null ? null : json["profile_url"],
    summary: json["summary"] == null ? null : json["summary"],
    specialization: json["specialization"] == null ? null : List<String>.from(json["specialization"].map((x) => x)),
    colorCode: json["color_code"] == null ? null : json["color_code"],
    dob: json["dob"] == null ? null : List<DateTime>.from(json["dob"].map((x) => DateTime.parse(x))),
    connectedCount: json["connectedCount"] == null ? null : json["connectedCount"],
    connectedUsr: json["connectedUsr"] == null ? null : List<String>.from(json["connectedUsr"].map((x) => x)),
    pendingCount: json["pendingCount"] == null ? null : json["pendingCount"],
    pendingUsr: json["pendingUsr"] == null ? null : List<String>.from(json["pendingUsr"].map((x) => x)),
    rejectedCount: json["rejectedCount"] == null ? null : json["rejectedCount"],
    likedCount: json["likedCount"] == null ? null : json["likedCount"],
    likedUsr: json["likedUsr"] == null ? null : List<String>.from(json["likedUsr"].map((x) => x)),
    viewedCount: json["viewedCount"] == null ? null : json["viewedCount"],
    viewedUsr: json["viewedUsr"] == null ? null : List<String>.from(json["viewedUsr"].map((x) => x)),
    version: json["_version_"] == null ? null : json["_version_"].toDouble(),
    rejectedUsr: json["rejectedUsr"] == null ? null : List<String>.from(json["rejectedUsr"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id == null ? null : id,
    "name": name == null ? null : name,
    "email": email == null ? null : email,
    "mobile_no": mobileNo == null ? null : mobileNo,
    "profile_image": profileImage == null ? null : profileImage,
    "city": city == null ? null : city,
    "country": country == null ? null : country,
    "professional_title": professionalTitle == null ? null : professionalTitle,
    "profile_url": profileUrl == null ? null : profileUrl,
    "summary": summary == null ? null : summary,
    "specialization": specialization == null ? null : List<dynamic>.from(specialization.map((x) => x)),
    "color_code": colorCode == null ? null : colorCode,
    "dob": dob == null ? null : List<dynamic>.from(dob.map((x) => x.toIso8601String())),
    "connectedCount": connectedCount == null ? null : connectedCount,
    "connectedUsr": connectedUsr == null ? null : List<dynamic>.from(connectedUsr.map((x) => x)),
    "pendingCount": pendingCount == null ? null : pendingCount,
    "pendingUsr": pendingUsr == null ? null : List<dynamic>.from(pendingUsr.map((x) => x)),
    "rejectedCount": rejectedCount == null ? null : rejectedCount,
    "likedCount": likedCount == null ? null : likedCount,
    "likedUsr": likedUsr == null ? null : List<dynamic>.from(likedUsr.map((x) => x)),
    "viewedCount": viewedCount == null ? null : viewedCount,
    "viewedUsr": viewedUsr == null ? null : List<dynamic>.from(viewedUsr.map((x) => x)),
    "_version_": version == null ? null : version,
    "rejectedUsr": rejectedUsr == null ? null : List<dynamic>.from(rejectedUsr.map((x) => x)),
  };
}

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
    this.wt,
  });

  String q;
  String wt;

  factory Params.fromJson(Map<String, dynamic> json) => Params(
    q: json["q"] == null ? null : json["q"],
    wt: json["wt"] == null ? null : json["wt"],
  );

  Map<String, dynamic> toJson() => {
    "q": q == null ? null : q,
    "wt": wt == null ? null : wt,
  };
}
