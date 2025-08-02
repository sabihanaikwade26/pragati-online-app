import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/themes/app_colors.dart';

class SuggestionViewTitle extends StatelessWidget {
  final String title;
  final double fontSize;
  final Function onPressed;

  SuggestionViewTitle({this.title, this.onPressed, this.fontSize = 15});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          flex: 8,
          child: Padding(
            padding: const EdgeInsets.only(left: 14.0, top: 10.0, bottom: 10.0),
            child: Text(
              title,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        Flexible(
          flex: 3,
          child: FlatButton(
            onPressed: () => onPressed(),
            child: Text(
              "See More",
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: primaryColor),
            ),
          ),
        ),
      ],
    );
  }
}

class StrikeThroughWidget extends StatelessWidget {
  final Widget _child;
  final double length;
  final Color color;
  final double lineHeight;

  StrikeThroughWidget(
      {Key key,
      @required Widget child,
      this.length,
      this.color = Colors.grey,
      this.lineHeight = 1})
      : this._child = child,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    /*return Container(
      child: _child,
      padding: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage('graphics/strikethrough.png'), fit: BoxFit.fitWidth),
      ),
    );*/
    return Container(
      child: Stack(
        children: <Widget>[
          _child,
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Container(
                height: lineHeight,
                //width: double.infinity,
                width: length,
                color: color,
              ),
            ),
          )
        ],
      ),
    );
  }
}

showSnackBar(BuildContext context,
    {Widget content,
    Color backgroundColor = const Color(0xff2F2F2F),
    Duration duration = const Duration(milliseconds: 2000)}) {
  try {
   ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        //behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: duration,
        content: content,
      ));
  } on Exception catch (e) {}
}

showOfflineSnackBar(BuildContext context,
    {Widget content = const Text("You are Offline"),
    Color backgroundColor = Colors.black,
    Duration duration = const Duration(milliseconds: 2000)}) {
  try {
    Scaffold.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        //behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: duration,
        content: content,
      ));
  } on Exception catch (e) {}
}

showOfflineSnackBarUsingScaffoldKey(
    BuildContext context, GlobalKey<ScaffoldState> scaffoldKey,
    {Widget content = const Text("You are Offline"),
    Color backgroundColor = Colors.black,
    Duration duration = const Duration(milliseconds: 2000)}) {
  try {
    scaffoldKey.currentState
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        //behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: duration,
        content: content,
      ));
  } on Exception catch (e) {}
}

class NoInternetView extends StatelessWidget {
  final Function onTap;

