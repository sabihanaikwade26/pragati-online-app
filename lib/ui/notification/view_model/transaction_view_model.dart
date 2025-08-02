import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/notification/model/get_transaction_model.dart';


class TransactionViewModel extends BaseModel
{
  UlektzApis ulektzApis;
  ApiHandler apiHandler;

  TransactionViewModel({this.ulektzApis, this.apiHandler});
  String data = '1';
  WalletTransaction wallet;
  List<UPointsTransaction> mTransactionPointList = [];
  List<UPointsTransaction> mTransactionCashList = [];


 getTransactionDetail(BuildContext context) async
  {
    setState(ViewState.BUSY);
    //wallet = await ulektzApis.callTransactionDetails( context);
    //mTransactionPointList = wallet.output.result.uPointsTransactions;
    //showLog("scratchCard :: ${wallet.output.result.uPointsTransactions}");
    setState(ViewState.IDLE);
  }

}


