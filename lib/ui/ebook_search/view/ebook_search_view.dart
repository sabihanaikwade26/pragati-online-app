import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/ebook_search/view_model/ebook_search_view_model.dart';
import 'package:ulektz/widgets/rating_Bar.dart';

import '../../base_widget.dart';

class EbookSearchView extends StatefulWidget {
  @override
  _EbookSearchViewState createState() => _EbookSearchViewState();
}

class _EbookSearchViewState extends State<EbookSearchView> {
  EbookSearchViewModel model;
  MiddleWare middleWare = MiddleWare();
  TextEditingController couponCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(85.0),
          child: AppBar(
            flexibleSpace: SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.only(
                      top: middleWare.minimumPadding * 2,
                      bottom: middleWare.minimumPadding * 1.5,
                      left: middleWare.minimumPadding * 2.5,
                      right: middleWare.minimumPadding * 2.5,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                                middleWare.minimumPadding * 1.5),
                            child: Container(
                              color: Colors.black12,
                              child: ListTile(
                                leading: Icon(
                                  Icons.search,
                                  color: Colors.black,
                                ),
                                title: TextFormField(
                                  style: middleWare.customTextStyle(
                                      13.00, Colors.black, 'Roboto', false),
                                  /*controller: searchController,*/
                                  decoration: InputDecoration(
                                      hintText: "Search",
                                      hintStyle: middleWare.customTextStyle(
                                          14.00,
                                          Colors.black.withOpacity(0.8),
                                          'Roboto',
                                          false),
                                      border: InputBorder.none),
                                  /*onChanged: onSearchTextChanged,*/
                                ),
                              ),
                            ),
                          ),
                          flex: 6,
                        ),
                        middleWare
                            .putSizedBoxWidth(middleWare.minimumPadding * 2),
                        Expanded(
                          child: CircleAvatar(
                            backgroundColor: middleWare.uiBgColor,
                            radius: 24.0,
                            child: Icon(
                              Icons.filter_list,
                              color: Colors.black,
                              size: 23,
                            ),
                          ),
                          flex: 1,
                        )
                      ],
                    ),
                  ),
                  getDivider()
                ],
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
          )),
      body: BaseWidgetWithNetworkConnectivity<EbookSearchViewModel>(
        model: EbookSearchViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getEBookData(context);
          return true;
        },
        builder: (context, model, child) {
          this.model = model;
          return Container(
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
                : SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        _eBookItemView(context),
                        _eBookItemView2(context),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  _eBookItemView(BuildContext context) {
    return InkWell(
      onTap: () {
        //TODO
      },
      child: Container(
          //color: Colors.white,
          color: Theme.of(context).backgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.only(top: 12.0, right: 12.0, left: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Image.asset(
                        "assets/images/scratch_card.png",
                        height: 95.0,
                        width: 80.0,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 9.0, right: 9.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              "Introduction to Indian Economy",
                              /*maxLines: 1,*/
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 2.0, bottom: 3.0),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text('NITTTR Chandigarh',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: Colors.black.withOpacity(0.6),
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            Padding(
                                padding: const EdgeInsets.only(
                                    left: 0.0, top: 5.0, bottom: 4.0),
                                child: Rating_Bar(
                                    initialRating: 4,
                                    isHalfAllowed: false,
                                    maxRating: 5,
                                    size: 20,
                                    onRatingChanged: null,
                                    emptyColor: Colors.grey.withOpacity(0.4),
                                    filledColor: Colors.amber,
                                    filledIcon: Icons.star,
                                    emptyIcon: Icons.star)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text("\u20B9799",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 17.0,
                                        color: Colors.red),
                                    overflow: TextOverflow.ellipsis),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: middleWare.minimumPadding * 3),
                                  child: Opacity(
                                    opacity: 0.5,
                                    child: Text(
                                      " \u20B9999",
                                      style: TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.0,
                                        //color: Colors.black54.withOpacity(0.4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              middleWare.putSizedBoxHeight(10.00),
              getDivider(),
            ],
          )),
    );
  }

  _eBookItemView2(BuildContext context) {
    return InkWell(
      onTap: () {
        //TODO
      },
      child: Container(
          //color: Colors.white,
          color: Theme.of(context).backgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.only(top: 12.0, right: 12.0, left: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Image.asset(
                        "assets/images/scratch_card_points.png",
                        height: 95.0,
                        width: 80.0,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 9.0, right: 9.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              "Robotics Courses as per AICTE Model Curriculum",
                              /*maxLines: 1,*/
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 2.0, bottom: 3.0),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text('NITTTR Chandigarh',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: Colors.black.withOpacity(0.6),
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            Padding(
                                padding: const EdgeInsets.only(
                                    left: 0.0, top: 5.0, bottom: 4.0),
                                child: Rating_Bar(
                                    initialRating: 4,
                                    isHalfAllowed: false,
                                    maxRating: 5,
                                    size: 20,
                                    onRatingChanged: null,
                                    emptyColor: Colors.grey.withOpacity(0.4),
                                    filledColor: Colors.amber,
                                    filledIcon: Icons.star,
                                    emptyIcon: Icons.star)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text("\u20B99000",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 17.0,
                                        color: Colors.red),
                                    overflow: TextOverflow.ellipsis),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: middleWare.minimumPadding * 3),
                                  child: Opacity(
                                    opacity: 0.5,
                                    child: Text(
                                      " \u20B911899",
                                      style: TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.0,
                                        //color: Colors.black54.withOpacity(0.4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              middleWare.putSizedBoxHeight(10.00),
              getDivider(),
            ],
          )),
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            /*bottom: middleWare.minimumPadding,*/
          ),
          child: middleWare.putDivider(1.5, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }
}
