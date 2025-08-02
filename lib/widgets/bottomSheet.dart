import 'package:flutter/material.dart';
//import 'package:flutter_svg/flutter_svg.dart';

showBottomSheetForPost(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isDismissible : false,
    builder: (BuildContext bc) {
      return Padding(
        padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
        child: Container(
          color: Colors.white,
          child: new Wrap(
            children: <Widget>[
              _bottomSheetOptionItem(Icons.highlight_off, 'Hide this post',
                  'See fewer posts like this'),
              _bottomSheetOptionItem(Icons.do_not_disturb, 'Unfollow',
                  'Stop seeing posts but stay in connect'),
              _bottomSheetOptionItem(Icons.announcement, 'Report this post',
                  'This post is inappropriate'),
            ],
          ),
        ),
      );
    },
  );
}

showBottomSheetForOtherUser(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isDismissible : false,
    builder: (BuildContext bc) {
      return Container(
        //color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Container(
            //color: Colors.white,
            child: new Wrap(
              children: <Widget>[
                _bottomSheetOptionItem(Icons.do_not_disturb, 'Unfollow',
                    'Stop seeing posts but stay in connect'),
                _bottomSheetOptionItemWithoutSubtitle(
                    Icons.delete, 'Remove Connection'),
                _bottomSheetOptionItemWithoutSubtitle(
                    Icons.announcement, 'Report or Block'),
              ],
            ),
          ),
        ),
      );
    },
  );
}

showBottomSheetEditAndDelete(BuildContext context,
    {Function onEdit, Function onDelete}) {
  showModalBottomSheet(
    context: context,
    isDismissible : false,
    builder: (BuildContext bc) {
      return Padding(
        padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
        child: Container(
          //color: Colors.white,
          child: new Wrap(
            children: <Widget>[
              _bottomSheetOptionItemWithoutSubtitle(Icons.edit, 'Edit',
                  onPressed: () => onEdit()),
              _bottomSheetOptionItemWithoutSubtitle(Icons.delete, 'Delete',
                  onPressed: () => onDelete()),
            ],
          ),
        ),
      );
    },
  );
}

_bottomSheetOptionItem(IconData icon, String title, String subTitle) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.only(
            top: 12.0, left: 8.0, right: 8.0, bottom: 10.0),
        child: Row(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(icon),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    subTitle,
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    ),
  );
}

class BottomSheetOption extends StatelessWidget {
  IconData icon;
 String image;
  String title;
  String subtitle;
  Function onPressed;


  BottomSheetOption({this.icon,this.image, this.title, this.subtitle, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onPressed(),
        child: Padding(
          padding: const EdgeInsets.only(
              top: 12.0, left: 15.0, right: 8.0, bottom: 10.0),
          child: Row(
            children: <Widget>[
              // Padding(
              //   padding: const EdgeInsets.only(right: 4.0),
              //   child: Padding(
              //     padding: const EdgeInsets.all(8.0),
              //     child: Icon(icon),
              //   ),
              // ),
              Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child:
                  //Icon(Icons.arrow_back_ios_outlined)
                  SizedBox(
                    height: 30,
                      width: 30,
                      child: Image.asset(image,fit: BoxFit.cover,)),
                 /* SvgPicture.asset(
                    image,
                  height: 30,
                    width: 30,
                    color: Colors.black,
                    fit: BoxFit.scaleDown,
                  ),*/
                ),
              ),
              SizedBox(width: 10,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  subtitle != null
                      ? Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(
                            subtitle,
                            style: TextStyle(
                                fontWeight: FontWeight.w400, fontSize: 13),
                          ),
                        )
                      : Container(),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

_bottomSheetOptionItemWithoutSubtitle(IconData icon, String title,
    {Function onPressed}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () => onPressed(),
      child: Padding(
        padding: const EdgeInsets.only(
            top: 12.0, left: 8.0, right: 8.0, bottom: 10.0),
        child: Row(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(icon),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            )
          ],
        ),
      ),
    ),
  );
}
