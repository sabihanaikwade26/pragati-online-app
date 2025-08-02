import 'dart:convert';

MyOrdersDetailModel myOrderDetailsModelFromJson(str) =>
    MyOrdersDetailModel.fromJson(json.decode(str));

String myOrderDetailsModelToJson(MyOrdersDetailModel data) =>
    json.encode(data.toJson());

class MyOrdersDetailModel {
  String statusmsg;
  Result result;

  MyOrdersDetailModel({this.statusmsg, this.result});

  MyOrdersDetailModel.fromJson(Map<String, dynamic> json) {
    try {
      statusmsg = json['statusmsg'];
      result =
          json['Result'] != null ? new Result.fromJson(json['Result']) : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['statusmsg'] = this.statusmsg;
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
  List<Orders> orders;

  Result({this.orders});

  Result.fromJson(Map<String, dynamic> json) {
    try {
      if (json['Orders'] != null) {
        orders = new List<Orders>();
        json['Orders'].forEach((v) {
          orders.add(new Orders.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.orders != null) {
        data['Orders'] = this.orders.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }
    return data;
  }
}

class Orders {
  String id;
  String orderId;
  String txnId;
  String txnDate;
  String amount;
  String status;
  String appliedCoupon;
  int ucash;
  int couponAmt;
  List<BookInfo> bookInfo;

  Orders(
      {this.id,
      this.orderId,
      this.txnId,
      this.txnDate,
      this.amount,
      this.status,
      this.appliedCoupon,
      this.ucash,
      this.couponAmt,
      this.bookInfo});

  Orders.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      orderId = json['order_id'];
      txnId = json['txn_id'];
      txnDate = json['txn_date'];
      amount = json['amount'];
      status = json['status'];
      appliedCoupon = json['appliedCoupon'];
      ucash = json['ucash'];
      couponAmt = json['coupon_amt'];
      if (json['bookInfo'] != null) {
        bookInfo = new List<BookInfo>();
        json['bookInfo'].forEach((v) {
          bookInfo.add(new BookInfo.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['order_id'] = this.orderId;
      data['txn_id'] = this.txnId;
      data['txn_date'] = this.txnDate;
      data['amount'] = this.amount;
      data['status'] = this.status;
      data['appliedCoupon'] = this.appliedCoupon;
      data['ucash'] = this.ucash;
      data['coupon_amt'] = this.couponAmt;
      if (this.bookInfo != null) {
        data['bookInfo'] = this.bookInfo.map((v) => v.toJson()).toList();

      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class BookInfo {
  String bookId;
  String bookName;
  String bookPath;

  BookInfo({this.bookId, this.bookName, this.bookPath});

  BookInfo.fromJson(Map<String, dynamic> json) {
    try {
      bookId = json['bookId'];
      bookName = json['bookName'];
      bookPath = json['bookPath'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['bookId'] = this.bookId;
      data['bookName'] = this.bookName;
      data['bookPath'] = this.bookPath;
    } catch (e) {
      print(e);
    }
    return data;
  }
}
