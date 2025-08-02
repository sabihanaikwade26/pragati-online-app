class ProfileInfo {
  ProfileInfo({
    this.firstname,
    this.lastname,
    this.occupation,
    this.aadharNo,
    this.email,
    this.mobileNo,
    this.gender,
    this.password,
    this.profileImage,
    this.currency,
    this.timezone,
    this.country,
    this.language,
    this.currentwork,
    this.department,
    this.experience,
    this.address,
    this.city,
    this.state,
    this.addressProof,
    this.employeeProof,
    this.educationalProof,
    this.allowEdit,
  });

  String firstname;
  String lastname;
  String occupation;
  String aadharNo;
  String email;
  String mobileNo;
  String gender;
  String password;
  String profileImage;
  String currency;
  String timezone;
  String country;
  String language;
  String currentwork;
  String department;
  String experience;
  String address;
  String city;
  String state;
  String addressProof;
  String employeeProof;
  String educationalProof;
  String allowEdit;

  factory ProfileInfo.fromJson(Map<String, dynamic> json) => ProfileInfo(
        firstname: json["firstname"],
        lastname: json["lastname"],
        occupation: json["occupation"],
        aadharNo: json["aadhar_no"],
        email: json["email"],
        mobileNo: json["mobile_no"],
        gender: json["gender"],
        password: json["password"],
        profileImage: json["profile_image"],
        currency: json["currency"],
        timezone: json["timezone"],
        country: json["country"],
        language: json["language"],
        currentwork: json["currentwork"],
        department: json["department"],
        experience: json["experience"],
        address: json["address"],
        city: json["city"],
        state: json["state"],
        addressProof: json["address_proof"],
        employeeProof: json["employee_proof"],
        educationalProof: json["educational_proof"],
        allowEdit: json["allow_edit"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "firstname": firstname,
        "lastname": lastname,
        "occupation": occupation,
        "aadhar_no": aadharNo,
        "email": email,
        "mobile_no": mobileNo,
        "gender": gender,
        "password": password,
        "profile_image": profileImage,
        "currency": currency,
        "timezone": timezone,
        "country": country,
        "language": language,
        "currentwork": currentwork,
        "department": department,
        "experience": experience,
        "address": address,
        "city": city,
        "state": state,
        "address_proof": addressProof,
        "employee_proof": employeeProof,
        "educational_proof": educationalProof,
        "allow_edit": allowEdit.toString(),
      };
}
