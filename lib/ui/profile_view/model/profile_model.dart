import 'dart:convert';

ProfileDetailModel profileDetailModelFromJson(str) =>
    ProfileDetailModel.fromJson(json.decode(str));

String profileDetailModelToJson(ProfileDetailModel data) =>
    json.encode(data.toJson());

class ProfileDetailModel {
  ProfileDetailModel({
    this.userInfo,
    this.languages,
    this.currencies,
    this.timezones,
    this.countries,
    this.statusmsg,
  });

  UserInfo userInfo;
  List<Language> languages;
  List<Currency> currencies;
  List<Timezone> timezones;
  List<Country> countries;
  String statusmsg;

  factory ProfileDetailModel.fromJson(Map<String, dynamic> json) =>
      ProfileDetailModel(
        userInfo: UserInfo.fromJson(json["userInfo"]),
        languages: List<Language>.from(
            json["languages"].map((x) => Language.fromJson(x))),
        currencies: List<Currency>.from(
            json["currencies"].map((x) => Currency.fromJson(x))),
        timezones: List<Timezone>.from(
            json["timezones"].map((x) => Timezone.fromJson(x))),
        countries: List<Country>.from(
            json["countries"].map((x) => Country.fromJson(x))),
        statusmsg: json["statusmsg"] == null ? null : json["statusmsg"],
      );

  Map<String, dynamic> toJson() => {
        "userInfo": userInfo.toJson(),
        "languages": List<dynamic>.from(languages.map((x) => x.toJson())),
        "currencies": List<dynamic>.from(currencies.map((x) => x.toJson())),
        "timezones": List<dynamic>.from(timezones.map((x) => x.toJson())),
        "countries": List<dynamic>.from(countries.map((x) => x.toJson())),
        "statusmsg": statusmsg == null ? null : statusmsg,
      };
}

class Country {
  Country({
    this.id,
    this.iso,
    this.name,
    this.iso3,
    this.numcode,
    this.phonecode,
  });

  String id;
  String iso;
  String name;
  String iso3;
  String numcode;
  String phonecode;

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        id: json["id"],
        iso: json["iso"],
        name: json["name"],
        iso3: json["iso3"],
        numcode: json["numcode"],
        phonecode: json["phonecode"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "iso": iso,
        "name": name,
        "iso3": iso3,
        "numcode": numcode,
        "phonecode": phonecode,
      };
}

class Currency {
  Currency({
    this.iso,
    this.name,
  });

  String iso;
  String name;

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        iso: json["iso"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "iso": iso,
        "name": name,
      };
}

class Language {
  Language({
    this.id,
    this.name,
  });

  int id;
  String name;

  factory Language.fromJson(Map<String, dynamic> json) => Language(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class Timezone {
  Timezone({
    this.id,
    this.name,
    this.timezone,
  });

  String id;
  String name;
  String timezone;

  factory Timezone.fromJson(Map<String, dynamic> json) => Timezone(
        id: json["id"],
        name: json["name"],
        timezone: json["timezone"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "timezone": timezone,
      };
}

class UserInfo {
  UserInfo({
    this.firstname,
    this.lastname,
    this.email,
    this.mobileNo,
    this.gender,
    this.password,
    this.profileImage,
    this.currency,
    this.timezone,
    this.country,
    this.language,
  });

  String firstname;
  String lastname;
  String email;
  String mobileNo;
  String gender;
  String password;
  String profileImage;
  dynamic currency;
  dynamic timezone;
  String country;
  String language;

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        firstname: json["firstname"] == null ? null : json["firstname"],
        lastname: json["lastname"] == null ? null : json["lastname"],
        email: json["email"] == null ? null : json["email"],
        mobileNo: json["mobile_no"] == null ? null : json["mobile_no"],
        gender: json["gender"] == null ? null : json["gender"],
        password: json["password"] == null ? null : json["password"],
        profileImage:
            json["profile_image"] == null ? null : json["profile_image"],
        currency: json["currency"] == null ? null : json["currency"],
        timezone: json["timezone"] == null ? null : json["timezone"],
        country: json["country"] == null ? null : json["country"],
        language: json["language"] == null ? null : json["language"],
      );

  Map<String, dynamic> toJson() => {
        "firstname": firstname == null ? null : firstname,
        "lastname": lastname == null ? null : lastname,
        "email": email == null ? null : email,
        "mobile_no": mobileNo == null ? null : mobileNo,
        "gender": gender == null ? null : gender,
        "password": password == null ? null : password,
        "profile_image": profileImage == null ? null : profileImage,
        "currency": currency == null ? null : currency,
        "timezone": timezone == null ? null : timezone,
        "country": country == null ? null : country,
      };
}
