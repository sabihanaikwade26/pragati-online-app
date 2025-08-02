import 'dart:convert';

CheckoutApiModel checkoutModelFromJson(str) =>
    CheckoutApiModel.fromJson(json.decode(str));

String myCartToJson(CheckoutApiModel data) => json.encode(data.toJson());

class CheckoutApiModel {
  CheckoutApiModel({
    this.statusmsg,
    this.output,
  });

  String statusmsg;
  Output output;

  factory CheckoutApiModel.fromJson(Map<String, dynamic> json) =>
      CheckoutApiModel(
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
        output: json["output"] == null ? null : Output.fromJson(json["output"]),
      );

  Map<String, dynamic> toJson() => {
        "statusmsg": statusmsg == null ? null : statusmsg,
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
  Result(
      {this.cartInfo,
      this.totalamt,
      this.totsellingamt,
      this.totalgst,
      this.netAmount,
      this.totWalletAmt,
      this.walletAppiledAmt,
      this.walletAmt});

  List<CartInfo> cartInfo;
  double totalamt;
  double totsellingamt;
  double totalgst;
  double netAmount;
  double totWalletAmt;
  double walletAppiledAmt;
  double walletAmt;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        cartInfo: json["CartInfo"] == null
            ? null
            : List<CartInfo>.from(
                json["CartInfo"].map((x) => CartInfo.fromJson(x))),
        totalamt: json["totalamt"] == null
            ? null
            : double.parse(json["totalamt"].toString()),
        totsellingamt: json["totsellingamt"] == null
            ? null
            : double.parse(json["totsellingamt"].toString()),
        totalgst: json["totalgst"] == null
            ? null
            : double.parse(json["totalgst"].toString()),
        netAmount: json["netAmount"] == null
            ? null
            : double.parse(json["netAmount"].toString()),
        totWalletAmt: json["totWalletAmt "] == null
            ? null
            : double.parse(json["totWalletAmt "].toString()),
        walletAppiledAmt: json["walletAppiledAmt"] == null
            ? null
            : double.parse(json["walletAppiledAmt"].toString()),
        walletAmt: json["walletAmt"] == null
            ? null
            : double.parse(json["walletAmt"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "CartInfo": cartInfo == null
            ? null
            : List<dynamic>.from(cartInfo.map((x) => x.toJson())),
        "totalamt": totalamt == null ? null : totalamt,
        "totsellingamt": totsellingamt == null ? null : totsellingamt,
        "totalgst": totalgst == null ? null : totalgst,
        "netAmount": netAmount == null ? null : netAmount,
        "totWalletAmt": totWalletAmt == null ? null : totWalletAmt,
        "walletAppiledAmt": walletAppiledAmt == null ? null : walletAppiledAmt,
        "walletAmt": walletAmt == null ? null : walletAmt,
      };
}

class CartInfo {
  CartInfo({
    this.type,
    this.id,
    this.name,
    this.imagePath,
    this.publishername,
    this.publisherId,
    this.originalPrice,
    this.sellingPrice,
    this.gstAmt,
    this.discountPrice,
    this.discountPercent,
    this.netPrice,
    this.fullprice,
    this.couponApplied,
    this.couponId,
    this.showCoupon,
    this.isLoadDeleteProcess = false,
    this.isLoadCouponCodeProcess = false,
  });

  String type;
  String id;
  String name;
  String imagePath;
  String publishername;
  String publisherId;
  double originalPrice;
  double sellingPrice;
  double gstAmt;
  double discountPrice;
  double discountPercent;
  double netPrice;
  String fullprice;
  String couponApplied;
  String couponId;
  bool showCoupon;
  bool isLoadDeleteProcess;
  bool isLoadCouponCodeProcess;

  factory CartInfo.fromJson(Map<String, dynamic> json) => CartInfo(
        type: json["type"] == null ? null : json["type"],
        id: json["id"] == null ? null : json["id"],
        name: json["name"] == null ? null : json["name"],
        imagePath: json["image_path"] == null ? null : json["image_path"],
        publishername:
            json["publishername"] == null ? null : json["publishername"],
        publisherId: json["publisher_id"] == null ? null : json["publisher_id"],
        originalPrice: json["originalPrice"] == null
            ? null
            : double.parse(json["originalPrice"].toString()),
        sellingPrice: json["sellingPrice"] == null
            ? null
            : double.parse(json["sellingPrice"].toString()),
        gstAmt: json["gstAmt"] == null
            ? null
            : double.parse(json["gstAmt"].toString()),
        discountPrice: json["discount_price"] == null
            ? null
            : double.parse(json["discount_price"].toString()),
        discountPercent: json["discount_percent"] == null
            ? null
            : double.parse(json["discount_percent"].toString()),
        netPrice: json["netPrice"] == null
            ? null
            : double.parse(json["netPrice"].toString()),
        fullprice: json["fullprice "] == null ? null : json["fullprice "],
        couponApplied:
            json["couponApplied"] == null ? null : json["couponApplied"],
        couponId: json["couponId"] == null ? null : json["couponId"],
        showCoupon: json["showCoupon"] == null ? null : json["showCoupon"],
      );

  Map<String, dynamic> toJson() => {
        "type": type == null ? null : type,
        "id": id == null ? null : id,
        "name": name == null ? null : name,
        "image_path": imagePath == null ? null : imagePath,
        "publishername": publishername == null ? null : publishername,
        "publisher_id": publisherId == null ? null : publisherId,
        "originalPrice": originalPrice == null ? null : originalPrice,
        "sellingPrice": sellingPrice == null ? null : sellingPrice,
        "gstAmt": gstAmt == null ? null : gstAmt,
        "discount_price": discountPrice == null ? null : discountPrice,
        "discount_percent": discountPercent == null ? null : discountPercent,
        "netPrice": netPrice == null ? null : netPrice,
        "couponApplied": couponApplied == null ? null : couponApplied,
        "couponId": couponId == null ? null : couponId,
        "fullprice": fullprice == null ? null : fullprice,
        "showCoupon": showCoupon == null ? null : showCoupon,
      };
}
