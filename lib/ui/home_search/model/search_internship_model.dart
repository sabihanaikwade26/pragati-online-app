// To parse this JSON data, do
//
//     final searchInternshipsModel = searchInternshipsModelFromJson(jsonString);

import 'dart:convert';

SearchInternshipsModel searchInternshipsModelFromJson(str) => SearchInternshipsModel.fromJson(json.decode(str));

String searchInternshipsModelToJson(SearchInternshipsModel data) => json.encode(data.toJson());

class SearchInternshipsModel {
  SearchInternshipsModel({
    this.version,
    this.query,
    this.location,
    this.paginationPayload,
    this.radius,
    this.dupefilter,
    this.highlight,
    this.totalResults,
    this.start,
    this.end,
    this.pageNumber,
    this.estimatedRevenue,
    this.results,
  });

  int version;
  String query;
  String location;
  String paginationPayload;
  int radius;
  bool dupefilter;
  bool highlight;
  int totalResults;
  int start;
  int end;
  int pageNumber;
  int estimatedRevenue;
  List<SearchInternship> results;

  factory SearchInternshipsModel.fromJson(Map<String, dynamic> json) => SearchInternshipsModel(
    version: json["version"] == null ? null : json["version"],
    query: json["query"] == null ? null : json["query"],
    location: json["location"] == null ? null : json["location"],
    paginationPayload: json["paginationPayload"] == null ? null : json["paginationPayload"],
    radius: json["radius"] == null ? null : json["radius"],
    dupefilter: json["dupefilter"] == null ? null : json["dupefilter"],
    highlight: json["highlight"] == null ? null : json["highlight"],
    totalResults: json["totalResults"] == null ? null : json["totalResults"],
    start: json["start"] == null ? null : json["start"],
    end: json["end"] == null ? null : json["end"],
    pageNumber: json["pageNumber"] == null ? null : json["pageNumber"],
    estimatedRevenue: json["estimatedRevenue"] == null ? null : json["estimatedRevenue"],
    results: json["results"] == null ? null : List<SearchInternship>.from(json["results"].map((x) => SearchInternship.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "version": version == null ? null : version,
    "query": query == null ? null : query,
    "location": location == null ? null : location,
    "paginationPayload": paginationPayload == null ? null : paginationPayload,
    "radius": radius == null ? null : radius,
    "dupefilter": dupefilter == null ? null : dupefilter,
    "highlight": highlight == null ? null : highlight,
    "totalResults": totalResults == null ? null : totalResults,
    "start": start == null ? null : start,
    "end": end == null ? null : end,
    "pageNumber": pageNumber == null ? null : pageNumber,
    "estimatedRevenue": estimatedRevenue == null ? null : estimatedRevenue,
    "results": results == null ? null : List<dynamic>.from(results.map((x) => x.toJson())),
  };
}

class SearchInternship {
  SearchInternship({
    this.jobtitle,
    this.company,
    this.city,
    this.state,
    this.country,
    this.language,
    this.formattedLocation,
    this.source,
    this.date,
    this.snippet,
    this.url,
    this.onmousedown,
    this.jobkey,
    this.sponsored,
    this.expired,
    this.indeedApply,
    this.formattedLocationFull,
    this.formattedRelativeTime,
    this.stations,
    this.refNum,
    this.advertiserId,
  });

  String jobtitle;
  String company;
  String city;
  String state;
  String country;
  String language;
  String formattedLocation;
  String source;
  String date;
  String snippet;
  String url;
  String onmousedown;
  String jobkey;
  bool sponsored;
  bool expired;
  bool indeedApply;
  String formattedLocationFull;
  String formattedRelativeTime;
  String stations;
  String refNum;
  int advertiserId;

  factory SearchInternship.fromJson(Map<String, dynamic> json) => SearchInternship(
    jobtitle: json["jobtitle"] == null ? null : json["jobtitle"],
    company: json["company"] == null ? null : json["company"],
    city: json["city"] == null ? null : json["city"],
    state: json["state"] == null ? null : json["state"],
    country: json["country"] == null ? null : json["country"],
    language: json["language"] == null ? null : json["language"],
    formattedLocation: json["formattedLocation"] == null ? null : json["formattedLocation"],
    source: json["source"] == null ? null : json["source"],
    date: json["date"] == null ? null : json["date"],
    snippet: json["snippet"] == null ? null : json["snippet"],
    url: json["url"] == null ? null : json["url"],
    onmousedown: json["onmousedown"] == null ? null : json["onmousedown"],
    jobkey: json["jobkey"] == null ? null : json["jobkey"],
    sponsored: json["sponsored"] == null ? null : json["sponsored"],
    expired: json["expired"] == null ? null : json["expired"],
    indeedApply: json["indeedApply"] == null ? null : json["indeedApply"],
    formattedLocationFull: json["formattedLocationFull"] == null ? null : json["formattedLocationFull"],
    formattedRelativeTime: json["formattedRelativeTime"] == null ? null : json["formattedRelativeTime"],
    stations: json["stations"] == null ? null : json["stations"],
    refNum: json["refNum"] == null ? null : json["refNum"],
    advertiserId: json["advertiserId"] == null ? null : json["advertiserId"],
  );

  Map<String, dynamic> toJson() => {
    "jobtitle": jobtitle == null ? null : jobtitle,
    "company": company == null ? null : company,
    "city": city == null ? null : cityValues.reverse[city],
    //"state": state == null ? null : stateValues.reverse[state],
    "country": country == null ? null : countryValues.reverse[country],
    "language": language == null ? null : languageValues.reverse[language],
    "formattedLocation": formattedLocation == null ? null : formattedLocation,
    "source": source == null ? null : source,
    "date": date == null ? null : date,
    "snippet": snippet == null ? null : snippet,
    "url": url == null ? null : url,
    "onmousedown": onmousedown == null ? null : onmousedownValues.reverse[onmousedown],
    "jobkey": jobkey == null ? null : jobkey,
    "sponsored": sponsored == null ? null : sponsored,
    "expired": expired == null ? null : expired,
    "indeedApply": indeedApply == null ? null : indeedApply,
    "formattedLocationFull": formattedLocationFull == null ? null : formattedLocationFull,
    "formattedRelativeTime": formattedRelativeTime == null ? null : formattedRelativeTime,
    "stations": stations == null ? null : stations,
    "refNum": refNum == null ? null : refNum,
    "advertiserId": advertiserId == null ? null : advertiserId,
  };
}

enum City { CHENNAI, EMPTY }

final cityValues = EnumValues({
  "Chennai": City.CHENNAI,
  "": City.EMPTY
});

enum Country { IN }

final countryValues = EnumValues({
  "IN": Country.IN
});

enum Language { EN }

final languageValues = EnumValues({
  "en": Language.EN
});

enum Onmousedown { INDEED_CLK_THIS_7008 }

final onmousedownValues = EnumValues({
  "indeed_clk(this,'7008');": Onmousedown.INDEED_CLK_THIS_7008
});

/*enum State { TN }

final stateValues = EnumValues({
  "TN": State.TN
});*/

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
