import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

//import 'package:flutter_svg/svg.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/login_and_register/view_model/login_view_model.dart';

import '../../main.dart';

class onboardscreen extends StatefulWidget {
  @override
  onboardscreenState createState() {
    return onboardscreenState();
  }
}

class onboardscreenState extends State<onboardscreen> {
  MiddleWare middleWare = MiddleWare();
  bool _isUserLogin = false;
  String mailConfirm = "";
  String currentRoleId = "";
  LoginViewModel loginViewModel;
  int pageNumber = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
        child: Container(
          child: Column(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  height: 40,
                )
                //topBackAndSkipButton(),
              ),
              Expanded(
                flex: 6,
                child: slidingPages(context),
                //ulektzLogo(),
              ),
              SizedBox(height: 10),
              Expanded(
                flex: 3,
                child: Bootomview(),
              ),
              SizedBox(height: 10)
            ],
          ),
        ),
      ),
    );
  }

  IntroductionScreen slidingPages(BuildContext context) {
    return IntroductionScreen(
      globalBackgroundColor: Colors.white,
      // isProgress: (pageNumber == 2) ? false : true,
      pages: [
        PageViewModel(
          title: "",
          body: "Get Books Delivered to your Doorstep or Access E-Books anywhere through this app",
          image: buildImage("assets/images/onboard-screen1.png"),
          decoration: getPageDecoration(),
        ),
        PageViewModel(
          title: "",
          body: "Successfully delivered over 5,00,000+ books across India",
          image: buildImage("assets/images/onboard-screen2.png"),
          decoration: getPageDecoration(),
        ),
        PageViewModel(
          title: "",
          body: "Trusted by 1,00,000+ customers",
          image: buildImage("assets/images/onboard-screen3.png"),
          decoration: getPageDecoration(),
        ),
        PageViewModel(
          title: "",
          body: "one of India’s Biggest book stores, established in 1975.",
          image: buildImage("assets/images/onboard-screen4.png"),
          decoration: getPageDecoration(),
        ),
      ],
      showNextButton: false,
      showDoneButton: false,
      // done: Text(""),
      // onDone: () {
      //   nextPage(context);
      // },
      onChange: (value) {
        setState(() {
          pageNumber = value;
        });
      },
      dotsDecorator: DotsDecorator(
          color: Color(0xffC7C9CB),
          activeColor: Colors.white,
          size: Size.square(7),
          activeSize: Size.square(13),
          activeShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Colors.black, width: 3))),
    );
  }

  Padding headerDescriptionText() {
    return Padding(
      padding: EdgeInsets.only(top: 10, left: 50, right: 50),
      child: Text(
        "Social Learning Platform for Education, Skills & Careers",
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Color(0xff545454),
            fontSize: 18,
            fontWeight: FontWeight.w500),
      ),
    );
  }

  Column Bootomview() {
    return Column(
      children: [
        SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              primary: Color(0xFFF58634),
            ),
            onPressed: () {
              Navigator.pushNamed(context, RoutePaths.Register);
              //_navigationPage();
            },
            child: Text(
              "Register",
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w400),
            ),
          ),
        ),
        SizedBox(
          height: 30,
        ),
        SizedBox(
          height: 50,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              side: BorderSide(width: 0.5, color: Color(0xff746E6B)),
              primary: Color(0xFFFEFFFF),
              minimumSize: Size(170, 40),
            ),
            onPressed: () {
              Navigator.pushReplacementNamed(context, RoutePaths.Login);
              //_navigationPage();
            },
            child: Text(
              "Log in",
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w400),
            ),
          ),
        )
      ],
    );
  }

  Container ulektzLogo() {
    return Container(
      height: 100,
      child: Image.asset(
        "assets/images/ulektz_logo.png",
        height: 220,
        // width: 220,
      ),
    );
  }

  Align topBackAndSkipButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: InkWell(
        onTap: () {
          Navigator.pushReplacementNamed(context, RoutePaths.Login);
        },
        child: Container(
          height: 50,
          width: 50,
          color: Colors.transparent,
          child: Text("Skip",
              style: TextStyle(
                color: Color(0xffF58634),
                fontSize: 16,
              )),
        ),
      ),
    );
  }

  Widget buildImage(String path) => Image.asset(path,fit: BoxFit.fill,);
      /* SvgPicture.asset(
      path,
      height: 500,
      width: 500,
      fit: BoxFit.contain,
    ),*/


  PageDecoration getPageDecoration() => PageDecoration(
        titleTextStyle: TextStyle(
          fontSize: 24,
         // fontWeight: FontWeight.w500,
          color:Colors.black87,
        ),
        bodyTextStyle: TextStyle(
          fontSize: 24,
          color: Colors.black,
        ),
        titlePadding: EdgeInsets.only(top: 0, bottom: 0),
        bodyPadding: EdgeInsets.only(left: 20, right: 20, bottom: 0),
        imagePadding: EdgeInsets.only(top: 10),
        pageColor: Colors.white,
      );

  // void nextPage(context) => Navigator.of(context)
  //     .pushReplacement(MaterialPageRoute(builder: (_) => LoginView()));
  _loadCounter() async {
    try {
      bool getUserStatus =
          await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      setState(() {
        _isUserLogin = getUserStatus;
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    try {
      super.initState();
      _loadCounter();
      getMailStatus();
      // _handleFcmConfig();
      // middleWare.getCurrentCountry();
      // Future.delayed(
      //     Duration.zero,()
      //         => Navigator.push(
      //       context,
      //       MaterialPageRoute(builder: (context) => _navigationPage()),
      //     ));
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });
    } catch (e) {
      print(e);
    }
  }

  getMailStatus() async {
    try {
      mailConfirm =
          await PreferenceHelper.getString(PreferenceConst.mailConfirm);
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  Future<void> onSelectNotification(String payload) async {
    try {
      print("payload $payload");
      if (payload != null) {
        showLog('onSelectNotification Background =====>>>>>>>>>>>>>.');
        /*_navigator.currentState.pushReplacement(MaterialPageRoute(
          builder: (BuildContext context) => AccountSettingsView()));*/
        /*if (_isUserLogin) {
          if (payload == 'MY_NOTICE_BOARD') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => NoticeBoardView()));
          } else if (message.data["screen"] == 'MY_BOOK_ADD' ||
              message.data["screen"] == 'MY_BOOK_ASSIGN' ||
              message.data["screen"] == 'MY_BOOK_PURCHASE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyBookView()));
          } else if (message.data["screen"] == 'MY_TIME_TABLE_ASSIGN') {
            if (currentRoleId == "4") {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => StudentTimeTableClass()));
            } else if (currentRoleId == "3" || currentRoleId == "6") {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyTimeTableClass()));
            } else {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => EmptyPageView(
                        title: "Time-table",
                      )));
            }
          } else if (message.data["screen"] == 'MY_CONNECTION_RESPONSE' ||
              message.data["screen"] == 'MY_CONNECTION_REQUEST' ||
              message.data["screen"] == 'MY_CONNECTION_MESSAGE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => RecommendedPeopleView(
                      type: "0",
                    )));
          } else if (message.data["screen"] == 'MY_MESSAGE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyMessagesView()));
          } else if (message.data["screen"] == 'MY_CALENDAR') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyCalendarView()));
          }
          */ /*else if (message.data["screen"] == 'ULEKTZ_NEWS')
          {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => NoticeBoardView()));
          } */ /*
          else if (message.data["screen"] == 'MY_VIDEO_ADD' ||
              message.data["screen"] == 'MY_VIDEO_ASSIGN') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyVideosCampusView()));
          }
        } else {
          _navigationPage();
        }*/
      }
    } catch (e) {
      print(e);
    }
  }

  ///-changes handlefcmconfig
/*  _handleFcmConfig() async {
    try {
      var initialzationSettingsAndroid =
      AndroidInitializationSettings(middleWare.strNotificationIcon);
      var initializationSettings =
      InitializationSettings(android: initialzationSettingsAndroid);

      await flutterLocalNotificationsPlugin.initialize(initializationSettings,
          onSelectNotification: onSelectNotification);

      FirebaseMessaging.instance
          .getInitialMessage()
          .then((RemoteMessage message) {
        print("RemoteMessage $message");
        if (message != null) {
          showLog('instance =====>>>>>>>>>>>>>.');
          if (_isUserLogin) {
            if (message.data["screen"] == 'MY_NOTICE_BOARD') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => NoticeBoardView()));
            } else if (message.data["screen"] == 'MY_BOOK_ADD' ||
                message.data["screen"] == 'MY_BOOK_ASSIGN' ||
                message.data["screen"] == 'MY_BOOK_PURCHASE') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyBookView()));
            } else if (message.data["screen"] == 'MY_TIME_TABLE_ASSIGN') {
              if (currentRoleId == "4") {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (BuildContext context) =>
                        StudentTimeTableClass()));
              } else if (currentRoleId == "3" || currentRoleId == "6") {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (BuildContext context) => MyTimeTableClass()));
              } else {
                Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (BuildContext context) => EmptyPageView(
                      title: "Time-table",
                    )));
              }
            } else if (message.data["screen"] == 'MY_CONNECTION_RESPONSE' ||
                message.data["screen"] == 'MY_CONNECTION_REQUEST' ||
                message.data["screen"] == 'MY_CONNECTION_MESSAGE') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => RecommendedPeopleView(
                    type: "0",
                  )));
            } else if (message.data["screen"] == 'MY_MESSAGE') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyMessagesView()));
            } else if (message.data["screen"] == 'MY_CALENDAR') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyCalendarView()));
            }
            */ /*else if (message.data["screen"] == 'ULEKTZ_NEWS')
          {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => NoticeBoardView()));
          } */ /*
            else if (message.data["screen"] == 'MY_VIDEO_ADD' ||
                message.data["screen"] == 'MY_VIDEO_ASSIGN') {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyVideosCampusView()));
            }
          } else {
            //_navigationPage();
            // startTime();
          }
        } else {
          showLog('Else instance =====>>>>>>>>>>>>>.');
          //_navigationPage();
          //startTime();
        }
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        RemoteNotification notification = message.notification;
        AndroidNotification android = message.notification?.android;
        if (notification != null && android != null) {
          flutterLocalNotificationsPlugin.show(
              notification.hashCode,
              notification.title,
              notification.body,
              NotificationDetails(
                android: AndroidNotificationDetails(
                  channel.id,
                  channel.name,
                  channel.description,
                  icon: middleWare.strNotificationIcon,
                  largeIcon: DrawableResourceAndroidBitmap(
                      middleWare.strNotificationIcon),
                ),
              ),
              payload: message.data["screen"]);
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        showLog('onMessageOpenedApp =====>>>>>>>>>>>>>.');
        showLog('message.data["screen"] ${message.data["screen"]}');

        if (_isUserLogin) {
          if (message.data["screen"] == 'MY_NOTICE_BOARD') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => NoticeBoardView()));
          } else if (message.data["screen"] == 'MY_BOOK_ADD' ||
              message.data["screen"] == 'MY_BOOK_ASSIGN' ||
              message.data["screen"] == 'MY_BOOK_PURCHASE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyBookView()));
          } else if (message.data["screen"] == 'MY_TIME_TABLE_ASSIGN') {
            if (currentRoleId == "4") {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => StudentTimeTableClass()));
            } else if (currentRoleId == "3" || currentRoleId == "6") {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => MyTimeTableClass()));
            } else {
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                  builder: (BuildContext context) => EmptyPageView(
                    title: "Time-table",
                  )));
            }
          } else if (message.data["screen"] == 'MY_CONNECTION_RESPONSE' ||
              message.data["screen"] == 'MY_CONNECTION_REQUEST' ||
              message.data["screen"] == 'MY_CONNECTION_MESSAGE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => RecommendedPeopleView(
                  type: "0",
                )));
          } else if (message.data["screen"] == 'MY_MESSAGE') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyMessagesView()));
          } else if (message.data["screen"] == 'MY_CALENDAR') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyCalendarView()));
          }
          */ /*else if (message.data["screen"] == 'ULEKTZ_NEWS')
          {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => NoticeBoardView()));
          } */ /*
          else if (message.data["screen"] == 'MY_VIDEO_ADD' ||
              message.data["screen"] == 'MY_VIDEO_ASSIGN') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (BuildContext context) => MyVideosCampusView()));
          }
        } else {
          //_navigationPage();
          //  startTime();
        }
      });
      String registrationId = await FirebaseMessaging.instance.getToken();
      print("registrationId $registrationId");
      UlektzApis().callAppConfigForFcm(context, registrationId);
    } catch (e) {
      print(e);
    }
  }*/

/*  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<LoginViewModel>(
          model: LoginViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
          ),
          onModelReady: (model) async {
            _isUserLogin =
                await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
            currentRoleId = await PreferenceHelper.getString(
                PreferenceConst.currentUserRoleId);
            if (middleWare.strCollegeId.trim().isNotEmpty && _isUserLogin) {
              await model.getInstStatus(context, 0);
              await model.getInstDetails(context);
              //startTime();
            } else {
              startTime();
            }
            return true;
          },
          isOffline: true,
          builder: (context, model, child) {
            this.loginViewModel = model;
            return model.state == ViewState.BUSY
                ? Container(
                    child: Center(
                      child: middleWare.circularProgressIndicator(
                        "Loading,Please Wait...",
                        middleWare.uiPacificBlueColor,
                        middleWare.uiNordicColor,
                      ),
                    ),
                  )
                : SafeArea(
                    //TODO
                    child: Image(
                      image: AssetImage(middleWare.strSplashImage),
                      fit: BoxFit.fill,
                      height: double.infinity,
                      width: double.infinity,
                      alignment: Alignment.center,
                    ),
                    */ /*child: Container(
          color: Colors.white,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeAnimation(
                    delay: -1.4,
                    child: Image.asset('assets/images/uLektz_books.png'),
                  ),
                  FutureBuilder<String>(
                    future: Future.delayed(Duration(seconds: 1))
                        .then((value) => ""),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData)
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SizedBox(height: 16),
                        );
                      //return Text("dsfdfd");
                      return Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: _TrackedOutText(
                          text: 'Read Endless Books!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 17,
                              height: 1.4,
                              color: buttonColor,
                              fontWeight: FontWeight.w500),
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          ),
        ),*/ /*
                  );
          },
        );
      }),
    );
  }*/

  startTime() async {
    try {
      var _duration = new Duration(seconds: 30);
      return new Timer(_duration, _navigationPage);
    } catch (e) {
      print(e);
    }
  }

  _navigationPage() {
    try {
      print("main mailConfirm $mailConfirm");
      /*if (mailConfirm.contains("0")) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (BuildContext context) => AccountConfirmationView()));
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (BuildContext context) => _isUserLogin
                ? MainRoute()
                : middleWare.strCollegeId.trim().isNotEmpty
                    ? MainRoute()
                    : BeforeLoginView()));
      }*/
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (BuildContext context) => _isUserLogin
            ? MainRoute()
            : Navigator.pushReplacementNamed(context, RoutePaths.Login),
        //middleWare.strCollegeId.trim().isNotEmpty
        //  ? MainRoute()
        //:Container()
        //BeforeLoginView()
      ));
      /*if (middleWare.strCollegeId.trim().isNotEmpty) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (BuildContext context) => MainRoute()));
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (BuildContext context) =>
                _isUserLogin ? MainRoute() : BeforeLoginView()));
      }*/
    } catch (e) {
      print(e);
    }
  }
}
