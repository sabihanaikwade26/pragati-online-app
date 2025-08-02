import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';

import '../../base_widget.dart';

class AddressType extends StatefulWidget {
  const AddressType({Key key}) : super(key: key);

  @override
  State<AddressType> createState() => _AddressTypeState();
}

class _AddressTypeState extends State<AddressType> {
  var username;
  MiddleWare middleWare = MiddleWare();
  var userid = "";

  WooCustomer customer;
  wooComApiHandler woocomApiHandler = wooComApiHandler();

  String userName = "",
      userBillingEmail = "",
      userBillingLastName = "",
      userBillingMobile = "",
      userBillingFirstname = "",
      userBillingCountry = "",
      userBillingAddress1 = "",
      userBillingAddress2 = "",
      userBillingCity = "",
      userBillingState = "",
      userBillingPostcode = "";
  String userShippingLastName = "",
      userShippingMobile = "",
      userShippingFirstname = "",
      userShippingCountry = "",
      userShippingAddress1 = "",
      userShippingAddress2 = "",
      userShippingCity = "",
      userShippingState = "",
      userShippingPostcode = "";

  @override
  void initState() {
    setState(() {
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: lightBackgroundColor,
        appBar: AppBar(
          leading: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back_ios_outlined)),
          elevation: 1,
          title: Text(
            'Address',
            style: TextStyle(color: Colors.black87),
          ),
        ),
        body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
            model: wooComApiHandler(),
            onModelReady: (model) async {
              await model.getcustomerbyid();

              customer = model.result;
              print('Customer$customer');
              print('Customer${customer.shipping.postcode}');

              return true;
            },
            builder: (context, model, child) {
              //this.model = model;
              return Container(
                  color: Theme.of(context).backgroundColor,
                  child: model.state == ViewState.IDLE
                      ? Container(
                          child: addressState(),
                        )
                      : Container(
                          color: Colors.white,
                          //Theme.of(context).dividerColor,
                          child: model.MyCartList.isNotEmpty
                              ? model.state == ViewState.IDLE
                                  ? Stack()
                                  : Center(child: CircularProgressIndicator())
                              : Center(child: CircularProgressIndicator())));
            }));
  }

  _spacer(double h, double w) {
    return SizedBox(
      height: h,
      width: w,
    );
  }

  addressState() {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 15),
      child: ListView(
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        physics: ClampingScrollPhysics(),
        children: [
          _spacer(20.0, 0.0),
          Text(
            'Addresses',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
            ),
          ),
          _spacer(20.0, 0.0),
          Text(
            'The following addresses will be used on the checkout page by default.',
            style: TextStyle(
              color: Color(0xff70747E),
              fontSize: 18,
            ),
          ),
          _spacer(20.0, 0.0),
          ListTile(
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '',
                  style: TextStyle(
                    color: Color(0xff70747E),
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Billing Address',
                  style: TextStyle(
                    color: Color(0xff70747E),
                    fontSize: 18,
                  ),
                ),

                // Text('You have not set up this address.',
                //    style: TextStyle(
                //      color: Color(0xffF04438),
                //      fontSize: 12,
                //
                //    ),),
              ],
            ),
            trailing: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, RoutePaths.Billingaddres);
              },
              child: Text('Edit'),
              style: ElevatedButton.styleFrom(
                  primary: buttoncolor,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),

          customer.billing.firstName.isNotEmpty &&
                  customer.billing.lastName.isNotEmpty
              ? Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[400], width: 1),
                      shape: BoxShape.rectangle),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Billing Address',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text(
                          '${customer.billing.firstName}  ${customer.billing.lastName}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        // SizedBox(
                        //   height: 5,
                        // ),
                        // Text(
                        //   customer.billing.lastName,
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //   ),
                        // ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.billing.email,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.billing.address1,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.billing.address2,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text('${customer.billing.city}, ${ customer.billing.state}'
                          ,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        // SizedBox(
                        //   height: 5,
                        // ),
                        // Text(
                        //   customer.billing.state,
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: 5,
                        // ),
                        Text(
                          '${customer.billing.country}, ${customer.billing.postcode} ',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        // SizedBox(
                        //   height: 5,
                        // ),
                        // Text(
                        //   customer.billing.postcode,
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //   ),
                        // ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.billing.phone,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
                  child: Text(
                    'You have not set up this address.',
                    style: TextStyle(
                      color: Color(0xffF04438),
                      fontSize: 12,
                    ),
                  ),
                ),
          _spacer(20.0, 0.0),
          ListTile(
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '',
                  style: TextStyle(
                    color: Color(0xff70747E),
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Shipping Address',
                  style: TextStyle(
                    color: Color(0xff70747E),
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            trailing: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, RoutePaths.Shipingaddress);
              },
              child: Text('Edit'),
              style: ElevatedButton.styleFrom(
                  primary: buttoncolor,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                  textStyle:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ),

          customer.shipping.firstName.isNotEmpty
              ? Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[400], width: 1),
                      shape: BoxShape.rectangle),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      textDirection: TextDirection.ltr,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shipping Address',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                      '${customer.shipping.firstName} ${customer.shipping.lastName}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        // SizedBox(
                        //   height: 10,
                        // ),
                        // Text(
                        //   customer.shipping.lastName,
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //   ),
                        // ),
                        // Text(
                        //   'Email          :  ${userShippingEmail}',
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //   ),
                        // ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.shipping.address1,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          customer.shipping.address2,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                         '${customer.shipping.city}, ${customer.shipping.state}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text('${customer.shipping.country}, ${customer.shipping.postcode}'
                          ,
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Container(
                  child: Text(
                    'You have not set up this address.',
                    style: TextStyle(
                      color: Color(0xffF04438),
                      fontSize: 12,
                    ),
                  ),
                ),
          _spacer(20.0, 0.0),

        ],
      ),
    );
  }
}
