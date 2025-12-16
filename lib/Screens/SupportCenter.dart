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
        title: const Text('Support Center '),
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
                      SranKText(TxtName: 'Business Type', Txtsize: 14),
                      SizedBox(
                        height: 6,
                      ),
                      _buildBusinessTypeDropdown(provider),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                SranKText(TxtName: 'Title*', Txtsize: 14),
                FromTextField(
                  controller: provider.tittleController,
                  hintText: 'Title',
                  prefixIcon: Icons.title,
                  errorText: provider.fieldErrors['tittle'],
                  onChanged: (_) => provider.clearError('tittle'),
                ),
                SranKText(TxtName: 'Description*', Txtsize: 14),
                FromTextField(
                  controller: provider.descController,
                  hintText: 'write Your Problem in Details',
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
                        text: '   Submit  ',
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
                                Get.snackbar("Thank You for reaching out!",
                                    'We have received your support request. Our team is reviewing your query and will get back to you within 72 working hours. We appreciate your patience. \n– Team SrankBazaar');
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
                                Get.snackbar("Thank You for reaching out!",
                                    'We have received your support request. Our team is reviewing your query and will get back to you within 72 working hours. We appreciate your patience. \n– Team SrankBazaar');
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
                SranKText(TxtName: 'Download Manual Guide', Txtsize: 20),
                buildManualCard(
                  title: "Sign Up / Login",
                  description:
                      "Easily register or log in to your SrankBazaar account using mobile number or email with OTP verification.",
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/662060210_Login & Signup Manual.pdf'),
                ),
                buildManualCard(
                  title: "Business Listing",
                  description:
                      "List your business with complete details including name, category, logo, and contact information to boost visibility.",
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/484459956_Business Listings Manual.pdf'),
                ),
                buildManualCard(
                  title: "Adset Upload",
                  description:
                      "Upload promotional banners and select top, middle, or bottom placement to promote your business across the platform.",
                  onCallback: () => openFileUrl(
                      'https://admin.srankbazaar.com/UserManual/630181762_Adset Listing Manual.pdf'),
                ),
                buildManualCard(
                  title: "Human Resource",
                  description:
                      "Post jobs, manage applicants, and streamline hiring through SrankBazaar's built-in HRMS tools.",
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
                    hint: const Text("Choose a business type"),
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
              "Please select business type",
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
                  child: const Text(
                    "View Now",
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
          title: const Text(
            'Frequently Asked Questions',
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
        'question': 'What is SrankBazaar, how does it work?',
        'answer':
            'SrankBazaar is an online local search platform and business directory. It helps users find businesses, services, and products across India.'
      },
      {
        'question': 'Is SrankBazaar available on Android and iOS?',
        'answer':
            'Yes, the app is available on both Android and iOS platforms with deals, discounts, and a wide business database.'
      },
      {
        'question': 'Can I find local services near me?',
        'answer':
            'Yes. Use location or GPS to find services like restaurants, electricians, and hospitals near you.'
      },
      {
        'question': 'Can I read/write reviews for businesses?',
        'answer':
            'Yes, just tap the business profile and add or view reviews and ratings.'
      },
      {
        'question': 'How to book appointments or services?',
        'answer':
            'Search the business → go to profile → book via call or WhatsApp. Set a reminder after confirmation.'
      },
      {
        'question': 'How do I contact customer support?',
        'answer':
            'Login to the app → Go to Account → Help Centre → Submit your query via email. Our team will reply shortly.'
      },
      {
        'question': 'Is the app available in multiple languages?',
        'answer': 'Currently available in English. More languages coming soon.'
      },
      {
        'question': 'Is my information secure?',
        'answer':
            'Yes. We use best practices to protect your personal and payment data.'
      },
      {
        'question': 'What services are available?',
        'answer':
            'Find restaurants, shops, schools, doctors, plumbers, electricians, and more by category, location, or name.'
      },
      {
        'question': 'Is SrankBazaar free to use?',
        'answer':
            'Yes. You can browse, search, and book services without any fee.'
      },
      {
        'question': 'What payment methods are accepted?',
        'answer':
            'Depends on the business. It may include COD, GPay, Paytm, Cards, NetBanking, etc.'
      },
      {
        'question': 'How to update my profile?',
        'answer':
            'Login → Go to Account → My Profile → Edit Profile → Update information.'
      },
      {
        'question': 'Facing technical issues?',
        'answer':
            'Check internet, restart app, update app. Still an issue? Contact us via Help Centre.'
      },
      {
        'question': 'How to create a business account?',
        'answer':
            'Login → Go to Account → Add Business → Fill required details → Submit → Approval by backend team.'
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
