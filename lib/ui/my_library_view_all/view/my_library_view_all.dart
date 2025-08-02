import 'dart:ui';

//import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_books/model/home_books_model.dart';
import 'package:ulektz/ui/my_library_view_all/view_model/my_library_view_all_view_model.dart';
import 'package:ulektz/widgets/expandable_text.dart';
import 'package:ulektz/widgets/rating_Bar.dart';

import '../../base_widget.dart';

class MyLibraryViewAllView extends StatefulWidget {
  @override
  _MyLibraryViewAllViewState createState() => _MyLibraryViewAllViewState();
}

class _MyLibraryViewAllViewState extends State<MyLibraryViewAllView> {
  MyLibraryViewAllViewModel model;
  MiddleWare middleWare = MiddleWare();
  double _width = 0.0;

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Purchased / Subscribed eBooks",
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
            preferredSize: Size.fromHeight(1)),
        actions: <Widget>[
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {
                  //TODO
                },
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
        ],
        elevation: 0,
      ),
      body: BaseWidget<MyLibraryViewAllViewModel>(
        model: MyLibraryViewAllViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getVideosData(context);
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
                : Container(
                    color: Theme.of(context).backgroundColor,
                    height: double.infinity,
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          _myLibraryViewAllItemInnerView(context),
                          _myLibraryViewAllItemInnerView2(context),
                          middleWare.putSizedBoxHeight(10.00),
                          model.eBook.length > 0
                              ? getEBooksItems(model)
                              : Container(),
                          middleWare.putSizedBoxHeight(10.00),
                          getExploreEBooks(),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  _myLibraryViewAllItemInnerView(BuildContext context) {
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
                            getOpenBtn(),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              getDivider(),
            ],
          )),
    );
  }

  _myLibraryViewAllItemInnerView2(BuildContext context) {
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
                              "Aircraft Structures",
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
                            getOpenBtn(),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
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

  Container getProceedBtn() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
        ),
        child: RaisedButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 3,
            bottom: middleWare.minimumPadding * 3,
            left: middleWare.minimumPadding * 7,
            right: middleWare.minimumPadding * 7,
          ),
          color: Colors.blueAccent,
          child: Text(
            "Proceed to Payment",
            style: TextStyle(
                fontSize: 16.00,
                color: Colors.white,
                fontWeight: FontWeight.w500),
          ),
          onPressed: () async {
            try {} catch (e) {
              print(e);
            }
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getOpenBtn() {
    try {
      return Container(
        child: RaisedButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.0)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 1.5,
            bottom: middleWare.minimumPadding * 1.5,
            left: middleWare.minimumPadding * 4,
            right: middleWare.minimumPadding * 4,
          ),
          color: Colors.blue,
          child: Text("Open".toUpperCase(),
              style: middleWare.customTextStyle(
                  12.00, Colors.white, 'Roboto', false)),
          onPressed: () {
            showAlertDialog(context);
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  showAlertDialog(BuildContext context) {
    // set up the buttons
    Widget yesButton = FlatButton(
      child: Text(
        "Yes".toUpperCase(),
        style: TextStyle(
            fontSize: 15.00, color: Colors.green, fontWeight: FontWeight.w500),
      ),
      onPressed: () {},
    );
    Widget noButton = FlatButton(
      child: Text(
        "no".toUpperCase(),
        style: TextStyle(
            fontSize: 15.00, color: Colors.green, fontWeight: FontWeight.w500),
      ),
      onPressed: () {},
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Confirmation",
        style: TextStyle(
            fontSize: 16.00, color: Colors.black, fontWeight: FontWeight.w500),
      ),
      content: Text(
        "Do you want add this video to My Library",
        style: TextStyle(
            fontSize: 14.50,
            color: Colors.black.withOpacity(0.8),
            fontWeight: FontWeight.w400),
      ),
      actions: [
        noButton,
        yesButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  Container getLabels(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          left: middleWare.minimumPadding * 3,
          right: middleWare.minimumPadding * 3,
        ),
        child: Row(
          children: [
            Text(
              "$strTitle",
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  15.00, Colors.black, "Roboto", true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Column getEBooksItems(MyLibraryViewAllViewModel model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("Recommended Books"),
          middleWare.putSizedBoxHeight(5.0),
          Container(
            width: _width,
            height: 360.0,
            margin: EdgeInsets.only(
              left: middleWare.minimumPadding,
              right: middleWare.minimumPadding,
            ),
            padding: EdgeInsets.all(middleWare.minimumPadding),
            child: ListView.builder(
                //shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                physics: BouncingScrollPhysics(),
                itemCount: model.eBook.length,
                itemBuilder: (BuildContext context, int index) =>
                    _eBooksView(model.eBook[index])),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _eBooksView(TopSelling topSelling) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          model.getBookDetail(topSelling.id, topSelling.name, topSelling.imagePath, topSelling.id, context);
        },
        child: Padding(
          padding: EdgeInsets.only(
            left: middleWare.minimumPadding,
            right: middleWare.minimumPadding,
          ),
          child: Container(
            decoration: BoxDecoration(
                //color: Colors.red,
                border: Border.all(color: Colors.grey.withOpacity(0.5))),
            width: MediaQuery.of(context).size.width * 0.44,
            child: Padding(
              padding: EdgeInsets.all(middleWare.minimumPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Hero(
                    tag: topSelling.id,
                    child:Image.network(topSelling.imagePath) /*CachedNetworkImage(
                      imageUrl: "${middleWare.validString(topSelling.imagePath)}",
                      height: 205,
                      width: double.infinity,
                      placeholder: (context, url) => Container(
                        height: 205,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.4))),
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.withOpacity(0.3),
                          size: 60,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 205,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.4))),
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.withOpacity(0.3),
                          size: 60,
                        ),
                      ),
                      fit: BoxFit.fill,
                    )*/,
                  ),
                  Expanded(
                      child: getItemTitle(
                          middleWare.validString(topSelling.name))),
                  getItemCollegeName(
                      middleWare.validString(topSelling.universityName)),
                  putRatingsValue("4.0"),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      middleWare.validString(topSelling.price) == '0' &&
                              middleWare.validString(topSelling.crossPrice) ==
                                  '0'
                          ? getItemPriceFree()
                          : getItemPrice(
                              "${middleWare.strRupeeCurrency}${middleWare.validString(topSelling.crossPrice)}",
                              "${middleWare.strRupeeCurrency}${middleWare.validString(topSelling.price)}"),
                      /*middleWare.putSizedBoxWidth(180.00),*/
                      RaisedButton(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2.0)),
                        padding: EdgeInsets.only(
                          top: middleWare.minimumPadding * 1.5,
                          bottom: middleWare.minimumPadding * 1.5,
                          left: middleWare.minimumPadding * 2,
                          right: middleWare.minimumPadding * 2,
                        ),
                        color: Colors.blue,
                        child: Text("Buy Now".toUpperCase(),
                            style: middleWare.customTextStyle(
                                11.00, Colors.white, 'Roboto', false)),
                        onPressed: () {
                          //TODO
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: ConstrainedText(
          "$strTitle",
          maxLines: 2,
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(11.00, Colors.black, 'Roboto', true),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemCollegeName(String strCollegeName) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: ConstrainedText(
          "$strCollegeName",
          maxLines: 1,
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(10.00, Colors.grey, 'Roboto', false),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container putRatingsValue(String strValue) {
    try {
      double ratingsValue = middleWare.validString(strValue).trim().isNotEmpty
          ? double.parse(middleWare.validString(strValue))
          : "0.0";
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
            Rating_Bar.readOnly(
              initialRating: 4,
              isHalfAllowed: false,
              //halfFilledIcon: Icons.star_half,
              filledIcon: Icons.star,
              emptyIcon: Icons.star,
              emptyColor: Colors.grey.withOpacity(0.45),
              filledColor: Colors.amber,
              size: 16,
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemPrice(String strPrice, String strDiscountPrice) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Column(
          children: [
            Text(
              "$strPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 11.00,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            Text(
              "$strDiscountPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style:
                  middleWare.customTextStyle(14.00, Colors.red, 'Roboto', true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemPriceFree() {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Text(
          'Free',
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 17.0, color: Colors.red),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getExploreEBooks() {
    try {
      return Container(
        width: double.infinity,
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding * 3.5,
          right: middleWare.minimumPadding * 3.5,
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 5,
        ),
        child: RaisedButton(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(3.0)),
          padding: EdgeInsets.only(
            top: middleWare.minimumPadding * 2.5,
            bottom: middleWare.minimumPadding * 2.5,
            left: middleWare.minimumPadding * 7,
            right: middleWare.minimumPadding * 7,
          ),
          color: Colors.blueAccent,
          child: Text("Explore All on ${MiddleWare.APP_NAME}",
              style: middleWare.customTextStyle(
                  14.00, Colors.white, 'Roboto', false)),
          onPressed: () {
            //TODO
          },
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }
}
