import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_library/view_model/my_library_view_model.dart';

import '../../base_widget.dart';

class MyLibraryView extends StatefulWidget {
  @override
  _MyLibraryViewState createState() => _MyLibraryViewState();
}

class _MyLibraryViewState extends State<MyLibraryView> {
  MyLibraryViewModel model;
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("My eBooks",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
        centerTitle: false,
        bottom: PreferredSize(
            child: Container(
              color: Colors.grey,
              height: 1,
            ),
            preferredSize: Size.fromHeight(1.5)),
        actions: <Widget>[
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.search,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.filter_list,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
        ],
        elevation: 0,
      ),
      body: BaseWidget<MyLibraryViewModel>(
        model: MyLibraryViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getHelpData(context);
          return true;
        },
        builder: (context, model, child) => Container(
          color: Theme.of(context).backgroundColor,
          child: model.state == ViewState.BUSY
              ? Container(
                  child: Center(
                    child: middleWare.circularProgressIndicator(
                      "Loading,Please Wait...",
                      middleWare.uiPacificBlueColor,
                      middleWare.uiNordicColor,
                    ),
                  ),
                )
              : Container(
                  color: Theme.of(context).backgroundColor,
                  height: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Image.asset(
                        'assets/images/no_connection.webp',
                        width: 163,
                        height: 163,
                      ),
                      Text(
                        "Currently, there are no Purchased/Subscribed eBooks",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 17.6,
                            fontWeight: FontWeight.w300,
                            color: Colors.black.withOpacity(0.45)),
                      )
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            bottom: middleWare.minimumPadding,
          ),
          child: middleWare.putDivider(1.5, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }
}
