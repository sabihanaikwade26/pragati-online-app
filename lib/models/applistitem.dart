import 'dart:core';

class AppListItem {
  String strImage;
  String strTitle;
  String strSubTitle;
  String strPlayStoreLink;
  bool appInstalled;

  AppListItem(this.strImage, this.strTitle, this.strSubTitle,
      this.strPlayStoreLink, this.appInstalled);
}
