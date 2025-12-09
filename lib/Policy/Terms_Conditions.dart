import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

class Terms_Conditions extends StatelessWidget { // Changed to StatelessWidget
  const Terms_Conditions({super.key});

  @override
  Widget build(BuildContext context) {
    Future<void> _launchURL(String url) async {
      try {
        await launchUrlString(url);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url. Error: $e')),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text("Terms & Conditions"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(  // Changed to ListView
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // AGREEMENT TO OUR LEGAL TERMS section
              const Text(
                'AGREEMENT TO OUR LEGAL TERMS',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'We are Srank Infotech Private Limited, doing business as SrankBazaar (Trademark) .\n'
                    'We operate the website ',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              InkWell(
                onTap: () => _launchURL('https://srankbazaar.com'),
                child: const Text(
                  'https://srankbazaar.com',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 18,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const Text(
                ' (the "Site"), the mobile application SrankBazaar (the "App"), ',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              InkWell( // Play Store link
                onTap: () => _launchURL('https://play.google.com/store/apps/details?id=com.SrankBazaar.BusinessListing'),
                child: const Text(
                  'https://play.google.com/store/apps/details?id=com.SrankBazaar.BusinessListing',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              Text(
                ' as well as any other related products and services that refer or link to these legal terms (the "Legal Terms") (collectively, the "Services").\n'
                    'These Legal Terms constitute a legally binding agreement made between you, whether personally or on behalf of an entity ("you"), and Srank Infotech Private Limited, concerning your access to and use of the Services. You agree that by accessing the Services, you have read, understood, and agreed to be bound by all of these Legal Terms. IF YOU DO NOT AGREE WITH ALL OF THESE LEGAL TERMS, THEN YOU ARE EXPRESSLY PROHIBITED FROM USING THE SERVICES AND YOU MUST DISCONTINUE USE IMMEDIATELY.\n'
                    'You agree that by accessing the Services, you have read, understood, and agreed to be bound by all of these Legal Terms. IF YOU DO NOT AGREE WITH ALL OF THESE LEGAL TERMS, THEN YOU ARE EXPRESSLY PROHIBITED FROM USING THE SERVICES AND YOU MUST DISCONTINUE USE IMMEDIATELY.\n'
                    'We will provide you with prior notice of any scheduled changes to the Services you are using. Changes to Legal Terms will become effective seven (7) days after the notice is given, except if the changes apply to security updates, and new functionality, in which case the changes will be effective immediately. By continuing to use the Services after the effective date of any changes, you agree to be bound by the modified terms. If you disagree with such changes, you may terminate Your Services.\n'
                    'The Services are intended for users who are at least 18 years old. Persons under the age of 18 are not permitted to use or register for the Services.\n'
                    'We recommend that you  a copy of these Legal Terms for your records',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 14),
              Text(
                'TABLE OF CONTENTS',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
              SizedBox(height: 6),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '1. ',  // Number 1 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'OUR SERVICES\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '2. ',  // Number 2 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'INTELLECTUAL PROPERTY RIGHTS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '3. ',  // Number 3 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'USER REPRESENTATIONS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '4. ',  // Number 4 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'USER REGISTRATION\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '5. ',  // Number 5 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'PURCHASES AND PAYMENT\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '6. ',  // Number 6 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'SUBSCRIPTIONS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '7. ',  // Number 7 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'PROHIBITED ACTIVITIES\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '8. ',  // Number 8 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'USER GENERATED CONTRIBUTIONS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '9. ',  // Number 9 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'CONTRIBUTION LICENSE\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '10. ',  // Number 10 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'GUIDELINES FOR REVIEWS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '11. ',  // Number 11 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'MOBILE APPLICATION LICENSE\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '12. ',  // Number 12 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'SERVICES MANAGEMENT\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '13. ',  // Number 13 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'PRIVACY POLICY\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '14. ',  // Number 14 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'COPYRIGHT INFRINGEMENTS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '15. ',  // Number 15 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'TERM AND TERMINATION\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '16. ',  // Number 16 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'MODIFICATIONS AND INTERRUPTIONS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '17. ',  // Number 17 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'GOVERNING LAW\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '18. ',  // Number 18 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'DISPUTE RESOLUTION\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '19. ',  // Number 19 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'CORRECTIONS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '20. ',  // Number 20 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'DISCLAIMER\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '21. ',  // Number 21 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'LIMITATIONS OF LIABILITY\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '22. ',  // Number 22 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'INDEMNIFICATION\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '23. ',  // Number 23 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'USER DATA\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '24. ',  // Number 24 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'ELECTRONIC COMMUNICATIONS, TRANSACTIONS, AND SIGNATURES\n',
                      style: TextStyle(color: Colors.blue, fontSize: 15),
                    ),
                    TextSpan(
                      text: '25. ',  // Number 25 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'MISCELLANEOUS\n',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                    TextSpan(
                      text: '26. ',  // Number 26 in black
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    TextSpan(
                      text: 'CONTACT US',
                      style: TextStyle(color: Colors.blue, fontSize: 16),
                    ),
                  ],
                ),
                textAlign: TextAlign.justify,
              ),

              SizedBox(height: 12),
              Text(
                '1. OUR SERVICES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'The information provided when using the Services is not intended for distribution to or use by any person or entity in any jurisdiction or country where such distribution or use would be contrary to law or regulation or which would subject us to any registration requirement within such jurisdiction or country. Accordingly, those persons who choose to access the Services from other locations do so on their own initiative and are solely responsible for compliance with local laws, if and to the extent local laws are applicable.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '2. INTELLECTUAL PROPERTY RIGHTS',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Our intellectual property\n'
                    'We are the owner or the licensee of all intellectual property rights in our Services, including all source code, databases, functionality, software, website designs, audio, video, text, photographs, and graphics in the Services (collectively, the "Content"), as well as the trademarks, service marks, and logos contained therein (the "Marks").\n'
                    'Our Content and Marks are protected by copyright and trademark laws (and various other intellectual property rights and unfair competition laws) and treaties in the United States and around the world.\n'
                    'The Content and Marks are provided in or through the Services "AS IS" for your personal, non-commercial use or internal business purpose only.\n'
                    'Your Use of Our Services\n'
                    'Subject to your compliance with these Legal Terms, including the "PROHIBITED ACTIVITIES" section below, we grant you a non-exclusive, non-transferable, revocable license to:\n'
                    '• Access the Services; and\n'
                    '• Download or  a copy of any portion of the Content to which you have properly gained access.\n'
                    'Solely for your personal, non-commercial use or internal business purpose.\n'
                    'Except as set out in this section or elsewhere in our Legal Terms, no part of the Services and no Content or Marks may be copied, reproduced, aggregated, republished, uploaded, posted, publicly displayed, encoded, translated, transmitted, distributed, sold, licensed, or otherwise exploited for any commercial purpose whatsoever, without our express prior written permission.\n'
                    'If you wish to make any use of the Services, Content, or Marks other than as set out in this section or elsewhere in our Legal Terms, please address your request to: support@srankbazaar.com . If we ever grant you the permission to post, reproduce, or publicly display any part of our Services or Content, you must identify us as the owners or licensors of the Services, Content, or Marks and ensure that any copyright or proprietary notice appears or is visible on posting, reproducing, or displaying our Content.\n'
                    'We reserve all rights not expressly granted to you in and to the Services, Content, and Marks.\n'
                    'Any breach of these Intellectual Property Rights will constitute a material breach of our Legal Terms and your right to use our Services will terminate immediately.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Your Submissions and Contributions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Please review this section and the "PROHIBITED ACTIVITIES" section carefully prior to using our Services to understand the (a) rights you give us and (b) obligations you have when you post or upload any content through the Services.\n'
                    'Submissions:\n'
                    'By directly sending us any question, comment, suggestion, idea, feedback, or other information about the Services ("Submissions"), you agree to assign to us all intellectual property rights in such Submission. You agree that we shall own this Submission and be entitled to its unrestricted use and dissemination for any lawful purpose, commercial or otherwise, without acknowledgment or compensation to you.\n'
                    'Contributions:\n'
                    'The Services may invite you to chat, contribute to, or participate in blogs, message boards, online forums, and other functionality during which you may create, submit, post, display, transmit, publish, distribute, or broadcast content and materials to us or through the Services, including but not limited to text, writings, video, audio, photographs, music, graphics, comments, reviews, rating suggestions, personal information, or other material ("Contributions"). Any Submission that is publicly posted shall also be treated as a Contribution.\n'
                    'You understand that Contributions may be viewable by other users of the Services.\n'
                    'When you post Contributions, you grant us a license (including use of your name, trademarks, and logos):\n'
                    'By posting any Contributions, you grant us an unrestricted, unlimited, irrevocable, perpetual, non-exclusive, transferable, royalty-free, fully-paid, worldwide right, and license to: use, copy, reproduce, distribute, sell, resell, publish, broadcast, retitle, store, publicly perform, publicly display, reformat, translate, excerpt (in whole or in part), and exploit your Contributions (including, without limitation, your image, name, and voice) for any purpose, commercial, advertising, or otherwise, to prepare derivative works of, or incorporate into other works, your Contributions, and to sublicense the licenses granted in this section.\n'
                    'Our use and distribution may occur in any media formats and through any media channels.\n'
                    'This license includes our use of your name, company name, and franchise name, as applicable, and any of the trademarks, service marks, trade names, logos, and personal and commercial images you provide.\n'
                    'You are responsible for what you post or upload:\n'
                    'By sending us Submissions and/or posting Contributions through any part of the Services or making Contributions accessible through the Services by linking your account through the Services to any of your social networking accounts, you:\n'
                    '• confirm that you have read and agree with our "PROHIBITED ACTIVITIES" and will not post, send, publish, upload, or transmit through the Services any Submission nor post any Contribution that is illegal, harassing, hateful, harmful, defamatory, obscene, bullying, abusive, discriminatory, threatening to any person or group, sexually explicit, false, inaccurate, deceitful, or misleading;\n'
                    '• to the extent permissible by applicable law, waive any and all moral rights to any such Submission and/or Contribution;\n'
                    '• warrant that any such Submission and/or Contributions are original to you or that you have the necessary rights and licenses to submit such Submissions and/or Contributions and that you have full authority to grant us the above-mentioned rights in relation to your Submissions and/or Contributions; and\n'
                    '• warrant and represent that your Submissions and/or Contributions do not constitute confidential information.\n'
                    'You are solely responsible for your Submissions and/or Contributions and you expressly agree to reimburse us for any and all losses that we may suffer because of your breach of\n'
                    '(a) this section,\n'
                    '(b) any third party\'s intellectual property rights, or\n'
                    '(c) applicable law\n'
                    'We may remove or edit your Content:\n'
                    'Although we have no obligation to monitor any Contributions, we shall have the right to remove or edit any Contributions at any time without notice if in our reasonable opinion we consider such Contributions harmful or in breach of these Legal Terms. If we remove or edit any such Contributions, we may also suspend or disable your account and report you to the authorities.\n'
                    'Copyright infringement\n'
                    'We respect the intellectual property rights of others. If you believe that any material available on or through the Services infringes upon any copyright you own or control, please immediately refer to the "COPYRIGHT INFRINGEMENTS" section below.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '3. USER REPRESENTATIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'By using the Services, you represent and warrant that:\n'
                    '(1) all registration information you submit will be true, accurate, current, and complete;\n'
                    '(2) you will maintain the accuracy of such information and promptly update such registration information as necessary;\n'
                    '(3) you have the legal capacity and you agree to comply with these Legal Terms;\n'
                    '(4) you are not a minor in the jurisdiction in which you reside;\n'
                    '(5) you will not access the Services through automated or non-human means, whether through a bot, script or otherwise;\n'
                    '(6) you will not use the Services for any illegal or unauthorized purpose; and\n'
                    '(7) your use of the Services will not violate any applicable law or regulation.\n'
                    'If you provide any information that is untrue, inaccurate, not current, or incomplete, we have the right to suspend or terminate your account and refuse any and all current or future use of the Services (or any portion thereof).',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '4. USER REGISTRATION',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'You may be required to register to use the Services. You agree to keep your password confidential and will be responsible for all use of your account and password. We reserve the right to remove, reclaim, or change a username you select if we determine, in our sole discretion, that such username is inappropriate, obscene, or otherwise objectionable.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '5. PURCHASES AND PAYMENT',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We accept the following forms of payment:\n'
                    'Mastercard\n'
                    'Visa\n'
                    'PayPal\n'
                    'UPI\n'
                    'Debit card\n'
                    'Credit card\n'
                    'You agree to provide current, complete, and accurate purchase and account information for all purchases made via the Services. You further agree to promptly update account and payment information, including email address, payment method, and payment card expiration date, so that we can complete your transactions and contact you as needed. Sales tax will be added to the price of purchases as deemed required by us. We may change prices at any time. All payments shall be in Indian rupee.\n'
                    'You agree to pay all charges at the prices then in effect for your purchases and any applicable shipping fees, and you authorize us to charge your chosen payment provider for any such amounts upon placing your order. We reserve the right to correct any errors or mistakes in pricing, even if we have already requested or received payment.\n'
                    'We reserve the right to refuse any order placed through the Services. We may, in our sole discretion, limit or cancel quantities purchased per person, per household, or per order. These restrictions may include orders placed by or under the same customer account, the same payment method, and/or orders that use the same billing or shipping address. We reserve the right to limit or prohibit orders that, in our sole judgment, appear to be placed by dealers, resellers, or distributors.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '6. SUBSCRIPTIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'BILLING AND RENEWAL\n'
                    '1. Renewal Process: -\n'
                    'Users who wish to continue advertising on the SrankBazaar (Trademark) Platform can renew their subscription by navigating to the "My Account" section in the mobile application. Under"Subscription Details," users will find the option to renew their subscription.\n'
                    '1. Users will be notified via email and within the app 7 days prior to the expiration of their current subscription, reminding them to renew.\n'
                    '2. Payment for Renewal: - To renew a subscription, users must select a preferred payment method from the options provided. Payments can be made through credit/debit cards, net banking, or other available payment gateways within the app.\n'
                    '3. Upon successful payment, the subscription will be renewed for the selected term, and users will receive a confirmation email with the renewal details.\n'
                    '4. Failure to Renew: - If a subscription is not renewed before the expiration date, the user\'s advertisements will be removed from the platform, and they will lose access to any premium features associated with the subscription.\n'
                    '5. Users can still reactivate their subscription within 30 days of expiration by following the renewal process. After 30 days, a new subscription will be required to resume advertising.\n'
                    'Cancellation\n'
                    'All purchases are non-refundable. You can cancel your subscription at any time by contacting us using the contact information provided below. Your cancellation will take effect at the end of the current paid term. If you have any questions or are unsatisfied with our Services, please email us at support@srankbazaar.com .\n'
                    'Fee Changes\n'
                    'We may, from time to time, make changes to the subscription fee and will communicate any price changes to you in accordance with applicable law.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '7. PROHIBITED ACTIVITIES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'You may not access or use the Services for any purpose other than that for which we make the Services available. The Services may not be used in connection with any commercial endeavors except those that are specifically endorsed or approved by us.\n'
                    'As a user of the Services, you agree not to:\n'
                    '• Systematically retrieve data or other content from the Services to create or compile, directly or indirectly, a collection, compilation, database, or directory without written permission from us.\n'
                    '• Trick, defraud, or mislead us and other users, especially in any attempt to learn sensitive account information such as user passwords.\n'
                    '• Circumvent, disable, or otherwise interfere with security-related features of the Services, including features that prevent or restrict the use or copying of any Content or enforce limitations on the use of the Services and/or the Content contained therein.\n'
                    '• Disparage, tarnish, or otherwise harm, in our opinion, us and/or the Services.\n'
                    '• Use any information obtained from the Services in order to harass, abuse, or harm another person.\n'
                    '• Make improper use of our support services or submit false reports of abuse or misconduct.\n'
                    '• Use the Services in a manner inconsistent with any applicable laws or regulations.\n'
                    '• Engage in unauthorized framing of or linking to the Services.\n'
                    '• Upload or transmit (or attempt to upload or to transmit) viruses, Trojan horses, or other material, including excessive use of capital letters and spamming (continuous posting of repetitive text), that interferes with any party\'s uninterrupted use and enjoyment of the Services or modifies, impairs, disrupts, alters, or interferes with the use, features, functions, operation, or maintenance of the Services.\n'
                    '• Engage in any automated use of the system, such as using scripts to send comments or messages, or using any data mining, robots, or similar data gathering and extraction tools.\n'
                    '• Delete the copyright or other proprietary rights notice from any Content.\n'
                    '• Attempt to impersonate another user or person or use the username of another user.\n'
                    '• Upload or transmit (or attempt to upload or to transmit) any material that acts as a passive or active information collection or transmission mechanism, including without limitation, clear graphics interchange formats ("gifs"), 1×1 pixels, web bugs, cookies, or other similar devices (sometimes referred to as "spyware" or "passive collection mechanisms" or "pcms")\n'
                    '• Interfere with, disrupt, or create an undue burden on the Services or the networks or services connected to the Services.\n'
                    '• Harass, annoy, intimidate, or threaten any of our employees or agents engaged in providing any portion of the Services to you.\n'
                    '• Attempt to bypass any measures of the Services designed to prevent or restrict access to the Services, or any portion of the Services.\n'
                    '• Copy or adapt the Services\' software, including but not limited to Flash, PHP, HTML, JavaScript, or other code.\n'
                    '• Except as permitted by applicable law, decipher, decompile, disassemble, or reverse engineer any of the software comprising or in any way making up a part of the Services.\n'
                    '• Except as may be the result of standard search engine or Internet browser usage, use, launch, develop, or distribute any automated system, including without limitation, any spider, robot, cheat utility, scraper, or offline reader that accesses the Services, or use or launch any unauthorized script or other software.\n'
                    '• Use a buying agent or purchasing agent to make purchases on the Services.\n'
                    '• Make any unauthorized use of the Services, including collecting usernames and/or email addresses of users by electronic or other means for the purpose of sending unsolicited email, or creating user accounts by automated means or under false pretenses.\n'
                    '• Use the Services as part of any effort to compete with us or otherwise use the Services and/or the Content for any revenue-generating endeavor or commercial enterprise.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '8. USER GENERATED CONTRIBUTIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'The Services may invite you to chat, contribute to, or participate in blogs, message boards, online forums, and other functionality, and may provide you with the opportunity to create, submit, post, display, transmit, perform, publish, distribute, or broadcast content and materials to us or on the Services, including but not limited to text, writings, video, audio, photographs, graphics, comments, suggestions, or personal information or other material (collectively, "Contributions"). Contributions may be viewable by other users of the Services and through third-party websites. As such, any Contributions you transmit may be treated as non-confidential and non-proprietary. When you create or make available any Contributions, you thereby represent and warrant that:\n'
                    '• The creation, distribution, transmission, public display, or performance, and the accessing, downloading, or copying of your Contributions do not and will not infringe the proprietary rights, including but not limited to the copyright, patent, trademark, trade secret, or moral rights of any third party.\n'
                    '• You are the creator and owner of or have the necessary licenses, rights, consents, releases, and permissions to use and to authorize us, the Services, and other users of the Services to use your Contributions in any manner contemplated by the Services and these Legal Terms.\n'
                    '• You have the written consent, release, and/or permission of each and every identifiable individual person in your Contributions to use the name or likeness of each and every such identifiable individual person to enable inclusion and use of your Contributions in any manner contemplated by the Services and these Legal Terms.\n'
                    '• Your Contributions are not false, inaccurate, or misleading.\n'
                    '• Your Contributions are not unsolicited or unauthorized advertising, promotional materials, pyramid schemes, chain letters, spam, mass mailings, or other forms of solicitation.\n'
                    '• Your Contributions are not obscene, lewd, lascivious, filthy, violent, harassing, libelous, slanderous, or otherwise objectionable (as determined by us).\n'
                    '• Your Contributions do not ridicule, mock, disparage, intimidate, or abuse anyone.\n'
                    '• Your Contributions are not used to harass or threaten (in the legal sense of those terms) any other person and to promote violence against a specific person or class of people.\n'
                    '• Your Contributions do not violate any applicable law, regulation, or rule.\n'
                    '• Your Contributions do not violate the privacy or publicity rights of any third party.\n'
                    '• Your Contributions do not violate any applicable law concerning child pornography, or otherwise intended to protect the health or well-being of minors.\n'
                    '• Your Contributions do not include any offensive comments that are connected to race, national origin, gender, sexual preference, or physical handicap.\n'
                    '• Your Contributions do not otherwise violate, or link to material that violates, any provision of these Legal Terms, or any applicable law or regulation.\n'
                    'Any use of the Services in violation of the foregoing violates these Legal Terms and may result in, among other things, termination or suspension of your rights to use the Services.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '9. CONTRIBUTION LICENSE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'By posting your Contributions to any part of the Services, you automatically grant, and you represent and warrant that you have the right to grant, to us an unrestricted, unlimited, irrevocable, perpetual, non-exclusive, transferable, royalty-free, fully-paid, worldwide right, and license to host, use, copy, reproduce, disclose, sell, resell, publish, broadcast, retitle, archive, store, cache, publicly perform, publicly display, reformat, translate, transmit, excerpt (in whole or in part), and distribute such Contributions (including, without limitation, your image and voice) for any purpose, commercial, advertising, or otherwise, and to prepare derivative works of, or incorporate into other works, such Contributions, and grant and authorize sublicenses of the foregoing. The use and distribution may occur in any media formats and through any media channels.\n'
                    'This license will apply to any form, media, or technology now known or hereafter developed, and includes our use of your name, company name, and franchise name, as applicable, and any of the trademarks, service marks, trade names, logos, and personal and commercial images you provide. You waive all moral rights in your Contributions, and you warrant that moral rights have not otherwise been asserted in your Contributions.\n'
                    'We do not assert any ownership over your Contributions. You retain full ownership of all of your Contributions and any intellectual property rights or other proprietary rights associated with your Contributions. We are not liable for any statements or representations in your Contributions provided by you in any area on the Services. You are solely responsible for your Contributions to the Services and you expressly agree to exonerate us from any and all responsibility and to refrain from any legal action against us regarding your Contributions.\n'
                    'We have the right, in our sole and absolute discretion,\n'
                    '(1) to edit, redact, or otherwise change any Contributions;\n'
                    '(2) to re-categorize any Contributions to place them in more appropriate locations on the Services; and\n'
                    '(3) to pre-screen or delete any Contributions at any time and for any reason, without notice.\n'
                    'We have no obligation to monitor your Contributions.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '10. GUIDELINES FOR REVIEWS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We may provide you areas on the Services to leave reviews or ratings. When posting a review, you must comply with the following criteria:\n'
                    '(1) you should have firsthand experience with the person/entity being reviewed;\n'
                    '(2) your reviews should not contain offensive profanity, or abusive, racist, offensive, or hateful language;\n'
                    '(3) your reviews should not contain discriminatory references based on religion, race, gender, national origin, age, marital status, sexual orientation, or disability;\n'
                    '(4) your reviews should not contain references to illegal activity;\n'
                    '(5) you should not be affiliated with competitors if posting negative reviews;\n'
                    '(6) you should not make any conclusions as to the legality of conduct;\n'
                    '(7) you may not post any false or misleading statements; and\n'
                    '(8) you may not organize a campaign encouraging others to post reviews, whether positive or negative.\n'
                    'We may accept, reject, or remove reviews in our sole discretion. We have absolutely no obligation to screen reviews or to delete reviews, even if anyone considers reviews objectionable or inaccurate. Reviews are not endorsed by us, and do not necessarily represent our opinions or the views of any of our affiliates or partners. We do not assume liability for any review or for any claims, liabilities, or losses resulting from any review. By posting a review, you hereby grant to us a perpetual, non-exclusive, worldwide, royalty-free, fully paid, assignable, and sublicensable right and license to reproduce, modify, translate, transmit by any means, display, perform, and/or distribute all content relating to review.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '11. MOBILE APPLICATION LICENSE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Use License\n'
                    'If you access the Services via the App, then we grant you a revocable, non-exclusive, non-transferable, limited right to install and use the App on wireless electronic devices owned or controlled by you, and to access and use the App on such devices strictly in accordance with the terms and conditions of this mobile application license contained in these Legal Terms.\n'
                    'You shall not:\n'
                    '(1) except as permitted by applicable law, decompile, reverse engineer, disassemble, attempt to derive the source code of, or decrypt the App;\n'
                    '(2) make any modification, adaptation, improvement, enhancement, translation, or derivative work from the App;\n'
                    '(3) violate any applicable laws, rules, or regulations in connection with your access or use of the App;\n'
                    '(4) remove, alter, or obscure any proprietary notice (including any notice of copyright or trademark) posted by us or the licensors of the App;\n'
                    '(5) use the App for any revenue-generating endeavor, commercial enterprise, or other purpose for which it is not designed or intended;\n'
                    '(6) make the App available over a network or other environment permitting access or use by multiple devices or users at the same time;\n'
                    '(7) use the App for creating a product, service, or software that is, directly or indirectly, competitive with or in any way a substitute for the App;\n'
                    '(8) use the App to send automated queries to any website or to send any unsolicited commercial email; or\n'
                    '(9) use any proprietary information or any of our interfaces or our other intellectual property in the design, development, manufacture, licensing, or distribution of any applications, accessories, or devices for use with the App.\n'
                    'Apple and Android Devices\n'
                    'The following terms apply when you use the App obtained from either the Apple Store or Google Play (each an "App Distributor") to access the Services:\n'
                    '(1) the license granted to you for our App is limited to a non-transferable license to use the application on a device that utilizes the Apple iOS or Android operating systems, as applicable, and in accordance with the usage rules set forth in the applicable App Distributor\'s terms of service;\n'
                    '(2) we are responsible for providing any maintenance and support services with respect to the App as specified in the terms and conditions of this mobile application license contained in these Legal Terms or as otherwise required under applicable law, and you acknowledge that each Appp Distributor has no obligation whatsoever to furnish any maintenance andsupport services with respect to the App;\n'
                    '(3) in the event of any failure of the App to conform to any applicable warranty, you maynotify the applicable App Distributor, and the App Distributor, in accordance with its termsand policies, may refund the purchase price, if any, paid for the App, and to the maximumextent permitted by applicable law, the App Distributor will have no other warrantyobligation whatsoever with respect to the App;\n'
                    '(4) you must comply with applicable third-party terms of agreement when using the App, e.g.,if you have a VoIP application, then you must not be in violation of their wireless data serviceagreement when using the App; and\n'
                    '(5) you acknowledge and agree that the App Distributors are third-party beneficiaries of theterms and conditions in this mobile application license contained in these Legal Terms, andthat each App Distributor will have the right (and will be deemed to have accepted the right)to enforce the terms and conditions in this mobile application license contained in these LegalTerms against you as a third-party beneficiary thereof.;',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '12. SERVICES MANAGEMENT',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We reserve the right, but not the obligation, to:\n'
                    '(1) monitor the Services for violations of these Legal Terms;\n'
                    '(2) take appropriate legal action against anyone who, in our sole discretion, violates the law or\n'
                    'these Legal Terms, including without limitation, reporting such user to law enforcement\n'
                    'authorities;\n'
                    '(3) in our sole discretion and without limitation, refuse, restrict access to, limit the availability\n'
                    'of, or disable (to the extent technologically feasible) any of your Contributions or any portion\n'
                    'thereof;\n'
                    '➢ Apple and Android Devices\n'
                    '(4) in our sole discretion and without limitation, notice, or liability, to remove from the\n'
                    'Services or otherwise disable all files and content that are excessive in size or are in any way\n'
                    'burdensome to our systems; and\n'
                    '(5) otherwise manage the Services in a manner designed to protect our rights and property\n'
                    'and to facilitate the proper functioning of the Services.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '13. PRIVACY POLICY',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We care about data privacy and security. Please review our Privacy\n'
                    'Policy:https://www.srankbazaar.com/privacyPolicy. By using the Services, you agree to be bound by\n'
                    'our Privacy Policy, which is incorporated into these Legal Terms. Please be advised the\n'
                    'Services are hosted in India. If you access the Services from any other region of the world with\n'
                    'laws or other requirements governing personal data collection, use, or disclosure that differ\n'
                    'from applicable laws in India, then through your continued use of the Services, you are\n'
                    'transferring your data to India, and you expressly consent to have your data transferred to and\n'
                    'processed in India.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '14. COPYRIGHT INFRINGEMENTS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We respect the intellectual property rights of others. If you believe that any material available\n'
                    'on or through the Services infringes upon any copyright you own or control, please\n'
                    'immediately notify us using the contact information provided below (a "Notification"). A copy\n'
                    'of your Notification will be sent to the person who posted or stored the material addressed in\n'
                    'the Notification. Please be advised that pursuant to applicable law you may be held liable for\n'
                    'damages if you make material misrepresentations in a Notification. Thus, if you are not sure\n'
                    'that material located on or linked to by the Services infringes your copyright, you should\n'
                    'consider first contacting an attorney.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '15. TERM AND TERMINATION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'These Legal Terms shall remain in full force and effect while you use the Services. WITHOUT\n'
                    'LIMITING ANY OTHER PROVISION OF THESE LEGAL TERMS, WE RESERVE THE RIGHT TO, IN\n'
                    'OUR SOLE DISCRETION AND WITHOUT NOTICE OR LIABILITY, DENY ACCESS TO AND USE OF\n'
                    'THE SERVICES (INCLUDING BLOCKING CERTAIN IP ADDRESSES), TO ANY PERSON FOR ANY\n'
                    'REASON OR FOR NO REASON, INCLUDING WITHOUT LIMITATION FOR BREACH OF ANY\n'
                    'REPRESENTATION, WARRANTY, OR COVENANT CONTAINED IN THESE LEGAL TERMS OR OF\n'
                    'ANY APPLICABLE LAW OR REGULATION. WE MAY TERMINATE YOUR USE OR PARTICIPATION IN\n'
                    'THE SERVICES OR DELETE YOUR ACCOUNT AND ANY CONTENT OR INFORMATION THAT YOU\n'
                    'POSTED AT ANY TIME, WITHOUT WARNING, IN OUR SOLE DISCRETION.\n'
                    'If we terminate or suspend your account for any reason, you are prohibited from registering\n'
                    'and creating a new account under your name, a fake or borrowed name, or the name of any\n'
                    'third party, even if you may be acting on behalf of the third party. In addition to terminating or\n'
                    'suspending your account, we reserve the right to take appropriate legal action, including\n'
                    'without limitation pursuing civil, criminal, and injunctive redress.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '16. MODIFICATIONS AND INTERRUPTIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We reserve the right to change, modify, or remove the contents of the Services at any time or\n'
                    'for any reason at our sole discretion without notice. However, we have no obligation to\n'
                    'update any information on our Services. We will not be liable to you or any third party for any\n'
                    'modification, price change, suspension, or discontinuance of the Services.\n'
                    'We cannot guarantee the Services will be available at all times. We may experience hardware,\n'
                    'software, or other problems or need to perform maintenance related to the Services, resulting\n'
                    'in interruptions, delays, or errors. We reserve the right to change, revise, update, suspend,\n'
                    'discontinue, or otherwise modify the Services at any time or for any reason without notice to\n'
                    'you. You agree that we have no liability whatsoever for any loss, damage, or inconvenience\n'
                    'caused by your inability to access or use the Services during any downtime or discontinuance\n'
                    'of the Services. Nothing in these Legal Terms will be construed to obligate us to maintain and\n'
                    'support the Services or to supply any corrections, updates, or releases in connection\n'
                    'therewith.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '17. GOVERNING LAW',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '1. These Legal Terms shall be governed by and defined following the laws of India. Srank\n'
                    'Infotech Private Limited and yourself irrevocably consent that the courts of India shall\n'
                    'have exclusive jurisdiction to resolve any dispute which may arise in connection with\n'
                    'these Legal Terms.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '18. DISPUTE RESOLUTION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '➢ Informal Negotiations\n'
                    'To expedite resolution and control the cost of any dispute, controversy, or claim related to\n'
                    'these Legal Terms (each a "Dispute" and collectively, the "Disputes") brought by either you or\n'
                    'us (individually, a "Party" and collectively, the "Parties"), the Parties agree to first attempt to\n'
                    'negotiate any Dispute (except those Disputes expressly provided below) informally for at\n'
                    'least thirty (30) days before initiating arbitration. Such informal negotiations commence upon\n'
                    'written notice from one Party to the other Party.\n'
                    '➢ Binding Arbitration\n'
                    'Any dispute arising out of or in connection with these Legal Terms, including any question\n'
                    'regarding its existence, validity, or termination, shall be referred to and finally resolved by the\n'
                    'Arbitration and Conciliation Act 1996,Governed by India, which, as a result of referring to it, is\n'
                    'considered as the part of this clause. The number of arbitrators shall be three (3). The seat, or\n'
                    'legal place, or arbitration shall be New delhi, India. The language ofthe proceedings shall be \n'
                    'Hindi. The governing law of these Legal Terms shall be substantive law of India.\n'
                    '➢ Restrictions\n'
                    'The Parties agree that any arbitration shall be limited to the Dispute between the Parties\n'
                    'individually. To the full extent permitted by law,\n'
                    '(a) no arbitration shall be joined with any other proceeding;\n'
                    '(b) there is no right or authority for any Dispute to be arbitrated on a class- action basis or to\n'
                    'utilize class action procedures; and\n'
                    '(c) there is no right or authority for any Dispute to be brought in a purported representative\n'
                    'capacity on behalf of the general public or any other persons.\n'
                    '➢ Exceptionsto Informal Negotiations and Arbitration\n'
                    'The Parties agree that the following Disputes are not subject to the above provisions\n'
                    'concerning informal negotiations binding arbitration:\n'
                    '(a) any Disputes seeking to enforce or protect, or concerning the validity of, any of the\n'
                    'intellectual property rights of a Party;\n'
                    '(b) any Dispute related to, or arising from, allegations of theft, piracy, invasion of privacy,\n'
                    'or unauthorized use; and\n'
                    '(c) any claim for injunctive relief. If this provision is found to be illegal or unenforceable, then\n'
                    'neither Party will elect to arbitrate any Dispute falling within that portion of this provision\n'
                    'found to be illegal or unenforceable and such Dispute shall be decided by a court of\n'
                    'competent jurisdiction within the courts listed for jurisdiction above, and the Parties agree to\n'
                    'submit to the personal jurisdiction of that court.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '19. CORRECTIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'There may be information on the Services that contains typographical errors, inaccuracies, or\n'
                    'omissions, including descriptions, pricing, availability, and various other information. We\n'
                    'reserve the right to correct any errors, inaccuracies, or omissions and to change or update the\n'
                    'information on the Services at any time, without prior notice',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '20. DISCLAIMER',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'THE SERVICES ARE PROVIDED ON AN AS-IS AND AS-AVAILABLE BASIS. YOU AGREE THAT YOUR\n'
                    'USE OF THE SERVICES WILL BE AT YOUR SOLE RISK. TO THE FULLEST EXTENT PERMITTED BY\n'
                    'LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, IN CONNECTION WITH THE\n'
                    'SERVICES AND YOUR USE THEREOF, INCLUDING, WITHOUT LIMITATION, THE IMPLIED\n'
                    'WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON INFRINGEMENT. WE MAKE NO WARRANTIES OR REPRESENTATIONS ABOUT THE ACCURACY\n'
                    'OR COMPLETENESS OF THE SERVICES\' CONTENT OR THE CONTENT OF ANY WEBSITES OR\n'
                    'MOBILE APPLICATIONS LINKED TO THE SERVICES AND WE WILL ASSUME NO LIABILITY OR\n'
                    'RESPONSIBILITY FOR ANY\n'
                    '(1) ERRORS, MISTAKES, OR INACCURACIES OF CONTENT AND MATERIALS,\n'
                    '(2) PERSONAL INJURY OR PROPERTY DAMAGE, OF ANY NATURE WHATSOEVER, RESULTING\n'
                    'FROM YOUR ACCESS TO AND USE OF THE SERVICES,\n'
                    '(3) ANY UNAUTHORIZED ACCESS TO OR USE OF OUR SECURE SERVERS AND/OR ANY AND ALL\n'
                    'PERSONAL INFORMATION AND/OR FINANCIAL INFORMATION STORED THEREIN,\n'
                    '(4) ANY INTERRUPTION OR CESSATION OF TRANSMISSION TO OR FROM THE SERVICES,\n'
                    '(5) ANY BUGS, VIRUSES, TROJAN HORSES, OR THE LIKE WHICH MAY BE TRANSMITTED TO OR\n'
                    'THROUGH THE SERVICES BY ANY THIRD PARTY, AND/OR\n'
                    '(6) ANY ERRORS OR OMISSIONS IN ANY CONTENT AND MATERIALS OR FOR ANY LOSS OR\n'
                    'DAMAGE OF ANY KIND INCURRED AS A RESULT OF THE USE OF ANY CONTENT POSTED,\n'
                    'TRANSMITTED, OR OTHERWISE MADE AVAILABLE VIA THE SERVICES.\n'
                    'WE DO NOT WARRANT, ENDORSE, GUARANTEE, OR ASSUME RESPONSIBILITY FOR ANY\n'
                    'PRODUCT OR SERVICE ADVERTISED OR OFFERED BY A THIRD PARTY THROUGH THE SERVICES,\n'
                    'ANY HYPERLINKED WEBSITE, OR ANY WEBSITE OR MOBILE APPLICATION FEATURED IN ANY\n'
                    'BANNER OR OTHER ADVERTISING, AND WE WILL NOT BE A PARTY TO OR IN ANY WAY BE\n'
                    'RESPONSIBLE FOR MONITORING ANY TRANSACTION BETWEEN YOU AND ANY THIRD-PARTY\n'
                    'PROVIDERS OF PRODUCTS OR SERVICES. AS WITH THE PURCHASE OF A PRODUCT OR SERVICE\n'
                    'THROUGH ANY MEDIUM OR IN ANY ENVIRONMENT, YOU SHOULD USE YOUR\n'
                    'BEST JUDGMENT AND EXERCISE CAUTION WHERE APPROPRIATE.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              const Text(
                '21. LIMITATIONS OF LIABILITY',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'IN NO EVENT WILL WE OR OUR DIRECTORS, EMPLOYEES, OR AGENTS BE LIABLE TO YOU OR\n'
                    'ANY THIRD PARTY FOR ANY DIRECT, INDIRECT, CONSEQUENTIAL, EXEMPLARY, INCIDENTAL,\n'
                    'SPECIAL, OR PUNITIVE DAMAGES, INCLUDING LOST PROFIT, LOST REVENUE, LOSS OF DATA,\n'
                    'OR OTHER DAMAGES ARISING FROM YOUR USE OF THE SERVICES, EVEN IF WE HAVE BEEN\n'
                    'ADVISED OF THE POSSIBILITY OF SUCH DAMAGES.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '22. INDEMNIFICATION',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'You agree to defend, indemnify, and hold us harmless, including our subsidiaries, affiliates,\n'
                    'and all of our respective officers, agents, partners, and employees, from and against any loss,\n'
                    'damage, liability, claim, or demand, including reasonable attorneys’ fees and expenses, made\n'
                    'by any third party due to or arising out of:\n'
                    '(1) your Contributions;\n'
                    '(2) use of the Services;\n'
                    '(3) breach of these Legal Terms;\n'
                    '(4) any breach of your representations and warranties set forth in these Legal Terms;\n'
                    '(5) your violation of the rights of a third party, including but not limited to intellectual\n'
                    'property rights; or\n'
                    '(6) any overt harmful act toward any other user of the Services with whom you connected via\n'
                    'the Services. Notwithstanding the foregoing, we reserve the right, at your expense, to assume\n'
                    'the exclusive defense and control of any matter for which you are required to indemnify us,\n'
                    'and you agree to cooperate, at your expense, with our defense of such claims.\n'
                    'We will use reasonable efforts to notify you of any such claim, action, or proceeding which is\n'
                    'subject to this indemnification upon becoming aware of it.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '23. USER DATA',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'We will maintain certain data that you transmit to the Services for the purpose of managing\n'
                    'the performance of the Services, as well as data relating to your use of the Services. Although\n'
                    'we perform regular routine backups of data, you are solely responsible for all data that you\n'
                    'transmit or that relatesto any activity you have undertaken using the Services. You agree that\n'
                    'we shall have no liability to you for any loss or corruption of any such data, and you hereby\n'
                    'waive any right of action against us arising from any such loss or corruption of such data.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: Text(
                  '24. ELECTRONIC COMMUNICATIONS, TRANSACTIONS, AND SIGNATURES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Visiting the Services, sending us emails, and completing online forms constitute electronic\n'
                    'communications. You consent to receive electronic communications, and you agree that all\n'
                    'agreements, notices, disclosures, and other communications we provide to you electronically,\n'
                    'via email and on the Services, satisfy any legal requirement that such communication be in\n'
                    'writing. YOU HEREBY AGREE TO THE USE OF ELECTRONIC SIGNATURES, CONTRACTS, ORDERS,\n'
                    'AND OTHER RECORDS, AND TO ELECTRONIC DELIVERY OF NOTICES, POLICIES, AND RECORDS\n'
                    'OF TRANSACTIONS INITIATED OR COMPLETED BY US OR VIA THE SERVICES.\n'
                    'You hereby waive any rights or requirements under any statutes, regulations, rules,\n'
                    'ordinances, or other laws in any jurisdiction which require an original signature or delivery or\n'
                    'retention of non-electronic records, or to payments or the granting of credits by any means\n'
                    'other than electronic means.',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 20),
              Text(
                '25. MISCELLANEOUS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'These Legal Terms and any policies or operating rules posted by us on the Services or in respect\n'
                    'to the Services constitute the entire agreement and understanding between you and us. Our\n'
                    'failure to exercise or enforce any right or provision of these Legal Terms shall not operate as a\n'
                    'waiver of such right or provision. These Legal Terms operate to the fullest extent permissible\n'
                    'by law. We may assign any or all of our rights and obligations to others at any time. We shall\n'
                    'not be responsible or liable for any loss, damage, delay, or failure to act caused by any cause\n'
                    'beyond our reasonable control.\n'
                    'If any provision or part of a provision of these Legal Terms is determined to be unlawful, void,\n'
                    'or unenforceable, that provision or part of the provision is deemed severable from these Legal\n'
                    'Terms and does not affect the validity and enforceability of any remaining provisions. There is\n'
                    'no joint venture, partnership, employment or agency relationship created between you and us\n'
                    'as a result of these Legal Terms or use of the Services.\n'
                    'You agree that these Legal Terms will not be construed against us by virtue of having drafted\n'
                    'them. You hereby waive any and all defenses you may have based on the electronic form of\n'
                    'these Legal Terms and the lack of signing by the parties hereto to execute these Legal Terms.\n'
                ,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              Text(
                '26. Contact Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                'For any questions, concerns, or disputes regarding these Terms & Conditions, users are\n'
                    'encouraged to contact SrankBazaar’s support team at:\n'
                ,
                style: TextStyle(
                  fontSize: 15,
                ),
              ),
              InkWell(
                onTap: () => _launchURL('mailto:support@srankbazaar.com'),
                child: const Text(
                  '➢ Email: support@srankbazaar.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _launchURL('mailto:srankbazaarindia@gmail.com'),
                child: const Text(
                  '➢ Email: srankbazaarindia@gmail.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              Text(
                '➢ Address:  B-7, sector -2, Next to Sector 15 Metro Station, Noida – 201301 (UP), India',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.blue,  // Address highlighted in blue
                ),
              ),
              InkWell(
                onTap: () => _launchURL('https://srankbazaar.com/support'),
                child: const Text(
                  '➢ Customer Support: https://srankbazaar.com/support',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'By using our website and services, the User acknowledges and agrees to these terms and\n'
                    'conditions.\n',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              Text(
                'Thanks & Regards,\n'
                    'Team SrankBazaar',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green,  // Customer support link highlighted in blue
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
