import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/ui/home_search/view/home_search_view.dart';

class MyAppBar extends StatelessWidget {
  final double barHeight = 66.0;

  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          AppBar(
            leading: IconButton(
                icon: Material(
                    shape: CircleBorder(),
                    color: Theme.of(context).hoverColor,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: () => Scaffold.of(context).openDrawer(),
                      splashColor: Colors.grey.withOpacity(0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(9.0),
                        child: Icon(
                          Icons.format_list_bulleted,
                          size: 21,
                        ),
                      ),
                    )),
                onPressed: () => Scaffold.of(context).openDrawer()),
            titleSpacing: 2,
            title: Image.asset(
              middleWare.strAppLogo,
              height: 40,
              width: double.maxFinite,
              alignment: Alignment.centerLeft,
            ),
            centerTitle: false,
            elevation: 0,
            actions: <Widget>[
              Padding(
                padding: EdgeInsets.only(
                    right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
                child: Material(
                    shape: CircleBorder(),
                    color: Theme.of(context).hoverColor,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: () {
                        Navigator.pushNamed(context, RoutePaths.HomeSearch,
                            arguments: HomeSearchArguments(
                                searchType: SearchType.Ebooks, query: ''));
                      },
                      splashColor: Colors.grey.withOpacity(0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(9.0),
                        child: Icon(
                          Icons.search,
                          size: 21,
                        ),
                      ),
                    )),
              ),
              Padding(
                padding: EdgeInsets.only(
                    right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
                child: Material(
                    shape: CircleBorder(),
                    color: Theme.of(context).hoverColor,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: () {
                        Navigator.pushNamed(context, RoutePaths.Notifications,
                            arguments: "uPoints Transaction Details");
                      },
                      splashColor: Colors.grey.withOpacity(0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(9.0),
                        child: Icon(
                          Icons.notifications,
                          size: 21,
                        ),
                      ),
                    )),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
