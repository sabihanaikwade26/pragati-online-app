// To parse this JSON data, do
//
//     final paymentApiModel = paymentApiModelFromJson(jsonString);

import 'dart:convert';

PaymentApiModel paymentApiModelFromJson(str) =>
    PaymentApiModel.fromJson(json.decode(str));

String paymentApiModelToJson(PaymentApiModel data) =>
    json.encode(data.toJson());

class PaymentApiModel {
  PaymentApiModel({
    this.txnid,
    this.amount,
    this.firstname,
    this.email,
    this.phone,
    this.state,
    this.productinfo,
    this.postUrl,
    this.surl,
    this.furl,
    this.serviceProvider,
    this.output,
  });

  String txnid;
  var amount;
  String firstname;
  String email;
  String phone;
  String state;
  String productinfo;
  String postUrl;
  String surl;
  String furl;
  String serviceProvider;
  Output output;

  factory PaymentApiModel.fromJson(Map<String, dynamic> json) =>
      PaymentApiModel(
        txnid: json["txnid"] == null ? null : json["txnid"],
        amount: json["amount"] == null ? null : json["amount"],
        firstname: json["firstname"] == null ? null : json["firstname"],
        email: json["email"] == null ? null : json["email"],
        phone: json["phone"] == null ? null : json["phone"],
        state: json["state"] == null ? null : json["state"],
        productinfo: json["productinfo"] == null ? null : json["productinfo"],
        postUrl: json["post_url"] == null ? null : json["post_url"],
        surl: json["surl"] == null ? null : json["surl"],
        furl: json["furl"] == null ? null : json["furl"],
        serviceProvider:
            json["service_provider"] == null ? null : json["service_provider"],
        output:
            json['Output'] != null ? new Output.fromJson(json['Output']) : null,
      );

  Map<String, dynamic> toJson() => {
        "txnid": txnid == null ? null : txnid,
        "amount": amount == null ? null : amount,
        "firstname": firstname == null ? null : firstname,
        "email": email == null ? null : email,
        "phone": phone == null ? null : phone,
        "state": state == null ? null : state,
        "productinfo": productinfo == null ? null : productinfo,
        "post_url": postUrl == null ? null : postUrl,
        "surl": surl == null ? null : surl,
        "furl": furl == null ? null : furl,
        "service_provider": serviceProvider == null ? null : serviceProvider,
        "Output": output == null ? null : output,
      };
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
  String paymentStatus;
  String status;
  String errorMessage;

  Result({this.paymentStatus, this.status, this.errorMessage});

  Result.fromJson(Map<String, dynamic> json) {
    try {
      paymentStatus = json['PaymentStatus'];
      status = json['Status'];
      errorMessage = json['ErrorMessage'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['PaymentStatus'] = this.paymentStatus;
      data['Status'] = this.status;
      data['ErrorMessage'] = this.errorMessage;
      return data;
    } catch (e) {
      print(e);
    }
  }
}
