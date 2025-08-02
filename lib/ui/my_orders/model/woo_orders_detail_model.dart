// To parse this JSON data, do
//
//     final getCustomerOrderModel = getCustomerOrderModelFromJson(jsonString);

import 'dart:convert';

List<GetCustomerOrderModel> getCustomerOrderModelFromJson(str) => List<GetCustomerOrderModel>.from(json.decode(str).map((x) => GetCustomerOrderModel.fromJson(x)));

String getCustomerOrderModelToJson(List<GetCustomerOrderModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GetCustomerOrderModel {
  GetCustomerOrderModel({
    this.id,
    this.parentId,
    this.status,
    this.currency,
    this.version,
    this.pricesIncludeTax,
    this.dateCreated,
    this.dateModified,
    this.discountTotal,
    this.discountTax,
    this.shippingTotal,
    this.shippingTax,
    this.cartTax,
    this.total,
    this.totalTax,
    this.customerId,
    this.orderKey,
    this.billing,
    this.shipping,
    this.paymentMethod,
    this.paymentMethodTitle,
    this.transactionId,
    this.customerIpAddress,
    this.customerUserAgent,
    this.createdVia,
    this.customerNote,
    this.dateCompleted,
    this.datePaid,
    this.cartHash,
    this.number,
    this.metaData,
    this.lineItems,
    this.taxLines,
    this.shippingLines,
    this.feeLines,
    this.couponLines,
    this.refunds,
    this.paymentUrl,
    this.dateCreatedGmt,
    this.dateModifiedGmt,
    this.dateCompletedGmt,
    this.datePaidGmt,
    this.currencySymbol,
    this.links,
  });

  int id;
  int parentId;
  Status status;
  Currency currency;
  Version version;
  bool pricesIncludeTax;
  DateTime dateCreated;
  DateTime dateModified;
  String discountTotal;
  String discountTax;
  String shippingTotal;
  String shippingTax;
  String cartTax;
  String total;
  String totalTax;
  int customerId;
  String orderKey;
  Ing billing;
  Ing shipping;
  PaymentMethod paymentMethod;
  PaymentMethodTitle paymentMethodTitle;
  String transactionId;
  CustomerIpAddress customerIpAddress;
  String customerUserAgent;
  CreatedVia createdVia;
  String customerNote;
  dynamic dateCompleted;
  dynamic datePaid;
  CartHash cartHash;
  String number;
  List<GetCustomerOrderModelMetaDatum> metaData;
  List<LineItem> lineItems;
  List<dynamic> taxLines;
  List<ShippingLine> shippingLines;
  List<FeeLine> feeLines;
  List<CouponLine> couponLines;
  List<dynamic> refunds;
  String paymentUrl;
  DateTime dateCreatedGmt;
  DateTime dateModifiedGmt;
  dynamic dateCompletedGmt;
  dynamic datePaidGmt;
  CurrencySymbol currencySymbol;
  Links links;

  factory GetCustomerOrderModel.fromJson(Map<String, dynamic> json) => GetCustomerOrderModel(
    id: json["id"],
    parentId: json["parent_id"],
    status: statusValues.map[json["status"]],
    currency: currencyValues.map[json["currency"]],
    version: versionValues.map[json["version"]],
    pricesIncludeTax: json["prices_include_tax"],
    dateCreated: DateTime.parse(json["date_created"]),
    dateModified: DateTime.parse(json["date_modified"]),
    discountTotal: json["discount_total"],
    discountTax: json["discount_tax"],
    shippingTotal: json["shipping_total"],
    shippingTax: json["shipping_tax"],
    cartTax: json["cart_tax"],
    total: json["total"],
    totalTax: json["total_tax"],
    customerId: json["customer_id"],
    orderKey: json["order_key"],
    billing: Ing.fromJson(json["billing"]),
    shipping: Ing.fromJson(json["shipping"]),
    paymentMethod: paymentMethodValues.map[json["payment_method"]],
    paymentMethodTitle: paymentMethodTitleValues.map[json["payment_method_title"]],
    transactionId: json["transaction_id"],
    customerIpAddress: customerIpAddressValues.map[json["customer_ip_address"]],
    customerUserAgent: json["customer_user_agent"],
    createdVia: createdViaValues.map[json["created_via"]],
    customerNote: json["customer_note"],
    dateCompleted: json["date_completed"],
    datePaid: json["date_paid"],
    cartHash: cartHashValues.map[json["cart_hash"]],
    number: json["number"],
    metaData: List<GetCustomerOrderModelMetaDatum>.from(json["meta_data"].map((x) => GetCustomerOrderModelMetaDatum.fromJson(x))),
    lineItems: List<LineItem>.from(json["line_items"].map((x) => LineItem.fromJson(x))),
    taxLines: List<dynamic>.from(json["tax_lines"].map((x) => x)),
    shippingLines: List<ShippingLine>.from(json["shipping_lines"].map((x) => ShippingLine.fromJson(x))),
    feeLines: List<FeeLine>.from(json["fee_lines"].map((x) => FeeLine.fromJson(x))),
    couponLines: List<CouponLine>.from(json["coupon_lines"].map((x) => CouponLine.fromJson(x))),
    refunds: List<dynamic>.from(json["refunds"].map((x) => x)),
    paymentUrl: json["payment_url"],
    dateCreatedGmt: DateTime.parse(json["date_created_gmt"]),
    dateModifiedGmt: DateTime.parse(json["date_modified_gmt"]),
    dateCompletedGmt: json["date_completed_gmt"],
    datePaidGmt: json["date_paid_gmt"],
    currencySymbol: currencySymbolValues.map[json["currency_symbol"]],
    links: Links.fromJson(json["_links"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "parent_id": parentId,
    "status": statusValues.reverse[status],
    "currency": currencyValues.reverse[currency],
    "version": versionValues.reverse[version],
    "prices_include_tax": pricesIncludeTax,
    "date_created": dateCreated.toIso8601String(),
    "date_modified": dateModified.toIso8601String(),
    "discount_total": discountTotal,
    "discount_tax": discountTax,
    "shipping_total": shippingTotal,
    "shipping_tax": shippingTax,
    "cart_tax": cartTax,
    "total": total,
    "total_tax": totalTax,
    "customer_id": customerId,
    "order_key": orderKey,
    "billing": billing.toJson(),
    "shipping": shipping.toJson(),
    "payment_method": paymentMethodValues.reverse[paymentMethod],
    "payment_method_title": paymentMethodTitleValues.reverse[paymentMethodTitle],
    "transaction_id": transactionId,
    "customer_ip_address": customerIpAddressValues.reverse[customerIpAddress],
    "customer_user_agent": customerUserAgent,
    "created_via": createdViaValues.reverse[createdVia],
    "customer_note": customerNote,
    "date_completed": dateCompleted,
    "date_paid": datePaid,
    "cart_hash": cartHashValues.reverse[cartHash],
    "number": number,
    "meta_data": List<dynamic>.from(metaData.map((x) => x.toJson())),
    "line_items": List<dynamic>.from(lineItems.map((x) => x.toJson())),
    "tax_lines": List<dynamic>.from(taxLines.map((x) => x)),
    "shipping_lines": List<dynamic>.from(shippingLines.map((x) => x.toJson())),
    "fee_lines": List<dynamic>.from(feeLines.map((x) => x.toJson())),
    "coupon_lines": List<dynamic>.from(couponLines.map((x) => x.toJson())),
    "refunds": List<dynamic>.from(refunds.map((x) => x)),
    "payment_url": paymentUrl,
    "date_created_gmt": dateCreatedGmt.toIso8601String(),
    "date_modified_gmt": dateModifiedGmt.toIso8601String(),
    "date_completed_gmt": dateCompletedGmt,
    "date_paid_gmt": datePaidGmt,
    "currency_symbol": currencySymbolValues.reverse[currencySymbol],
    "_links": links.toJson(),
  };
}

class Ing {
  Ing({
    this.firstName,
    this.lastName,
    this.company,
    this.address1,
    this.address2,
    this.city,
    this.state,
    this.postcode,
    this.country,
    this.email,
    this.phone,
  });

  FirstName firstName;
  LastName lastName;
  String company;
  Address1 address1;
  Address2 address2;
  City city;
  State state;
  String postcode;
  Country country;
  Email email;
  Phone phone;

  factory Ing.fromJson(Map<String, dynamic> json) => Ing(
    firstName: firstNameValues.map[json["first_name"]],
    lastName: lastNameValues.map[json["last_name"]],
    company: json["company"],
    address1: address1Values.map[json["address_1"]],
    address2: address2Values.map[json["address_2"]],
    city: cityValues.map[json["city"]],
    state: stateValues.map[json["state"]],
    postcode: json["postcode"],
    country: countryValues.map[json["country"]],
    email: json["email"] == null ? null : emailValues.map[json["email"]],
    phone: phoneValues.map[json["phone"]],
  );

  Map<String, dynamic> toJson() => {
    "first_name": firstNameValues.reverse[firstName],
    "last_name": lastNameValues.reverse[lastName],
    "company": company,
    "address_1": address1Values.reverse[address1],
    "address_2": address2Values.reverse[address2],
    "city": cityValues.reverse[city],
    "state": stateValues.reverse[state],
    "postcode": postcode,
    "country": countryValues.reverse[country],
    "email": email == null ? null : emailValues.reverse[email],
    "phone": phoneValues.reverse[phone],
  };
}

enum Address1 { THE_100_LAKEVIEW_ESTATE, EMPTY }

final address1Values = EnumValues({
  "": Address1.EMPTY,
  "100, Lakeview Estate": Address1.THE_100_LAKEVIEW_ESTATE
});

enum Address2 { KUNDRATHUR_MAIN_RD_PORUR, EMPTY }

final address2Values = EnumValues({
  "": Address2.EMPTY,
  "Kundrathur Main Rd, Porur": Address2.KUNDRATHUR_MAIN_RD_PORUR
});

enum City { CHENNAI, EMPTY }

final cityValues = EnumValues({
  "Chennai": City.CHENNAI,
  "": City.EMPTY
});

enum Country { IN, EMPTY }

final countryValues = EnumValues({
  "": Country.EMPTY,
  "IN": Country.IN
});

enum Email { ANANTH_M_ULEKTZ_IN }

final emailValues = EnumValues({
  "ananth.m@ulektz.in": Email.ANANTH_M_ULEKTZ_IN
});

enum FirstName { ANANTH, EMPTY }

final firstNameValues = EnumValues({
  "Ananth": FirstName.ANANTH,
  "": FirstName.EMPTY
});

enum LastName { M, EMPTY }

final lastNameValues = EnumValues({
  "": LastName.EMPTY,
  "M": LastName.M
});

enum Phone { THE_9629395993, EMPTY }

final phoneValues = EnumValues({
  "": Phone.EMPTY,
  "9629395993": Phone.THE_9629395993
});

enum State { TN, EMPTY }

final stateValues = EnumValues({
  "": State.EMPTY,
  "TN": State.TN
});

enum CartHash { BB5_B993_B113_F9_B8_F2_A6_EC26_D2_E121823, C65_E3_A5_AF4_C7_EF7_C1_B2_A4784_C8_D07431, F558_D445671340_B66_DD1_E97_F7_D3_F06_C3 }

final cartHashValues = EnumValues({
  "bb5b993b113f9b8f2a6ec26d2e121823": CartHash.BB5_B993_B113_F9_B8_F2_A6_EC26_D2_E121823,
  "c65e3a5af4c7ef7c1b2a4784c8d07431": CartHash.C65_E3_A5_AF4_C7_EF7_C1_B2_A4784_C8_D07431,
  "f558d445671340b66dd1e97f7d3f06c3": CartHash.F558_D445671340_B66_DD1_E97_F7_D3_F06_C3
});

class CouponLine {
  CouponLine({
    this.id,
    this.code,
    this.discount,
    this.discountTax,
    this.metaData,
  });

  int id;
  String code;
  String discount;
  String discountTax;
  List<CouponLineMetaDatum> metaData;

  factory CouponLine.fromJson(Map<String, dynamic> json) => CouponLine(
    id: json["id"],
    code: json["code"],
    discount: json["discount"],
    discountTax: json["discount_tax"],
    metaData: List<CouponLineMetaDatum>.from(json["meta_data"].map((x) => CouponLineMetaDatum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "discount": discount,
    "discount_tax": discountTax,
    "meta_data": List<dynamic>.from(metaData.map((x) => x.toJson())),
  };
}

class CouponLineMetaDatum {
  CouponLineMetaDatum({
    this.id,
    this.key,
    this.value,
    this.displayKey,
    this.displayValue,
  });

  int id;
  String key;
  DisplayValueClass value;
  String displayKey;
  DisplayValueClass displayValue;

  factory CouponLineMetaDatum.fromJson(Map<String, dynamic> json) => CouponLineMetaDatum(
    id: json["id"],
    key: json["key"],
    value: DisplayValueClass.fromJson(json["value"]),
    displayKey: json["display_key"],
    displayValue: DisplayValueClass.fromJson(json["display_value"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value.toJson(),
    "display_key": displayKey,
    "display_value": displayValue.toJson(),
  };
}

class DisplayValueClass {
  DisplayValueClass({
    this.id,
    this.code,
    this.amount,
    this.status,
    this.dateCreated,
    this.dateModified,
    this.dateExpires,
    this.discountType,
    this.description,
    this.usageCount,
    this.individualUse,
    this.productIds,
    this.excludedProductIds,
    this.usageLimit,
    this.usageLimitPerUser,
    this.limitUsageToXItems,
    this.freeShipping,
    this.productCategories,
    this.excludedProductCategories,
    this.excludeSaleItems,
    this.minimumAmount,
    this.maximumAmount,
    this.emailRestrictions,
    this.virtual,
    this.metaData,
  });

  int id;
  String code;
  String amount;
  String status;
  Date dateCreated;
  Date dateModified;
  Date dateExpires;
  String discountType;
  String description;
  int usageCount;
  bool individualUse;
  List<dynamic> productIds;
  List<dynamic> excludedProductIds;
  int usageLimit;
  int usageLimitPerUser;
  dynamic limitUsageToXItems;
  bool freeShipping;
  List<dynamic> productCategories;
  List<dynamic> excludedProductCategories;
  bool excludeSaleItems;
  String minimumAmount;
  String maximumAmount;
  List<dynamic> emailRestrictions;
  bool virtual;
  List<DisplayValueMetaDatum> metaData;

  factory DisplayValueClass.fromJson(Map<String, dynamic> json) => DisplayValueClass(
    id: json["id"],
    code: json["code"],
    amount: json["amount"],
    status: json["status"],
    dateCreated: Date.fromJson(json["date_created"]),
    dateModified: Date.fromJson(json["date_modified"]),
    dateExpires: Date.fromJson(json["date_expires"]),
    discountType: json["discount_type"],
    description: json["description"],
    usageCount: json["usage_count"],
    individualUse: json["individual_use"],
    productIds: List<dynamic>.from(json["product_ids"].map((x) => x)),
    excludedProductIds: List<dynamic>.from(json["excluded_product_ids"].map((x) => x)),
    usageLimit: json["usage_limit"],
    usageLimitPerUser: json["usage_limit_per_user"],
    limitUsageToXItems: json["limit_usage_to_x_items"],
    freeShipping: json["free_shipping"],
    productCategories: List<dynamic>.from(json["product_categories"].map((x) => x)),
    excludedProductCategories: List<dynamic>.from(json["excluded_product_categories"].map((x) => x)),
    excludeSaleItems: json["exclude_sale_items"],
    minimumAmount: json["minimum_amount"],
    maximumAmount: json["maximum_amount"],
    emailRestrictions: List<dynamic>.from(json["email_restrictions"].map((x) => x)),
    virtual: json["virtual"],
    metaData: List<DisplayValueMetaDatum>.from(json["meta_data"].map((x) => DisplayValueMetaDatum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "amount": amount,
    "status": status,
    "date_created": dateCreated.toJson(),
    "date_modified": dateModified.toJson(),
    "date_expires": dateExpires.toJson(),
    "discount_type": discountType,
    "description": description,
    "usage_count": usageCount,
    "individual_use": individualUse,
    "product_ids": List<dynamic>.from(productIds.map((x) => x)),
    "excluded_product_ids": List<dynamic>.from(excludedProductIds.map((x) => x)),
    "usage_limit": usageLimit,
    "usage_limit_per_user": usageLimitPerUser,
    "limit_usage_to_x_items": limitUsageToXItems,
    "free_shipping": freeShipping,
    "product_categories": List<dynamic>.from(productCategories.map((x) => x)),
    "excluded_product_categories": List<dynamic>.from(excludedProductCategories.map((x) => x)),
    "exclude_sale_items": excludeSaleItems,
    "minimum_amount": minimumAmount,
    "maximum_amount": maximumAmount,
    "email_restrictions": List<dynamic>.from(emailRestrictions.map((x) => x)),
    "virtual": virtual,
    "meta_data": List<dynamic>.from(metaData.map((x) => x.toJson())),
  };
}

class Date {
  Date({
    this.date,
    this.timezoneType,
    this.timezone,
  });

  DateTime date;
  int timezoneType;
  String timezone;

  factory Date.fromJson(Map<String, dynamic> json) => Date(
    date: DateTime.parse(json["date"]),
    timezoneType: json["timezone_type"],
    timezone: json["timezone"],
  );

  Map<String, dynamic> toJson() => {
    "date": date.toIso8601String(),
    "timezone_type": timezoneType,
    "timezone": timezone,
  };
}

class DisplayValueMetaDatum {
  DisplayValueMetaDatum({
    this.id,
    this.key,
    this.value,
  });

  int id;
  String key;
  dynamic value;

  factory DisplayValueMetaDatum.fromJson(Map<String, dynamic> json) => DisplayValueMetaDatum(
    id: json["id"],
    key: json["key"],
    value: json["value"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value,
  };
}

enum PaymentMethod { RAZORPAY, COD }

final paymentMethodValues = EnumValues({
  "cod": PaymentMethod.COD,
  "razorpay": PaymentMethod.RAZORPAY
});

enum ValueEnum { EMPTY, NO, YES }

final valueEnumValues = EnumValues({
  "": ValueEnum.EMPTY,
  "no": ValueEnum.NO,
  "yes": ValueEnum.YES
});

enum CreatedVia { CHECKOUT }

final createdViaValues = EnumValues({
  "checkout": CreatedVia.CHECKOUT
});

enum Currency { INR }

final currencyValues = EnumValues({
  "INR": Currency.INR
});

enum CurrencySymbol { EMPTY }

final currencySymbolValues = EnumValues({
  "₹": CurrencySymbol.EMPTY
});

enum CustomerIpAddress { THE_492071834 }

final customerIpAddressValues = EnumValues({
  "49.207.183.4": CustomerIpAddress.THE_492071834
});

class FeeLine {
  FeeLine({
    this.id,
    this.name,
    this.taxClass,
    this.taxStatus,
    this.amount,
    this.total,
    this.totalTax,
    this.taxes,
    this.metaData,
  });

  int id;
  String name;
  String taxClass;
  String taxStatus;
  String amount;
  String total;
  String totalTax;
  List<dynamic> taxes;
  List<dynamic> metaData;

  factory FeeLine.fromJson(Map<String, dynamic> json) => FeeLine(
    id: json["id"],
    name: json["name"],
    taxClass: json["tax_class"],
    taxStatus: json["tax_status"],
    amount: json["amount"],
    total: json["total"],
    totalTax: json["total_tax"],
    taxes: List<dynamic>.from(json["taxes"].map((x) => x)),
    metaData: List<dynamic>.from(json["meta_data"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "tax_class": taxClass,
    "tax_status": taxStatus,
    "amount": amount,
    "total": total,
    "total_tax": totalTax,
    "taxes": List<dynamic>.from(taxes.map((x) => x)),
    "meta_data": List<dynamic>.from(metaData.map((x) => x)),
  };
}

class LineItem {
  LineItem({
    this.id,
    this.name,
    this.productId,
    this.variationId,
    this.quantity,
    this.taxClass,
    this.subtotal,
    this.subtotalTax,
    this.total,
    this.totalTax,
    this.taxes,
    this.metaData,
    this.sku,
    this.price,
    this.parentName,
  });

  int id;
  String name;
  int productId;
  int variationId;
  int quantity;
  String taxClass;
  String subtotal;
  String subtotalTax;
  String total;
  String totalTax;
  List<dynamic> taxes;
  List<LineItemMetaDatum> metaData;
  String sku;
  double price;
  dynamic parentName;

  factory LineItem.fromJson(Map<String, dynamic> json) => LineItem(
    id: json["id"],
    name: json["name"],
    productId: json["product_id"],
    variationId: json["variation_id"],
    quantity: json["quantity"],
    taxClass: json["tax_class"],
    subtotal: json["subtotal"],
    subtotalTax: json["subtotal_tax"],
    total: json["total"],
    totalTax: json["total_tax"],
    taxes: List<dynamic>.from(json["taxes"].map((x) => x)),
    metaData: List<LineItemMetaDatum>.from(json["meta_data"].map((x) => LineItemMetaDatum.fromJson(x))),
    sku: json["sku"],
    price: json["price"].toDouble(),
    parentName: json["parent_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "product_id": productId,
    "variation_id": variationId,
    "quantity": quantity,
    "tax_class": taxClass,
    "subtotal": subtotal,
    "subtotal_tax": subtotalTax,
    "total": total,
    "total_tax": totalTax,
    "taxes": List<dynamic>.from(taxes.map((x) => x)),
    "meta_data": List<dynamic>.from(metaData.map((x) => x.toJson())),
    "sku": sku,
    "price": price,
    "parent_name": parentName,
  };
}

class LineItemMetaDatum {
  LineItemMetaDatum({
    this.id,
    this.key,
    this.value,
    this.displayKey,
    this.displayValue,
  });

  int id;
  String key;
  String value;
  String displayKey;
  String displayValue;

  factory LineItemMetaDatum.fromJson(Map<String, dynamic> json) => LineItemMetaDatum(
    id: json["id"],
    key: json["key"],
    value: json["value"],
    displayKey: json["display_key"],
    displayValue: json["display_value"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value,
    "display_key": displayKey,
    "display_value": displayValue,
  };
}

class Links {
  Links({
    this.self,
    this.collection,
    this.customer,
  });

  List<Collection> self;
  List<Collection> collection;
  List<Collection> customer;

  factory Links.fromJson(Map<String, dynamic> json) => Links(
    self: List<Collection>.from(json["self"].map((x) => Collection.fromJson(x))),
    collection: List<Collection>.from(json["collection"].map((x) => Collection.fromJson(x))),
    customer: List<Collection>.from(json["customer"].map((x) => Collection.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "self": List<dynamic>.from(self.map((x) => x.toJson())),
    "collection": List<dynamic>.from(collection.map((x) => x.toJson())),
    "customer": List<dynamic>.from(customer.map((x) => x.toJson())),
  };
}

class Collection {
  Collection({
    this.href,
  });

  String href;

  factory Collection.fromJson(Map<String, dynamic> json) => Collection(
    href: json["href"],
  );

  Map<String, dynamic> toJson() => {
    "href": href,
  };
}

class GetCustomerOrderModelMetaDatum {
  GetCustomerOrderModelMetaDatum({
    this.id,
    this.key,
    this.value,
  });

  int id;
  String key;
  String value;

  factory GetCustomerOrderModelMetaDatum.fromJson(Map<String, dynamic> json) => GetCustomerOrderModelMetaDatum(
    id: json["id"],
    key: json["key"],
    value: json["value"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "key": key,
    "value": value,
  };
}

enum PaymentMethodTitle { CREDIT_CARD_DEBIT_CARD_NET_BANKING_UPI_MOBILE_WALLETS, CASH_ON_DELIVERY_COD }

final paymentMethodTitleValues = EnumValues({
  "Cash on Delivery (COD)": PaymentMethodTitle.CASH_ON_DELIVERY_COD,
  "Credit Card/Debit Card/NetBanking/UPI/Mobile Wallets": PaymentMethodTitle.CREDIT_CARD_DEBIT_CARD_NET_BANKING_UPI_MOBILE_WALLETS
});

class ShippingLine {
  ShippingLine({
    this.id,
    this.methodTitle,
    this.methodId,
    this.instanceId,
    this.total,
    this.totalTax,
    this.taxes,
    this.metaData,
  });

  int id;
  String methodTitle;
  String methodId;
  String instanceId;
  String total;
  String totalTax;
  List<dynamic> taxes;
  List<dynamic> metaData;

  factory ShippingLine.fromJson(Map<String, dynamic> json) => ShippingLine(
    id: json["id"],
    methodTitle: json["method_title"],
    methodId: json["method_id"],
    instanceId: json["instance_id"],
    total: json["total"],
    totalTax: json["total_tax"],
    taxes: List<dynamic>.from(json["taxes"].map((x) => x)),
    metaData: List<dynamic>.from(json["meta_data"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "method_title": methodTitle,
    "method_id": methodId,
    "instance_id": instanceId,
    "total": total,
    "total_tax": totalTax,
    "taxes": List<dynamic>.from(taxes.map((x) => x)),
    "meta_data": List<dynamic>.from(metaData.map((x) => x)),
  };
}

enum Status { PENDING, PROCESSING, CANCELLED }

final statusValues = EnumValues({
  "cancelled": Status.CANCELLED,
  "pending": Status.PENDING,
  "processing": Status.PROCESSING
});

enum Version { THE_651 }

final versionValues = EnumValues({
  "6.5.1": Version.THE_651
});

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
