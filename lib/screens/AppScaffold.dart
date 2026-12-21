import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final BottomNavigationBar? bottomNavigationBar;
  final Color? backgroundColor;
  final String? backgroundImage;
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const AppScaffold({
    super.key,
    this.scaffoldKey,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.drawer,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      extendBodyBehindAppBar: true,
      backgroundColor: backgroundColor,
      drawer: drawer,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          Positioned(
            top: 20,
            right: 0,
            child: Image.asset(
              backgroundImage ?? 'assets/images/scaffold-bg.png',
              width: backgroundImage == null ? 200 : 300,
              height: 200,
              fit: BoxFit.contain,
            ),
          ),
          SafeArea(child: body),
        ],
      ),
      appBar: appBar,
    );
  }
}
