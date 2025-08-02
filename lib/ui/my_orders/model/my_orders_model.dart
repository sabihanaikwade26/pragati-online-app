import 'dart:convert';

MyOrdersModel myOrdersModelFromJson(str) =>
    MyOrdersModel.fromJson(json.decode(str));

String myOrdersModelToJson(MyOrdersModel data) => json.encode(data.toJson());

class MyOrdersModel {
  MyOrdersModel({
    this.statusmsg,
    this.result,
  });

  String statusmsg;
  Result result;

  factory MyOrdersModel.fromJson(Map<String, dynamic> json) => MyOrdersModel(
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
        result: json["Result"] == null ? null : Result.fromJson(json["Result"]),
      );

  Map<String, dynamic> toJson() => {
        "statusmsg": statusmsg == null ? null : statusmsg,
        "Result": result == null ? null : result.toJson(),
      };
}

class Result {
  Result({
    this.orders,
  });

  List<Order> orders;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        orders: json["Orders"] == null
            ? null
            : List<Order>.from(json["Orders"].map((x) => Order.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "Orders": orders == null
            ? null
            : List<dynamic>.from(orders.map((x) => x.toJson())),
      };
}

class Order {
  Order({
    this.id,
    this.orderId,
    this.txnId,
    this.txnDate,
    this.amount,
    this.status,
    this.statusText,
    this.qty,
  });

  String id;
  String orderId;
  String txnId;
  DateTime txnDate;
  String amount;
  Status status;
  String statusText;
  String qty;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json["id"] == null ? null : json["id"],
        orderId: json["order_id"] == null ? null : json["order_id"],
        txnId: json["txn_id"] == null ? null : json["txn_id"],
        txnDate:
            json["txn_date"] == null ? null : DateTime.parse(json["txn_date"]),
        amount: json["amount"] == null ? null : json["amount"],
        statusText: json["status"] == null ? null : json["status"],
        status:
            json["status"] == null ? null : statusValues.map[json["status"]],
        qty: json["qty"] == null ? null : json["qty"],
      );

  Map<String, dynamic> toJson() => {
        "id": id == null ? null : id,
        "order_id": orderId == null ? null : orderId,
        "txn_id": txnId == null ? null : txnId,
        "txn_date": txnDate == null ? null : txnDate.toIso8601String(),
        "amount": amount == null ? null : amount,
        "status": statusText == null ? null : statusText,
        "status": status == null ? null : statusValues.reverse[status],
        "qty": qty == null ? null : qty,
      };
}

enum Status { SUCCESS, FAILURE }

final statusValues =
    EnumValues({"Failure": Status.FAILURE, "Success": Status.SUCCESS});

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
