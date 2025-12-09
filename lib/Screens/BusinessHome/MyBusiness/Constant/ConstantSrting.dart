import 'package:flutter/material.dart';
import '../../../../Model/Static/MenuItems.dart';

final List<MenuItem> buisenessList = [
  MenuItem(
    "My Business",
    "View and manage your registered businesses",
    Icons.business,
    Colors.blue,
  ),
  MenuItem(
    "Add Business",
    "Register a new business with details",
    Icons.add_business_outlined,
    Colors.green,
  ),
  MenuItem(
    "Business Certificate",
    "Download and verify your business certificate",
    Icons.verified, // thoda relevant icon use kiya
    Colors.orange,
  ),
];
