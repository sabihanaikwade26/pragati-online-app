import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:csc_picker/csc_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';

import '../../base_widget.dart';

class shipingaddress extends StatefulWidget {
  const shipingaddress({Key key}) : super(key: key);

  @override
  State<shipingaddress> createState() => _shipingaddressState();
}

class _shipingaddressState extends State<shipingaddress> {
  final _formkey = GlobalKey<FormState>();

  var _firstnamecontroller = TextEditingController();
  var _lastnamecontroller = TextEditingController();
  var _countrycontroller = TextEditingController();
  var _streetcontroller = TextEditingController();
  var _apartmentcontroller = TextEditingController();
  var _toumncontroller = TextEditingController();
  var _statecontroller = TextEditingController();
  var _pincontroller = TextEditingController();

  TextEditingController country = TextEditingController();
  TextEditingController state = TextEditingController();
  TextEditingController city = TextEditingController();
  var _phonecontroller = TextEditingController();
  var _emailcontroller = TextEditingController();
  MiddleWare middleWare = MiddleWare();
  var _validationKey;
  var userid = "";
  WooCustomer customer;
  wooComApiHandler WooComApiHandler = wooComApiHandler();
  String countryValue = "";
  String stateValue = "";
  String cityValue = "";
  String address = "";

  String userName = "",
      userShippingEmail = "",
      userShippingLastName = "",
      userShippingMobile = "",
      userShippingFirstname = "",
      userShippingCountry = "",
      userShippingaddress1 = "",
      userShippingaddress2 = "",
      userShippingcity = "",
      userShippingState = "",
      userShippingPostcode = "";

  String countryCode;
  String stateCode;
  bool isLoading = false;

