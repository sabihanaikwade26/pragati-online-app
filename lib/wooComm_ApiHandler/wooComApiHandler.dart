import 'dart:convert';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:ulektz/core/common_providers/connectivity_service.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/Addresse_page/model/countryList_model.dart';
import 'package:ulektz/ui/Addresse_page/model/stateList_model.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/ui/my_orders/model/woo_orders_detail_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/Add-To-Cart/model/addToCart-Model.dart';
import 'package:ulektz/wooComm_ApiHandler/WooOrderPayload/model/WooOrderPayload_Model.dart';
import 'package:ulektz/wooComm_ApiHandler/customeCreate_order/custome_order_model.dart';
import 'package:ulektz/wooComm_ApiHandler/getCart-Items/model/getCartItems-model.dart';
import 'package:woocommerce/models/customer.dart';
import 'package:woocommerce/utilities/local_db.dart';
import 'package:woocommerce/woocommerce.dart';
import 'package:flutter/material.dart';
import 'package:woocommerce/models/payment_gateway.dart';
import 'getBook_Type/model/getBook_type_model.dart';
import 'getCart-Items/model/cartItemForCheckout-model.dart';

// String baseUrl = "https://www.pragationline.com";
///new change
//String baseUrl = "http://pragati.ulektz.com";
//String baseUrl = "http://pragati.ulektz.com";
String baseUrl = "https://www.pragationline.com";
//String baseUrl1 = "http://pragati.ulektz.com/wp-json/wc/store/cart/items?";

String consumerKey = "ck_4d87a744a7863430d65d70ddb0fb33e683de57d9";
String consumerSecret = "cs_402273b9a37710b13460f72f02fe7f5e6763c487";

class wooComApiHandler extends BaseModel {
  MiddleWare middleWare = MiddleWare();
  ConnectivityService connectivityService;
  BookUplodeTypeModel bookUplodeTypeModel;
  Uri queryUri;
  String get apiResourceUrl => queryUri.toString();
  String apiPath;
  WooCreateOrderModel wooCreateOrderModel;


  UlektzApis ulektzApis;
  BuildContext context;
  wooComApiHandler({this.ulektzApis});
  CountryListModel countryListModel;
  StateStateModel stateStateModel;

  String _authToken;
  String get authToken => _authToken;
  LocalDatabaseService _localDbService = LocalDatabaseService();
  Map<String, String> _urlHeader = {'Authorization': ''};
  WooCommerce wooCommerce = WooCommerce(
    baseUrl: baseUrl,
    consumerKey: consumerKey,
    consumerSecret: consumerSecret,
    isDebug: false,
  );
  bool isShowProgress = false;
  List<WooProduct> products = [];
  List<WooProduct> featuredProducts = [];
  List<WooProduct> pharmacyList = [];
  List<WooProduct> enginneringList = [];
  List<WooProduct> ManagementList = [];
  List<WooProduct> categoryProduct = [];
  List<WooProduct> relatedBooks = [];
  List<WooProductCategory> categoryList = [];
  List<WooProductCategory> ParentcategoryList = [];
  // List<WooCartItem> myCartList = [];
  List<WooCustomer> customerDetails = [];
  List categoryName = [];
  WooCustomer result;
  WooProduct productById;
  List<GetCartItemsModel> MyCartList = [];
  List<GetCustomerOrderModel> MyOrderList = [];
  List<Datum> bookTypeList = [];
  List<WooOrder> getMyOrderList = [];
  List<WooOrder> getMyOrderDetailsList;
  WooOrder customerOrder;
  WooOrder customerOrderLineItem;
  WoocartForCkeckoutModel getcartForCheckout;
  List<WooPaymentGateway> wooPaymentGateway = [];
  int totalPrice = 0;
  List<Map<String, String>> authors_name = [], upload_type = [];

  List<Map<String, String>> relattedAuthors_name = [];
  List<Map<String, String>> relattedupload_type = [];

  List imagesrc = [];
  List<WooProduct> products1 = [];
  WooOrder wooOrder;
  List paymentList = [];

  ///create order
  // List<LineItems> line_items = [];
  // List<WooOrderPayloadFeeLines> fee_lines = [];
  // List<ShippingLines> shipping_lines = [];
  // List<WooOrderPayloadMetaData> meta_data = [];
  // List<WooOrderPayloadCouponLines> coupon_lines = [];

  ///custome model
  List<LineItemsModel> line_items = [];
  List<WooOrderPayloadFeeLinesModel> fee_lines = [];
  List<ShippingLinesModel> shipping_lines = [];
  List<WooOrderPayloadMetaDataModel> meta_data = [];
  List<WooOrderPayloadMetaDataModel> meta_data1 = [];
  List<WooOrderPayloadCouponLinesModel> coupon_lines = [];

  List<WooCoupon> couponList = [];
  List authornames = [],
      uploadtype = [],
      Fauthornames = [],
      Fuploadtype = [],
      Pauthornames = [],
      Puploadtype = [],
      Eauthornames = [],
      Euploadtype = [],
      Mauthornames = [],
      Muploadtype = [];
  String phonepeUrl = '', phonepeorderstatus = '';

  getAuthTokenFromDb() async {
    _authToken = await _localDbService.getSecurityToken();
    showLog('token  $_authToken');
    return _authToken;
  }

  static const String URL_STORE_API_PATH = '/wp-json/wc/store/';
  static const DEFAULT_WC_API_PATH = "/wp-json/wc/v3/";
  // Sets the Uri for an endpoint.
  String _setApiResourceUrl({
    @required String path,
    String host,
    port,
    queryParameters,
    bool isShop = false,
  }) {
    this.apiPath = DEFAULT_WC_API_PATH;
    if (isShop) {
      this.apiPath = URL_STORE_API_PATH;
    } else {
      this.apiPath = DEFAULT_WC_API_PATH;
    }
    //List<Map>param = [];
    // queryParameters.forEach((k, v) => param.add({k : v})); print(param.toString());
    getAuthTokenFromDb();
    queryUri = new Uri(
        path: path, queryParameters: queryParameters, port: port, host: host);
    showLog('Query : ' + queryUri.toString());
    //queryUri = new Uri.http( path, param);
    return queryUri.toString();
  }

