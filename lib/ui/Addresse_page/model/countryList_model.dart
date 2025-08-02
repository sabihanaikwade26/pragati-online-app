// To parse this JSON data, do
//
//     final countryListModel = countryListModelFromJson(jsonString);

import 'dart:convert';

CountryListModel countryListModelFromJson(str) => CountryListModel.fromJson(json.decode(str));

String countryListModelToJson(CountryListModel data) => json.encode(data.toJson());

class CountryListModel {
  CountryListModel({
    this.success,
    this.message,
    this.countries,
  });

  int success;
  String message;
  Map<String, String> countries;

  factory CountryListModel.fromJson(Map<String, dynamic> json) => CountryListModel(
    success: json["success"] == null ? null : json["success"],
    message: json["message"] == null ? null : json["message"],
    countries: json["countries"] == null ? null : Map.from(json["countries"]).map((k, v) => MapEntry<String, String>(k, v)),
  );

  Map<String, dynamic> toJson() => {
    "success": success == null ? null : success,
    "message": message == null ? null : message,
    "countries": countries == null ? null : Map.from(countries).map((k, v) => MapEntry<String, dynamic>(k, v)),
  };
}
