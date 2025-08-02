import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
//import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
// import 'package:social_login_3/social_login_3.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/login_and_register/view_model/login_view_model.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../main.dart';
import '../../../themes/app_colors.dart';
import '../../base_widget.dart';
import 'dart:math';
import 'package:woocommerce/woocommerce.dart';
import 'dart:math';
import 'package:ulektz/ui/login_and_register/view/email_service.dart';

class LoginView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return LoginViewState1();
  }
}

class LoginViewState1 extends State<LoginView> {
  WooCustomer result;
  bool _isBusy = false;
  WooCommerce wooCommerce;
  bool socialGoogleLoginLoder = false;
  bool socialFacebookLoginLoader = false;
  bool socialwocomotpLoginLoder = false;
  var _userNameTextController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  wooComApiHandler WooComApiHandler = wooComApiHandler();
  bool passwordVisible = false;
  bool socialLoginLoder = false;

  bool socialFacebookEmailLoder = false;

  // facebookLogin() async {
  //   print("Facebook login method called");
  //   try {
  //     // Request login with Facebook and permissions for 'public_profile' and 'email'
  //     final result = await FacebookAuth.i.login(permissions: ['public_profile', 'email']);
  //
  //     // Check if the login was successful
  //     if (result.status == LoginStatus.success) {
  //       // Fetch the user data from Facebook
  //       final userData = await FacebookAuth.i.getUserData();
  //       print(userData);
  //
  //       // Extract necessary details from the Facebook user data
  //       String userId = userData['id'] ?? '';
  //       String userName = userData['name'] ?? '';
  //       String userEmail = userData['email'] ?? '';
  //       String profileImage = userData['picture']['data']['url'] ?? '';
  //
  //       // Store the Facebook login data in shared preferences
  //       await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
  //       await PreferenceHelper.setString(PreferenceConst.userId, userId);
  //       await PreferenceHelper.setString(PreferenceConst.userName, userName);
  //       await PreferenceHelper.setString(PreferenceConst.userEmail, userEmail);
  //       await PreferenceHelper.setString(PreferenceConst.profileImage, profileImage);
  //
  //       // Print confirmation of stored data
  //       print("User ID stored: $userId");
  //       print("User Name stored: $userName");
  //       print("User Email stored: $userEmail");
  //       print("Profile Image URL stored: $profileImage");
  //
  //       // Generate a random password for the new user
  //       String password = generateRandomPassword();
  //
  //       // Create WooCommerce customer for social login
  //       bool isUserCreated = await createwoocustomer(
  //           context, userName, password, userEmail
  //       );
  //
  //       if (isUserCreated) {
  //         print("WooCommerce user created successfully via Facebook Login.");
  //         Navigator.pushReplacementNamed(context, RoutePaths.Home);
  //         print("Navigating to Home after successful WooCommerce login.");
  //       } else {
  //         print("Failed to create WooCommerce user via Facebook Login.");
  //       }
  //
  //       // Navigate to the Home route after successful login
  //       Navigator.pushReplacementNamed(context, RoutePaths.Home);
  //       print("Navigating to Home after successful Facebook login.");
  //     } else {
  //       // Print message if the login was not successful
  //       print("Facebook login was not successful: ${result.status}");
  //     }
  //   } catch (error) {
  //     print("Error during Facebook login: $error");
  //   }
  // }


