import 'package:flutter/material.dart';

class ResponsivePadding extends StatelessWidget {
  final Widget child;

  const ResponsivePadding({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    double horizontalPadding;
    if (width < 360) {
      horizontalPadding = 16.0;
    } else if (width < 414) {
      horizontalPadding = 20.0;
    } else {
      horizontalPadding = 24.0;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: child,
    );
  }
}
