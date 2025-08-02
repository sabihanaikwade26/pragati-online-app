//import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class RoundedImage extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  Widget previewWidget;

  RoundedImage(this.url, {this.width, this.height, this.previewWidget});

  @override
  Widget build(BuildContext context) {
    if (previewWidget == null) {
      previewWidget = Container(
        decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.3), shape: BoxShape.circle),
        //child: Icon(Icons.person, color: Colors.grey,),
      );
    }

    return /*CachedNetworkImage(
      imageUrl: url,
      imageBuilder: (context, imageProvider) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
        ),
      ),
      placeholder: (context, url) =>
          Container(width: width, height: height, child: previewWidget),
      errorWidget: (context, url, error) =>
          Container(width: width, height: height, child: previewWidget),
    );*/
    Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: NetworkImage(url),
            fit: BoxFit.cover,
          ),
        ),
      );
  }
}

class RoundedLetterImage extends StatelessWidget {
  final String name;
  final double width;
  final double height;
  final String color;
  final double fontSize;

  RoundedLetterImage(this.name,
      {this.width, this.height, this.color, this.fontSize = 25});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
          color: Color(int.parse("0xff${color.substring(1)}")),
          shape: BoxShape.circle),
      child: Center(
        child: Text(
          "${name[0].toUpperCase()}",
          style: TextStyle(color: Colors.white, fontSize: fontSize),
        ),
      ),
    );
  }
}
