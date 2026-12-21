import 'package:flutter/material.dart';

class CustomPageTransitionBuilder extends PageTransitionsBuilder {
  const CustomPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );

    if (route.canTransitionTo(route)) {
      // Push - slide from right, fade, and scale
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.2, 0.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.3, end: 1.0).animate(curvedAnimation),
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.95,
              end: 1.0,
            ).animate(curvedAnimation),
            child: child,
          ),
        ),
      );
    } else {
      // Pop - slide to right, fade, and scale
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0.2, 0.0),
        ).animate(curvedAnimation),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1.0, end: 0.3).animate(curvedAnimation),
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 1.0,
              end: 0.95,
            ).animate(curvedAnimation),
            child: child,
          ),
        ),
      );
    }
  }
}
