import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:device_info/device_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_browser/flutter_web_browser.dart';
import 'package:html/parser.dart' as dom;
import 'package:html/parser.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:ulektz/themes/theme.dart';

const bool isLogEnabled = true;

final youtubeRegExp1 = RegExp(
    r"^https:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([_\-a-zA-Z0-9]{11}).*$");
final youtubeRegExp2 = RegExp(
    r"^https:\/\/(?:www\.|m\.)?youtube(?:-nocookie)?\.com\/embed\/([_\-a-zA-Z0-9]{11}).*$");
final youtubeRegExp3 = RegExp(r"^https:\/\/youtu\.be\/([_\-a-zA-Z0-9]{11}).*$");

final emailRegEx = RegExp(
    "^[a-zA-Z0-9.!#\$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)*\$");

final mobileRegEx = RegExp(r'(^(?:[+0]9)?[0-9]{10,11}$)');

final networkUrlRegex =
    RegExp("^(https?)://[-a-zA-Z0-9+&@#/%?=~_|!:,.;]*[-a-zA-Z0-9+&@#/%=~_|]");

final networkUrlRegex1 = RegExp(
    "https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)");

//final matches = regex.allMatches(link);

showLog(message) {
  if (isLogEnabled) {
    print("AEL: " + message);
  } else {}
}

String getDateFromTimeStampForPost(String dateInString) {
  // December 3, 2020 at 11.00 AM
  // Yesterday at 9:35 PM
  // June 3 at 9:35 PM
  // Ex: 2020-02-07 01:34:00
  var now = DateTime.now();
  var date = DateTime.parse(dateInString);
  var hourFormat = DateFormat('hh:mm a');
  var hour24 = DateFormat.H().format(date);
  var diff = now.difference(date);
  if (diff.inMinutes < 1) {
    return "Seconds ago"; //
  } else if (diff.inHours < 1) {
    if (diff.inMinutes == 1)
      return "${diff.inMinutes} min ago"; //
    else
      return "${diff.inMinutes} mins ago"; //
  } else if ((int.parse(hour24) + diff.inHours) < 24) {
    if (diff.inHours == 1)
      return "${diff.inHours} hr ago"; //
    else
      return "${diff.inHours} hrs ago"; //
  } else if ((int.parse(hour24) + diff.inHours) > 24 &&
      (int.parse(hour24) + diff.inHours) < 48) {
    return "Yesterday at ${hourFormat.format(date)}"; //
  } else if (now.year == date.year) {
    return "${DateFormat.MMMMd().format(date)} at ${hourFormat.format(date)}";
  } else {
    return "${DateFormat.yMMMMd().format(date)} at ${hourFormat.format(date)}";
  }
}

String getDateFromTimeStampForEpub(String dateInString) {
  // December 3, 2020 at 11.00 AM
  // Yesterday at 9:35 PM
  // June 3 at 9:35 PM
  // Ex: 2020-02-07 01:34:00
  var now = DateTime.now();
  var date = DateTime.parse(dateInString);
  var hourFormat = DateFormat('hh:mm a');
  var hour24 = DateFormat.H().format(date);
  var diff = now.difference(date);
  if (diff.inMinutes < 1) {
    return "Sec ago"; //
  } else if (diff.inHours < 1) {
    if (diff.inMinutes == 1)
      return "${diff.inMinutes} m ago"; //
    else
      return "${diff.inMinutes} m ago"; //
  } else if ((int.parse(hour24) + diff.inHours) < 24) {
    if (diff.inHours == 1)
      return "${diff.inHours} hr ago"; //
    else
      return "${diff.inHours} hrs ago"; //
  } else if ((int.parse(hour24) + diff.inHours) > 24 &&
      (int.parse(hour24) + diff.inHours) < 48) {
    return "Yesterday at ${hourFormat.format(date)}"; //
  } else if (now.year == date.year) {
    return "${DateFormat.MMMMd().format(date)} at ${hourFormat.format(date)}";
  } else {
    return "${DateFormat.yMMMMd().format(date)} at ${hourFormat.format(date)}";
  }
}

