//import 'package:connect/ui/routes/cart/model/my_videos_model.dart';
//import 'package:connect/ui/routes/my_book/model/get_book_cart_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_cart/model/my_cart_model.dart';

class MyCartViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;

  MyCartViewModel({this.context, this.ulektzApis});

  MyCart myCart;

  List<CartInfo> cartInfo = List();

  getMyCart({bool isChecked = false}) async {
    try {
      setState(ViewState.BUSY);
      myCart =
          await ulektzApis.callMyCartDetails(context, isChecked.toString());
      if (myCart.output != null) {
        cartInfo = myCart.output.result.cartInfo;
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<bool> removeCartItem(CartInfo cartInfo) async {
    cartInfo.isLoadDeleteProcess = true;
    setState(ViewState.PROCESS);
    var response = await ulektzApis.callRemoveFromCart(
        context, cartInfo.id, cartInfo.type);
    if (response.toLowerCase() == 'Deleted successfully'.toLowerCase()) {
      cartInfo.isLoadDeleteProcess = true;
      setState(ViewState.IDLE);
      return true;
    }
    return false;
  }

  refresh() {
    setState(ViewState.BUSY);
    setState(ViewState.IDLE);
  }
}
