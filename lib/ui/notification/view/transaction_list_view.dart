import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/notification/view_model/transaction_view_model.dart';

import '../../base_widget.dart';

class NotificationsView extends StatefulWidget {
  final String transactionType;

  NotificationsView({this.transactionType});

  @override
  NotificationsViewState createState() => NotificationsViewState();
}

class NotificationsViewState extends State<NotificationsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications',
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: BaseWidgetWithNetworkConnectivity<TransactionViewModel>(
        model: TransactionViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          return true;
        },
        builder: (context, model, child) {
          return Container(
            color: Theme.of(context).backgroundColor,
            child: model.state == ViewState.BUSY
                ? Container(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
                : widget.transactionType.contains("uPoints Transaction Details")
                ? model.data.isEmpty
                ? Center(
              child: Text("No Transaction Available",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.black26.withOpacity(0.6),
                      fontSize: 19.0,
                      fontWeight: FontWeight.w500)),
            )
                : Container(
                color: Theme.of(context).dividerColor,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: _mTransactionView(model),
                )
            )
                : Center(
              child: Text("No Transaction Available",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.black26.withOpacity(0.6),
                      fontSize: 19.0,
                      fontWeight: FontWeight.w500)),
            ),
          );
        },
      ),
    );
  }

  _mTransactionView(TransactionViewModel model) {
    var _notificationListKey = GlobalKey<AnimatedListState>();

    if (widget.transactionType.contains("uPoints Transaction Details")) {
      return AnimatedList(
          key: _notificationListKey,
          initialItemCount: 10,
          itemBuilder: (context, index, animation) {
            return SizeTransition(
              sizeFactor: animation,
              child: Container(
                color: Colors.white,
                child: Column(
                  children: <Widget>[
                    Padding(
                        padding: const EdgeInsets.only(left : 12.0,right: 12.0,top: 12.0,bottom: 12.0),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async
                            {

                            },
                            child: Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10.0,right: 10.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: <Widget>
                                      [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(60.0),
                                                border: Border.all(color: Colors.grey.withOpacity(0.5))),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(60.0),
                                              child: Container(
                                                width: 60,
                                                height: 60,
                                                child: anotherIcon('Education',index),
                                                decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: anotherColor('Education',index)),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Flexible(
                                          fit: FlexFit.tight,
                                          child: Padding(
                                            padding: const EdgeInsets.only(left: 12.0,top: 10),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.start,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.max,
                                              children: <Widget>[
                                                Opacity(
                                                  opacity: 0.9,
                                                  child: Text(
                                                    "Retail Management(O.U - eBook has been Purchased",
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                        fontSize: 16.0,
                                                        fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 8,
                                                ),
                                                Row(
                                                  mainAxisSize: MainAxisSize.max,
                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    Text('45m ago',
                                                        style: TextStyle(
                                                            color: Colors.black54,
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w700)),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                    ),
                    Container(
                      color: Colors.grey.withOpacity(0.5),
                      height: 1,
                    )
                  ],
                ),
              ),
            );
          });
    } else {
      return Center(
        child: Text("No Transaction Available",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.black26.withOpacity(0.6),
                fontSize: 19.0,
                fontWeight: FontWeight.w500)),
      );
    }
  }

  anotherColor(String rewardType, int index) {
    if (index.isEven)
    {
      return Colors.pink.withOpacity(0.7);
    }  else if  (index.isOdd)
    {
      return Colors.blue;
    }
  }

  anotherIcon(String rewardType, int index) {
    if (index.isEven)
    {
      return Icon(
        Icons.person_outline,
        color: Colors.white,
        size: 28,
      );
    }
    else if (index.isOdd) {
      return Icon(
        Icons.local_library,
        color: Colors.white,
        size: 28,
      );
    }
  }

}