import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/Addresse_page/model/countryList_model.dart';
import 'package:ulektz/ui/login_and_register/view_model/register_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';

import '../../base_widget.dart';

class BillingAddress extends StatefulWidget {
  final bool isBackArrow;

  const BillingAddress({Key key, this.isBackArrow}) : super(key: key);

  @override
  State<BillingAddress> createState() => _BillingAddressState();
}

class _BillingAddressState extends State<BillingAddress> {
  final _formKey = GlobalKey<FormState>();

  var _firstNameController = TextEditingController();
  var _lastNameController = TextEditingController();
  var _countryController = TextEditingController();
  var _streetController = TextEditingController();
  var _apartmentController = TextEditingController();
  var _townController = TextEditingController();
  var _stateController = TextEditingController();
  var _pinController = TextEditingController();
  var _phoneController = TextEditingController();
  var _emailController = TextEditingController();
  TextEditingController country = TextEditingController();
  TextEditingController state = TextEditingController();
  TextEditingController city = TextEditingController();
  var username;
  MiddleWare middleWare = MiddleWare();
  var userid = "";
  WooCustomer customer;
  wooComApiHandler WooComApiHandler = wooComApiHandler();
  String countryValue = "";
  String stateValue = "";
  String cityValue = "";
  String address = "";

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



  String countryCode;
  String stateCode;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _countryController.dispose();
    _streetController.dispose();
    _apartmentController.dispose();
    _townController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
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
          automaticallyImplyLeading: true,
          elevation: 0,
          leading: InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back_ios_outlined)),
          title: Text(
            'Billing Address',
            style: TextStyle(color: Colors.black87),
          ),
        ),
        body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
            model: wooComApiHandler(ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
            onModelReady: (model) async {
              customer = await model.getcustomerbyid();
                await model.getCountryList(context);


              _firstNameController.text = customer.billing.firstName;
              _lastNameController.text = customer.billing.lastName;
              _countryController.text = customer.billing.country;
              _streetController.text = customer.billing.address1;
              _apartmentController.text = customer.billing.address2;
              _townController.text = customer.billing.city;
              _stateController.text = customer.billing.state;
              _pinController.text = customer.billing.postcode;
              _phoneController.text = customer.billing.phone;
              _emailController.text = customer.billing.email;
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
      padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
      child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            physics: ClampingScrollPhysics(),
            children: [
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.text,
                controller: _firstNameController,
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
                controller: _lastNameController,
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
              // TextFormField(
              //   //autovalidateMode: AutovalidateMode.always,
              //   controller: _countrycontroller,
              //   validator: (String value){
              //     if(value.trim().isEmpty)
              //     {
              //       return"please enter Country/Region address";
              //     }else{
              //       return null;
              //     }
              //   },
              //   decoration:InputDecoration(
              //     isDense: true,
              //     contentPadding: EdgeInsets.only(top: 15, bottom: 15, left: 8, right: 8),
              //     labelText:'Country/Region *',
              //     suffixIcon:Icon(Icons.keyboard_arrow_down,size: 30,),
              //
              //   ),
              // ),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                controller: _streetController,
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
                controller: _apartmentController,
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
              // TextFormField(
              //   //autovalidateMode: AutovalidateMode.always,
              //   controller: _toumncontroller,
              //   keyboardType: TextInputType.text,
              //   decoration: CustomAppTheme.bottomlinedecoration('Town/City *'),
              //   validator: (String value){
              //     if(value.trim().isEmpty)
              //     {
              //       return"please enter Town/City";
              //     }else{
              //       return null;
              //     }
              //   },
              // ),
              SizedBox(
                height: 10,
              ),

              TextFormField(
                controller: _countryController,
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
                controller: _stateController,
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
              // CountryStateCityPicker(
              //   country: _countryController,
              //   state: _stateController,
              //   city: _townController,
              //   textFieldInputBorder: UnderlineInputBorder(),
              // ),
              SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.text,
                controller: _townController,
                decoration: CustomAppTheme.bottomlinedecoration(
                    'City*'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please enter city";
                  } else {
                    return null;
                  }
                },
              ),

              // TextFormField(
              //           //autovalidateMode: AutovalidateMode.always,
              //           controller: _statecontroller,
              //           decoration:InputDecoration(
              //             isDense: true,
              //             contentPadding: EdgeInsets.only(top: 15, bottom: 15, left: 8, right: 8),
              //             labelText: 'State *',
              //             suffixIcon:GestureDetector(
              //               onTap: (){
              //
              //
              //               },
              //
              //                 child: Icon(Icons.keyboard_arrow_down,size: 30,)),
              //
              //           ),
              //           validator: (String value){
              //             if(value.trim().isEmpty)
              //             {
              //               return"select a option *";
              //             }
              //             else{
              //               return null;
              //             }
              //           },
              //         ),

              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.number,
                controller: _pinController,
                decoration: CustomAppTheme.bottomlinedecoration('PIN *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please  enter pin";
                  } else {
                    return null;
                  }
                },
              ),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.number,
                controller: _phoneController,
                decoration: CustomAppTheme.bottomlinedecoration('Phone *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please  enter phone number";
                  } else if (!mobileRegEx.hasMatch(value.trim())) {
                    return "please  enter valid phone number";
                  } else {
                    return null;
                  }
                },
              ),
              TextFormField(
                //autovalidateMode: AutovalidateMode.always,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                decoration:
                    CustomAppTheme.bottomlinedecoration('email address *'),
                validator: (String value) {
                  if (value.trim().isEmpty) {
                    return "please  enter email";
                  } else if (!emailRegEx.hasMatch(value.trim())) {
                    return "please  enter valid email";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(
                height: 40,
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

                    if (_formKey.currentState.validate()) {
                      FocusScope.of(context).unfocus();

                      setState(() async {
                        customer = await model.updateBillingaddress(
                            context,
                            _firstNameController.text,
                            _lastNameController.text,
                            _streetController.text,
                            _apartmentController.text,
                            _countryController.text,
                            _stateController.text,
                            _townController.text,
                            _pinController.text,
                          _phoneController.text,
                            _emailController.text,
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
                                        _countryController.text=mapEntry.key;
                                      }
                                    }
                                  });
                                  await  model.getStateList(context, countryCode).then((value){
                                    _stateController.clear();
                                    Navigator.pop(context);
                                  });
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
                                        _stateController.text= mapEntry.key;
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
