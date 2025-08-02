import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/widgets/common.dart';

class BaseWidget<T extends ChangeNotifier> extends StatefulWidget {
  final Widget Function(BuildContext context, T model, Widget child) builder;
  final T model;
  final Widget child;
  final Function(T) onModelReady;

  BaseWidget({
    Key key,
    this.builder,
    this.model,
    this.child,
    this.onModelReady,
  }) : super(key: key);

  _BaseWidgetState<T> createState() => _BaseWidgetState<T>();
}

class _BaseWidgetState<T extends ChangeNotifier> extends State<BaseWidget<T>> {
  T model;

  @override
  void initState() {
    model = widget.model;
    if (widget.onModelReady != null) {
      widget.onModelReady(model);
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<T>(
      create: (context) => model,
      child: Consumer<T>(
        builder: widget.builder,
        child: widget.child,
      ),
    );
  }
}

bool isFirstTimeShow = false;

class BaseWidgetWithNetworkConnectivity<T extends ChangeNotifier>
    extends StatefulWidget {
  final Widget Function(BuildContext context, T model, Widget child) builder;
  final T model;
  final Widget child;
  final Future<bool> Function(T) onModelReady;
  final bool isOffline;

  BaseWidgetWithNetworkConnectivity({
    Key key,
    @required this.builder,
    @required this.model,
    this.child,
    this.onModelReady,
    this.isOffline = false,
  }) : super(key: key);

  _BaseWidgetState1<T> createState() => _BaseWidgetState1<T>();
}

class _BaseWidgetState1<T extends ChangeNotifier>
    extends State<BaseWidgetWithNetworkConnectivity<T>> {
  T model;

  DataConnectionStatus dataConnectionStatus;
  ValueNotifier<bool> isInitiallyLoaded = ValueNotifier(false);
  BuildContext buildContext;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.dependOnInheritedWidgetOfExactType();
  }

  @override
  void initState() {
    super.initState();
    model = widget.model;
    if (widget.isOffline) isInitiallyLoaded.value = true;

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.onModelReady != null &&
          (dataConnectionStatus == DataConnectionStatus.connected ||
              widget.isOffline)) {
        widget.onModelReady(model).then((value) {
          isInitiallyLoaded.value = value;
        });
      }
      DataConnectionChecker().onStatusChange.listen((event) {
        if (event == DataConnectionStatus.connected &&
            !isInitiallyLoaded.value) {
          widget.onModelReady(model).then((value) {
            isInitiallyLoaded.value = value;
          });
        }
        if (event == DataConnectionStatus.connected) {
          if (isFirstTimeShow) {
            showSnackBar(buildContext,
                content: Text("Back Online"), backgroundColor: Colors.green);
          }
          isFirstTimeShow = true;
        } else {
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
    return ChangeNotifierProvider<T>(
      create: (context) => model,
      child: Consumer<T>(
        child: widget.child,
        builder: (context, model, child) {
          return ValueListenableBuilder(
            valueListenable: isInitiallyLoaded,
            builder: (context, value, child) {
              return dataConnectionStatus == DataConnectionStatus.connected
                  ? widget.builder(context, model, child)
                  : value
                  ? widget.builder(context, model, child)
                  : NoInternetView(
                onTap: () {
                  if (CommonConst.isOnline) {
                    widget.onModelReady(model).then((value) {
                      isInitiallyLoaded.value = value;
                    });
                  } else {
                    showSnackBar(context,
                        content: Text("You are Offline"));
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class BaseWidgetWithNetworkConnectivity1<T extends ChangeNotifier>
    extends StatefulWidget {
  final Widget Function(
      BuildContext context, T model, Widget child, bool isReady) builder;
  final T model;
  final Widget child;
  final Future<bool> Function(T) onModelReady;
  final bool isOffline;

  BaseWidgetWithNetworkConnectivity1({
    Key key,
    @required this.builder,
    @required this.model,
    this.child,
    this.onModelReady,
    this.isOffline = false,
  }) : super(key: key);

  BaseWidgetWithNetworkConnectivityState1<T> createState() =>
      BaseWidgetWithNetworkConnectivityState1<T>();
}

class BaseWidgetWithNetworkConnectivityState1<T extends ChangeNotifier>
    extends State<BaseWidgetWithNetworkConnectivity1<T>> {
  T model;

  DataConnectionStatus dataConnectionStatus;
  ValueNotifier<bool> isInitiallyLoaded = ValueNotifier(false);
  BuildContext buildContext;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.dependOnInheritedWidgetOfExactType();
  }

  @override
  void initState() {
    super.initState();
    model = widget.model;
    widget.builder(context, model, SizedBox(), false);
    if (widget.isOffline) isInitiallyLoaded.value = true;
    /*if (widget.onModelReady != null &&
        (CommonConst.isOnline || widget.isOffline)) {
      widget.onModelReady(model).then((value) {
        isInitiallyLoaded.value = value;
      });
    }*/
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.onModelReady != null &&
          (dataConnectionStatus == DataConnectionStatus.connected ||
              widget.isOffline)) {
        showLog("BaseWidgetWithNetworkConnectivity1 :: initState :: if");
        widget.onModelReady(model).then((value) {
          isInitiallyLoaded.value = value;
        }).catchError((error) {
          widget.builder(context, model, SizedBox(), false);
        });
      } else {
        showLog("BaseWidgetWithNetworkConnectivity1 :: initState :: if else");
      }
      showLog(
          "BaseWidgetWithNetworkConnectivity1 :: initState :: $dataConnectionStatus");

      DataConnectionChecker().onStatusChange.listen((event) {
        if (event == DataConnectionStatus.connected &&
            !isInitiallyLoaded.value) {
          widget.onModelReady(model).then((value) {
            isInitiallyLoaded.value = value;
          });
        }
        if (event == DataConnectionStatus.connected) {
          showSnackBar(buildContext,
              content: Text("Back Online"), backgroundColor: Colors.green);
        } else {
          showOfflineSnackBar(buildContext);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    buildContext = context;
    return ChangeNotifierProvider<T>(
      create: (context) => model,
      child: Consumer<T>(
        child: widget.child,
        builder: (context, model, child) {
          return ValueListenableBuilder(
            valueListenable: isInitiallyLoaded,
            builder: (context, value, child) {
              return dataConnectionStatus == DataConnectionStatus.connected
                  ? widget.builder(context, model, child, true)
                  : value
                  ? widget.builder(context, model, child, true)
                  : NoInternetView(
                onTap: () {
                  if (CommonConst.isOnline) {
                    widget.onModelReady(model).then((value) {
                      isInitiallyLoaded.value = value;
                    });
                  } else {
                    showSnackBar(context,
                        content: Text("You are Offline"));
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class RouteObserverUtil extends RouteObserver<PageRoute<dynamic>> {
  RouteObserverUtil({this.onChange});

  final Function onChange;

  void _sendScreenView(PageRoute<dynamic> route) {
    showLog("RouteObserverUtil :: _sendScreenView()");
    String screenName = route.settings.name;
    if (onChange != null) {
      onChange(screenName);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic> previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _sendScreenView(route);
    }
  }

  @override
  void didReplace({Route<dynamic> newRoute, Route<dynamic> oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _sendScreenView(newRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic> previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _sendScreenView(previousRoute);
    }
  }
}