  facebookLogin() async {
    print("Facebook login method called");

    try {
      setState(() {
        socialFacebookLoginLoader = true;
      });

      final result = await FacebookAuth.i.login(permissions: ['public_profile', 'email']);

      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.i.getUserData();

        print("Facebook Sign-In Successful:");
        print(userData);

        String userId = userData['id'] ?? '';
        String userName = userData['name'] ?? '';
        String userEmail = userData['email'] ?? '';
        String profileImage = userData['picture']['data']['url'] ?? '';

        // Save user basic info
        await PreferenceHelper.setBool(PreferenceConst.isUserLogin, true);
        await PreferenceHelper.setString(PreferenceConst.userId, userId);
        await PreferenceHelper.setString(PreferenceConst.userName, userName);
        await PreferenceHelper.setString(PreferenceConst.userEmail, userEmail);
        await PreferenceHelper.setString(PreferenceConst.profileImage, profileImage);

        // Extract name details
        String firstName = userName.split(" ").first;
        String lastName = userName.split(" ").length > 1 ? userName.split(" ").last : "";
        String password = generateRandomPassword();

        // Create WooCommerce user
        bool isUserCreated = await createwoocustomer(
          context, userName, password, userEmail,
        );

        if (isUserCreated) {
          print("WooCommerce user created successfully via Facebook Login.");

          _userNameTextController.text = userName;
          _passwordTextController.text = password;

          await PreferenceHelper.setString(PreferenceConst.userName, userName);
          await PreferenceHelper.setString(PreferenceConst.userPassword, password);

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text("Account Created Successfully!"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Your Facebook account has been used to create an account."),
                    SizedBox(height: 10),
                    SelectableText("Username: $userName"),
                    SelectableText("Password: $password", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text("You can now log in using these credentials."),
                  ],
                ),
                actions: [
                  TextButton(
                    child: Text("OK"),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              );
            },
          );
        } else {
          print("Facebook account already registered.");
          _userNameTextController.text = "";
          _passwordTextController.text = "";

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text("Facebook Account Already Registered"),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("This Facebook account is already registered."),
                    SizedBox(height: 10),
                    Text("Please log in manually using your password."),
                  ],
                ),
                actions: [
                  TextButton(
                    child: Text("OK"),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              );
            },
          );
        }
      } else {
        print("Facebook login was not successful: ${result.status}");
      }

      setState(() {
        socialFacebookLoginLoader = false;
      });
    } catch (error) {
      print("Error during Facebook login: $error");

      setState(() {
        socialFacebookLoginLoader = false;
      });
    }
  }



  googleLogin() async {
    print("googleLogin method Called");
    GoogleSignIn _googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
    );

    try {
      // Show loading indicator
      setState(() {
        socialGoogleLoginLoder = true;
      });

      var result = await _googleSignIn.signIn();
      if (result == null) {
        setState(() {
          socialGoogleLoginLoder = false;
        });
        print("User canceled the Google sign-in process.");
        return;
      }

      print("Google Sign-In Successful:");
      print("Name: ${result.displayName}");
      print("Email: ${result.email}");
      print("Photo: ${result.photoUrl}");

      // Extract user details
      String username = result.displayName ?? result.email.split('@')[0];
      String email = result.email;
      String password = generateRandomPassword();  // Generate a random password
      String firstName = result.displayName?.split(" ").first ?? "";
      String lastName = result.displayName?.split(" ").last ?? "";
      String avatarUrl = result.photoUrl ?? "";

      // Create WooCommerce customer for social login
      bool isUserCreated = await createwoocustomer(
        context, username, password, email,
      );

      if (isUserCreated) {
        print("WooCommerce user created successfully via Google Login.");

        // ✅ Prefill username and password in the login form
        _userNameTextController.text = username;
        _passwordTextController.text = password;

        // ✅ Save credentials securely (optional)
        await PreferenceHelper.setString(PreferenceConst.userName, username);
        await PreferenceHelper.setString(PreferenceConst.userPassword, password);

        // ✅ Show a prompt with username & password
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text("Account Created Successfully!"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Your account has been created."),
                  SizedBox(height: 10),
                  SelectableText("Username: $username"),
                  SelectableText("Password: $password", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text("You can log in using these credentials."),
                ],
              ),
              actions: [
                TextButton(
                  child: Text("OK"),
                  onPressed: () {
                    Navigator.pop(context); // Close the dialog
                  },
                ),
              ],
            );
          },
        );
      } else {
        print("Google account already registered.");
        _userNameTextController.text = "";
        _passwordTextController.text = ""; // Keep password empty

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text("Google Account Already Registered"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("This Google account is already registered."),
                  SizedBox(height: 10),
                  // SelectableText("Username: \$username"),
                  SizedBox(height: 10),
                  Text("Please log in by entering your username and password credential."),
                ],
              ),
              actions: [
                TextButton(
                  child: Text("OK"),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            );
          },
        );
      }


      // Hide loading indicator
      setState(() {
        socialGoogleLoginLoder = false;
      });

    } catch (error) {
      print("Error during Google sign-in: $error");

      setState(() {
        socialGoogleLoginLoder = false;
      });
    }
  }


  String generateRandomPassword({int length = 8}) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*()';
    Random random = Random();
    return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
  }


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

  GoogleSignIn googleSignIn = GoogleSignIn();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
      // scopes: [
      //   'https://www.googleapis.com/auth/gmail.readonly',
      //   'https://www.googleapis.com/auth/gmail.send',
      // ],
      );
  // final SocialLogin socialLogin = SocialLogin();
  GoogleSignInAccount _currentUser;
  // static const FACEBOOK_APP_ID = "1023309881709128";
  // static const GOOGLE_WEB_CLIENT_ID =
  //     "990935710087-8cqi3a62a86bgrt4ukbib8ekujauas2u.apps.googleusercontent.com";
  // static const TWITTER_CONSUMER_KEY = "LfNAorWdEOHjjz3ugRd3v3Fyu";
  // static const TWITTER_CONSUMER_SECRET =null;
  //"fomJMRxC1XzqLYTaFLqEcknLqfuJBG6naIS1BL3Umma4t4I6et";