String getDateFromTimeStampForComment(String dateInString) {
  // December 3, 2020 at 11.00 AM
  // Yesterday at 9:35 PM
  // June 3 at 9:35 PM
  // Ex: 2020-02-07 01:34:00
  var now = DateTime.now();
  var date = DateTime.parse(dateInString);
  var hourFormat = DateFormat('hh:mm a');
  var hour24 = DateFormat.H().format(date);
  var diff = now.difference(date);
  if (diff.inMinutes < 1) {
    return "Sec"; //
  } else if (diff.inHours < 1) {
    if (diff.inMinutes == 1)
      return "${diff.inMinutes} min"; //
    else
      return "${diff.inMinutes} mins"; //
  } else if ((int.parse(hour24) + diff.inHours) < 24) {
    if (diff.inHours == 1)
      return "${diff.inHours} hr"; //
    else
      return "${diff.inHours} hrs"; //
  } else if ((int.parse(hour24) + diff.inHours) > 24 &&
      (int.parse(hour24) + diff.inHours) < 48) {
    //return "Yesterday at ${hourFormat.format(date)}"; //
    return "1 day";
  } else if (now.year == date.year) {
    //return "${DateFormat.MMMMd().format(date)} at ${hourFormat.format(date)}";
    //return "${diff.inDays ~/ 30} mon";
    if (diff.inDays ~/ 30 == 0) {
      return "${diff.inDays} days";
    }
  } else {
    //return "${DateFormat.yMMMMd().format(date)} at ${hourFormat.format(date)}";
    return "1 year";
  }
}

bool isValidYoutubeUrl(String youtubeUrl) {
  if (youtubeRegExp1.hasMatch(youtubeUrl))
    return true;
  else if (youtubeRegExp2.hasMatch(youtubeUrl))
    return true;
  else if (youtubeRegExp3.hasMatch(youtubeUrl))
    return true;
  else
    return false;
}

Future fetchPreviewUrl(url) async {
  final client = Client();
  final response = await client.get(_validateUrl(url));
  final document = dom.parse(response.body);

  String description, title, image, appleIcon, favIcon;

  var elements = document.getElementsByTagName('meta');
  final linkElements = document.getElementsByTagName('link');

  elements.forEach((tmp) {
    if (tmp.attributes['property'] == 'og:title') {
      //fetch seo title
      title = tmp.attributes['content'];
    }
    //if seo title is empty then fetch normal title
    if (title == null || title.isEmpty) {
      title = document.getElementsByTagName('title')[0].text;
    }

    //fetch seo description
    if (tmp.attributes['property'] == 'og:description') {
      description = tmp.attributes['content'];
    }
    //if seo description is empty then fetch normal description.
    if (description == null || description.isEmpty) {
      //fetch base title
      if (tmp.attributes['name'] == 'description') {
        description = tmp.attributes['content'];
      }
    }

    //fetch image
    if (tmp.attributes['property'] == 'og:image') {
      image = tmp.attributes['content'];
    }
  });

  linkElements.forEach((tmp) {
    if (tmp.attributes['rel'] == 'apple-touch-icon') {
      appleIcon = tmp.attributes['href'];
    }
    if (tmp.attributes['rel']?.contains('icon') == true) {
      favIcon = tmp.attributes['href'];
    }
  });

  var imageUrl = '';
  if (!isNullOrEmpty(image)) {
    if (image.startsWith('http')) {
      imageUrl = image;
    } else if (!isNullOrEmpty(appleIcon)) {
      if (appleIcon.startsWith('http')) {
        imageUrl = appleIcon;
      } else if (!isNullOrEmpty(favIcon)) {
        if (favIcon.startsWith('http')) {
          imageUrl = favIcon;
        }
      }
    } else if (!isNullOrEmpty(favIcon)) {
      if (favIcon.startsWith('http')) {
        imageUrl = favIcon;
      }
    }
  } else if (!isNullOrEmpty(appleIcon)) {
    if (appleIcon.startsWith('http')) {
      imageUrl = appleIcon;
    } else if (!isNullOrEmpty(favIcon)) {
      if (favIcon.startsWith('http')) {
        imageUrl = favIcon;
      }
    }
  } else if (!isNullOrEmpty(favIcon)) {
    if (favIcon.startsWith('http')) {
      imageUrl = favIcon;
    }
  }

  var map = {
    'title': title ?? '',
    'description': description ?? '',
    'image': imageUrl ?? '',
  };
  showLog("ORI URL => : $url");
  showLog("TITLE: $title");
  showLog("Description : $description");
  showLog("Image : $image");
  showLog("appleIcon : $appleIcon");
  showLog("favIcon : $favIcon");
  showLog('##############################################');
  return map;
}

