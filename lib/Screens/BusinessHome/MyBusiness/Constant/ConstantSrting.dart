import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import '../../../../Model/Static/MenuItems.dart';

final List<MenuItem> buisenessList = [
  MenuItem(
    "my_business",
    "view_manage_businesses",
    Icons.business,
    Colors.blue,
  ),
  MenuItem(
    "addBusiness",
    "register_new_business",
    Icons.add_business_outlined,
    Colors.green,
  ),
  MenuItem(
    "businessCertificate",
    "download_verify_certificate",
    Icons.verified, // thoda relevant icon use kiya
    Colors.orange,
  ),
];
