import 'package:ai_lingo/core/routing/routes.dart';
import 'package:flutter/material.dart';

abstract final class TabNavigation {
  static const List<String> _routes = [
    Routes.home,
    Routes.practice,
    Routes.vocabulary,
    Routes.progress,
    Routes.profile,
  ];

  static void go(BuildContext context, int index, {required int current}) {
    if (index == current) return;
    Navigator.of(context).pushReplacementNamed(_routes[index]);
  }
}
