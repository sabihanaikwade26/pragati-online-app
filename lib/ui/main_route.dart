import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/widgets/app_drawer.dart';

import 'home_view.dart';

class MainRouteScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return MainRouteScreenState();
  }
}

GlobalKey bottomGlobalKey = GlobalKey();

class MainRouteScreenState extends State<MainRouteScreen> {
  var selectedIndex = 0;
  MiddleWare middleWare = MiddleWare();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<BottomNavigationBarItem> _bottomBarOptions = [
      _bottomNavigationBarItem(
          active: 'assets/images/home_select.webp',
          normal: 'assets/images/home_unselect.webp',
          title: "Home"),
      _bottomNavigationBarItem(
          active: 'assets/images/my_network_select.webp',
          normal: 'assets/images/my_network_unselect.webp',
          title: "My Network"),
      _bottomNavigationBarItem(
          active: 'assets/images/message_select.webp',
          normal: 'assets/images/message_unselect.webp',
          title: "Messages"),
      _bottomNavigationBarItem(
          active: 'assets/images/timeline_select.webp',
          normal: 'assets/images/timeline_unselect.webp',
          title: "My Timeline"),
      _bottomNavigationBarItem(
          active: 'assets/images/resources_select.webp',
          normal: 'assets/images/resources_unselect.webp',
          title: "Resources")
    ];

    List<Widget> _children = [
      HomeView(),
      HomeView(),
      HomeView(),
      HomeView(),
      HomeView()
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 2,
        title: Text(
          MiddleWare.APP_NAME,
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(14.00, Colors.black, 'Roboto', true),
        ),
        centerTitle: false,
        actions: <Widget>[
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.search,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
          Padding(
              padding: EdgeInsets.only(right: middleWare.minimumPadding * 4),
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: Colors.black12, shape: BoxShape.circle),
                  child: Icon(
                    Icons.notifications,
                    size: 20.0,
                    color: Colors.black,
                  ),
                ),
              )),
        ],
        elevation: 0,
      ),
      backgroundColor: Theme.of(context).backgroundColor,
      drawer: AppDrawer(),
      body: _children[selectedIndex],
      bottomNavigationBar: AnimatedContainer(
        duration: Duration(milliseconds: 500),
        height: 53.00,
        child: Wrap(
          children: <Widget>[
            Container(
              height: 0.4,
              color: Colors.grey,
            ),
            BottomNavigationBar(
                //backgroundColor: Colors.white,
                //elevation: 68,
                key: bottomGlobalKey,
                type: BottomNavigationBarType.fixed,
                fixedColor: Colors.blue,
                onTap: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                currentIndex: selectedIndex,
                items: _bottomBarOptions),
          ],
        ),
      ),
    );
  }

  _bottomNavigationBarItem({String normal, String active, String title}) {
    return BottomNavigationBarItem(
      backgroundColor: Colors.red,
      icon: Image.asset(
        normal,
        height: 26,
        width: 36,
        fit: BoxFit.fitWidth,
        //alignment: Alignment.topCenter,
      ),
      label: title,
      /*title: Padding(
        padding: const EdgeInsets.only(top: 1.0),
        child: Text(
          title,
          style: TextStyle(fontSize: 11.5),
        ),
      ),*/
      //title: Text(""),
      activeIcon: Image.asset(
        active,
        height: 26,
        width: 36,
        fit: BoxFit.fitWidth,
      ),
    );
  }
}