_validateUrl(String url) {
  if (url?.startsWith('http://') == true ||
      url?.startsWith('https://') == true) {
    return url;
  } else {
    return 'http://$url';
  }
}

bool isNullOrEmpty(String str) {
  if (str == null) {
    return true;
  }
  if (str.isEmpty) {
    return true;
  }
  return false;
}

Future<Map<String, String>> getDeviceDetails() async {
  String deviceName;
  String deviceVersion;
  String identifier;
  final DeviceInfoPlugin deviceInfoPlugin = new DeviceInfoPlugin();
  try {
    if (Platform.isAndroid) {
      var build = await deviceInfoPlugin.androidInfo;
      deviceName = build.model;
      deviceVersion = build.version.toString();
      identifier = build.androidId; //UUID for Android
    } else if (Platform.isIOS) {
      var data = await deviceInfoPlugin.iosInfo;
      deviceName = data.name;
      deviceVersion = data.systemVersion;
      identifier = data.identifierForVendor; //UUID for iOS
    }
  } on PlatformException {
    showLog('Failed to get platform version');
  }
  return {
    'deviceName': deviceName ?? '',
    'deviceVersion': deviceVersion ?? '',
    'deviceId': identifier ?? ''
  };
}

String parseHtmlString(String htmlString) {
  final document = parse(htmlString);
  final String parsedString = parse(document.body.text).documentElement.text;
  parsedString.split('').forEach((element) {});
  return parsedString;
}

/*String removeTag(String htmlString) {
  //String htmlString = '<p> first ... line.<br>second.....line.<p>';
  List<String> cleanStrings = new List<String>();
  var ps =
      dom.parse(htmlString.replaceAll('<br>', '</p><p>')).querySelectorAll('p');
  if (ps.isNotEmpty)
    ps.forEach((f) {
      if (f.text != '') cleanStrings.add(f.text);
    });
  return cleanStrings.toString();
}*/

String randomFileNameGenerator(String fileName) {
  String name;
  Random rnd = new Random();
  name = fileName + '/' + (100000 + rnd.nextInt(900000)).toString();
  return (name);
}

Future openWebBrowser(BuildContext context, String url) async {
  await FlutterWebBrowser.openWebPage(
    url: url,
    customTabsOptions: CustomTabsOptions(
      colorScheme: Theme.of(context).brightness == Brightness.light
          ? CustomTabsColorScheme.light
          : CustomTabsColorScheme.dark,
      toolbarColor: Colors.white,
      //secondaryToolbarColor: Colors.green,
      //navigationBarColor: Colors.grey.withOpacity(0.3),
      addDefaultShareMenuItem: true,
      instantAppsEnabled: true,
      showTitle: true,
      urlBarHidingEnabled: true,
    ),
    safariVCOptions: SafariViewControllerOptions(
      barCollapsingEnabled: true,
      preferredBarTintColor: Colors.white,
      preferredControlTintColor: Colors.black,
      dismissButtonStyle: SafariViewControllerDismissButtonStyle.close,
      modalPresentationCapturesStatusBarAppearance: true,
    ),
  );
}

String removeTag(String data) {
  //showLog("Html String :: BEFORE :: $data");
  var unescape = new HtmlUnescape();
  var text = unescape.convert(data);
  //showLog("Html String :: AFTER :: $text");
  return '''<html><body>$text</body></html>''';
}

Future<dynamic> showCustomBottomSheet(
    {@required BuildContext context, @required Widget child}) async {
  dynamic result = await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return StatefulBuilder(
          builder: (BuildContext context, setState) {
            return
            FractionallySizedBox(
            heightFactor: 0.9,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 9.5, sigmaY: 9.5),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  color: Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: GestureDetector(
                            onTap: () {},
                            child: Container(
                              child: Stack(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Container(
                                        width: 80,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(12.0)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20.0),
                                    child: Container(
                                      width: CustomAppTheme.fullWidth(context),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(33),
                                          topRight: Radius.circular(33),
                                        ),
                                      ),
                                      padding: const EdgeInsets.only(top: 18.0),
                                      child: SingleChildScrollView(
                                        child: Column(
                                          //mainAxisAlignment: MainAxisAlignment.end,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[child],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );});


    },
  );
  return result;
}
