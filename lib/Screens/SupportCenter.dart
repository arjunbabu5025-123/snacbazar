import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import 'package:srankbazaar/CustomWidget/SrankButton.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../CustomWidget/SrankText.dart';
import '../CustomWidget/TextFieldaddBusiness.dart';
import 'AccountSetting/BackEnd/AccountProvider.dart';
import '../StateManagement/SupportProvider.dart';

class Supportcenter extends StatelessWidget {
  const Supportcenter({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<Supportprovider>(context);
    final bool buasinessHas =
        Provider.of<UserProvider>(context, listen: false).hasBusiness;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColor.topBars,
        title: Text('support_center'.tr),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (buasinessHas)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SranKText(TxtName: 'business_type'.tr, Txtsize: 14),
                      SizedBox(
                        height: 6,
                      ),
                      _buildBusinessTypeDropdown(provider),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                SranKText(TxtName: 'title_required'.tr, Txtsize: 14),
                FromTextField(
                  controller: provider.tittleController,
                  hintText: 'title'.tr,
                  prefixIcon: Icons.title,
                  errorText: provider.fieldErrors['tittle'],
                  onChanged: (_) => provider.clearError('tittle'),
                ),
                SranKText(TxtName: 'description_required'.tr, Txtsize: 14),
                FromTextField(
                  controller: provider.descController,
                  hintText: 'write_problem_details'.tr,
                  prefixIcon: Icons.description,
                  errorText: provider.fieldErrors['dsc'],
                  maxLines: 4,
                  onChanged: (_) => provider.clearError('dsc'),
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SrankButton(
                        text: 'submit_button'.tr,
                        onPressed: () async {
                          if (buasinessHas) {
                            bool busines = provider.validate();
                            if (provider.validateFields() && busines) {
                              final response = await SrankBazaar.support(
                                  Provider.of<UserProvider>(context,
                                          listen: false)
                                      .user!,
                                  buasinessHas ? provider.businessType! : "",
                                  provider.tittleController.text,
                                  provider.descController.text);
                              if (response!.statusCode == 200) {
                                Get.snackbar("thank_you_reaching_out".tr,
                                    'support_request_received'.tr);
                              }
                              provider.clearAllFields();
                              Navigator.of(context).pop();
                            }
                          } else {
                            if (provider.validateFields()) {
                              final response = await SrankBazaar.support(
                                  Provider.of<UserProvider>(context,
                                          listen: false)
                                      .user!,
                                  buasinessHas ? provider.businessType! : "",
                                  provider.tittleController.text,
                                  provider.descController.text);
                              if (response!.statusCode == 200) {
                                Get.snackbar("thank_you_reaching_out".tr,
                                    'support_request_received'.tr);
                              }
                              provider.clearAllFields();
                              Navigator.of(context).pop();
                            }
                          }
                        }),
                  ],
                ),
                SizedBox(
                  height: 50,
                ),
                SranKText(TxtName: 'download_manual_guide'.tr, Txtsize: 20),
                buildManualCard(
                  title: "signup_login".tr,
                  description: "signup_login_description".tr,
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/662060210_Login & Signup Manual.pdf'),
                ),
                buildManualCard(
                  title: "business_listing".tr,
                  description: "business_listing_description".tr,
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/484459956_Business Listings Manual.pdf'),
                ),
                buildManualCard(
                  title: "adset_upload".tr,
                  description: "adset_upload_description".tr,
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/630181762_Adset Listing Manual.pdf'),
                ),
                buildManualCard(
                  title: "human_resource".tr,
                  description: "hr_description".tr,
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/443486483_Job Listing Manual.pdf'),
                ),
                _faq(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //yaha ke uper tak ka ho gya...

  Widget _buildBusinessTypeDropdown(Supportprovider supportprovider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              height: 50,
              width: double.infinity,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  border: InputBorder.none,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: supportprovider.businessType,
                    hint: Text("choose_business_type".tr),
                    isExpanded: true,
                    isDense: true,
                    items: supportprovider.businessTypeList.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['value'],
                        child: Text(item['title']!),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      supportprovider.setBusinessType(newValue);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        if (supportprovider.validateBusinessType &&
            supportprovider.businessType == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              "select_business_type".tr,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget buildManualCard({
    required VoidCallback onCallback,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue.shade50,
            radius: 22,
            child: const Icon(Icons.menu_book_rounded,
                color: Colors.blueAccent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Title and Description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // View Button
                TextButton(
                  onPressed: onCallback,
                  child: Text(
                    "view_now".tr,
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _faq() {
    return Card(
      color: CustomColor.backgroundBar,
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.help_outline, color: Colors.blueAccent),
          title: Text(
            'faq'.tr,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          childrenPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: _buildFaqList(),
        ),
      ),
    );
  }

  List<Widget> _buildFaqList() {
    final List<Map<String, String>> faqData = [
      {
        'question': 'what_is_srankbazaar_question'.tr,
        'answer':
            'what_is_srankbazaar_answer'.tr
      },
      {
        'question': 'android_ios_question'.tr,
        'answer':
            'android_ios_answer'.tr
      },
      {
        'question': 'local_services_question'.tr,
        'answer':
            'local_services_answer'.tr
      },
      {
        'question': 'reviews_question'.tr,
        'answer':
            'reviews_answer'.tr
      },
      {
        'question': 'booking_question'.tr,
        'answer':
            'booking_answer'.tr
      },
      {
        'question': 'customer_support_question'.tr,
        'answer':
            'customer_support_answer'.tr
      },
      {
        'question': 'multi_language_question'.tr,
        'answer':
            'multi_language_answer'.tr
      },
      {
        'question': 'data_security_question'.tr,
        'answer':
            'data_security_answer'.tr
      },
      {
        'question': 'services_question'.tr,
        'answer':
            'services_answer'.tr
      },
      {
        'question': 'free_use_question'.tr,
        'answer':
            'free_use_answer'.tr
      },
      {
        'question': 'payment_methods_question'.tr,
        'answer':
            'payment_methods_answer'.tr
      },
      {
        'question': 'update_profile_question'.tr,
        'answer':
            'update_profile_answer'.tr
      },
      {
        'question': 'technical_issues_question'.tr,
        'answer':
            'technical_issues_answer'.tr
      },
      {
        'question': 'create_business_account_question'.tr,
        'answer':
            'create_business_account_answer'.tr
      },
    ];

    return faqData.map((faq) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ExpansionTile(
          title: Text(
            faq['question']!,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                faq['answer']!,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            )
          ],
        ),
      );
    }).toList();
  }

  void openFileUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri,
          mode: LaunchMode
              .externalApplication); // Opens PDF in browser or external app
    } else {
      throw 'Could not launch $url';
    }
  }
}
