import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';

/// A page that adapts its look and feel according to the platform (iOS or Android).
class AdaptivePage extends StatelessWidget {
  final String previousPageTitle;
  final String title;
  final Widget child;
  final PreferredSizeWidget bottomNavigationBar;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const AdaptivePage({
    super.key,
    required this.title,
    required this.child,
    this.backgroundColor,
    this.padding,
    this.previousPageTitle = 'Back',
    this.bottomNavigationBar = const PreferredSize(
      preferredSize: const Size.fromHeight(0),
      child: SizedBox(),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Platform.isIOS ? _buildCupertinoPage() : _buildMaterialPage();
  }

  Widget _buildCupertinoPage() {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        bottom: bottomNavigationBar,
        previousPageTitle: previousPageTitle,
        middle: Text(title),
        backgroundColor: backgroundColor ?? CustomColor.topBars,
      ),
      child: SafeArea(
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }

  Widget _buildMaterialPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: bottomNavigationBar,
      ),
      body: SafeArea(
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}
