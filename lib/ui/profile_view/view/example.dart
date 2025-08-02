import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/profile_view/view/profile_view_new.dart';
import 'package:ulektz/ui/profile_view/view_model/profile_view_model.dart';

class ProfileViewOld extends StatefulWidget
{
  @override
  ProfileViewState createState() => ProfileViewState();
}

class ProfileViewState extends State<ProfileViewOld>
{
  List<String> _genderDropDownOptionsList = ['Male', 'Female', 'Transgender'];
  MiddleWare middleWare = MiddleWare();
  final backgroundColor = Color(0xFF191719);

  bool mAllowEditForUser = false;
  var _firstNameTextEditingController = TextEditingController();
  var _lastNameTextEditingController = TextEditingController();
  var _mobileTextEditingController = TextEditingController();
  var _emailTextEditingController = TextEditingController();
  var _passwordTextController = TextEditingController();

  ProfileDetailViewModel model;
  bool passwordVisible = false;
  bool confirmPasswordVisible = false;

  var _validationKey;

  @override
  void initState() {
    try {
      super.initState();
      _validationKey = GlobalKey<FormState>();
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BaseWidgetWithNetworkConnectivity<ProfileDetailViewModel>(
          model: ProfileDetailViewModel(
              ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
          onModelReady: (model) async {
            await model.callMyProfileDetail(context);
            return true;
          },
          builder: (context, model, child) {
            this.model = model;
            _emailTextEditingController.text = model.emailInfo;
            _firstNameTextEditingController.text = model.firstNameInfo;
            _lastNameTextEditingController.text = model.lastNameInfo;
            _mobileTextEditingController.text = model.mobileInfo;
            mAllowEditForUser = model.mAllowEditForUser;
            _passwordTextController.text = model.passwordInfo;

            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
                  :  Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        HeaderWidget(imagePath : model.profileImageInfo,nameStr :model.firstNameInfo,),
                        //AlbumWidget(),
                        SliverList(
                          delegate: SliverChildListDelegate(
                            <Widget>
                            [
                              Card(

                                child: Container(
                                    decoration: BoxDecoration(borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(60.0), topRight: Radius.circular(60.0))),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10.0),
                                      child: Center(
                                        child: Form(
                                          key: _validationKey,
                                          child: Container(
                                            color: Theme.of(context).backgroundColor,
                                            child: SingleChildScrollView(
                                              child: Column(
                                                children: <Widget>[
                                                  Padding(
                                                    padding: const EdgeInsets.all(10.0),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.max,
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: <Widget>[
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets.only(
                                                        left: 15,
                                                        right: 15,
                                                        top: 15,
                                                        bottom: 0),
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.max,
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.spaceEvenly,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: <Widget>[
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("First Name",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child: TextFormField(
                                                                controller:
                                                                _firstNameTextEditingController,
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Enter First Name"),
                                                                validator: (value) {
                                                                  if (value.isEmpty) {
                                                                    return 'Please enter the first name';
                                                                  }
                                                                  return null;
                                                                },
                                                                keyboardType:
                                                                TextInputType.name,
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Last Name",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child: TextFormField(
                                                                controller:
                                                                _lastNameTextEditingController,
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Enter Last Name"),
                                                                validator: (value) {
                                                                  if (value.isEmpty) {
                                                                    return 'Please enter the last name';
                                                                  }
                                                                  return null;
                                                                },
                                                                keyboardType:
                                                                TextInputType.name,
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Mobile Number",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child: GestureDetector(
                                                                onTap: () {},
                                                                child: TextFormField(
                                                                  enabled: false,
                                                                  controller: _mobileTextEditingController,
                                                                  inputFormatters: [
                                                                    new LengthLimitingTextInputFormatter(
                                                                        10)
                                                                  ],
                                                                  validator: (value) {
                                                                    return null;
                                                                  },
                                                                  keyboardType:
                                                                  TextInputType.phone,
                                                                  decoration: CustomAppTheme
                                                                      .textProfileFieldDecoration(
                                                                      context,
                                                                      'Enter Mobile Number'),
                                                                ),
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Email Address",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child: GestureDetector(
                                                                onTap: () {},
                                                                child: TextFormField(
                                                                  enabled: false,
                                                                  decoration: CustomAppTheme
                                                                      .textProfileFieldDecoration(
                                                                      context,
                                                                      'Enter Email Address'),
                                                                  controller:
                                                                  _emailTextEditingController,
                                                                  validator: (value) {
                                                                    return null;
                                                                  },
                                                                  keyboardType:
                                                                  TextInputType
                                                                      .emailAddress,
                                                                ),
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Gender",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child:
                                                              DropdownButtonFormField<
                                                                  String>(
                                                                value: model.genderInfo,
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Select Gender")
                                                                    .copyWith(
                                                                    floatingLabelBehavior:
                                                                    FloatingLabelBehavior
                                                                        .never),
                                                                items:
                                                                _genderDropDownOptionsList
                                                                    .map((genderType) {
                                                                  return DropdownMenuItem(
                                                                    value: genderType
                                                                        .toString()
                                                                        .trim(),
                                                                    child: Opacity(
                                                                      opacity: 0.8,
                                                                      child: Text(
                                                                        genderType
                                                                            .toString()
                                                                            .trim(),
                                                                        style: TextStyle(
                                                                            fontSize: 17,
                                                                            fontWeight:
                                                                            FontWeight
                                                                                .w400),
                                                                      ),
                                                                    ),
                                                                  );
                                                                }).toList(),
                                                                validator: (value) {
                                                                  if (value.isEmpty) {
                                                                    return 'Please fill this field';
                                                                  }

                                                                  return null;
                                                                },
                                                                onChanged: (value) {},
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Language",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child:
                                                              DropdownButtonFormField<
                                                                  String>(
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Select Language")
                                                                    .copyWith(
                                                                    floatingLabelBehavior:
                                                                    FloatingLabelBehavior
                                                                        .never),
                                                                value: model.languageInfo,
                                                                items:
                                                                model.profileModel
                                                                    .languages
                                                                    .map(
                                                                      (e) =>
                                                                      DropdownMenuItem(
                                                                        value: e.name
                                                                            .toString()
                                                                            .trim().toLowerCase(),
                                                                        child: Opacity(
                                                                          opacity: 0.8,
                                                                          child: Text(
                                                                            e.name
                                                                                .toString()
                                                                                .trim().toLowerCase(),
                                                                            maxLines: 1,
                                                                            overflow:
                                                                            TextOverflow
                                                                                .ellipsis,
                                                                            style: TextStyle(
                                                                                fontSize:
                                                                                17,
                                                                                fontWeight:
                                                                                FontWeight.w400),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                )
                                                                    .toList(),
                                                                validator: (value) {
                                                                  if (value.isEmpty) {
                                                                    return 'Please fill this field';
                                                                  }

                                                                  return null;
                                                                },
                                                                onChanged: (value) {},
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Currency",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child:
                                                              DropdownButtonFormField<
                                                                  String>(
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Select Currency")
                                                                    .copyWith(
                                                                  floatingLabelBehavior:
                                                                  FloatingLabelBehavior
                                                                      .never,
                                                                ),
                                                                value: model.currencyIfo,
                                                                items:
                                                                model.profileModel
                                                                    .currencies
                                                                    .map(
                                                                      (e) =>
                                                                      DropdownMenuItem(
                                                                        value: e.name
                                                                            .toString()
                                                                            .trim().toLowerCase(),
                                                                        child: Opacity(
                                                                          opacity: 0.8,
                                                                          child:
                                                                          Container(
                                                                            width: CustomAppTheme.fullWidth(
                                                                                context) *
                                                                                0.75,
                                                                            child: Text(
                                                                              e.name
                                                                                  .toString()
                                                                                  .trim(),
                                                                              maxLines:
                                                                              1,
                                                                              overflow:
                                                                              TextOverflow
                                                                                  .ellipsis,
                                                                              style: TextStyle(
                                                                                  fontSize:
                                                                                  17,
                                                                                  fontWeight:
                                                                                  FontWeight.w400),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                )
                                                                    .toList(),
                                                                onChanged: (value) {},
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Time Zone",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: Container(
                                                              width: double.infinity,
                                                              child: AbsorbPointer(
                                                                absorbing:
                                                                mAllowEditForUser,
                                                                child:
                                                                DropdownButtonFormField<
                                                                    String>(
                                                                  decoration: CustomAppTheme
                                                                      .textProfileFieldDecoration(
                                                                      context,
                                                                      "Select Time Zone")
                                                                      .copyWith(
                                                                    floatingLabelBehavior:
                                                                    FloatingLabelBehavior
                                                                        .never,
                                                                  ),
                                                                  value: model.timeZoneInfo,
                                                                  items: model.profileModel
                                                                      .timezones
                                                                      .map(
                                                                        (e) =>
                                                                        DropdownMenuItem(
                                                                          value: e.id
                                                                              .toString()
                                                                              .trim().toLowerCase(),
                                                                          child: Opacity(
                                                                            opacity: 0.8,
                                                                            child:
                                                                            Container(
                                                                              width: CustomAppTheme
                                                                                  .fullWidth(
                                                                                  context) *
                                                                                  0.75,
                                                                              child: Text(
                                                                                e.name
                                                                                    .toString()
                                                                                    .trim(),
                                                                                maxLines: 1,
                                                                                overflow:
                                                                                TextOverflow
                                                                                    .ellipsis,
                                                                                style: TextStyle(
                                                                                    fontSize:
                                                                                    17,
                                                                                    fontWeight:
                                                                                    FontWeight.w400),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                  )
                                                                      .toList(),
                                                                  onChanged: (value) {},
                                                                ),
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8),
                                                          child: Text("Country",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                            padding:
                                                            EdgeInsets.only(bottom: 24),
                                                            child: AbsorbPointer(
                                                              absorbing: mAllowEditForUser,
                                                              child:
                                                              DropdownButtonFormField<
                                                                  String>(
                                                                decoration: CustomAppTheme
                                                                    .textProfileFieldDecoration(
                                                                    context,
                                                                    "Select Country")
                                                                    .copyWith(
                                                                  floatingLabelBehavior:
                                                                  FloatingLabelBehavior
                                                                      .never,
                                                                ),
                                                                value: model.countryInfo,
                                                                items:
                                                                model.profileModel
                                                                    .countries
                                                                    .map(
                                                                      (e) =>
                                                                      DropdownMenuItem(
                                                                        value: e.name
                                                                            .toString()
                                                                            .trim().toLowerCase(),
                                                                        child: Opacity(
                                                                          opacity: 0.8,
                                                                          child:
                                                                          Container(
                                                                            width: CustomAppTheme.fullWidth(
                                                                                context) *
                                                                                0.75,
                                                                            child: Text(
                                                                              e.name
                                                                                  .toString()
                                                                                  .trim(),
                                                                              overflow:
                                                                              TextOverflow
                                                                                  .ellipsis,
                                                                              maxLines:
                                                                              1,
                                                                              style: TextStyle(
                                                                                  fontSize:
                                                                                  17,
                                                                                  fontWeight:
                                                                                  FontWeight.w400),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                )
                                                                    .toList(),
                                                                onChanged: (value) {},
                                                              ),
                                                            )),
                                                        Padding(
                                                          padding: const EdgeInsets.only(
                                                              bottom: 8.0),
                                                          child: Text("Password",
                                                              style: TextStyle(
                                                                  fontSize: 14.0,
                                                                  color: primary,
                                                                  fontWeight:
                                                                  FontWeight.w500)),
                                                        ),
                                                        Padding(
                                                          padding: EdgeInsets.only(
                                                              bottom: MediaQuery.of(context)
                                                                  .viewInsets
                                                                  .bottom),
                                                          child: AbsorbPointer(
                                                            absorbing: mAllowEditForUser,
                                                            child: TextFormField(
                                                              keyboardType:
                                                              TextInputType.text,
                                                              controller:
                                                              _passwordTextController,
                                                              obscureText: !passwordVisible,
                                                              decoration: CustomAppTheme
                                                                  .textProfileFieldDecoration(
                                                                  context,
                                                                  'Password')
                                                                  .copyWith(
                                                                suffixIcon: IconButton(
                                                                  icon: Icon(
                                                                    passwordVisible
                                                                        ? Icons.visibility
                                                                        : Icons
                                                                        .visibility_off,
                                                                  ),
                                                                  onPressed: () {
                                                                    setState(() {
                                                                      passwordVisible =
                                                                      !passwordVisible;
                                                                    });
                                                                  },
                                                                ),
                                                              ),
                                                              validator: (String value) {
                                                                if (value
                                                                    .toString()
                                                                    .trim()
                                                                    .isEmpty) {
                                                                  return "Please enter your password";
                                                                }
                                                                return null;
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(height: 20.0),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 20.0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    )),
                              ),
                            ],
                          ),
                        ),

                      ],
                    ),
                  ),
                  //BottomWidget(),
                ],
              ),




            );
          })


    );
  }

  @override
  void dispose() {
    try {
      _firstNameTextEditingController.dispose();
      _lastNameTextEditingController.dispose();
      _mobileTextEditingController.dispose();
      _emailTextEditingController.dispose();
      _validationKey = null;
      super.dispose();
    } catch (e) {
      print(e);
    }
  }
}


class AlbumWidget extends StatelessWidget {
  const AlbumWidget({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.only(
              topLeft: Radius.circular(60.0), topRight: Radius.circular(60.0))),
          child: Row(
            children: [
              Image.network(
                'https://clanfmok.com/wp-content/uploads/2019/12/unnamed.png',
                height: 90,
              ),
              const SizedBox(
                width: 12,
              ),
              Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60.0), topRight: Radius.circular(60.0))),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:
                  [
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BottomWidget extends StatelessWidget {
  const BottomWidget({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Image.network(
            'https://images.genius.com/aaedbb591aa119f91b9339bbe97f20ae.1000x998x1.png',
            height: 40,
          ),
          const SizedBox(
            width: 10,
          ),
          Text('Confirm'),
          Spacer(),
          IconButton(
            icon: Icon(
              Icons.play_arrow,
              color: Colors.white,
            ),
            onPressed: () => null,
          ),
          Align(
            widthFactor: 0.2,
            child: IconButton(
              icon: Icon(
                Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: () => null,
            ),
          ),
          Align(
            widthFactor: 0.2,
            child: IconButton(
              icon: Icon(
                Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: () => null,
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderWidget extends StatelessWidget
{
  final String imagePath;
  final String nameStr;
  const HeaderWidget({this.imagePath,this.nameStr});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      leading: BackButton(color: Colors.white,),
      expandedHeight: 300,
      stretch: true,
      pinned: true,
      floating: true,
      backgroundColor: Color(0xFF0B0B14),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: [
          StretchMode.zoomBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.network(
                'https://pbs.twimg.com/media/DbQDvwGXkAgkh5f.jpg',
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nameStr,
                      style: Theme.of(context).textTheme.headline6.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    InkWell(
                      onTap: ()
                      {
                       Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProfileViewNew ()));
                      },
                      child: CircleAvatar(
                        backgroundColor: Colors.pinkAccent,
                        child: Icon(
                          Icons.edit,
                          color: Colors.white,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

