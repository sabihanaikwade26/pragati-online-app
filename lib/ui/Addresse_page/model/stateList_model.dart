// To parse this JSON data, do
//
//     final countryStateModel = countryStateModelFromJson(jsonString);

import 'dart:convert';

StateStateModel countryStateModelFromJson(str) => StateStateModel.fromJson(json.decode(str));

String countryStateModelToJson(StateStateModel data) => json.encode(data.toJson());

class StateStateModel {
  StateStateModel({
    this.success,
    this.message,
    this.countryCode,
    this.states,
  });

  int success;
  String message;
  String countryCode;
  Map<String, String> states;

  factory StateStateModel.fromJson(Map<String, dynamic> json) => StateStateModel(
    success: json["success"],
    message: json["message"],
    countryCode: json["countryCode"],
    states: json["states"] == null ? null : Map.from(json["states"]).map((k, v) => MapEntry<String, String>(k, v),),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "countryCode": countryCode,
    "states": states == null ? null : Map.from(states).map((k, v) => MapEntry<String, dynamic>(k, v)),
  };
}