  Future<List<WooProduct>> getProducts(
      BuildContext context, int currentPage) async {
    try {
      //   if (isShowProgress)
      setState(ViewState.BUSY);
      getgst();
      var response = await wooCommerce.getProducts(
        page: currentPage,
        status: "publish",
      );
      products.addAll(response);
      authornames.clear();
      uploadtype.clear();
      Fauthornames.clear();
      Fuploadtype.clear();
      Pauthornames.clear();
      Puploadtype.clear();
      Eauthornames.clear();
      Euploadtype.clear();
      Mauthornames.clear();
      Muploadtype.clear();
      for (int i = 0; i < products.length; i++) {
        int authorIndex =
            products[i].metaData.indexWhere((f) => f.key == "authors_name");
        if (authorIndex == -1) {
          authornames.add("");
        } else {
          authornames.add(products[i].metaData[authorIndex].value);
        }
        int uploadtypeIndex =
            products[i].metaData.indexWhere((f) => f.key == "upload_type");
        if (uploadtypeIndex == -1) {
          uploadtype.add("");
        } else {
          uploadtype.add(products[i].metaData[uploadtypeIndex].value);
        }
      }
      showLog("authors_name $authornames uploadtype $uploadtype");
      showLog("product length ${products.length}");
      featuredProducts = await wooCommerce.getProducts(
          featured: true,
          page: currentPage,
          orderBy: 'date',
          status: "publish",
          perPage: 10);
      for (int i = 0; i < featuredProducts.length; i++) {
        int authorIndex = featuredProducts[i]
            .metaData
            .indexWhere((f) => f.key == "authors_name");
        if (authorIndex == -1) {
          Fauthornames.add("");
        } else {
          Fauthornames.add(featuredProducts[i].metaData[authorIndex].value);
        }
        int uploadtypeIndex = featuredProducts[i]
            .metaData
            .indexWhere((f) => f.key == "upload_type");
        if (uploadtypeIndex == -1) {
          Fuploadtype.add("");
        } else {
          Fuploadtype.add(featuredProducts[i].metaData[uploadtypeIndex].value);
        }
      }
      setState(ViewState.IDLE);
      categoryList =
          await wooCommerce.getProductCategories(parent: 0, perPage: 50);
      pharmacyList = await wooCommerce.getProducts(
          category: '1954', page: currentPage, status: "publish", perPage: 10);
      for (int i = 0; i < pharmacyList.length; i++) {
        int authorIndex =
            pharmacyList[i].metaData.indexWhere((f) => f.key == "authors_name");
        if (authorIndex == -1) {
          Pauthornames.add("");
        } else {
          Pauthornames.add(pharmacyList[i].metaData[authorIndex].value);
        }
        int uploadtypeIndex =
            pharmacyList[i].metaData.indexWhere((f) => f.key == "upload_type");
        if (uploadtypeIndex == -1) {
          Puploadtype.add("");
        } else {
          Puploadtype.add(pharmacyList[i].metaData[uploadtypeIndex].value);
        }
      }
      enginneringList = await wooCommerce.getProducts(
          category: '1595', page: currentPage, status: "publish", perPage: 10);
      for (int i = 0; i < enginneringList.length; i++) {
        int authorIndex = enginneringList[i]
            .metaData
            .indexWhere((f) => f.key == "authors_name");
        if (authorIndex == -1) {
          Eauthornames.add("");
        } else {
          Eauthornames.add(enginneringList[i].metaData[authorIndex].value);
        }
        int uploadtypeIndex = enginneringList[i]
            .metaData
            .indexWhere((f) => f.key == "upload_type");
        if (uploadtypeIndex == -1) {
          Euploadtype.add("");
        } else {
          Euploadtype.add(enginneringList[i].metaData[uploadtypeIndex].value);
        }
      }
      ManagementList = await wooCommerce.getProducts(
          category: '1835', page: currentPage, status: "publish", perPage: 10);
      for (int i = 0; i < ManagementList.length; i++) {
        int authorIndex = ManagementList[i]
            .metaData
            .indexWhere((f) => f.key == "authors_name");
        if (authorIndex == -1) {
          Mauthornames.add("");
        } else {
          Mauthornames.add(ManagementList[i].metaData[authorIndex].value);
        }
        int uploadtypeIndex = ManagementList[i]
            .metaData
            .indexWhere((f) => f.key == "upload_type");
        if (uploadtypeIndex == -1) {
          Muploadtype.add("");
        } else {
          Muploadtype.add(ManagementList[i].metaData[uploadtypeIndex].value);
        }
      }
      return products;
    } catch (e) {
      showLog(e);
    }
  }

  getgst() async {
    setState(ViewState.BUSY);
    final response1 =
        await get(Uri.parse('$baseUrl/wp-json/custom-api/get-gst-details'));
    var gstDetails = json.decode(response1.body)["data"];
    showLog("gstDetails ${response1.body} ");
    if (gstDetails != null) {
      var ebookgst, printgst, bothgst;
      if (gstDetails["gst_enabled"] == "1") {
        ebookgst = gstDetails["ebook_gst_percent"];
        printgst = gstDetails["print_gst_percent"];
        bothgst = gstDetails["both_gst_percent"];
      } else {
        ebookgst = 0;
        printgst = 0;
        bothgst = 0;
      }
      await PreferenceHelper.setDouble(
          PreferenceConst.ebookgst, double.parse(ebookgst.toString()));
      await PreferenceHelper.setDouble(
          PreferenceConst.printgst, double.parse(printgst.toString()));
      await PreferenceHelper.setDouble(
          PreferenceConst.bothgst, double.parse(bothgst.toString()));
    }
    // setState(ViewState.IDLE);
  }

  Future<List<WooProduct>> woogetProducts(
      {int page,
      int perPage,
      String search,
      String after,
      String before,
      String order,
      String orderBy,
      String slug,
      String status,
      String type,
      String sku,
      String category,
      String tag,
      String shippingClass,
      String attribute,
      String attributeTerm,
      String taxClass,
      String minPrice,
      String maxPrice,
      String stockStatus,
      List<int> exclude,
      List<int> parentExclude,
      List<int> include,
      List<int> parent,
      int offset,
      bool featured,
      bool onSale}) async {
    Map<String, dynamic> payload = {};
    // page: currentPage, status: "publish"
    ({
      'page': page,
      'per_page': perPage,
      'search': search,
      'after': after,
      'before': before,
      'exclude': exclude,
      'include': include,
      'offset': offset,
      'order': order,
      'orderby': orderBy,
      'parent': parent,
      'parent_exclude': parentExclude,
      'slug': slug,
      'status': status,
      'type': type,
      'sku': sku,
      'featured': featured,
      'category': category,
      'tag': tag,
      'shipping_class': shippingClass,
      'attribute': attribute,
      'attribute_term': attributeTerm,
      'tax_class': taxClass,
      'on_sale': onSale,
      'min_price': minPrice,
      'max_price': maxPrice,
      'stock_status': stockStatus,
    }).forEach((k, v) {
      if (v != null) payload[k] = v.toString();
    });

    showLog("Parameters: " + payload.toString());
    List<WooProduct> products = [];
    _setApiResourceUrl(path: 'products', queryParameters: payload);
    final response = await get(queryUri.toString());
    showLog('response gotten : ' + response.toString());
    showLog('this is the queri uri : ' + queryUri.toString());
    // for(var p in response){
    //   var prod = WooProduct.fromJson(p);
    //   print('product gotten here : '+prod.name.toString());
    //   products.add(prod);
    // }
    return products;
  }

  Future<WooProduct> getProductImageById({int productid}) async {
    setState(ViewState.BUSY);
    showLog('selected id$productid');
    productById = await wooCommerce.getProductById(id: productid);
    // print('selected${productById}');
    productById.images.isNotEmpty
        ? imagesrc.add(productById.images[0].src)
        : imagesrc.add('$baseUrl/wp-content/uploads/2022/05/PP019.jpg');
    //imagesrc.add(productById.images[0].src);
    showLog('image src ${imagesrc.length}');
    setState(ViewState.IDLE);
    return productById;
  }

  Future<WooProduct> getProductCategoryName(
      {List<dynamic> productcategryId}) async {
    try {
      for (int i = 0; i < productcategryId.length; i++) {
        final result =
            await wooCommerce.getProductById(id: productcategryId[i].toInt());
        categoryName.add(result.categories[0].id);
      }
      return productById;
    } catch (e) {
      return e;
    }
  }

  Future<WooCustomer> getcustomerDetails() async {
    if (isShowProgress) setState(ViewState.BUSY);
    final userId = await wooCommerce.fetchLoggedInUserId();
    result = await wooCommerce.getCustomerById(id: userId);
    //customerDetails=result;
    showLog('customerDEtails${result.email}');
  }

