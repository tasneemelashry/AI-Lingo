import 'package:flutter/material.dart';

class ScenarioIcons {
  static const Map<String, IconData> icons = {
    'coffee': Icons.coffee_outlined,
    'restaurant': Icons.restaurant_outlined,
    'flight': Icons.flight_takeoff_outlined,
    'hotel': Icons.hotel_outlined,
    'work': Icons.work_outline,
    'study': Icons.menu_book_outlined,
    'shopping': Icons.shopping_bag_outlined,
    'health': Icons.local_hospital_outlined,
    'home': Icons.home_outlined,
    'phone': Icons.phone_iphone_outlined,
    'people': Icons.people_outline,
    'sports': Icons.sports_soccer_outlined,
    'music': Icons.music_note_outlined,
    'transport': Icons.directions_bus_outlined,
    'money': Icons.payments_outlined,
    'chat': Icons.chat_bubble_outline,
  };

  static IconData of(String key) => icons[key] ?? Icons.chat_bubble_outline;
}
