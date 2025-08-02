import 'package:flutter/material.dart';
//import 'package:flutter_svg/svg.dart';
import 'package:ulektz/core/constants/route_const.dart';

class verifyemail extends StatefulWidget {
  const verifyemail({Key key}) : super(key: key);

  @override
  State<verifyemail> createState() => _verifyemailState();
}

class _verifyemailState extends State<verifyemail> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(right: 20, left: 20, top: 10),
        child: Center(
          child: ListView(
            shrinkWrap: true,
            physics: ClampingScrollPhysics(),
            children: [
              Center(
                child: Text("Check your email",
                    style: TextStyle(fontSize: 25, color: Color(0xff0B121F))),
              ),
              SizedBox(
                height: 10,
              ),
              Center(
                child: Text("we've sent a password recover instruction ",
                    style: TextStyle(color: Colors.grey[500])),
              ),
              Center(
                child: Text("to your email",
                    style: TextStyle(color: Colors.grey[500])),
              ),
              SizedBox(
                height: 30,
              ),
              BuildImage("assets/images/checkyourmail.png"),
              SizedBox(
                height: 50,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RoutePaths.SetPassword,
                  );
                },
                child: Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Color(0xff265AE8),
                      borderRadius: BorderRadius.circular(5)),
                  child: Center(
                      child: Text(
                    "Open email app ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  )),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Center(
                  child: Text(
                "Will do it later",
                style: TextStyle(color: Color(0xff265AE8), fontSize: 16),
              )),
              SizedBox(
                height: 30,
              ),
              Center(
                child: Align(
                  alignment: FractionalOffset.bottomCenter,
                  child: Text("Didn't get any email?  Check your spam",
                      style: TextStyle(color: Colors.grey[500], fontSize: 15)),
                ),
              ),
              Center(
                child: Text(" folder or try again with a valid email",
                    style: TextStyle(color: Colors.grey[500], fontSize: 15)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget BuildImage(String path) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      height: 250,
    );
    /*SvgPicture.asset(
      path,
      height: 300,
      width: 300,
      fit: BoxFit.contain,
    );*/
  }
}
