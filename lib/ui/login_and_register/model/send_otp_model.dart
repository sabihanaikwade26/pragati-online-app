// To parse this JSON data, do
//
//     final sendOtpModel = sendOtpModelFromJson(jsonString);

import 'dart:convert';

SendOtpModel sendOtpModelFromJson(str) => SendOtpModel.fromJson(json.decode(str));

String sendOtpModelToJson(SendOtpModel data) => json.encode(data.toJson());

class SendOtpModel {
  SendOtpModel({
    this.output,
  });

  Output output;

  factory SendOtpModel.fromJson(Map<String, dynamic> json) => SendOtpModel(
    output: json["output"] == null ? null : Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output == null ? null : output.toJson(),
  };
}

class Output {
  Output({
    this.result,
  });

  Result result;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    result: json["Result"] == null ? null : Result.fromJson(json["Result"]),
  );

  Map<String, dynamic> toJson() => {
    "Result": result == null ? null : result.toJson(),
  };
}

class Result {
  Result({
    this.status,
    this.errorMessage,
    this.otp,
  });

  String status;
  String errorMessage;
  String otp;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    status: json["status"] == null ? null : json["status"],
    errorMessage: json["ErrorMessage"] == null ? null : json["ErrorMessage"],
    otp: json["otp"] == null ? null : (json["otp"]).toString(),
  );

  Map<String, dynamic> toJson() => {
    "status": status == null ? null : status,
    "otp": otp == null ? null : otp,
  };
}
