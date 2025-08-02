// To parse this JSON data, do
//
//     final loginModel = loginModelFromJson(jsonString);

import 'dart:convert';

LoginModel loginModelFromJson(str) => LoginModel.fromJson(json.decode(str));

String loginModelToJson(LoginModel data) => json.encode(data.toJson());

class LoginModel {
  String statusMsg;
  List<UserInfo> userInfo;
  List<Institution> institution;

  LoginModel({this.statusMsg, this.userInfo, this.institution});

  LoginModel.fromJson(Map<String, dynamic> json) {
    try {
      statusMsg = json['statusMsg'];
      if (json['userInfo'] != null) {
        userInfo = new List<UserInfo>();
        json['userInfo'].forEach((v) {
          userInfo.add(new UserInfo.fromJson(v));
        });
      }
      if (json['institution'] != null) {
        institution = new List<Institution>();
        json['institution'].forEach((v) {
          institution.add(new Institution.fromJson(v));
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['statusMsg'] = this.statusMsg;
      if (this.userInfo != null) {
        data['userInfo'] = this.userInfo.map((v) => v.toJson()).toList();
      }
      if (this.institution != null) {
        data['institution'] = this.institution.map((v) => v.toJson()).toList();
      }
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class UserInfo {
  String userId;
  String roleId;
  String registerRoleId;
  String role;
  String profileImage;
  String username;
  String email;
  String mobileNo;
  String firstName;
  String lastName;
  String specialisation;
  String settingProfile;
  bool couponUsdStus;
  List<String> addedOerId;
  String loginType;
  bool firstLoginStatus;
  String aiStatus;
  String solrPath;
  String instNames;
  String institutionNames;
  String institutionIds;
  String userRoleIds;
  String userInstLogos;
  String liteCampus;
  String instAddress;
  String catNames;
  String pendingInstIds;
  String instJoinStatus;
  String referralUsedStatus;
  Mycourseids mycourseids;
  int tnUpStatus;

  UserInfo(
      {this.userId,
      this.roleId,
      this.registerRoleId,
      this.role,
      this.profileImage,
      this.username,
      this.email,
      this.mobileNo,
      this.firstName,
      this.lastName,
      this.specialisation,
      this.settingProfile,
      this.couponUsdStus,
      this.addedOerId,
      this.loginType,
      this.firstLoginStatus,
      this.aiStatus,
      this.solrPath,
      this.instNames,
      this.institutionNames,
      this.institutionIds,
      this.userRoleIds,
      this.userInstLogos,
      this.liteCampus,
      this.instAddress,
      this.catNames,
      this.pendingInstIds,
      this.instJoinStatus,
      this.referralUsedStatus,
      this.mycourseids,
      this.tnUpStatus});

  UserInfo.fromJson(Map<String, dynamic> json) {
    try {
      userId = json['user_id'];
      roleId = json['role_id'];
      registerRoleId = json['register_role_id'];
      role = json['Role'];
      profileImage = json['profile_image'];
      username = json['username'];
      email = json['email'];
      mobileNo = json['mobile_no'];
      firstName = json['first_name'];
      lastName = json['last_name'];
      specialisation = json['specialisation'];
      settingProfile = json['setting_profile'];
      couponUsdStus = json['couponUsdStus'];
      if (json['addedOerId'] != null) {
        addedOerId = new List<String>();
        json['addedOerId'].forEach((v) {
          addedOerId.add(v);
        });
      }
      loginType = json['loginType'];
      firstLoginStatus = json['firstLoginStatus'];
      aiStatus = json['ai_status'];
      solrPath = json['solrPath'];
      instNames = json['inst_names'];
      institutionNames = json['InstitutionNames'];
      institutionIds = json['InstitutionIds'];
      userRoleIds = json['userRoleIds'];
      userInstLogos = json['userInstLogos'];
      liteCampus = json['LiteCampus'];
      instAddress = json['instAddress'];
      catNames = json['cat_names'];
      pendingInstIds = json['pending_inst_ids'];
      instJoinStatus = json['instJoinStatus'];
      referralUsedStatus = json['referral_used_status'];
      mycourseids = json['mycourseids'] != null
          ? new Mycourseids.fromJson(json['mycourseids'])
          : null;
      tnUpStatus = json['tn_up_status'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['user_id'] = this.userId;
      data['role_id'] = this.roleId;
      data['register_role_id'] = this.registerRoleId;
      data['Role'] = this.role;
      data['profile_image'] = this.profileImage;
      data['username'] = this.username;
      data['email'] = this.email;
      data['mobile_no'] = this.mobileNo;
      data['first_name'] = this.firstName;
      data['last_name'] = this.lastName;
      data['specialisation'] = this.specialisation;
      data['setting_profile'] = this.settingProfile;
      data['couponUsdStus'] = this.couponUsdStus;
      if (this.addedOerId != null) {
        data['addedOerId'] = this.addedOerId.map((v) => v).toList();
      }
      data['loginType'] = this.loginType;
      data['firstLoginStatus'] = this.firstLoginStatus;
      data['ai_status'] = this.aiStatus;
      data['solrPath'] = this.solrPath;
      data['inst_names'] = this.instNames;
      data['InstitutionNames'] = this.institutionNames;
      data['InstitutionIds'] = this.institutionIds;
      data['userRoleIds'] = this.userRoleIds;
      data['userInstLogos'] = this.userInstLogos;
      data['LiteCampus'] = this.liteCampus;
      data['instAddress'] = this.instAddress;
      data['cat_names'] = this.catNames;
      data['pending_inst_ids'] = this.pendingInstIds;
      data['instJoinStatus'] = this.instJoinStatus;
      data['referral_used_status'] = this.referralUsedStatus;
      if (this.mycourseids != null) {
        data['mycourseids'] = this.mycourseids.toJson();
      }
      data['tn_up_status'] = this.tnUpStatus;
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Mycourseids {
  String courseid;

  Mycourseids({this.courseid});

  Mycourseids.fromJson(Map<String, dynamic> json) {
    try {
      courseid = json['courseid'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['courseid'] = this.courseid;
    } catch (e) {
      print(e);
    }

    return data;
  }
}

class Institution {
  String instId;
  String userRole;
  String id;
  String name;
  String instDesc;
  String address1;
  String address2;
  String city;
  String aboutUs;
  String contactUrl;
  String websiteUrl;
  String tinyUrl;
  String lat;
  String lng;
  String liteCampus;
  String logo;

  Institution(
      {this.instId,
      this.userRole,
      this.id,
      this.name,
      this.instDesc,
      this.address1,
      this.address2,
      this.city,
      this.aboutUs,
      this.contactUrl,
      this.websiteUrl,
      this.tinyUrl,
      this.lat,
      this.lng,
      this.liteCampus,
      this.logo});

  Institution.fromJson(Map<String, dynamic> json) {
    try {
      instId = json['instId'];
      userRole = json['user_role'];
      id = json['id'];
      name = json['name'];
      instDesc = json['instDesc'];
      address1 = json['address1'];
      address2 = json['address2'];
      city = json['city'];
      aboutUs = json['aboutUs'];
      contactUrl = json['contact_url'];
      websiteUrl = json['website_url'];
      tinyUrl = json['tiny_url'];
      lat = json['lat'];
      lng = json['lng'];
      liteCampus = json['lite_campus'];
      logo = json['logo'];
    } catch (e) {
      print(e);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    try {
      data['instId'] = this.instId;
      data['user_role'] = this.userRole;
      data['id'] = this.id;
      data['name'] = this.name;
      data['instDesc'] = this.instDesc;
      data['address1'] = this.address1;
      data['address2'] = this.address2;
      data['city'] = this.city;
      data['aboutUs'] = this.aboutUs;
      data['contact_url'] = this.contactUrl;
      data['website_url'] = this.websiteUrl;
      data['tiny_url'] = this.tinyUrl;
      data['lat'] = this.lat;
      data['lng'] = this.lng;
      data['lite_campus'] = this.liteCampus;
      data['logo'] = this.logo;
    } catch (e) {
      print(e);
    }
    return data;
  }
}
