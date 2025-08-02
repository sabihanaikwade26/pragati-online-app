import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class ContainerTransition extends StatelessWidget {

  final OpenContainerBuilder closedBuilder;
  final OpenContainerBuilder openBuilder;
  final ContainerTransitionType transitionType;
  final ClosedCallback<bool> onClosed;
  final Widget openWidget;

  ContainerTransition({
    this.closedBuilder,
    this.openBuilder,
    this.transitionType = ContainerTransitionType.fade,
    this.onClosed,
    this.openWidget
  });

  @override
  Widget build(BuildContext context) {
    return OpenContainer<bool>(
      transitionType: transitionType,
      /*openBuilder: (BuildContext context, VoidCallback ) {
        return openWidget;
      },*/
      openBuilder: openBuilder,
      onClosed: onClosed,
      tappable: false,
      closedBuilder: closedBuilder,
    );
  }
}
