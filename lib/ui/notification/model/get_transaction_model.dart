// To parse this JSON data, do
//
//     final walletTransaction = walletTransactionFromJson(jsonString);

import 'dart:convert';

WalletTransaction walletTransactionFromJson(str) => WalletTransaction.fromJson(json.decode(str));

String walletTransactionToJson(WalletTransaction data) => json.encode(data.toJson());

class WalletTransaction {
  WalletTransaction({
    this.output,
  });

  Output output;

  factory WalletTransaction.fromJson(Map<String, dynamic> json) => WalletTransaction(
    output: Output.fromJson(json["output"]),
  );

  Map<String, dynamic> toJson() => {
    "output": output.toJson(),
  };
}

class Output {
  Output({
    this.status,
    this.result,
  });

  String status;
  Result result;

  factory Output.fromJson(Map<String, dynamic> json) => Output(
    status: json["status"],
    result: Result.fromJson(json["Result"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "Result": result.toJson(),
  };
}

class Result {
  Result({
    this.uPointsTransactions,
    this.ucashTransactions,
  });

  List<UPointsTransaction> uPointsTransactions;
  List<dynamic> ucashTransactions;

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    uPointsTransactions: List<UPointsTransaction>.from(json["uPointsTransactions"].map((x) => UPointsTransaction.fromJson(x))),
    ucashTransactions: List<dynamic>.from(json["ucashTransactions"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "uPointsTransactions": List<dynamic>.from(uPointsTransactions.map((x) => x.toJson())),
    "ucashTransactions": List<dynamic>.from(ucashTransactions.map((x) => x)),
  };
}

class UPointsTransaction {
  UPointsTransaction({
    this.labelName,
    this.rewardType,
    this.points,
    this.date,
    this.sumPoints,
  });

  String labelName;
  String rewardType;
  String points;
  String date;
  int sumPoints;

  factory UPointsTransaction.fromJson(Map<String, dynamic> json) => UPointsTransaction(
    labelName: json["label_name"],
    rewardType: json["reward_type"],
    points: json["points"],
    date: (json["date"]),
    sumPoints: json["sumPoints"],
  );

  Map<String, dynamic> toJson() => {
    "label_name": labelNameValues.reverse[labelName],
    "reward_type": rewardTypeValues.reverse[rewardType],
    "points": points,
    "date": date,
    "sumPoints": sumPoints,
  };
}

enum LabelName { PER_DAY_ACTIVITY, CONNECTION, CONNECTION_REQUEST, PROFILE_VIEW, PROFILE_LIKE, PROFILE_SPECIALISATION, PROFILE_LOCATION, PROFILE_HEADLINE, CONTACT_DETAILS, PERSONAL_DETAILS }

final labelNameValues = EnumValues({
  "Connection": LabelName.CONNECTION,
  "Connection Request": LabelName.CONNECTION_REQUEST,
  "Contact Details": LabelName.CONTACT_DETAILS,
  "Personal Details": LabelName.PERSONAL_DETAILS,
  "Per day activity": LabelName.PER_DAY_ACTIVITY,
  "Profile Headline": LabelName.PROFILE_HEADLINE,
  "Profile Like": LabelName.PROFILE_LIKE,
  "Profile Location": LabelName.PROFILE_LOCATION,
  "Profile Specialisation": LabelName.PROFILE_SPECIALISATION,
  "Profile View": LabelName.PROFILE_VIEW
});

enum RewardType { PER_DAY_ACTIVITY, CONNECTION, CONNECTION_REQUEST, PROFILE_VIEW, PROFILE_LIKE, PROFILE_SPECIALISATION, PROFILE_LOCATION, PROFILE_HEADLINE, CONTACT_DETAILS, PERSONAL_DETAILS }

final rewardTypeValues = EnumValues({
  "connection": RewardType.CONNECTION,
  "connection_request": RewardType.CONNECTION_REQUEST,
  "contact_details": RewardType.CONTACT_DETAILS,
  "personal_details": RewardType.PERSONAL_DETAILS,
  "per_day_activity": RewardType.PER_DAY_ACTIVITY,
  "profile_headline": RewardType.PROFILE_HEADLINE,
  "profile_like": RewardType.PROFILE_LIKE,
  "profile_location": RewardType.PROFILE_LOCATION,
  "profile_specialisation": RewardType.PROFILE_SPECIALISATION,
  "profile_view": RewardType.PROFILE_VIEW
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
