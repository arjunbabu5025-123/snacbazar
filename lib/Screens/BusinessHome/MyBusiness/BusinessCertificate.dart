import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../../../Constant/ConstantColor.dart';
import '../../../CustomFunction.dart';
import '../../../CustomWidget/SrankIconsButton.dart';
import '../../../CustomWidget/SrankText.dart';



class BusinessCertificate extends StatelessWidget {
  const BusinessCertificate({super.key});

  @override
  Widget build(BuildContext context) {
    final businessList = Provider.of<UserProvider>(context).businessListAprroved;
    if (businessList.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: 100,
            color: CustomColor.topBars,
            child: Padding(
              padding: const EdgeInsets.only(left: 10, top: 60),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: const SrankIcon(
                      icon: Icons.arrow_back_ios_new_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const SranKText(
                    TxtName: "My Business Certificate",
                    Txtsize: 25,
                    Txtfontweight: FontWeight.bold,
                    textlength: 100,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: businessList.length,
              itemBuilder: (context, index) {
                final business = businessList[index];
                return GestureDetector(
                  onTap: (){
                    Get.toNamed('/pdfView',arguments: {
                      "/businessId":business.businessId
                    });
                  },
                  child: showBusinessList(context,business),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}








