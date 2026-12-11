import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class JobProvide extends StatelessWidget {
  const JobProvide({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('job_business'.tr),
      ),
    );
  }
}