  NoInternetView({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        color: Theme.of(context).backgroundColor,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 36.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Image.asset(
                    'assets/images/no_internet.webp',
                    width: 163,
                    height: 163,
                  ),
                  Opacity(
                    opacity: 0.5,
                    child: Text(
                      "No internet connections",
                      style: TextStyle(
                        fontSize: 17.3,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  OutlineButton(
                    borderSide: BorderSide(color: Colors.blue, width: 1.2),
                    splashColor: Colors.grey.withOpacity(0.03),
                    onPressed: () {
                      onTap();
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0, right: 10.0),
                      child: Text(
                        "RETRY",
                        style: TextStyle(
                            color: Colors.blue,
                            fontSize: 14,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NetworkConnectivity1 extends StatefulWidget {final Future<bool> Function() onNetworkAvailable;

  final Widget child;
  final bool isOffline;

  NetworkConnectivity1(
      {@required this.onNetworkAvailable, this.isOffline = false, this.child});

  @override
  _NetworkConnectivityState1 createState() => _NetworkConnectivityState1();
}

class _NetworkConnectivityState1 extends State<NetworkConnectivity1> {
  //ConnectivityService connectivityService;
  DataConnectionStatus dataConnectionStatus;
  ValueNotifier<bool> isInitiallyLoaded = ValueNotifier(false);
  BuildContext buildContext;

  @override
  void initState() {
    super.initState();
    showLog("NoInternetWithRetryView :: initState() :: step 1");
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      showLog("NoInternetWithRetryView :: initState() :: addPostFrameCallback");
      showLog(
          "NoInternetWithRetryView :: initState() :: $dataConnectionStatus");
      if (dataConnectionStatus == DataConnectionStatus.connected ||
          widget.isOffline) {
        widget.onNetworkAvailable().then((value) {
          isInitiallyLoaded.value = value;
        });
      }
      DataConnectionChecker().onStatusChange.listen((event) {
        if (event == DataConnectionStatus.connected &&
            !isInitiallyLoaded.value) {
          widget.onNetworkAvailable().then((value) {
            isInitiallyLoaded.value = value;
          });
        }
        if (event == DataConnectionStatus.connected) {
          showSnackBar(
            buildContext,
            content: Text("Back Online"),
            backgroundColor: Colors.green,
          );
        } else {
          showSnackBar(buildContext, content: Text("You are Offline"));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    //connectivityService = Provider.of<ConnectivityService>(context);
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    buildContext = context;
    return ValueListenableBuilder<bool>(
        valueListenable: isInitiallyLoaded,
        builder: (context, value, child) {
          return dataConnectionStatus == DataConnectionStatus.connected
              ? widget.child
              : value
                  ? widget.child
                  : NoInternetView(
                      onTap: () {
                        if (Provider.of<DataConnectionStatus>(context,
                                listen: false) ==
                            DataConnectionStatus.connected) {
                          widget.onNetworkAvailable().then((value) {
                            isInitiallyLoaded.value = value;
                          });
                        } else {
                          showSnackBar(context,
                              content: Text("You are Offline"));
                        }
                      },
                    );
        });
  }
}

class NetworkConnectivity extends StatefulWidget {
  final Future<bool> Function() onNetworkAvailable;

  //final bool isInitiallyLoaded;
  final Widget Function(bool value) onReadyToShow;
  final Function onNetworkResume;

  final bool isOffline;

  NetworkConnectivity(
      {@required this.onNetworkAvailable,
      this.onNetworkResume,
      this.isOffline = false,
      this.onReadyToShow});

  @override
  _NetworkConnectivityState createState() => _NetworkConnectivityState();
}

class _NetworkConnectivityState extends State<NetworkConnectivity> {
  DataConnectionStatus dataConnectionStatus;
  ValueNotifier<bool> isInitiallyLoaded = ValueNotifier(false);
  BuildContext buildContext;

  @override
  void initState() {
    super.initState();
    showLog("NoInternetWithRetryView :: initState() :: step 1");
    widget.onReadyToShow(false);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (dataConnectionStatus == DataConnectionStatus.connected ||
          widget.isOffline) {
        widget.onNetworkAvailable().then((value) {
          isInitiallyLoaded.value = value;
          widget.onReadyToShow(true);
        });
      }
      DataConnectionChecker().onStatusChange.listen((event) {
        if (event == DataConnectionStatus.connected &&
            !isInitiallyLoaded.value) {
          widget.onNetworkAvailable().then((value) {
            isInitiallyLoaded.value = value;
          });
        }
        if (event == DataConnectionStatus.connected &&
            isInitiallyLoaded.value) {
          if (widget.onNetworkResume != null) {
            widget.onNetworkResume();
          }
        }
        if (event == DataConnectionStatus.connected) {
          showSnackBar(
            buildContext,
            content: Text("Back Online"),
            backgroundColor: Colors.green,
          );
        } else {
          //showSnackBar(buildContext, content: Text("You are Offline"));
          Scaffold.of(buildContext)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              duration: Duration(milliseconds: 2000),
              content: Text("You are Offline"),
            ));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    buildContext = context;
    return ValueListenableBuilder<bool>(
        valueListenable: isInitiallyLoaded,
        builder: (context, value, child) {
          return dataConnectionStatus == DataConnectionStatus.connected
              ? widget.onReadyToShow(true)
              : value
                  ? widget.onReadyToShow(true)
                  : NoInternetView(
                      onTap: () {
                        if (Provider.of<DataConnectionStatus>(context,
                                listen: false) ==
                            DataConnectionStatus.connected) {
                          if (!isInitiallyLoaded.value) {
                            widget.onNetworkAvailable().then((value) {
                              isInitiallyLoaded.value = value;
                            });
                          } else {
                            if (widget.onNetworkResume != null) {
                              widget.onNetworkResume();
                            }
                          }
                        } else {
                          showSnackBar(context,
                              content: Text("You are Offline"));
                        }
                      },
                    );
        });
    /*return !connectivityService.isOnline && !widget.isInitiallyLoaded
        ? NoInternetView(
            onTap: () {
              if (Provider.of<DataConnectionStatus>(context, listen: false) ==
          DataConnectionStatus.connected) {
                widget.onNetworkAvailable();
              } else {
                showSnackBar(context, content: Text("You are Offline"));
              }
            },
          )
        : widget.child;*/
  }
}

// ignore: must_be_immutable
class CustomOnTap extends StatelessWidget {
  final Function onTap;
  final Widget child;
  final bool isShowSplash;

  CustomOnTap({this.onTap, this.isShowSplash = true, this.child});

  DataConnectionStatus dataConnectionStatus;

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of(context);
    return isShowSplash
        ? Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (dataConnectionStatus == DataConnectionStatus.connected)
                  onTap();
                else
                  showSnackBar(context, content: Text("You are Offline"));
              },
              child: child,
            ),
          )
        : InkWell(
            onTap: () {
              if (dataConnectionStatus == DataConnectionStatus.connected)
                onTap();
              else
                showSnackBar(context, content: Text("You are Offline"));
            },
            child: child,
          );
  }
}

// ignore: must_be_immutable
class CustomButtonWithProgress extends StatelessWidget {
  final String text;
  final bool isShowProgress;
  final Function onPressed;
  final TextStyle textStyle;
  final bool hideText;
  final Color buttonColor;
  final double progressSize;
  final double borderRadius;

  CustomButtonWithProgress(
      {@required this.text,
      @required this.onPressed,
      this.isShowProgress = false,
      this.textStyle = const TextStyle(fontSize: 17.2, color: Colors.white),
      this.hideText = false,
      this.buttonColor = primary,
      this.progressSize = 25,
      this.borderRadius = 6});

  DataConnectionStatus dataConnectionStatus;

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return RaisedButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      color: buttonColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          hideText && isShowProgress
              ? SizedBox()
              : Text(text, style: textStyle),
          SizedBox(width: isShowProgress ? 10 : 0),
          isShowProgress
              ? Container(
                  width: progressSize,
                  height: progressSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.7,
                    valueColor: new AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Container()
        ],
      ),
      onPressed: () {
        if (!isShowProgress) {
          if (dataConnectionStatus == DataConnectionStatus.connected) {
            onPressed();
          } else {
            showOfflineSnackBar(context);
          }
        }
      },
      /*child: Padding(
        padding: const EdgeInsets.only(left: 22.0),
        child: Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  "Login",
                  style: TextStyle(
                      fontSize: 17.2, color: Colors.white),
                ),
                SizedBox(
                  width: 14,
                ),
                Opacity(
                  opacity:
                  model.state == ViewState.IDLE ? 0.0 : 1.0,
                  //opacity: 1.0,
                  child: Container(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.7,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white),
                    ),
                  ),
                )
              ],
            ),
//            Align(
//                          alignment: Alignment.center,
//                          child: Row(
//                            mainAxisAlignment: MainAxisAlignment.end,
//                            children: [
//                              model.state == ViewState.IDLE
//                                  ? Container(
//                                      width: 25,
//                                      height: 25,
//                                      child: CircularProgressIndicator(
//                                        strokeWidth: 1.7,
//                                        valueColor:
//                                            new AlwaysStoppedAnimation<Color>(
//                                                Colors.white),
//                                      ),
//                                    )
//                                  : Container()
//                            ],
//                          ),
//                        )
          ],
        ),
      ),*/
    );
  }
}

// ignore: must_be_immutable
class CustomBottomSheetButtonWithProgress extends StatelessWidget {
  final String text;
  final bool isShowProgress;
  final Function onPressed;
  final TextStyle textStyle;
  final bool hideText;
  final Color buttonColor;
  final double progressSize;
  final double borderRadius;
  final Function onNetworkError;

  CustomBottomSheetButtonWithProgress({
    @required this.text,
    @required this.onPressed,
    this.isShowProgress = false,
    this.textStyle = const TextStyle(fontSize: 17.2, color: Colors.white),
    this.hideText = false,
    this.buttonColor = const Color(0xff0077E3),
    this.progressSize = 25,
    this.borderRadius = 6,
    this.onNetworkError,
  });

  DataConnectionStatus dataConnectionStatus;

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return RaisedButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      color: buttonColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          hideText && isShowProgress
              ? SizedBox()
              : Text(text, style: textStyle),
          SizedBox(width: isShowProgress ? 10 : 0),
          isShowProgress
              ? Container(
                  width: progressSize,
                  height: progressSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.7,
                    valueColor: new AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Container()
        ],
      ),
      onPressed: () {
        if (!isShowProgress) {
          if (dataConnectionStatus == DataConnectionStatus.connected) {
            onPressed();
          } else {
            //showOfflineSnackBar(context);
            onNetworkError();
          }
        }
      },
    );
  }
}