  void initState() {
    super.initState();
  }
  @override
  void dispose() {
_firstnamecontroller.dispose();
 _lastnamecontroller.dispose();
  _countrycontroller.dispose();
 _streetcontroller.dispose();
 _apartmentcontroller.dispose();
 _toumncontroller.dispose();
 _statecontroller.dispose();
 _pincontroller.dispose();
 country.dispose();
 state.dispose();
 city.dispose();
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back_ios_outlined)),
          title: Text(
            'Shipping Address',
            style: TextStyle(color: Colors.black87),
          ),
        ),
        body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
            model: wooComApiHandler(ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
            onModelReady: (model) async {
              customer = await model.getcustomerbyid();
              await model.getCountryList(context);
              _firstnamecontroller.text = customer.shipping.firstName;
              _lastnamecontroller.text = customer.shipping.lastName;
              _streetcontroller.text = customer.shipping.address1;
              _apartmentcontroller.text = customer.shipping.address2;
              _statecontroller.text = customer.shipping.state;
              _toumncontroller.text = customer.shipping.city;
              _countrycontroller.text = customer.shipping.country;
              _pincontroller.text = customer.shipping.postcode;
              return true;
            },
            builder: (context, model, child) {
              WooComApiHandler = model;

              //this.model = model;
              return Container(
                  color: Theme.of(context).backgroundColor,
                  child: model.state == ViewState.BUSY
                      ? Container(
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : Container(
                          color: Colors.white,
                          //Theme.of(context).dividerColor,
                          child: model.state == ViewState.IDLE
                              ? customer.toString().isNotEmpty
                                  ? Stack(
                                      children: [showShimmerLoader(model)],
                                    )
                                  : CircularProgressIndicator()
                              : Center(
                                  child: Center(
                                      child: CircularProgressIndicator())),
                        ));
            }));
  }

  showShimmerLoader(wooComApiHandler model) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15, right: 20),
      child: Form(
          key: _formkey,
          child: ListView(
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            physics: ClampingScrollPhysics(),
            children: [
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.text,
                controller: _firstnamecontroller,
                decoration: CustomAppTheme.bottomlinedecoration('First name *'),
                validator: (String value) {
                  if (value.toString().trim().isEmpty) {
                    return "Please enter user name";
                  } else if (value.toString().trim().length < 3) {
                    return "Name must be of atleast 3 characters";
                  }
                  return null;
                },
              ),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                controller: _lastnamecontroller,
                keyboardType: TextInputType.text,
                decoration: CustomAppTheme.bottomlinedecoration(
                  'Last name *',
                ),
                validator: (String value) {
                  if (value.toString().trim().isEmpty) {
                    return "please enter a last name";
                  } else {
                    return null;
                  }
                },
              ),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                controller: _streetcontroller,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.only(top: 15, bottom: 15, left: 8, right: 8),
                  labelText: 'Street Address *',
                ),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please enter street address";
                  } else {
                    return null;
                  }
                },
              ),
              TextFormField(
                keyboardType: TextInputType.text,
                controller: _apartmentcontroller,
                decoration: CustomAppTheme.bottomlinedecoration(
                    'Apartment,suite,unit,etc *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please enter apartment";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(
                height: 10,
              ),
              // CountryStateCityPicker(
              //   country: _countrycontroller,
              //   state: _statecontroller,
              //   city: _toumncontroller,
              //   textFieldInputBorder: UnderlineInputBorder(),
              // ),
              TextFormField(
                controller: _countrycontroller,
                onTap: (){

                  if(model.countryListModel.countries.isNotEmpty){
                    _showDialogCountry(context,model);
                  }
                },
                validator: (String value) {
                  if (value.toString().trim().isEmpty) {
                    return "Please select Country";
                  }
                  return null;
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Select Country',
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                readOnly: true,
              ),
              SizedBox(
                height: 10,
              ),

              TextFormField(
                controller: _statecontroller,
                onTap: (){

                  if(model.stateStateModel.states.isNotEmpty)
                    _showDialogState(context,model);
                },
                validator: (String value) {
                  if (value.toString().trim().isEmpty) {
                    return "Please select State";
                  }
                  return null;
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Select State',
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                readOnly: true,
              ),
              SizedBox(height: 10),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.text,
                controller: _toumncontroller,
                decoration: CustomAppTheme.bottomlinedecoration('City *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please  enter city";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 10),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.number,
                controller: _pincontroller,
                decoration: CustomAppTheme.bottomlinedecoration('PIN *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please  enter pin";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(
                height: 50,
              ),
              Container(
                height: 50,
                child: CustomButtonWithProgress(
                  textStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      fontSize: 16),
                  buttonColor: Color(0xffFD853A),
                  text: 'Save address',
                  isShowProgress: model.state == ViewState.BUSY,
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    // WooComApiHandler.updateBillingaddress(context, _firstnamecontroller.text, _lastnamecontroller.text,_countrycontroller.text, _streetcontroller.text, _apartmentcontroller.text, _toumncontroller.text, _statecontroller.text, _pincontroller.text, _countrycontroller.text, _emailcontroller.text, _phonecontroller.text);

                    if (_formkey.currentState.validate()) {
                      FocusScope.of(context).unfocus();

                      setState(() async {
                        customer = await model.updateShipingaddress(
                          context,
                          _firstnamecontroller.text,
                          _lastnamecontroller.text,
                          _streetcontroller.text,
                          _apartmentcontroller.text,
                          _toumncontroller.text,
                          _statecontroller.text,
                          _countrycontroller.text,
                          _pincontroller.text,
                        );
                        Navigator.pushReplacementNamed(
                            context, RoutePaths.Addresstype);
                      });
                    }

                    ///home screen navigation
                  },
                ),
              ),
              SizedBox(
                height: 40,
              ),
            ],
          )),
    );
  }

  void _showDialogCountry(BuildContext context, wooComApiHandler model,){

    showGeneralDialog(

      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: Duration(milliseconds: 500),
      context: context,
      pageBuilder: (context,__,___){
        return Material(
          color: Colors.transparent,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState){
              return Align(
                alignment: Alignment.topCenter,
                child:  Container(
                  height: MediaQuery.of(context).size.height*.7,
                  margin: EdgeInsets.only(top: 60, left: 12, right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      Text("Select Country",style: TextStyle(color:Colors.grey.shade800,
                          fontSize: 17,fontWeight: FontWeight.w500)),
                      SizedBox(height: 10),
                      ///Dropdown Items
                      Expanded(
                        child: Container(
                          child: ListView.builder(
                            itemCount: model.countryListModel.countries.entries.length,

                            physics: ClampingScrollPhysics(),
                            itemBuilder: (context,index){
                              String values = model.countryListModel.countries.values.elementAt(index);
                              return InkWell(
                                onTap: ()async{
                                  setState(() {
                                    for (final mapEntry in model.countryListModel.countries.entries) {
                                      final value = mapEntry.value;
                                      if(value.startsWith(values)){
                                        countryCode = mapEntry.key;
                                        _countrycontroller.text=mapEntry.key;
                                      }
                                    }
                                    //isLoading=true;
                                  });
                                  await  model.getStateList(context, countryCode).then((value){
                                    _statecontroller.clear();
                                    isLoading=false;
                                    Navigator.pop(context);
                                  });
                                  //controller.clear();
                                  // _controller2.clear();
                                  // _controller3.clear();

                                },
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 20.0,left: 20.0,right: 20.0),
                                  child: Text('$values',
                                      style: TextStyle(
                                          color: Colors.grey.shade800,
                                          fontSize: 16.0
                                      )),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: (){
                          Navigator.pop(context);
                        },
                        child: Text('Close'),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      transitionBuilder: (_,anim,__,child) {
        return SlideTransition(
          position: Tween(begin: Offset(0, -1), end: Offset(0, 0)).animate(anim),
          child: child,
        );
      },
    );
  }

  void _showDialogState(BuildContext context, wooComApiHandler model,){

    showGeneralDialog(

      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: Duration(milliseconds: 500),
      context: context,
      pageBuilder: (context,__,___){
        return Material(
          color: Colors.transparent,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState){
              return Align(
                alignment: Alignment.topCenter,
                child:  Container(
                  height: MediaQuery.of(context).size.height*.7,
                  margin: EdgeInsets.only(top: 60, left: 12, right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      Text("Select State",style: TextStyle(color:Colors.grey.shade800,
                          fontSize: 17,fontWeight: FontWeight.w500)),
                      SizedBox(height: 10),
                      ///Dropdown Items
                      Expanded(
                        child: Container(
                          child: ListView.builder(
                            itemCount: model.stateStateModel.states.entries.length,

                            physics: ClampingScrollPhysics(),
                            itemBuilder: (context,index){
                              String values = model.stateStateModel.states.values.elementAt(index);
                              return InkWell(
                                onTap: ()async{
                                  setState(() {
                                    for (final mapEntry in model.stateStateModel.states.entries) {
                                      final value = mapEntry.value;
                                      if(value.startsWith(values)){
                                        stateCode = mapEntry.key;
                                      _statecontroller.text=mapEntry.key;
                                      }
                                    }
                                  });

                                  Navigator.pop(context);

                                  //controller.clear();
                                  // _controller2.clear();
                                  // _controller3.clear();

                                },
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 20.0,left: 10.0,right: 10.0),
                                  child: Text('$values',
                                      style: TextStyle(
                                          color: Colors.grey.shade800,
                                          fontSize: 16.0
                                      )),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: (){
                          Navigator.pop(context);
                        },
                        child: Text('Close'),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      transitionBuilder: (_,anim,__,child) {
        return SlideTransition(
          position: Tween(begin: Offset(0, -1), end: Offset(0, 0)).animate(anim),
          child: child,
        );
      },
    );
  }
}
