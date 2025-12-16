import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

class CancellationRefundPolicyPage extends StatelessWidget {
  const CancellationRefundPolicyPage({super.key});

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
        title: const Text('Cancellation & Refund Policy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Center(
              child: Text(
                'Cancellation & Refund Policy',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            SizedBox(height: 16),

            // Section 1: Acceptance of Terms
            Text(
              '1. Acceptance of Terms',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This Cancellation and Refund Policy (hereinafter referred to as "Policy") applies to all users of SrankBazaar, a unit of Srank Infotech Private Limited. By subscribing to or using any of our services, you acknowledge that you have read, understood, and agree to be bound by this Policy. This Policy is applicable to all subscriptions, payments, and services rendered through our mobile application and website.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),

            // Section 2: Cancellation Policy
            Text(
              '2. Cancellation Policy',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 12),
            // 2.1 Cancellation by User
            Text(
              '2.1 Cancellation by User',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 8),
            SizedBox(height: 8),
            Text(
              '➢ No Voluntary Cancellation : ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              ' Once a subscription to a business listing or any other service offered by SrankBazaar is initiated, the user cannot voluntarily cancel the subscription. The subscription will remain active for the entire duration of the selected period and will automatically terminate upon reaching its expiry date.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Automatic Cancellation Upon Expiry : ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'Subscriptions are designed to expire automatically at the end of the billing cycle or the selected subscription period. Users will be notified of the impending expiry via email or notifications within the platform.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Renewal Options :',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'Users may choose to renew their subscription manually before the expiry date to avoid interruption of service. No partial refunds will be provided for any unused days remaining in the current subscription period if a new subscription is purchased before expiry.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            SizedBox(height: 16),

            Text(
              '2.2 Cancellation by SrankBazaar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Violation of Terms of Service :',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'SrankBazaar reserves the right to terminate a user’s subscription without prior notice if the user is found to violate our Terms of Service, including but not limited to:',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '- Engaging in fraudulent activities.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Misusing the platform for illegal activities.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Providing false or misleading business information.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Repeated violations of platform guidelines.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Immediate Effect:',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'Cancellation of a subscription by SrankBazaar due to violations will take effect immediately. No refund will be provided for any remaining subscription period.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Notification of Cancellation: ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'Users whose subscriptions are canceled by SrankBazaar will be notified via the email address associated with their account. The notification will include the reason for cancellation and any further actions required by the user.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            SizedBox(height: 16),

            // Section 3: Refund Policy
            Text(
              '3. Refund Policy :',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 8),

            // 3.1 Refunds for Subscription Fees
            Text(
              '3.1 Refunds for Subscription Fees',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Non-Refundable Policy: ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'All subscription fees paid to SrankBazaar are strictly non-refundable. This includes, but is not limited to, cases of:',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '- Early termination of subscription by the user.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Non-usage of the service after payment.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Dissatisfaction with the service provided.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ No Partial Refunds: ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'SrankBazaar does not provide partial refunds for any remaining days of an active subscription if the service is discontinued or if the user decides not to use the service.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            SizedBox(height: 16),

            // 3.2 Refunds for Service Interruption
            Text(
              '3.2 Refunds for Service Interruption',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Eligibility for Refund :',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'In the event of a significant and documented service interruption that persists for more than 7 consecutive days, users may be eligible for a pro-rated refund. This refund will be calculated based on the number of days the service was unavailable in relation to the total subscription period.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Definition of Service Interruption: ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'A service interruption is defined as a period during which the user is unable to access the subscribed service due to issues within SrankBazaar’s control. This does not include interruptions caused by:',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '- Scheduled maintenance.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Internet connectivity issues on the user’s end.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- External factors beyond SrankBazaar’s control.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              '➢ Documentation Requirements: ',
              style: TextStyle(
                color: Colors.blue, // Highlight in blue
                fontSize: 16,
              ),
            ),
            Text(
              'To qualify for a refund, users must provide documented evidence of the interruption. This includes, but is not limited to:',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '- Screenshots of error messages.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Detailed logs of the interruption.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '- Correspondence with SrankBazaar’s support team.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3.3 Refunds for Cancellations
            const Text(
              '3.3 Refunds for Cancellations',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            const SizedBox(height: 8),
            const Text(
              '➢ No Refund for User-Initiated Cancellations:',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const Text(
              'Refunds will not be provided for any user-initiated cancellations of the subscription. Once a subscription fee is paid, it is considered final and non-refundable.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),

            // Section 4: Changes to the Policy
            const Text(
              '4. Changes to the Policy :',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '➢ Right to Modify :',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const Text(
              'SrankBazaar reserves the right to modify, amend, or update this Policy at any time without prior notice. Any changes made to the Policy will be effective immediately upon being posted on our platform.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '➢ User Notification : ',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
            const Text(
              'Users will be notified of any significant changes to the Policy via email or through notifications on the platform. It is the user’s responsibility to review the Policy periodically to stay informed of any updates.',
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),

            // Section 5: Contact Information
            const Text(
              '5. Contact Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'For any questions, concerns, or disputes regarding this Policy, users are encouraged to contact SrankBazaar’s support team at:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    //Clickable email 1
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
                    // Clickable email 2
                    onTap: () =>
                        _launchURL('mailto:srankbazaarindia@gmail.com'),
                    child: const Text(
                      '➢ Email: srankbazaarindia@gmail.com',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    //Address - not clickable
                    '➢ Address: B-7, sector -2, Next to Sector 15 Metro Station, Noida – 201301 (UP), India',
                    style: TextStyle(fontSize: 16, color: Colors.blue),
                  ),
                  const SizedBox(height: 5),
                  InkWell(
                    // Clickable support URL
                    onTap: () => _launchURL('https://srankbazaar.com/support'),
                    child: const Text(
                      '➢ Customer Support: https://srankbazaar.com/support',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'By using our website and services, the User acknowledges and agrees to these terms and conditions.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Thanks & Regards,\nTeam SrankBazaar',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ], // End of children for the main Column
        ),
      ),
    );
  }
}