//   SocialUser _facebookUser;
  // SocialUser _googleUser;
  // SocialUser _twitterUser;
  Map<String, dynamic> _userData;
  final _fbLogin = GlobalKey<FormState>();
  var _fbLoginEmail = TextEditingController();

  @override
  void initState() {
    super.initState();
    wooCommerce = WooCommerce(
          baseUrl: "https://www.pragationline.com",
          consumerKey: "ck_4d87a744a7863430d65d70ddb0fb33e683de57d9",
          consumerSecret: "cs_402273b9a37710b13460f72f02fe7f5e6763c487",
          isDebug: true,
        );
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount account) {
      setState(() {
        _currentUser = account;
      });
    });
    _googleSignIn.signInSilently();
    // socialLogin.setConfig(SocialConfig(

//       facebookAppId: FACEBOOK_APP_ID,
//       googleWebClientId: GOOGLE_WEB_CLIENT_ID,
//       twitterConsumer: TWITTER_CONSUMER_KEY,
//       twitterSecret: TWITTER_CONSUMER_SECRET,
        // ));

//     socialLogin.getCurrentFacebookUser().then((user) {
//       setState(() {
//         _facebookUser = user;
//       });
//     });

    // socialLogin.getCurrentGoogleUser().then((user) {
    //   setState(() {
    //     _googleUser = user;
    //   });
    // });

    // socialLogin.getCurrentTwitterUser().then((user) {
    //   setState(() {
    //     _twitterUser = user;
    //   });
    // });
  }

  _login() async {
    final LoginResult result = await FacebookAuth.instance.login();

    if (result.status == LoginStatus.success) {
      final AccessToken accessToken = result.accessToken;
      var userData = await FacebookAuth.i.getUserData(
        fields: "name,email,picture.width(200),birthday,friends,gender,link",
      );
      // setState(() {
      //   _userData = userData;
      //   _name = _userData['name'];
      //   _email = _userData['email'];
      //   _loggedIn = true;
      // });
    } else {
      print(result.status);
      print(result.message);
    }
  }

  _logout() async {
    await FacebookAuth.instance.logOut();
    setState(() {
      // _name = "You're not logged in";
      // _email = "You're not logged in";
      // _loggedIn = false;
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _googleSignIn.signOut();
    FacebookAuth.instance.logOut();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).viewInsets.bottom;
    if (height != 0.0) {
      PreferenceHelper.getDouble(PreferenceConst.deviceKeyBoardHeight)
          .then((value) {
        if (value < height) {
          PreferenceHelper.setDouble(
              PreferenceConst.deviceKeyBoardHeight, height);
        }
      });
    }
    return Scaffold(
      body: Builder(builder: (BuildContext context1) {
        return BaseWidgetWithNetworkConnectivity<LoginViewModel>(
          model: LoginViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
          //onModelReady: (model) => model.showNetworkStatus(context1),
          onModelReady: (model) async => true,
          isOffline: true,
          builder: (context, model, child) => Container(
            color: Colors.white,
            //Theme.of(context).backgroundColor,
            height: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(top: 10, right: 20, left: 20),
              child: Center(
                child: ListView(
                  shrinkWrap: true,
                  physics: ClampingScrollPhysics(),
                  children: <Widget>[
                    SizedBox(
                      height: 20,
                    ),
                    Container(
                      height: 50,
                      //width: 100,
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage(
                                middleWare.strAppDrawerLogo,
                              ),
                              fit: BoxFit.fitHeight)),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    /*Center(
                        child: Text(
                      "Welcome back!",
                      style: TextStyle(
                          fontSize: 25,
                          color: Color(0xff0B121F),
                          fontWeight: FontWeight.w400),
                    )),
                    Center(
                        child: Text(
                      "Sign in to continue!",
                      style: TextStyle(
                          fontSize: 25,
                          color: Color(0xff0B121F),
                          fontWeight: FontWeight.w400),
                    ))*/
                    //SizedBox(height: 20.0),
                    _loginForm(model, context1),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  _loginForm(LoginViewModel model, BuildContext context1) {
    /*final action1 = _facebookUser == null ? logInFacebook : logOutFacebook;
    final action = _googleUser == null ? logInGoogle : logOutGoogle;*/

    return Form(
      key: _key,
      child: Container(
        child: ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          //mainAxisAlignment: MainAxisAlignment.center,
          //mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 20,
            ),
            Text(
              "Sign in to continue!",
              style: TextStyle(
                  fontSize: 20,
                  color: Color(0xff0B121F),
                  fontWeight: FontWeight.w400),
            ),
            SizedBox(
              height: 10,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _userNameTextController,
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 18, left: 14, right: 14),
                labelText: "User name",
                isDense: true,
              ),
              //CustomAppTheme.boxTextFieldDecoration(
              //  'user name'),
              validator: (String value) {
                if (value.trim().isEmpty) {
                  return "Please enter user name or Email";
                } else if (!emailRegEx.hasMatch(value.trim()) &&
                    !mobileRegEx.hasMatch(value.trim()) &&
                    value.length == 8) {
                  return "Please enter valid user name or Email";
                }
                return null;
              },
            ),
            SizedBox(
              height: 20.0,
            ),
            TextFormField(
              keyboardType: TextInputType.text,
              controller: _passwordTextController,
              obscureText: !passwordVisible,
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.only(top: 8, bottom: 18, left: 14, right: 14),
                labelText: "Password",
                isDense: true,
              )
                  //CustomAppTheme.boxTextFieldDecoration('Password').
                  .copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    passwordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      passwordVisible = !passwordVisible;
                    });
                  },
                ),
              ),
              validator: (String value) {
                if (value.isEmpty) {
                  return "Please enter your password";
                }
                return null;
              },
            ),
            SizedBox(
              height: 15.0,
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () =>
                    Navigator.pushNamed(context, RoutePaths.ForgotPassword),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Forgot Password?",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: Color(0xff265AE8),
                        fontSize: 16,
                        fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 15.0,
            ),
            Container(
              height: 50,
              child: CustomButtonWithProgress(
                textStyle: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    fontSize: 16),
                buttonColor: Color(0xff265AE8),
                text: 'LogIn',
                isShowProgress: model.state == ViewState.BUSY,
                onPressed: () async {
                  ///home screen navigation
                  try {
                    //WooComApiHandler.getNoncevalue();
                    //  WooComApiHandler.getMyCartItems();
                    if (model.state == ViewState.IDLE) {
                      if (_key.currentState.validate()) {
                        FocusScope.of(context).unfocus();
                        var result = await model.userLogin(
                            context1,
                            _userNameTextController.text.trim(),
                            _passwordTextController.text.trim());
                        if (result) {
                          print('login$result');
                          //Navigator.pop(context);
                          Navigator.pushReplacementNamed(
                              context, RoutePaths.Home);
                        }
                      }
                    }

                    // if (model.state == ViewState.IDLE) {
                    //   if (_key.currentState.validate()) {
                    //     FocusScope.of(context).unfocus();
                    //     var result = await model.login(
                    //         context1,
                    //         _userNameTextController.text.trim(),
                    //         _passwordTextController.text.trim());
                    //     if (result) {
                    //        print('login${result}');
                    //       //Navigator.pop(context);
                    //       Navigator.pushReplacementNamed(
                    //           context, RoutePaths.Home);
                    //     }
                    //   }
                    // }
                  } catch (e) {
                    print(e);
                  }
                },
              ),
            ),
            SizedBox(
              height: 20.0,
            ),
            Center(
                child: Text(
              "OR",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w400),
            )),
            SizedBox(
              height: 20.0,
            ),
            GestureDetector(
                    onTap: googleLogin,
                          child: Container(
                            height: 50,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xffEDEEF0), // Light grey background
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/googleicon.png", // Google icon
                                  height: 30,
                                  width: 30,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 20),
                                Text(
                                  "LogIn with Google",
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400),
                                ),
                                SizedBox(width: 10),
                                Visibility(
                                  visible: socialGoogleLoginLoder, // Show loader if true
                                  child: SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
            SizedBox(
              height: 15.0,
            ),
            // GestureDetector(
            //   onTap: facebookLogin,
            //   child: Container(
            //     height: 50,
            //     width: double.infinity,
            //     decoration: BoxDecoration(
            //       color: Color(0xffEDEEF0),
            //       borderRadius: BorderRadius.circular(5),
            //     ),
            //     child: Row(
            //       mainAxisAlignment: MainAxisAlignment.center,
            //       children: [
            //         Image.asset(
            //           "assets/images/facebookicon.png",
            //           height: 30,
            //           width: 30,
            //           fit: BoxFit.contain,
            //         ),
            //         SizedBox(
            //           width: 20,
            //         ),
            //         Text(
            //           "LogIn with Facebook",
            //           style: TextStyle(
            //               color: Colors.black,
            //               fontSize: 15,
            //               fontWeight: FontWeight.w400),
            //         ),
            //         SizedBox(
            //           width: 10,
            //         ),
            //         Visibility(
            //           visible: socialFacebookLoginLoader,
            //           child: SizedBox(
            //             height: 25,
            //             width: 25,
            //             child: CircularProgressIndicator(
            //               strokeWidth: 2,
            //             ),
            //           ),
            //         )
            //       ],
            //     ),
            //   ),
            // ),
            SizedBox(
              height: 10,
            ),
            // GestureDetector(
            //   onTap: () {
            //     Navigator.pushNamed(context, RoutePaths.EmailVerify);
            //   },
            //   child: Container(
            //     height: 50,
            //     width: double.infinity,
            //     decoration: BoxDecoration(
            //       color: Color(0xffEDEEF0),
            //       borderRadius: BorderRadius.circular(5),
            //     ),
            //     child: Row(
            //       mainAxisAlignment: MainAxisAlignment.center,
            //       children: [
            //         Image.asset(
            //           "assets/images/pragati_app_logo.png",
            //           height: 30,
            //           width: 30,
            //           fit: BoxFit.contain,
            //         ),
            //         SizedBox(
            //           width: 20,
            //         ),
            //         Text(
            //           "LogIn with Woocommerce API",
            //           style: TextStyle(
            //               color: Colors.black,
            //               fontSize: 15,
            //               fontWeight: FontWeight.w400),
            //         ),
            //         SizedBox(
            //           width: 10,
            //         ),
            //         Visibility(
            //           visible: socialwocomotpLoginLoder,
            //           child: SizedBox(
            //             height: 25,
            //             width: 25,
            //             child: CircularProgressIndicator(
            //               strokeWidth: 2,
            //             ),
            //           ),
            //         )
            //       ],
            //     ),
            //   ),
            // ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Don't have an account?",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w400),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, RoutePaths.Register);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        "Sign Up",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xff265AE8),
                            fontSize: 18,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }

  /*Future<void> logInFacebook() async {
    try {
      _facebookUser = await socialLogin
          .logInFacebookWithPermissions(FacebookPermissions.DEFAULT);
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  Future<void> logOutFacebook() async {
    try {
      await socialLogin.logOutFacebook();
      _facebookUser = null;
      setState(() {

      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> logInGoogle() async {
    try {
      _googleUser = await socialLogin.logInGoogle() ;
      setState(() {
        if(logInGoogle==true){
          Navigator.pushNamed(
              context, RoutePaths.Home);
        }
        print('ggggf${_googleUser}');
      });
    } catch (e) {
      print('ggggf${_googleUser}');
      print(e);
    }
  }

  Future<void> logOutGoogle() async {
    try {
      await socialLogin.logOutGoogle();
      _googleUser = null;
      setState(() {

      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> logInTwitter() async {
    try {
      _twitterUser = await socialLogin.logInTwitter();
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  Future<void> logOutTwitter() async {
    try {
      await socialLogin.logOutTwitter();
      _twitterUser = null;
      setState(() {});
    } catch (e) {
      print(e);
    }
  }*/
  showCouponAlertDialog(BuildContext context, String title, onClickEvent) {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
              contentPadding: EdgeInsets.zero,
              //shape: BoxDecoration(),
              content: Container(
                height: 255,
                // width:double.infinity,
                //color: Colors.grey,
                child: Column(
                  //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                  children: [
                    Container(
                      height: 80,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        //  color: Colors.greenAccent,
                        image: DecorationImage(
                            image: AssetImage(
                              'assets/images/pragatiBanner.png',
                            ),
                            fit: BoxFit.fill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Align(
                          alignment: Alignment.center,
                          child: Text(title,
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10, left: 10),
                      child: Form(
                        key: _fbLogin,
                        child: TextFormField(
                          keyboardType: TextInputType.emailAddress,
                          controller: _fbLoginEmail,
                          decoration: InputDecoration(
                            // labelText: "Enter Email",
                            fillColor: Colors.white,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              borderSide: BorderSide(
                                color: Colors.blue,
                              ),
                            ),
                            hintText: 'enter email address.....',
                            helperStyle: TextStyle(fontSize: 12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15.0),
                              borderSide: BorderSide(
                                color: buttoncolor,
                                width: 1.0,
                              ),
                            ),
                          ),
                          //CustomAppTheme.boxTextFieldDecoration('email address'),
                          validator: (String value) {
                            if (value.trim().isEmpty) {
                              return "Please enter email";
                            } else if (!emailRegEx.hasMatch(value.trim()) &&
                                !mobileRegEx.hasMatch(value.trim())) {
                              return "Please enter valid email";
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 15,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: buttoncolor,
                          side: BorderSide(width: 1, color: buttoncolor),
                          primary: buttoncolor,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Submit',
                              style: TextStyle(color: Colors.white),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Visibility(
                              visible: socialFacebookEmailLoder,
                              child: SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              ),
                            )
                          ],
                        ),
                        onPressed: onClickEvent,
                      ),
                    )
                  ],
                ),
              ));
        });
      },
    );
    // set up the button
  }

  signinwithgoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    final GoogleSignInAccount googleSignInAccount = await googleSignIn.signIn();
    showLog(
        'BeforeLoginView :: signup() :: ${googleSignInAccount.displayName} :: ${googleSignInAccount.toString()}');
  }

  Future<void> signup(BuildContext context) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();
    final GoogleSignInAccount googleSignInAccount = await googleSignIn.signIn();
    if (googleSignInAccount != null) {
      final GoogleSignInAuthentication googleSignInAuthentication =
          await googleSignInAccount.authentication;
      // final AuthCredential authCredential = GoogleAuthProvider.credential(
      //     idToken: googleSignInAuthentication.idToken,
      //     accessToken: googleSignInAuthentication.accessToken);
    }
  }
}

