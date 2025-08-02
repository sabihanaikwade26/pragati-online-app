import 'dart:async';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';
import 'package:ulektz/ui/login_and_register/view/login_view.dart';
import 'package:ulektz/ui/my_book/view/my_book_view.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/ui/profile_view/view/profile_view_new.dart';
import 'package:ulektz/widgets/app_drawer.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/home_books/view/home_books_view.dart';
import 'package:ulektz/widgets/onboardscreen.dart';
import 'core/common_providers/connectivity_service.dart';
import 'core/common_providers/theme_provider.dart';
import 'core/constants/shared_preference_const.dart';
import 'core/middleware.dart';
import 'core/services/api/api_helper.dart';
import 'core/services/api/ulektz_apis.dart';
import 'core/services/shared_preference_helper.dart';
import 'core/utils/ael_utils.dart';
import 'route_setup.dart';
import 'core/common_providers/bottom_navigation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:device_info_plus/device_info_plus.dart';


int isViewed;
bool _isUserLogin = false;
Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    DataConnectionStatus dataConnectionStatus =
        await DataConnectionChecker().connectionStatus;
    showLog("Main :: dataConnectionStatus() :: $dataConnectionStatus");
    _isUserLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
    isViewed = await PreferenceHelper.getInt('isViewed');
    await PreferenceHelper.setInt('isViewed', 1);
    runZonedGuarded<Future<void>>(() async {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown
      ]).then((_) => runApp(MyApp(dataConnectionStatus: dataConnectionStatus)));
    }, FirebaseCrashlytics.instance.recordError);
  } catch (e) {
    print(e);
  }
}

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class MyApp extends StatelessWidget {
  final DataConnectionStatus dataConnectionStatus;

  MyApp({this.dataConnectionStatus});

  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: ApiHandler()),
        ChangeNotifierProvider(create: (context) => BottomBarVisibleModel()),
        ChangeNotifierProvider(create: (context) => ConnectivityService()),
        StreamProvider<DataConnectionStatus>(
            create: (_) => DataConnectionChecker().onStatusChange,
            initialData: dataConnectionStatus),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => SearchKeyProvider()),
        ProxyProvider<ApiHandler, UlektzApis>(
            update: (BuildContext context, ApiHandler apiHandler,
                    UlektzApis ulektzApis) =>
                UlektzApis(apiHandler: apiHandler)),
      ],
      child: Consumer<ThemeProvider>(builder: (context, model, child) {
        showLog("Main :: Consumer()");

        return MaterialApp(
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaleFactor: mediaQuery.textScaleFactor.clamp(1.0, 1.1),
              ),
              child: child,
            );
          },
          debugShowCheckedModeBanner: false,
          title: MiddleWare.APP_NAME,
          theme: CustomAppTheme.lightAppTheme,
          themeMode: ThemeMode.light,
          onGenerateRoute: RouterViews.generateRoute,
          navigatorObservers: [routeObserver],
          home: SplashScreen(_isUserLogin),
          //_isUserLogin?MainRoute():onboardscreen(),
          //onboardscreen(),
        );
      }),
    );
  }
}

class SplashScreen extends StatefulWidget {
  SplashScreen(bool isUserLogin);

  @override
  SplashScreenState createState() {
    return SplashScreenState();
  }
}

class SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  MiddleWare middleWare = MiddleWare();
  AnimationController _controller;
  Animation<double> _animation;
  bool _isForceUpdateDialogShown = false; // Flag to track dialog visibility

  @override
  Future<void> initState() {
    super.initState();
    // _checkAndroidVersion();  // Start the version check early

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.fastOutSlowIn,
    );

    Future.delayed(Duration.zero, () {
      middleWare.hideKeyBoard(context);
      startTime();  // Start the splash screen timer
    });
  }

  // Check if the Android version is less than Android 13 (API level 33)
  Future<void> _checkAndroidVersion() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    int androidVersion = androidInfo.version.sdkInt;

    if (androidVersion < 34 && !_isForceUpdateDialogShown) {
      // If the Android version is less than Android 13, show the force update dialog
      _showForceUpdateDialog();
      setState(() {
        _isForceUpdateDialogShown = true; // Mark that the dialog has been shown
      });
    }
  }

  // Show a dialog prompting the user to update the app
  void _showForceUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,  // Prevent dismissing the dialog by tapping outside
      builder: (context) => AlertDialog(
        title: Text("Update Required"),
        content: Text("Your device's Android version is outdated. Please update to Android 14 or above to continue using this app."),
        actions: [
          TextButton(
            onPressed: () {
              _openPlayStore();  // Open the Play Store to update the app
            },
            child: Text("Update Now"),
          ),
        ],
      ),
    );
  }

  void _openPlayStore() {
    String appPackageName = 'com.pragati.online';  // Replace with your app's package name
    String url = 'https://play.google.com/store/apps/details?id=$appPackageName';
    launch(url);  // Launch the Play Store URL
  }

  @override
  dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(middleWare.strSplashImage),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _animation,
            alignment: Alignment.center,
            child: SizedBox(
              height: MediaQuery.of(context).size.height / 2,
              width: MediaQuery.of(context).size.height / 2,
              child: Image.asset(
                'assets/images/pragati_splash_icon.png',
              ),
            ),
          ),
        ),
      ),
    );
  }

  startTime() async {
    try {
      var _duration = Duration(seconds: 2);
      return Timer(_duration, _navigationPage);  // Delay navigation
    } catch (e) {
      print(e);
    }
  }

  _navigationPage() {
    // Ensure navigation happens only after the dialog is dismissed or updated
    if (!_isForceUpdateDialogShown) {
      try {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (BuildContext context) => isViewed == 0 || isViewed == null
              ? onboardscreen()
              : _isUserLogin
              ? MainRoute()
              : LoginView(),
        ));
      } catch (e) {
        print(e);
      }
    }
  }
}