  // Future<WooCustomer> getCustumerInfo() async {
  //   showLog("getCustumerInfo :");
  //   // try{
  //   //
  //   //
  //   //
  //   //
  //   //   if (isShowProgress) setState(ViewState.BUSY);
  //   //   customerDetails = await wooCommerce.getCustomerById(id: userId);
  //   //   setState(ViewState.IDLE);
  //   //   print(customerDetails);
  //   //  return customerDetails;
  //   //
  //   //
  //   // }catch(e){
  //   //   print(e);
  //   // }
  //   if (isShowProgress) setState(ViewState.BUSY);
  //   final userId = await wooCommerce.fetchLoggedInUserId();
  //   final myprofile = await wooCommerce.getCustomerById(id: userId);
  //   setState(ViewState.IDLE);
  //   showLog(userId);
  //   return myprofile;
  // }
  //
  Future<WooCustomer> getCustomerDetails() async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);

      final userId = await wooCommerce.fetchLoggedInUserId();
      if (userId == null) {
        print("No logged-in user found.");
        return null;
      }

      WooCustomer customerDetails = await wooCommerce.getCustomerById(id: userId);

      print("Customer Details: ${customerDetails.email}");

      setState(ViewState.IDLE);
      return customerDetails;
    } catch (error) {
      print("Error fetching customer details: $error");
      setState(ViewState.IDLE);
      return null;
    }
  }

  Future<WooCustomer> getCustomerInfo() async {
    try {
      print("Fetching Customer Info...");

      if (isShowProgress) setState(ViewState.BUSY);

      final userId = await wooCommerce.fetchLoggedInUserId();
      if (userId == null) {
        print("No logged-in user found.");
        return null;
      }

      WooCustomer myProfile = await wooCommerce.getCustomerById(id: userId);

      setState(ViewState.IDLE);
      print("User ID: $userId");
      return myProfile;
    } catch (error) {
      print("Error fetching customer info: $error");
      setState(ViewState.IDLE);
      return null;
    }
  }


  Future<List<WooProduct>> getcategoryProduct({
    String categoryId,
    int currentPage,
  }) async {
    try {
      // Set the state to BUSY to indicate loading
      setState(ViewState.BUSY);

      // Log categoryId and currentPage types to confirm correct types
      showLog('Fetching products for categoryId: $categoryId (type: ${categoryId.runtimeType}), currentPage: $currentPage (type: ${currentPage.runtimeType})');

      // Fetch products directly with categoryId as a String
      categoryProduct = await wooCommerce.getProducts(
        category: categoryId, // Now using categoryId directly as a String
        page: currentPage,
        perPage: 10,
      );

      // Log the current page and fetched products
      showLog('Products fetched for categoryId: $categoryId, currentPage: $currentPage');

      // Set the state to IDLE to indicate loading is complete
      setState(ViewState.IDLE);
    } catch (e) {
      // Log any errors encountered during the fetching process
      showLog('Error fetching products for categoryId: $categoryId, Error: $e');

      // Ensure the state is set to IDLE even if there's an error
      setState(ViewState.IDLE);
    }
  }


  getCategoryList(int parentId) async {
    ParentcategoryList =
        await wooCommerce.getProductCategories(parent: parentId);
  }

  Future<void> getCategoryDetailsWithProducts(int parentId, String categoryId, int currentPage) async {
    try {
      // Set the state to BUSY to indicate loading
      setState(ViewState.BUSY);

      // Log the parentId and categoryId for debugging
      showLog('Fetching details for parentId: $parentId, categoryId: $categoryId, currentPage: $currentPage');

      // First, fetch the subcategories (ParentcategoryList)
      await wooCommerce.getProductCategories(parent: parentId); // Pass parentId to get subcategories
      showLog('Subcategories fetched for parentId: $parentId');

      // Then, fetch the products for the given category, including pagination
      await wooCommerce.getProducts(
        category: categoryId,
        page: currentPage, // Pass the currentPage to support pagination
        perPage: 10, // You can adjust this number based on your needs
      );
      showLog('Products fetched for categoryId: $categoryId, currentPage: $currentPage');

      // Set the state to IDLE to indicate that fetching is complete
      setState(ViewState.IDLE);

    } catch (e) {
      // Log any errors encountered during the fetching process
      showLog('Error fetching category details: $e');

      // Ensure the state is set to IDLE even if there's an error
      setState(ViewState.IDLE);
    }
  }


  // Future<List<WooProduct>> getcategoryProduct({String categoryId, int currentPage}) async {
  //   try {
  //     setState(ViewState.BUSY); // Set loading state
  //     categoryProduct = await wooCommerce.getProducts(
  //         category: categoryId, page: currentPage, perPage: 10);
  //
  //     // Debugging: Check if data was fetched
  //     if (categoryProduct.isEmpty) {
  //       showLog('No products found for category $categoryId');
  //     } else {
  //       showLog('Loaded ${categoryProduct.length} products for category $categoryId');
  //     }
  //   } catch (e) {
  //     showLog('Error fetching products: $e');
  //   } finally {
  //     // Ensure loading state is reset even if an error occurs
  //     setState(ViewState.IDLE);
  //   }
  // }
  //
  // Future<void> getCategoryList(int parentId) async {
  //   try {
  //     setState(ViewState.BUSY);
  //
  //     // Fetch the categories
  //     ParentcategoryList = await wooCommerce.getProductCategories(parent: parentId);
  //
  //     // Log each category's details for debugging
  //     ParentcategoryList.forEach((category) {
  //       showLog('Category ID: ${category.id}, Name: ${category.name}, Display: ${category.display}');
  //     });
  //
  //     // Additional debugging: check if the list is empty
  //     if (ParentcategoryList.isEmpty) {
  //       showLog('No categories found for parent ID $parentId');
  //     }
  //   } catch (e) {
  //     showLog('Error fetching categories: $e');
  //   } finally {
  //     setState(ViewState.IDLE);
  //   }
  // }



  Future<bool> userLogin(
      BuildContext context, String username, String password) async {
    try {
      setState(ViewState.BUSY);
      WooCustomer login = await wooCommerce.loginCustomer(
          username: username, password: password);
      showLog('login responce $login.');
      if (login.id != null) {
        await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
        await PreferenceHelper.setString(PreferenceConst.userId,
            middleWare.validString(login.id.toString()));
        await PreferenceHelper.setString(PreferenceConst.profileImage,
            middleWare.validString(login.avatarUrl.toString()));
        await PreferenceHelper.setString(PreferenceConst.userLastName,
            middleWare.validString(login.lastName.toString()));

        await PreferenceHelper.setString(PreferenceConst.userMobileNumber,
            middleWare.validString(login.billing.phone.toString()));
        await PreferenceHelper.setString(
            PreferenceConst.userName, middleWare.validString(login.username));
        await PreferenceHelper.setString(PreferenceConst.userFirstName,
            middleWare.validString(login.firstName));
        await PreferenceHelper.setString(PreferenceConst.userBillingFirstName,
            middleWare.validString(login.billing.firstName));
        await PreferenceHelper.setString(
            PreferenceConst.userEmail, middleWare.validString(login.email));
        await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, true);
        setState(ViewState.IDLE);
        return true;
      }
    } catch (e) {
      setState(ViewState.IDLE);
      showSnackBar(context, content: Text('Invalid username and password'));
      return false;
      //print("exception $e");
    }
  }

  /// create user for woocomerce plugin
  Future<bool> createwoocustomer(BuildContext context, String username,
      String password, String email) async {
    try {
      final user = WooCustomer(
        username: username,
        password: password,
        email: email,
        //  billing:Billing(phone: MobileNumber)
      );
      showLog("user created $user");
      var result = await wooCommerce.createCustomer(user);
      showLog("user created or not here $result");
      return true;
    } catch (e) {
      showLog("exception chk $e");
      return false;
    }
  }

 /// Create WooCommerce customer for social logins (using only username and email)
 Future<bool> createWooCustomerForSocialLogin(
     BuildContext context, String username, String email, {String firstName, String lastName, String avatarUrl}) async {
   try {
     // Set state to BUSY while the process is ongoing
     setState(ViewState.BUSY);

     // Create a WooCustomer object with the provided social login details
     final user = WooCustomer(
       username: username,
       email: email,
       firstName: firstName ?? '',
       lastName: lastName ?? '',
       avatarUrl: avatarUrl ?? '',
     );

     showLog("Social login user created: $user");

     // Call the WooCommerce API to create the customer
     var result = await wooCommerce.createCustomer(user);

     // Log the result of the API call
     showLog("WooCommerce customer creation result for social login: $result");

     // Set the state back to IDLE after completion
     setState(ViewState.IDLE);

     // Return success if the user is created successfully
//      return result != null && result.id != null;
   } catch (e) {
     // Set the state back to IDLE in case of error
     setState(ViewState.IDLE);

     // Log any exceptions that occur
     showLog("Exception during social login customer creation: $e");

     // Show error message to the user
     showSnackBar(context, content: Text('Failed to create user. Please try again.'));

     // Return false if an error occurs
     return false;
   }
 }


  Future<WooCustomer> updateBillingaddress(
    BuildContext context,
    String firstName,
    String lastName,
    String address1,
    String address2,
    String Country,
    String state,
    String city,
    String postcode,
    String phone,
    String email,
  ) async {
    try {
      final user = WooCustomer();
      setState(ViewState.BUSY);
      // var firstname=user.billing.firstName;
      final userId = await wooCommerce.fetchLoggedInUserId();

      result = await wooCommerce.updateCustomer(id: userId, data: {
        "billing": {
          "first_name": firstName,
          "last_name": lastName,
          "phone": phone,
          "company": '',
          "address_1": address1,
          "address_2": address2,
          "city": city,
          "postcode": postcode,
          "country": Country,
          "state": state,
          "email": email
        },
      });
      setState(ViewState.IDLE);
      showLog("user billing address updated $result");
      return result;
    } catch (e) {
      showLog("Not Updated $e");
      return null;
    }
  }

  // Future<WooCustomer>  updateprofileurl() async {
  //   final userId = await wooCommerce.fetchLoggedInUserId();
  //   print('userId${userId}');
  //   WooCustomer update=await wooCommerce.updateCustomer(id: userId,data: {
  //     "avatar_url" : 'https://lh3.googleusercontent.com/a-/AFdZucpUbui9HDHnlBs9ZwzoD52I5Q2hFpfvONFeZHLQ=s96-c',
  //    // "avatar_url" : "https://lh3.googleusercontent.com/a-/AFdZucpUbui9HDHnlBs9ZwzoD52I5Q2hFpfvONFeZHLQ=s96-c"
  //   });
  //   print('updateavater${update.avatarUrl}');
  // }

  // 'first_name':firstName,
  // 'user.billing.last_name':user.billing.lastName,
  // 'company':user.billing.company,'address_1':user.billing.address1,'address_2':user.billing.address2,'city':user.billing.city,'state':user.billing.state,'postcode':user.billing.postcode,
  // 'country':user.billing.country,'email':user.billing.email,'phone':user.billing.phone
  Future<WooCustomer> updateShipingaddress(
    BuildContext context,
    String firstName,
    String lastName,
    String address1,
    String address2,
    String city,
    String state,
    String Country,
    String postcode,
  ) async {
    try {
      final user = WooCustomer();
      setState(ViewState.BUSY);
      // var firstname=user.billing.firstName;
      final userId = await wooCommerce.fetchLoggedInUserId();

      result = await wooCommerce.updateCustomer(id: userId, data: {
        "shipping": {
          "first_name": firstName,
          "last_name": lastName,
          "company": '',
          "address_1": address1,
          "address_2": address2,
          "city": city,
          "postcode": postcode,
          "country": Country,
          "state": state,
          "phone": ''
        }
      });
      setState(ViewState.IDLE);
      showLog("user shipping address updated $result");
      return result;
    } catch (e) {
      showLog("Not Updated $e");
      return null;
    }
  }

  // async {
  //
  //   final userId = await wooCommerce.fetchLoggedInUserId();
  //   WooCustomer updatecustomer=await wooCommerce.updateCustomer(id:userId ,data : {'last_name':lastName, 'first_name': firstName,});
  //
  //   print("updatecustomer value:${updatecustomer}");
  // }

  Future<WooCustomer> updateCustomer(BuildContext context, String FirstName,
      String lastName, String email, String phone, String password) async {
    // var body;
    // body= WooCustomer.fromJson(jsonDecode(body) as Map<String, dynamic>);
    setState(ViewState.BUSY);
    final userId = await wooCommerce.fetchLoggedInUserId();
    result = await wooCommerce.updateCustomer(id: userId, data: {
      "first_name": FirstName,
      "email": email,
      "last_name": lastName,
      "password": password,
      "billing": {
        "phone": phone,
      },
    });
    setState(ViewState.IDLE);
    showLog("updatecustomer value:$result");
    return result;
  }

  @override
  Future<List<WooCoupon>> getCoupons() async {
    try {
      var response = await wooCommerce.getCoupons(page: 1, perPage: 5);
      showLog(response.toString());
      return null;
//      return Coupons.getListCoupons(response);
    } catch (e) {
      throw e;
    }
  }


  Future<WooCustomer> getcustomerbyid() async {
    try {
      setState(ViewState.BUSY);
      final userid = await wooCommerce.fetchLoggedInUserId();
      result = await wooCommerce.getCustomerById(id: userid);
      var phone = result.billing.phone;

      setState(ViewState.IDLE);
      showLog('Customerdetails:$result');
      return result;
    } catch (e) {
      showLog('exception:$e');

      // WooCommerceError err =
      // WooCommerceError.fromJson(json.decode(response.body));
      // throw err;
    }
  }

  // Future<WooCartItem> getMyCartItems() async {
  //   try {
  //     setState(ViewState.BUSY);
  //     myCartList = await wooCommerce.getMyCartItems();
  //     setState(ViewState.IDLE);
  //     print('my cart status:${myCartList}');
  //   } catch (e) {
  //     print('exception:${e}');
  //
  //     // WooCommerceError err =
  //     // WooCommerceError.fromJson(json.decode(response.body));
  //     // throw err;
  //   }
  //   ;
  // }

  Future deletCartItem(String itemKey) async {
    // setState(ViewState.BUSY);
    var responce = await wooCommerce.deleteMyCartItem(key: itemKey);
    //  setState(ViewState.IDLE);
    showLog('delete cart item $responce');
  }

  Future<WooCartItem> addToMyCart(String itemId, String quantity) async {
    try {
      setState(ViewState.BUSY);
      var cartitem =
          await wooCommerce.addToMyCart(itemId: itemId, quantity: quantity);
      setState(ViewState.IDLE);
    } catch (e) {
      showLog('exception:$e');
      // WooCommerceError err =
      // WooCommerceError.fromJson(json.decode(response.body));
      // throw err;
    }
  }

  Future<WooOrder> listallorders(int customerId) async {
    try {
      setState(ViewState.BUSY);
      customerOrder = await wooCommerce.getOrderById(customerId);
      showLog(' object$customerOrder');
      setState(ViewState.IDLE);
      return customerOrder;
    } catch (e) {
      showLog('exception $e');
    }
  }

  Future<AddToCartModel> customaddToMyCart(
      {@required String itemId,
      @required String quantity,
      @required String uploadtype,
      List<WooProductVariation> variations}) async {
    isShowProgress = false;
    Map<String, dynamic> data = {
      'id': itemId,
      'quantity': quantity,
      'uploadtype': uploadtype,
    };
    showLog('map data $data');
    showLog('url data ${baseUrl + '/wp-json/wc/store/' + 'cart/items'}');

    if (variations != null) data['variations'] = variations;
    await getAuthTokenFromDb();
    _urlHeader['Authorization'] = 'Bearer ' + _authToken;
    final response = await post(baseUrl + '/wp-json/wc/store/' + 'cart/items',
        headers: _urlHeader, body: data);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final jsonStr = json.decode(response.body);
      showLog('added to my cart : ' + jsonStr.toString());
      isShowProgress = true;
      return AddToCartModel.fromJson(jsonStr);
    } else {
      showLog('error');
      // WooCommerceError err =
      // WooCommerceError.fromJson(json.decode(response.body));
      // throw err;
    }
  }

  Future<List<GetCartItemsModel>> customeGetMyCartItems() async {
    setState(ViewState.BUSY);
    await getAuthTokenFromDb();
    _urlHeader['Authorization'] = 'Bearer ' + _authToken;
    final response = await get(baseUrl + '/wp-json/wc/store/' + 'cart/items',
        headers: _urlHeader);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final jsonStr = json.decode(response.body);
      totalPrice = 0;
      //  print('response gotten : '+response.toString());
      for (var p in jsonStr) {
        var prod = GetCartItemsModel.fromJson(p);
        // print('prod gotten here : '+prod.name.toString());
        MyCartList.add(prod);

        totalPrice = totalPrice + int.parse(prod.totals.lineSubtotal);
      }
      setState(ViewState.IDLE);
      showLog('account user fetch : ' + '$totalPrice');
      return MyCartList;
    } else {
      showLog(' error : ' + response.body);
      // WooCommerceError err =
      // WooCommerceError.fromJson(json.decode(response.body));
      // throw err;
    }
  }

  updateCartItem(String cartItemKey, int itemId, int quantity) async {
    setState(ViewState.BUSY);
    WooCartItem updateCartItem = await wooCommerce.updateMyCartItemByKey(
        key: cartItemKey, id: itemId, quantity: quantity);
    showLog('update cart items${updateCartItem.price}');

    setState(ViewState.IDLE);
  }

  // Future<List<WooOrder>> getCustomerOrders() async {
  //   setState(ViewState.BUSY);
  //   final userId = await wooCommerce.fetchLoggedInUserId();
  //   showLog('userid$userId');
  //   getMyOrderList = await wooCommerce.getOrders(customer: userId);
  //   showLog('getCustomerOrders$getMyOrderList');
  //   setState(ViewState.IDLE);
  // }

  Future<List<WooOrder>> getCustomerOrders() async {
    setState(ViewState.BUSY);
    try {
      final userId = await wooCommerce.fetchLoggedInUserId();
      showLog('Fetched User ID: $userId');

      getMyOrderList = await wooCommerce.getOrders(customer: userId);
      showLog('Fetched Orders: ${getMyOrderList.length} orders found.');

      if (getMyOrderList.isEmpty) {
        showLog('No orders found for User ID: $userId');
      }
    } catch (e) {
      showLog('Error fetching orders: $e');
    } finally {
      setState(ViewState.IDLE);
    }
    return getMyOrderList;
  }


  Future<WoocartForCkeckoutModel> getCartListForCheckout() async {
    setState(ViewState.BUSY);
    await getAuthTokenFromDb();
    _urlHeader['Authorization'] = 'Bearer ' + _authToken;
    // WooCart cart;
    final response =
        await get(baseUrl + URL_STORE_API_PATH + 'cart', headers: _urlHeader);
    showLog('response gotten : ' + response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final jsonStr = json.decode(response.body);
      getcartForCheckout = WoocartForCkeckoutModel.fromJson(jsonStr);

      showLog('cart list${getcartForCheckout.items.length}');
      setState(ViewState.IDLE);
      return getcartForCheckout;
    } else {
      showLog(' error : ' + response.body);
      WooCommerceError err =
          WooCommerceError.fromJson(json.decode(response.body));
      throw err;
    }
  }

  // Future<WooCart> getCartListForCheckout() async {
  //   setState(ViewState.BUSY);
  //   getcartForCheckout = await wooCommerce.getMyCart();
  //   print('getcartForCheckout${getcartForCheckout}');
  //   setState(ViewState.IDLE);
  // }

  Future<List<GetCustomerOrderModel>> customeGetOrderList(int id) async {
    setState(ViewState.BUSY);
    await getAuthTokenFromDb();
    // _urlHeader['Authorization'] = 'Bearer '+_authToken;
    showLog('currenly there1');
    var map = {
      'ConsumerKey': consumerKey,
      'ConsumerSecret': consumerSecret,
      'Version': '1.0',
    };
    final response =
        await get('$baseUrl/wp-json/wc/v3/orders?customer=22754', headers: map);
    showLog('currenly there2');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final jsonStr = json.decode(response.body);
      //  print('response gotten : '+response.toString());
      for (var p in jsonStr) {
        var prod = GetCustomerOrderModel.fromJson(p);
        // print('prod gotten here : '+prod.name.toString());
        MyOrderList.add(prod);
      }
      setState(ViewState.IDLE);
      showLog('account user fetch : ' + jsonStr.toString());
      return MyOrderList;
    } else {
      showLog(' error : ' + response.body);
      // WooCommerceError err =
      // WooCommerceError.fromJson(json.decode(response.body));
      // throw err;
    }
  }

  Future<BookUplodeTypeModel> getBookType() async {
    setState(ViewState.BUSY);
    final userId = await wooCommerce.fetchLoggedInUserId();
    showLog('currenly there1 $userId');
    var map = {"user_id": userId};
    final response = await post(
        Uri.parse('$baseUrl/wp-json/custom-api/get-cart-meta'),
        body: json.encode(map));
    showLog('response ${response.body}');
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return compute(bookUplodeTypeModelFromJson, response.body);
    } else {
      showLog(' error : ' + response.body);
    }
  }

  getbooktype() async {
    bookUplodeTypeModel = await getBookType();
    bookUplodeTypeModel.message.toLowerCase() == "cart is empty"
        ? null
        : bookTypeList = bookUplodeTypeModel.data;
  }

  // Future<List<WooPaymentGateway>> getPaymentGateways() async {
  //   setState(ViewState.BUSY);
  //   final result = await wooCommerce.getPaymentGateways();
  //   showLog('text${result.length}');
  //
  //   for (int i = 0; i < result.length; i++) {
  //     showLog("result[i] ${result[i].title}");
  //     showLog(
  //         "${int.parse(getcartForCheckout.totals.totalPrice.toString()) / 100}");
  //
  //     if (result[i].enabled == true) {
  //       // Exclude PhonePe from the list
  //       if (result[i].title.toLowerCase().contains('phonepe')) {
  //         continue; // Skip PhonePe
  //       }
  //
  //       if (result[i].title.toLowerCase().contains('cash on delivery')) {
  //         int ebookvalue = bookTypeList.indexWhere((f) =>
  //         f.type.toLowerCase() == 'both' ||
  //             f.type.toLowerCase() == 'ebook');
  //         if (ebookvalue == -1 &&
  //             int.parse(getcartForCheckout.totals.totalPrice.toString()) / 100 >
  //                 100) {
  //           wooPaymentGateway.add(result[i]);
  //         }
  //       } else {
  //         wooPaymentGateway.add(result[i]);
  //       }
  //     }
  //   }
  //
  //   setState(ViewState.IDLE);
  //   return wooPaymentGateway;
  // }

  Future<List<WooPaymentGateway>> getPaymentGateways(BuildContext context) async {
    setState(ViewState.BUSY);
    final result = await wooCommerce.getPaymentGateways();
    showLog('Payment gateways found: ${result.length}');
    bool isCodSkipped = false; // Flag to indicate COD was skipped

    for (int i = 0; i < result.length; i++) {
      showLog("Payment Gateway: ${result[i].title}, Enabled: ${result[i].enabled}");

      if (result[i].enabled == true) {
        if (result[i].title.toLowerCase().contains('phonepe')) {
          showLog("Skipping PhonePe");
          continue;
        }

        if (result[i].title.toLowerCase().contains('cash on delivery')) {
          showLog("Processing Cash on Delivery option");

          int ebookvalue = bookTypeList.indexWhere((f) =>
          f.type.toLowerCase() == 'both' || f.type.toLowerCase() == 'ebook');

          double totalPriceInCents = double.tryParse(getcartForCheckout.totals.totalPrice.toString()) ?? 0;
          double totalPriceInDollars = totalPriceInCents / 100;
          showLog("Parsed Total Price (in dollars): $totalPriceInDollars");

          if (ebookvalue == -1 && totalPriceInDollars >= 200) {
            wooPaymentGateway.add(result[i]);
            showLog("Added Cash on Delivery option (Total Price > 200)");
          } else {
            isCodSkipped = true; // COD skipped
            showLog("Skipped Cash on Delivery option (Total Price <= 200)");
          }
        } else {
          wooPaymentGateway.add(result[i]);
          showLog("Added other payment gateway: ${result[i].title}");
        }
      }
    }

    setState(ViewState.IDLE);

    // If COD skipped, show a dialog in the context
    if (isCodSkipped) {
      Future.microtask(() {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Cash on Delivery Unavailable'),
            content: Text('Cash on Delivery is available only for orders above 200.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
      });
    }

    return wooPaymentGateway;
  }

  ///plugin create order
/*
  Future<WooOrder> createOrder({
    List<WoocartForCkeckoutModelItem> items,
    List<ShippingRateShippingRate> shippingrates,
    String phone,
    address_1,
    address_2,
    city,
    country,
    email,
    first_name,
    last_name,
    postcode,
    state,
    WooOrderPayloadBilling billingAddress,
    String payment_method_title,
    payment_method,
    currency,
    customer_note,
    bool set_paid,
    //  String status,
    //  String feeLineTitle,
  }) async {
    try {
      setState(ViewState.BUSY);
      final customer_id = await wooCommerce.fetchLoggedInUserId();
      // print('customerId${customer_id}');
      items.forEach((element) {
        line_items.add(LineItems(
          productId: element.id,
          quantity: element.quantity,
        ));
      });
      print('shippingrates;${shippingrates[0]}');
      shippingrates.forEach((element) {
        shipping_lines.add(ShippingLines(
          total: element.price == null
              ? null
              : (int.parse(element.price) / 100).toString(),
          methodTitle: element.name == null ? null : element.name,
          methodId: "wbs",
        ));
      });
      //   coupon_lines.add(WooOrderPayloadCouponLines(code:"flat50" ));
      // print('shippingrates;${coupon_lines[0].code}');
      // feeLineTitle.contains('Cash on Delivery (COD)')?
      // fee_lines.add(WooOrderPayloadFeeLines(total: "20",name: feeLineTitle)):fee_lines;
      // print('fee_lines;${fee_lines[0]}');
      final plaseOrder = WooOrderPayload(
        shipping: WooOrderPayloadShipping(
          address1: address_1,
          address2: address_2,
          city: city,
          country: country,
          firstName: first_name,
          lastName: last_name,
          postcode: postcode,
          state: state,
        ),
        billing: billingAddress,
        customerNote: customer_note,
        currency: currency,
        customerId: customer_id,
        paymentMethod: payment_method,
        lineItems: line_items,
        shippingLines: shipping_lines,
        feeLines: fee_lines,
        //  status:status ,
        //couponLines:couponLine,
        // parentId:parentId ,
        paymentMethodTitle: payment_method_title,
        setPaid: set_paid,
      );
      print('plaseOrder:${plaseOrder}');
      try {
        wooOrder = await wooCommerce.createOrder(plaseOrder);

        print('wooOrderId${wooOrder.id}');
        print('wooOrder${wooOrder}');
        // print('wooOrderId${wooOrder.shippingLines[0].total}');
        // print('wooOrderId${wooOrder.feeLines[0].total}');
        final cartList = await wooCommerce.deleteAllMyCartItems();
        print('cart list${cartList}');
        setState(ViewState.IDLE);
        return wooOrder;
      } catch (e) {
        print('exception${e}');
      }
    } catch (e) {
      return e;
    }
  }
*/

  ///create custome order
//WooCreateOrderModel

/*  Future<WooCreateOrderModel> woocreateOrder({
    List<WoocartForCkeckoutModelItem> items,
    List<ShippingRateShippingRate> shippingrates,
    String phone,
    address_1,
    address_2,
    city,
    country,
    email,
    first_name,
    last_name,
    postcode,
    state,
    couponCode,
    WooOrderPayloadBilling billingAddress,
    String payment_method_title,
    payment_method,
    currency,
    customer_note,
//   bool set_paid,
  }) async {
    setState(ViewState.BUSY);
    final customer_id = await wooCommerce.fetchLoggedInUserId();
    items.forEach((element) {
      line_items.add(LineItems(
        productId: element.id,
        quantity: element.quantity,

      ));
    });
    shippingrates.forEach((element) {
      shipping_lines.add(ShippingLines(
        total: element.price == null
            ? null
            : (int.parse(element.price) / 100).toString(),
        methodTitle: element.name == null ? null : element.name,
        methodId: "wbs",
      ));
    });
    meta_data.add(
        WooOrderPayloadMetaData(key: "upload_type", value: "print"));
    // print('data${meta_data}');
    coupon_lines.add(WooOrderPayloadCouponLines(code: couponCode));
    //   coupon_lines.add(WooOrderPayloadCouponLines(code:"flat50" ));
    // print('shippingrates;${coupon_lines[0].code}');
    // fee_lines.add(WooOrderPayloadFeeLines(total: "20",name: feeLineTitle)):fee_lines;
    // print('fee_lines;${fee_lines[0]}');
    final plaseOrder = WooOrderPayload(
      shipping: WooOrderPayloadShipping(
        address1: address_1,
        address2: address_2,
        city: city,
        country: country,
        firstName: first_name,
        lastName: last_name,
        postcode: postcode,
        state: state,
      ),
      billing: billingAddress,
      customerNote: customer_note,
      currency: currency,
      customerId: customer_id,
      paymentMethod: payment_method,
      lineItems: line_items,
      shippingLines: shipping_lines,
      feeLines: fee_lines,
      //  status:status ,
      //couponLines:couponLine,
      couponLines: coupon_lines != null ? coupon_lines : null,
      // parentId:parentId ,
      paymentMethodTitle: payment_method_title,
      //setPaid: set_paid,
      metaData: meta_data,
    );

    try {
      print('billing address:${plaseOrder.customerNote}');
      final encodedata = jsonEncode(plaseOrder);
      // wooCreateOrderModel = await post("http://pragati.ulektz.com/wp-json/custom-api/create-order", body: enccode1);
      final result = await post(
          Uri.parse(baseUrl + '/wp-json/custom-api/create-order'),
          headers: _urlHeader,
          body: encodedata);
      if (result.statusCode >= 200 && result.statusCode < 300) {
        final jsonStr = json.decode(result.body);
       // print('response:${}');
        wooCreateOrderModel = WooCreateOrderModel.fromJson(jsonStr);
        print('order noter:${jsonStr}');
        setState(ViewState.IDLE);
      } else {
        print('error');
        // WooCommerceError err =
        // WooCommerceError.fromJson(json.decode(response.body));
        // throw err;
      }

      return wooCreateOrderModel;
    } catch (e) {
      print('exception${e}');
    }
  }*/
  Future<bool> getPhonepeorderStatus(String checksum, String orderid) async {
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'X-VERIFY': checksum,
      'X-MERCHANT-ID': 'PRAGATIBOOKCENTREONLINE'
    };
    final result = await get(
      Uri.parse(
          "https://api.phonepe.com/apis/hermes/pg/v1/status/PRAGATIBOOKCENTREONLINE/$orderid"),
      headers: header,
    );
    print("phonepe order status ${result.body}");
    if (result.statusCode >= 200 && result.statusCode < 300) {
      final jsonStr = json.decode(result.body);
      phonepeorderstatus = jsonStr['data']['state'];
      showLog('order noter:$phonepeorderstatus');
      showLog('order noter:$jsonStr');
    } else {
      showLog('error');
    }
    return true;
  }

  Future<bool> callPhonepe(String bodydata, String checksum) async {
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'X-VERIFY': checksum,
      'X-CALLBACK-URL': 'https://www.pragationline.com/test.php',
      //'X-CALL-MODE' : 'POST'
    };
    var map = jsonEncode({"request": bodydata});
    final result = await post(
        Uri.parse("https://api.phonepe.com/apis/hermes/pg/v1/pay"),
        headers: header,
        body: map);
    print("phonepe result ${result.body}");
    if (result.statusCode >= 200 && result.statusCode < 300) {
      final jsonStr = json.decode(result.body);
      phonepeUrl = jsonStr['data']['instrumentResponse']['redirectInfo']['url'];
      showLog('order noter:$jsonStr');
    } else {
      showLog('error');
    }
    return true;
  }

  ///create order customice order model
  Future<WooCreateOrderModel> wooCreateOrder(
      {BuildContext context,
        List<WoocartForCkeckoutModelItem> items,
      List<ShippingRateShippingRate> shippingrates,
      List<Datum> bookTypeList,
      String phone,
      address_1,
      address_2,
      city,
      country,
      email,
      first_name,
      last_name,
      postcode,
      state,
      couponCode,
      bookType,
      WooOrderPayloadBillingModel billingAddress,
      String payment_method_title,
      payment_method,
      currency,
      customer_note,
      String Gstprice,
      double roundoff
//   bool set_paid,
      }) async {
    setState(ViewState.BUSY);
    final customerId = await wooCommerce.fetchLoggedInUserId();
    meta_data
        .add(WooOrderPayloadMetaDataModel(key: "uploadtype", value: bookType));
    if (Gstprice != "") {
      fee_lines.add(WooOrderPayloadFeeLinesModel(
        name: "GST",
        total: Gstprice,
      ));
    }
    print("roundoff value 1 $roundoff");
    if (roundoff > 0) {
      fee_lines.add(WooOrderPayloadFeeLinesModel(
        name: "Rounding Off",
        total: roundoff.toString(),
      ));
    }
    // ✅ Add COD fee **only** if the payment method is "cod"
    if (payment_method == "cod") {
      fee_lines.add(WooOrderPayloadFeeLinesModel(
        name: "Cash on Delivery Fee",
        total: "30.00",  // Adjust fee amount if needed
      ));
    }

    print("roundoff value $roundoff");
    bookTypeList.forEach((element) {
      meta_data1.add(WooOrderPayloadMetaDataModel(
        key: "uploadtype",
        value: element.type,
      ));
    });

    items.asMap().forEach((index, element) {
      line_items.add(LineItemsModel(
        productId: element.id,
        quantity: element.quantity,
        //metaData:[meta_data1.elementAt(index)],
        metaData: getmeta(bookTypeList, element, index),
      ));
    });
    shippingrates.forEach((element) {
      shipping_lines.add(ShippingLinesModel(
        total: element.price == null
            ? null
            : (int.parse(element.price) / 100).toString(),
        methodTitle: element.name == null ? null : element.name,
        methodId: "wbs",
      ));
    });

    print('data:${meta_data1.elementAt(0)}');
    coupon_lines.add(WooOrderPayloadCouponLinesModel(code: couponCode));
    //   coupon_lines.add(WooOrderPayloadCouponLines(code:"flat50" ));
    // print('shippingrates;${coupon_lines[0].code}');
    // fee_lines.removeWhere((fee) => fee.name.trim().toLowerCase() == 'Cash on delivery');
    if (fee_lines.isNotEmpty) {
      print('fee_lines;${fee_lines[0]}');
    } else {
      print('fee_lines is empty');
    }

    print('Billing Address: $billingAddress');
    print('Customer Note: $customer_note');
    print('Currency: $currency');
    print('Customer ID: $customerId');
    print('Payment Method: $payment_method');

    meta_data.add(WooOrderPayloadMetaDataModel(
      key: "additional_info",
      value: "via Mobile Phone",
    ));


    final plaseOrder = WooOrderPayloadModel(
      shipping: WooOrderPayloadShippingModel(
        address1: address_1,
        address2: address_2,
        city: city,
        country: country,
        firstName: first_name,
        lastName: last_name,
        postcode: postcode,
        state: state,
      ),
      // billing: WooOrderPayloadBillingModel(
      //   address1: address_1,
      //   address2: address_2,
      //   city: city,
      //   country: country,
      //   firstName: first_name,
      //   lastName: last_name,
      //   postcode: postcode,
      //   state: state,
      //   // phone: phone,
      //   email: email
      //
      // ) ,
      // feeLines: [ // Wrap in a list
      //   WooOrderPayloadFeeLinesModel(
      //     metaData: meta_data, // Ensure total is defined in WooOrderPayloadFeeLinesModel
      //   ),
      // ],
      // shippingLines: [ // Wrap in a list
      //   ShippingLinesModel(
      //
      //   )
      // ],
      // lineItems: [
      //   LineItemsModel()
      // ] ,
        billing: billingAddress,
        customerNote: customer_note,
        currency: currency,
        customerId: customerId,
        // paymentMethod: payment_method,
        paymentMethod: payment_method == "razorpay"
          ? "Credit Card/Debit Card/NetBanking/UPI/Mobile Wallets (via Mobile Phone)"
            : payment_method ,
        lineItems: line_items,
        shippingLines: shipping_lines,
        feeLines: fee_lines,
        // //  status:status ,
        //couponLines:couponLine,
        couponLines: coupon_lines != null ? coupon_lines : null,
        metaData: meta_data,
        // parentId:parentId ,
      paymentMethodTitle: payment_method_title.contains("Cash on Delivery (COD)")
          ? payment_method_title + " (via Mobile Phone)"
          : payment_method_title,


      // //setPaid: set_paid,

    );

    try {

      showLog("placeOrder: $plaseOrder");
      final encodedata = jsonEncode(plaseOrder);
      // wooCreateOrderModel = await post("http://pragati.ulektz.com/wp-json/custom-api/create-order", body: enccode1);
      showLog("placeOrder1: $encodedata");
      log('plaseorder  ${plaseOrder.toString()}');
      log(baseUrl + '/wp-json/custom-api/create-order');
   //   _urlHeader['Content-Type'] = "application/json";
      showLog("_urlHeader:::: $_urlHeader");
       final result = await post(
           Uri.parse(baseUrl + '/wp-json/custom-api/create-order'),
           headers: _urlHeader,
           body: encodedata);
      showLog("placeOrder2: ${result.request}");

       if (result.statusCode >= 200 && result.statusCode < 300) {
         final jsonStr = json.decode(result.body);
         showLog('success status::${jsonStr["success"]}');
         if(jsonStr["success"] == 1){
           wooCreateOrderModel = WooCreateOrderModel.fromJson(jsonStr);
         } else{
           showSnackBar(context, content: Text('Something went wrong try again later'));
         }
         showLog('order noter:$jsonStr');
         setState(ViewState.IDLE);
       } else {
         showLog('error${result.statusCode}');
         // WooCommerceError err =
         // WooCommerceError.fromJson(json.decode(response.body));
         // throw err;
       }

      showLog("feedata ${jsonEncode(plaseOrder.feeLines)}");
      showLog("encodedata $encodedata");
      showLog("encodedata ${encodedata.substring(500, encodedata.length)}");
      showLog('REST Request: statusCode::${result.statusCode} Url:${baseUrl + '/wp-json/custom-api/create-order'}, Body:$encodedata, headers:$_urlHeader} statusCode::${result.statusCode} ');


      return wooCreateOrderModel;
    } catch (e) {
      showLog('exception$e');
    }
  }

  Future<WooOrder> updateOrder(int id, String status) async {
    final result = await wooCommerce.updateOrder(id: id, orderMap: {
      "status": status
      /* "payment_method": "cod",
      "payment_method_title": "Cash on delivery",
      "set_paid": false,
      "customer_id": 24289,
      "status": "completed",
      "billing": {
        "first_name": "update order",
        "last_name": "texter1",
        "address_1": "chennai ",
        "address_2": "porur",
        "city": "chennail",
        "state": "tamilnadu",
        "postcode": "600617",
        "country": "",
        "mailto:email": "mdroky360@gmail.com",
        "phone": "01683946462"
      },
      "shipping": {
        "first_name": "ulektz",
        "last_name": "",
        "address_1": "tamilnadu",
        "address_2": "",
        "city": "chennai",
        "state": "tamilnadu",
        "postcode": "600617",
        "country": "IN"
      },
      "line_items": [
        {"product_id": 176810, "quantity": 1}
      ],
      "coupon_lines": [
        {"code": "flat501"}
      ]*/
    });
    showLog('update order$result');
  }

  getBookDetail(WooProduct bookdetailsList, BuildContext context) async {
    try {
      //showLog("bookId : $bookId");
      await Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
          arguments: BookDetailViewArguments(
            bookdetailsList: bookdetailsList,
          ));
      //   _getRefresh();
    } catch (e) {
      showLog("bookId Error : ${e.toString()}");
    }
  }

  showNetworkStatus(BuildContext context1) {
    try {
      connectivityService =
          ConnectivityService(context: context1, isCurrent: true);
      connectivityService.connectionStatusController.stream
          .listen((event) async {});
    } catch (e) {
      showLog(e);
    }
  }

  Future<List<WooProduct>> getfilterseemore(
      String selection, String CategoryId, int pageno) async {
    setState(ViewState.BUSY);
    showLog('hloo$selection');
    if (selection.toLowerCase() == "popularity") {
      products1 = await wooCommerce.getProducts(
          orderBy: selection,
          status: "publish",
          perPage: 10,
          category: CategoryId,
          page: pageno);
    } else if (CategoryId.toLowerCase() == "featured") {
      showLog('feature');
      products1 = await wooCommerce.getProducts(
          featured: true,
          order: selection,
          orderBy: 'price',
          status: "publish",
          perPage: 10,
          category: CategoryId,
          page: pageno);
    } else {
      showLog('feature');
      products1 = await wooCommerce.getProducts(
          order: selection,
          orderBy: 'price',
          status: "publish",
          perPage: 10,
          category: CategoryId,
          page: pageno);
    }
    showLog('fillter$products1');
    setState(ViewState.IDLE);
    return products1;
  }

  // Future<List<WooProduct>> getfilterseemore( String selection ,String Category) async {
  //   setState(ViewState.BUSY);
  //   showLog(selection);
  //   if (selection.toLowerCase() == "popularity") {
  //     products1 = await wooCommerce.getProducts(
  //
  //       orderBy: selection,
  //       status: "publish",
  //       perPage: 10,
  //     );
  //   } else {
  //     products1 = await wooCommerce.getProducts(
  //
  //         order: selection,
  //         status: "publish",
  //         perPage: 10,
  //         category: Category
  //     );
  //   }
  //   setState(ViewState.IDLE);
  //   return products1;
  // }
  Future<List<WooProduct>> getProductsview(String Search) async {
    setState(ViewState.BUSY);
    products1 = await wooCommerce.getProducts(
      status: 'publish',
      search: Search,
    );

    showLog('product page:$products1');
    setState(ViewState.IDLE);
    return products1;

    //String Searchtext,int currentPage
  }

  Future<List<WooProduct>> getfilterProducts(
      String search, String selection) async {
    setState(ViewState.BUSY);
    showLog(selection);
    if (selection.toLowerCase() == "popularity") {
      products1 = await wooCommerce.getProducts(
        search: search,
        orderBy: selection,
        status: "publish",
        perPage: 10,
      );
    } else {
      products1 = await wooCommerce.getProducts(
        order: selection,
        orderBy: 'price',
        search: search,
        status: "publish",
        perPage: 10,
      );
    }
    setState(ViewState.IDLE);
    return products1;
  }

  Future<List<WooCoupon>> getCouponList({String code}) async {
    try {
      //  code: "flat50"
      couponList = await wooCommerce.getCoupons(code: code);
      showLog('coupon List${couponList[0].amount}');
    } catch (e) {
      showLog('EXCEPTION$e');
    }
    return couponList;
  }

  Future<List<WooProduct>> getrelatedbooks({List<int> relattedId}) async {
    showLog('dynomic ideas$relattedId');
    setState(ViewState.BUSY);
    try {
      //  relatedBooks = await wooCommerce.getProducts(status: 'publish',include: relattedId,);
      // showLog('relatedBooks:${relatedBooks}');
      for (int i = 0; i < relattedId.length; i++) {
        final result =
            await wooCommerce.getProductById(id: relattedId[i].toInt());

        relatedBooks.add(result);
        showLog('lenth$relatedBooks');
        for (final mapEntry in relatedBooks[i].metaData) {
          final key = mapEntry.key;
          if (key.startsWith("authors_name")) {
            relattedAuthors_name.add({
              "index": i.toString(),
              "key": mapEntry.value,
            });
            //upload_type.add("");
          } else if (key.startsWith("upload_type")) {
            relattedupload_type.add({
              "index": i.toString(),
              "key": mapEntry.value,
            });
          }
        }
        setState(ViewState.IDLE);
        showLog('final lenth$relatedBooks');

        // showLog('related${relatedBooks[i].name}');
      }

      return relatedBooks;
    } catch (e) {
      showLog("exception$e");
    }
  }

  getmeta(
      List<Datum> bookTypeList, WoocartForCkeckoutModelItem items, int index) {
    String type;
    if (bookTypeList[index].key == items.key) {
      type = bookTypeList[index].type;
    } else {
      int index = bookTypeList.indexWhere((f) => f.key == items.key);
      type = bookTypeList[index].type;
    }
    showLog(" index $index type $type");
    return [
      WooOrderPayloadMetaDataModel(
        key: "uploadtype",
        value: type,
      )
    ];
  }

  getCountryList(BuildContext context) async {
    try{
      setState(ViewState.BUSY);
      countryListModel = await ulektzApis.getCountryList(context);
      setState(ViewState.IDLE);
    } catch(e){
      print(e);
    }}

  getStateList(BuildContext context,String countryCode)async  {
    try{
      setState(ViewState.BUSY);
      stateStateModel = await ulektzApis.getStateListData(context,countryCode);
      setState(ViewState.IDLE);
    }catch(e){
      setState(ViewState.IDLE);
      return false;
    }
  }
}
