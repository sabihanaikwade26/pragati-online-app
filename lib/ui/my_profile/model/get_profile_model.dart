// To parse this JSON data, do
//
//     final profileModelModel = profileModelModelFromJson(jsonString);

import 'dart:convert';

ProfileModel profileModelFromJson(str) =>
    ProfileModel.fromJson(json.decode(str));

String profileModelToJson(ProfileModel data) => json.encode(data.toJson());

class ProfileModel {
  Profile profile;

  ProfileModel({this.profile});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    try {
      profile = json['profile'] != null
          ? new Profile.fromJson(json['profile'])
          : null;
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      if (this.profile != null) {
        data['profile'] = this.profile.toJson();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Profile {
  String id;
  String name;
  String profileImage;
  String email;
  String mobileNo;
  String profileUrl;
  String city;
  String country;
  String professionalTitle;
  String summary;
  String specialisations;
  String secondaryEmail;
  String secondaryMobileNo;
  String permanentAddress;
  String aadharNo;
  String relationship;
  String dob;
  String gender;
  String religion;
  String hobbies;
  int profileCompletion;
  String likeUsrCount;
  String connectedcount;
  String viewUsrCount;
  List<Experience> experience;
  List<Education> education;
  List<String> skills;
  List<String> awards;

  Profile(
      {this.id,
      this.name,
      this.profileImage,
      this.email,
      this.mobileNo,
      this.profileUrl,
      this.city,
      this.country,
      this.professionalTitle,
      this.summary,
      this.specialisations,
      this.secondaryEmail,
      this.secondaryMobileNo,
      this.permanentAddress,
      this.aadharNo,
      this.relationship,
      this.dob,
      this.gender,
      this.religion,
      this.hobbies,
      this.profileCompletion,
      this.likeUsrCount,
      this.connectedcount,
      this.viewUsrCount,
      this.experience,
      this.education,
      this.skills,
      this.awards});

  Profile.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      name = json['name'];
      profileImage = json['profile_image'];
      email = json['email'];
      mobileNo = json['mobile_no'];
      profileUrl = json['profile_url'];
      city = json['city'];
      country = json['country'];
      professionalTitle = json['professional_title'];
      summary = json['summary'];
      specialisations = json['specialisations'];
      secondaryEmail = json['secondary_email'];
      secondaryMobileNo = json['secondary_mobile_no'];
      permanentAddress = json['permanent_address'];
      aadharNo = json['aadhar_no'];
      relationship = json['relationship'];
      dob = json['dob'];
      gender = json['gender'];
      religion = json['religion'];
      hobbies = json['hobbies'];
      profileCompletion = json['profile_completion'];
      likeUsrCount = json['likeUsrCount'];
      connectedcount = json['connectedcount'];
      viewUsrCount = json['viewUsrCount'];
      if (json['Experience'] != null) {
        experience = new List<Experience>();
        json['Experience'].forEach((v) {
          experience.add(new Experience.fromJson(v));
        });
      }
      if (json['Education'] != null) {
        education = new List<Education>();
        json['Education'].forEach((v) {
          education.add(new Education.fromJson(v));
        });
      }
      if (json['Skills'] != null) {
        skills = new List<String>();
        json['Skills'].forEach((v) {
          skills.add(v);
        });
      }
      if (json['Awards'] != null) {
        awards = new List<String>();
        json['Awards'].forEach((v) {
          awards.add(v);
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
      data['name'] = this.name;
      data['profile_image'] = this.profileImage;
      data['email'] = this.email;
      data['mobile_no'] = this.mobileNo;
      data['profile_url'] = this.profileUrl;
      data['city'] = this.city;
      data['country'] = this.country;
      data['professional_title'] = this.professionalTitle;
      data['summary'] = this.summary;
      data['specialisations'] = this.specialisations;
      data['secondary_email'] = this.secondaryEmail;
      data['secondary_mobile_no'] = this.secondaryMobileNo;
      data['permanent_address'] = this.permanentAddress;
      data['aadhar_no'] = this.aadharNo;
      data['relationship'] = this.relationship;
      data['dob'] = this.dob;
      data['gender'] = this.gender;
      data['religion'] = this.religion;
      data['hobbies'] = this.hobbies;
      data['profile_completion'] = this.profileCompletion;
      data['likeUsrCount'] = this.likeUsrCount;
      data['connectedcount'] = this.connectedcount;
      data['viewUsrCount'] = this.viewUsrCount;
      if (this.experience != null) {
        data['Experience'] = this.experience.map((v) => v.toJson()).toList();
      }
      if (this.education != null) {
        data['Education'] = this.education.map((v) => v.toJson()).toList();
      }
      if (this.skills != null) {
        data['Skills'] = this.skills.map((v) => v).toList();
      }
      if (this.awards != null) {
        data['Awards'] = this.awards.map((v) => v).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Experience {
  String id;
  String userId;
  String title;
  String company;
  String location;
  String fromMonth;
  String toMonth;
  String fromYear;
  String toYear;
  String currentlyWorking;
  String description;

  Experience(
      {this.id,
      this.userId,
      this.title,
      this.company,
      this.location,
      this.fromMonth,
      this.toMonth,
      this.fromYear,
      this.toYear,
      this.currentlyWorking,
      this.description});

  Experience.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      userId = json['user_id'];
      title = json['title'];
      company = json['company'];
      location = json['location'];
      fromMonth = json['from_month'];
      toMonth = json['to_month'];
      fromYear = json['from_year'];
      toYear = json['to_year'];
      currentlyWorking = json['currently_working'];
      description = json['description'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['user_id'] = this.userId;
      data['title'] = this.title;
      data['company'] = this.company;
      data['location'] = this.location;
      data['from_month'] = this.fromMonth;
      data['to_month'] = this.toMonth;
      data['from_year'] = this.fromYear;
      data['to_year'] = this.toYear;
      data['currently_working'] = this.currentlyWorking;
      data['description'] = this.description;
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Education {
  String id;
  String userId;
  String type;
  String title;
  String university;
  String location;
  String schoolName;
  String stream;
  String yearCompletion;
  String fromDate;
  String toDate;
  String precentage;
  String percentageType;
  String description;
  String degree;

  Education(
      {this.id,
      this.userId,
      this.type,
      this.title,
      this.university,
      this.location,
      this.schoolName,
      this.stream,
      this.yearCompletion,
      this.fromDate,
      this.toDate,
      this.precentage,
      this.percentageType,
      this.description,
      this.degree});

  Education.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      userId = json['user_id'];
      type = json['type'];
      title = json['title'];
      university = json['university'];
      location = json['location'];
      schoolName = json['school_name'];
      stream = json['stream'];
      yearCompletion = json['year_completion'];
      fromDate = json['from_date'];
      toDate = json['to_date'];
      precentage = json['precentage'];
      percentageType = json['percentage_type'];
      description = json['description'];
      degree = json['degree'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['id'] = this.id;
      data['user_id'] = this.userId;
      data['type'] = this.type;
      data['title'] = this.title;
      data['university'] = this.university;
      data['location'] = this.location;
      data['school_name'] = this.schoolName;
      data['stream'] = this.stream;
      data['year_completion'] = this.yearCompletion;
      data['from_date'] = this.fromDate;
      data['to_date'] = this.toDate;
      data['precentage'] = this.precentage;
      data['percentage_type'] = this.percentageType;
      data['description'] = this.description;
      data['degree'] = this.degree;
    } catch (e) {
      print(e);
    }
    return data;
  }
}