class MainRoute extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return MainRouteState();
  }
}

GlobalKey bottomGlobalKey = GlobalKey();

class MainRouteState extends State<MainRoute> {
  var selectedIndex = 0;

  MiddleWare middleWare = MiddleWare();
  DateTime currentBackPressTime;

  @override
  Widget build(BuildContext context) {
    List<BottomNavigationBarItem> _bottomBarOptions = [
      _bottomNavigationBarItem(
        active: 'assets/images/Homeicon.png',
        normal: 'assets/images/Homeicon.png',
        title: "Home",
      ),
      _bottomNavigationBarItem(
        active: 'assets/images/my_library.png',
        normal: 'assets/images/my_library.png',
        title: "My eBooks",
      ),
      _bottomNavigationBarItem(
        active: 'assets/images/carticon.png',
        normal: 'assets/images/carticon.png',
        title: "Cart",
      ),
      _bottomNavigationBarItem(
          active: 'assets/images/account.png',
          normal: 'assets/images/account.png',
          title: "Account"),
    ];

    List<Widget> _children = [
      HomeBooksView(),
      MyBookView(isBackArrow: false),

      MyCartView(isBackArrow: false),
      ProfileViewNew(isBackArrow: false),
    ];

    return Consumer<BottomBarVisibleModel>(
      builder: (builder, model, child) => WillPopScope(
        onWillPop: () async {
          return onBackPress();
        },
        child: Scaffold(
          backgroundColor: Theme.of(context).backgroundColor,
          drawer: AppDrawer(),
          body: _children[selectedIndex],
          bottomNavigationBar: AnimatedContainer(
            duration: Duration(milliseconds: 500),
            child: model.bottomVisibleStatus
                ? Wrap(
                    children: <Widget>[
                      Container(
                        height: 0.4,
                        color: Colors.grey,
                      ),
                      BottomNavigationBar(
                          key: bottomGlobalKey,
                          type: BottomNavigationBarType.fixed,
                          selectedItemColor: Colors.orange,
                          onTap: (index) {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                          currentIndex: selectedIndex,
                          items: _bottomBarOptions),
                    ],
                  )
                : Container(
                    color: Theme.of(context).backgroundColor,
                    width: MediaQuery.of(context).size.width,
                  ),
          ),
        ),
      ),
    );
  }

  _bottomNavigationBarItem({String normal, String active, String title}) {
    return BottomNavigationBarItem(
      backgroundColor: Colors.red,
      icon: normal.contains("svg")
          ?
          Icon(Icons.stream)
          : Image.asset(
              normal,
              height: 26,
              width: 36,
              fit: BoxFit.contain,
              color: Colors.black,
            ),
      label: title,
      activeIcon: active.contains("svg")
          ? Icon(Icons.stream)
          : Image.asset(
              active,
              height: 26,
              width: 36,
              color: Color(0xffFF9100),
              fit: BoxFit.contain,
            ),
    );
  }

  bool onBackPress() {
    try {
      DateTime now = DateTime.now();
      if (selectedIndex != 0) {
        setState(() {
          selectedIndex = 0;
        });
        return false;
      } else {
        if ((currentBackPressTime == null ||
            now.difference(currentBackPressTime) > Duration(seconds: 2))) {
          currentBackPressTime = now;
          middleWare.showToastMsg("Press back again to exit", 14.00,
              Colors.black, Colors.white, Toast.LENGTH_SHORT);
          return false;
        }
      }
      return true;
    } catch (e) {
      print(e);
    }
    return true;
  }
}

class _TrackedOutText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  //final Animation animation;

  List<String> slices;

  _TrackedOutText({
    this.text,
    this.style,
    //this.animation,
    this.textAlign = TextAlign.left,
  }) : slices = _generateSlices(text).toList(growable: false);

  static Iterable<String> _generateSlices(String text) sync* {
    const step = 3;
    int i = 0;
    for (; i < text.length - step; i = i + step) {
      yield text.substring(i, i + step);
    }
    yield text.substring(i);
  }

  @override
  __TrackedOutTextState createState() => __TrackedOutTextState();
}

class __TrackedOutTextState extends State<_TrackedOutText>
    with SingleTickerProviderStateMixin {
  AnimationController animationController;

  @override
  void initState() {
    super.initState();
    animationController =
        AnimationController(duration: Duration(milliseconds: 500), vsync: this);
    animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return Text.rich(
          TextSpan(
            children: [
              for (var i = 0; i < widget.slices.length; i++)
                TextSpan(
                  text: widget.slices[i],
                  style: (i / widget.slices.length <= animationController.value)
                      ? null
                      : TextStyle(color: Colors.transparent),
                )
            ],
          ),
          textAlign: widget.textAlign,
          style: widget.style,
        );
      },
    );
  }
}
