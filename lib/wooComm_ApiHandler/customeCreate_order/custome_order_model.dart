// To parse this JSON data, do
//
//     final wooCreateOrderModel = wooCreateOrderModelFromJson(jsonString);

import 'dart:convert';

WooCreateOrderModel wooCreateOrderModelFromJson(str) => WooCreateOrderModel.fromJson(json.decode(str));

String wooCreateOrderModelToJson(WooCreateOrderModel data) => json.encode(data.toJson());

class WooCreateOrderModel {
  WooCreateOrderModel({
    this.success,
    this.message,
    this.data,
  });

  int success;
  String message;
  Data data;

  factory WooCreateOrderModel.fromJson(Map<String, dynamic> json) => WooCreateOrderModel(
    success: json["success"],
    message: json["message"],
    data: Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class Data {
  Data({
    this.type,
    this.orderId,
    this.amount,
    this.currency,
    this.razorpayOrderId,
  });

  String type;
  int orderId;
  var amount;
  String currency;
  String razorpayOrderId;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    type: json["type"],
    orderId: json["order_id"],
    amount: json["amount"],
    currency: json["currency"],
    razorpayOrderId: json["razorpay_order_id"],
  );

  Map<String, dynamic> toJson() => {
    "type": type,
    "order_id": orderId,
    "amount": amount,
    "currency": currency,
    "razorpay_order_id": razorpayOrderId,
  };
}
