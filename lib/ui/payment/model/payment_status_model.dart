import 'dart:convert';

PaymentStatusApiModel paymentStatusFromJson(str) =>
    PaymentStatusApiModel.fromJson(json.decode(str));

String paymentStatusToJson(PaymentStatusApiModel data) =>
    json.encode(data.toJson());

class PaymentStatusApiModel {
  PaymentStatusApiModel({
    this.statusmsg,
    this.output,
  });

  String statusmsg;
  Output output;

  factory PaymentStatusApiModel.fromJson(Map<String, dynamic> json) =>
      PaymentStatusApiModel(
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
        output: json["Output"] == null ? null : Output.fromJson(json["Output"]),
      );

  Map<String, dynamic> toJson() => {
        "statusmsg": statusmsg == null ? null : statusmsg,
        "Output": output == null ? null : output.toJson(),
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
  Result({this.Status, this.txn_id, this.ErrorMessage});

  String Status;
  String txn_id;
  String ErrorMessage;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        Status: json["Status"] == null ? null : json["Status"].toString(),
        txn_id: json["txn_id"] == null ? null : json["txn_id"].toString(),
        ErrorMessage: json["ErrorMessage"] == null
            ? null
            : json["ErrorMessage"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "Status": Status == null ? null : Status,
        "txn_id": txn_id == null ? null : txn_id,
        "ErrorMessage": ErrorMessage == null ? null : ErrorMessage,
      };
}