class LoginViewState extends State<LoginView> {
  var _userNameTextController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _key = GlobalKey<FormState>();
  MiddleWare middleWare = MiddleWare();

  var scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      body: Builder(
        builder: (BuildContext context1) => BaseWidget<LoginViewModel>(
          model: LoginViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
          onModelReady: (model) => model.showNetworkStatus(context1),
          builder: (context, model, child) => Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    _loginForm(model, context1),
                    _listOptions()
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  showSnackBar(BuildContext context,
      {Widget content,
      Color backgroundColor = const Color(0xff2F2F2F),
      Duration duration = const Duration(milliseconds: 2000)}) {
    try {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          //behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor,
          duration: duration,
          content: content,
        ));
    } on Exception catch (e) {}
  }

  _loginForm(LoginViewModel model, BuildContext context1) {
    return Form(
      key: _key,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(
              middleWare.strAppLoginLogo,
              height: 45,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "World's #1 Social and Professional Learning Platform exclusively for Higher Education",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500, /*color: Colors.black*/
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
                left: 24.0, right: 24.0, top: 16.0, bottom: 8.0),
            child: Theme(
              data: ThemeData(primaryColor: Colors.blue),
              child: TextFormField(
                keyboardType: TextInputType.text,
                controller: _userNameTextController,
                decoration: CustomAppTheme.textFieldDecoration(
                    context, "Enter Email / Mobile / Registration No"),
                validator: (String value) {
                  if (value.isEmpty) {
                    return "Please enter email or mobile address";
                  }
                  /*else if (!emailRegEx.hasMatch(value)) {
                    return "Please enter valid email address";
                  }*/
                  return null;
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
                left: 24.0, right: 24.0, top: 16.0, bottom: 8.0),
            child: Theme(
              data: ThemeData(primaryColor: Colors.blue),
//              child: TextFormField(
//                decoration: InputDecoration(
//                    contentPadding:
//                        EdgeInsets.only(top: 16, bottom: 16, left: 14, right: 14),
//                    labelText: "Password",
//                    border: OutlineInputBorder(
//                        borderRadius: BorderRadius.circular(10))),
//              ),
              child: TextFormField(
                keyboardType: TextInputType.text,
                controller: _passwordTextController,
                obscureText: true,
                decoration:
                    CustomAppTheme.textFieldDecoration(context, "Password"),
                validator: (String value) {
                  if (value.isEmpty) {
                    return "Please enter your phone number";
                  }
                  return null;
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
                left: 18.0, right: 18.0, top: 16.0, bottom: 16.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 55,
                    /*child: CustomRaisedButton(
                      buttonColor: Color(0xff007EE2),
                      text: "LOGIN",
                      fontSize: 18,
                      onPressed: () async {
                        if (_key.currentState.validate()) {
                          var result = await model.login(
                              _userNameTextController.text,
                              _passwordTextController.text);
                          if(result){
                            Navigator.pushNamed(context, RoutePaths.Home);
                          }
                        }
                      },
                    ),*/
                    child: RaisedButton(
                      color: Color(0xff007EE2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            "LOGIN",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                          SizedBox(
                            width: 8,
                          ),
                          model.state == ViewState.BUSY
                              ? Container(
                                  width: 25,
                                  height: 25,
                                  child: CircularProgressIndicator(
                                    valueColor:
                                        new AlwaysStoppedAnimation<Color>(
                                            Colors.white),
                                  ),
                                )
                              : Container()
                        ],
                      ),
                      onPressed: () async {
                        try {
                          if (model.state == ViewState.IDLE) {
                            if (_key.currentState.validate()) {
                              var result = await model.login(
                                  context1,
                                  _userNameTextController.text.trim(),
                                  _passwordTextController.text.trim());
                              if (result) {
                                Navigator.pop(context);
                                Navigator.pushReplacementNamed(
                                    context, RoutePaths.Home);
                              }
                            }
                          }
                        } catch (e) {
                          print(e);
                        }
                      },
                    ),
                  ),
                ),
                Container(
                  width: 13,
                ),
                Expanded(
                  child: Container(
                    height: 55,
                    child: CustomRaisedButton(
                      buttonColor: Color(0xffFBAB14),
                      text: "Create Account",
                      fontSize: 18,
                      onPressed: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              "FORGOT PASSWORD?",
              style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Container(
              //color: Color(0xff00008b),
              color: Colors.blue,
              height: 1,
            ),
          )
        ],
      ),
    );
  }

  _listOptions() {
    var asset = 'assets/images/';
    List<ListOptions> list = [];
    list.add(ListOptions(
        imagePath: '${asset}connect_icon.webp',
        title: 'Connect',
        subTitle: 'Social learning platform to connect, share & learn'));
    list.add(ListOptions(
        imagePath: '${asset}campus_icon.webp',
        title: 'Campus',
        subTitle: 'Learning and campus management system'));
    list.add(ListOptions(
        imagePath: '${asset}books_icon.webp',
        title: 'Books',
        subTitle: 'Educational ebooks for online and offline access'));
    list.add(ListOptions(
        imagePath: '${asset}videos_icon.webp',
        title: 'Videos',
        subTitle: 'Easy to understand curated educational videos'));
    list.add(ListOptions(
        imagePath: '${asset}skills_icon.webp',
        title: 'Skills',
        subTitle:
            'Industry-required latest skill courses with certifications'));
    list.add(ListOptions(
        imagePath: '${asset}preps_icon.webp',
        title: 'Preps',
        subTitle:
            'Test preparations for various competitive & entrance exams'));
    list.add(ListOptions(
        imagePath: '${asset}interns_icon.webp',
        title: 'Interns',
        subTitle: 'Internships to gain real-time industry experience'));
    list.add(ListOptions(
        imagePath: '${asset}jobs_icon.webp',
        title: 'Jobs',
        subTitle: 'Explore jobs and placements opportunities'));

    return ListView.separated(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        itemCount: list.length,
        itemBuilder: (context, index) {
          return _listItem(list[index]);
        },
        separatorBuilder: (context, index) {
          return Divider(
            color: Colors.grey,
          );
        });
  }

  _listItem(ListOptions list) {
    return ListTile(
      leading: Image.asset(list.imagePath),
      title: Text(
        list.title,
        style: TextStyle(
            color: Colors.black, fontWeight: FontWeight.w500, fontSize: 18),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(
          list.subTitle,
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w400, color: Colors.grey),
        ),
      ),
    );
  }
}

class ListOptions {
  String imagePath;
  String title;
  String subTitle;

  ListOptions({this.imagePath, this.title, this.subTitle});
}
