import 'package:animations/animations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/themes/app_colors.dart';

class CustomAppTheme {
  const CustomAppTheme();

  static ThemeData lightAppTheme = ThemeData.light().copyWith(
    primaryColor: primaryColor,
    accentColor: primaryColor,
    brightness: Brightness.light,
    appBarTheme: AppBarTheme(
        elevation: 2,
        color: Colors.white,
        textTheme: TextTheme(
            subtitle1: TextStyle(color: Colors.black),
            caption: TextStyle(color: Colors.black)),
        iconTheme: IconThemeData(color: Colors.black)),
    primaryTextTheme: TextTheme(subtitle1: TextStyle(color: Colors.black)),
    backgroundColor: lightBackgroundColor,
    hoverColor: lightIconBackgroundColor,
    dividerColor: lightIconBackgroundColor,
    sliderTheme: SliderThemeData(trackShape: CustomTrackShape()),
    bottomNavigationBarTheme:
        BottomNavigationBarThemeData(backgroundColor: Colors.white),
    bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: lightBackgroundColor,
        modalBackgroundColor: lightBackgroundColor),
    /*textTheme: TextTheme().apply(
      bodyColor: Colors.pink,
      displayColor: Colors.pink,
    ),*/
    textTheme: TextTheme(
      headline6: TextStyle(
        color: Colors.black,
      ),
      bodyText2: TextStyle(
        color: Colors.black,
      ),
      subtitle1: TextStyle(
        color: Colors.black,
      ),
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal,
        ),
        TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal,
        ),
      },
    ),
    /*pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
      },
    ),*/
    //scaffoldBackgroundColor: Colors.white,
    //primaryColorLight: primaryColorLight1,
    //primaryColorDark: primaryColorDark,
    //accentColor: accentColor,
    //cardTheme: CardTheme(color: Colors.white),
    //bottomAppBarColor: Colors.white,
    //dividerColor: Colors.grey[100],
    //fontFamily: 'OpenSans',
    /*textTheme: TextTheme(
      //body1: TextStyle(color: LightColor.titleTextColor),
      headline5: TextStyle(
        fontSize: 22.0,
        fontWeight: FontWeight.bold,
      ),
      subtitle1: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      headline6: TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
      ),
      subtitle2: TextStyle(
        fontSize: 17.0,
        fontWeight: FontWeight.w600,
      ),
      bodyText2: TextStyle(
        fontSize: 15.0,
        fontStyle: FontStyle.normal,
        color: Colors.black,
      ),
      bodyText1: TextStyle(
        fontSize: 15.0,
        fontStyle: FontStyle.normal,
        color: Colors.grey,
      ),
      headline4: TextStyle(
        fontSize: 16.0,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
      headline3: TextStyle(
          fontSize: 15.0, fontStyle: FontStyle.normal, color: Colors.black54),
      headline2: TextStyle(
          fontSize: 15.0, fontWeight: FontWeight.w800, color: Colors.black),
    ),
    buttonTheme: ButtonThemeData(
        splashColor: Colors.tealAccent,
        buttonColor: Colors.teal,
        textTheme: ButtonTextTheme.accent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0))),*/
  );

  static ThemeData darkAppTheme = ThemeData.dark().copyWith(
    //primarySwatch: Colors.red,
    primaryColor: primaryColor,
    brightness: Brightness.dark,
    accentColor: primaryColor,
    //cursorColor: primaryColor,
    textSelectionHandleColor: primaryColor,
    appBarTheme: AppBarTheme(
        elevation: 4,
        //color: Color(0xff212121),
        color: darkBackgroundColor,
        textTheme: TextTheme(subtitle1: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white)),
    backgroundColor: darkBackgroundColor,
    hoverColor: darkIconBackgroundColor,
    dividerColor: Colors.black.withOpacity(0.5),
    sliderTheme: SliderThemeData(trackShape: CustomTrackShape()),
    bottomNavigationBarTheme:
        BottomNavigationBarThemeData(backgroundColor: darkBackgroundColor),
    bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: darkBackgroundColor,
        modalBackgroundColor: darkBackgroundColor),
    textTheme: TextTheme(
      headline6: TextStyle(
        color: Colors.white,
      ),
      bodyText2: TextStyle(
        color: Colors.white,
      ),
      subtitle1: TextStyle(
        color: Colors.white,
      ),
    ),
    /*inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: Colors.white),

    ),*/
    /*pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal,
        ),
        TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
          transitionType: SharedAxisTransitionType.horizontal,
        ),
      },
    ),*/
    /*pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
      },
    ),*/
    //scaffoldBackgroundColor: Colors.white,
    //primaryColorLight: primaryColorLight1,
    //primaryColorDark: primaryColorDark,
    //accentColor: accentColor,
    //cardTheme: CardTheme(color: Colors.white),
    //bottomAppBarColor: Colors.white,
    //dividerColor: Colors.grey[100],
    //fontFamily: 'OpenSans',
    /*textTheme: TextTheme(
      //body1: TextStyle(color: LightColor.titleTextColor),
      headline5: TextStyle(
        fontSize: 22.0,
        fontWeight: FontWeight.bold,
      ),
      subtitle1: TextStyle(
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
      headline6: TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
      ),
      subtitle2: TextStyle(
        fontSize: 17.0,
        fontWeight: FontWeight.w600,
      ),
      bodyText2: TextStyle(
        fontSize: 15.0,
        fontStyle: FontStyle.normal,
        color: Colors.black,
      ),
      bodyText1: TextStyle(
        fontSize: 15.0,
        fontStyle: FontStyle.normal,
        color: Colors.grey,
      ),
      headline4: TextStyle(
        fontSize: 16.0,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
      headline3: TextStyle(
          fontSize: 15.0, fontStyle: FontStyle.normal, color: Colors.black54),
      headline2: TextStyle(
          fontSize: 15.0, fontWeight: FontWeight.w800, color: Colors.black),
    ),
    buttonTheme: ButtonThemeData(
        splashColor: Colors.tealAccent,
        buttonColor: Colors.teal,
        textTheme: ButtonTextTheme.accent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0))),*/
  );

  static Brightness brightness(BuildContext context) {
    //return MediaQuery.of(context).platformBrightness;
    //return WidgetsBinding.instance.window.platformBrightness;
    return Theme.of(context).brightness;
  }

  static TextStyle titleStyle =
      const TextStyle(color: Colors.black54, fontSize: 16);
  static TextStyle subTitleStyle =
      const TextStyle(color: Colors.grey, fontSize: 12);

  static List<BoxShadow> shadow = <BoxShadow>[
    BoxShadow(color: Color(0xfff8f8f8), blurRadius: 10, spreadRadius: 15),
  ];

  static EdgeInsets padding =
      const EdgeInsets.symmetric(horizontal: 20, vertical: 10);
  static EdgeInsets hPadding = const EdgeInsets.symmetric(
    horizontal: 10,
  );

  static double fullWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double statusBarHeight(BuildContext context){
    return MediaQuery.of(context).padding.top;
  }

  static var circleBorder = (double size) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(size));

  static double fullHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static var textFieldDecoration1 = (String label) => InputDecoration(
        //floatingLabelBehavior: FloatingLabelBehavior.auto,

        //hoverColor: Colors.grey,
        contentPadding: EdgeInsets.only(bottom: 6, top: 0),
        labelText: label,
        labelStyle: TextStyle(fontSize: 16.6, fontWeight: FontWeight.w500),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue[600], width: 1),
        ),
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[600], width: 0.6)),
      );


  static var textFieldDecorationLine = (BuildContext context, String label) => InputDecoration(
    contentPadding:
    EdgeInsets.only(top: 18, bottom: 18, left: 14, right: 14),
    hintText: label,
    hintStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: Colors.grey.withOpacity(0.8), width: 0.7),
    ),
    focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.8), width: 0.7),
      borderRadius: BorderRadius.circular(6),
    ),

  );



  static var textFieldDecoration = (BuildContext context, String label) => InputDecoration(
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Color(0xffF5F5F5)
                : Theme.of(context).hoverColor.withOpacity(0.6),
            filled: true,
            labelText: label,
            //border: InputBorder,
            labelStyle: TextStyle(fontSize: 15.6, fontWeight: FontWeight.w400),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.blue[700], width: 1.3),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10))),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey[100]
                        : Colors.grey.withOpacity(0.4),
                    width: 1),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10))),
          );



  static var textProfileFieldDecoration = (BuildContext context, String label) => InputDecoration(
    // fillColor: Theme.of(context).brightness == Brightness.light
    //     ? Color(0xffF5F5F5)
    //     : Theme.of(context).hoverColor.withOpacity(0.6),
    isDense: true,

//    filled: true,
    hintText: label,
    hintStyle: TextStyle(fontSize: 14.0),
    focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 1.3),
        borderRadius: BorderRadius.all(Radius.circular(6.0))),
    enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Theme.of(context).brightness == Brightness.light ? Colors.grey : Colors.grey, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(6.0))),
  );




  static var boxTextFieldDecoration = (String label) => InputDecoration(
        contentPadding:
        EdgeInsets.only(top: 18, bottom: 18, left: 14, right: 14),
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.8), width: 0.7),
        ),
      );
  static var bottomlinedecoration=(String label)=>InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.only(top: 15, bottom: 15, left: 8, right: 8),
    labelText: label,

  );

  static var profileTextFieldDecoration = (String label) => InputDecoration(
        contentPadding: EdgeInsets.only(top: 8, bottom: 8, left: 8, right: 8),
        hintText: label,
        hintStyle: TextStyle(
          fontSize: 14.0,
        ),
        filled: false,
        isDense: true,
        enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[300])),
        focusedBorder:
            UnderlineInputBorder(borderSide: BorderSide(color: primaryColor)),
        fillColor: lightBackgroundColor,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
        ),
      );
}

class CustomTrackShape extends RoundedRectSliderTrackShape {
  Rect getPreferredRect({
    @required RenderBox parentBox,
    Offset offset = Offset.zero,
    @required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    //final double trackHeight = sliderTheme.trackHeight;
    final double trackHeight = sliderTheme.trackHeight;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, 3);
    //return Rect.fromLTRB(trackLeft, trackTop, trackTop, trackHeight);
  }
}
