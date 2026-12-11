import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class HRMSBusinessAdd extends StatelessWidget {
  const HRMSBusinessAdd({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('add_job'.tr),
      ),
    );
  }
}
