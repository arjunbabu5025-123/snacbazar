// notification_page.dart
import 'package:intl/intl.dart';
import 'package:srankbazaar/Comptech.dart';

import 'Backend/NotificationProvider.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final notifi = Provider.of<NotificationProvider>(context, listen: false);
      notifi.fetchStats();
      notifi.fetchPrivateNotifications();
      notifi.fetchEnquiryNotifications();
    });

    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String formatDateTime(DateTime dt) {
    return DateFormat('dd MMM, hh:mm a').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final publicNotify = Provider.of<NotificationProvider>(context).stats;
    final privateNotify =
        Provider.of<NotificationProvider>(context).notifications;
    final enquiryNotify = Provider.of<NotificationProvider>(context).enquiries;
    return Scaffold(
      appBar: AppBar(
        title: Text('notifications'.tr),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.green,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.green,
          tabs: [
            Tab(text: 'public'.tr),
            Tab(text: 'private'.tr),
            Tab(text: 'enquiry'.tr),
          ],
        ),
      ),
      body: publicNotify == null
          ? Center(child: PlatformProgress())
          : TabBarView(
              controller: _tabController,
              children: [
                // 🟢 Public Notifications List
                ListView.builder(
                  itemCount: publicNotify.messages.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.public, color: Colors.green),
                        title: Text(
                          "public_notification".tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(publicNotify.messages[index]),
                      ),
                    );
                  },
                ),

                // 🔵 Private Notifications List
                ListView.builder(
                  itemCount: privateNotify.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    final notification = privateNotify[index];
                    return Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.lock, color: Colors.blue),
                        title: Text(
                          notification.type,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(notification.message),
                      ),
                    );
                  },
                ),

                // 🟡 Enquiry Notifications List
                ListView.builder(
                  itemCount: enquiryNotify.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    final enquiry = enquiryNotify[index];
                    return Card(
                      color: Colors.orange.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.question_answer,
                            color: Colors.orange),
                        title: Text(
                          enquiry.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                        'enquiryN'.trParams({
                        'value': enquiry.enquiry ?? '',
                        }),
                      ),

                        Text(
                          'from'.trParams({
                            'value': enquiry.mobile ?? '',
                          }),
                        ),

                        Text(
                          'status'.trParams({
                            'value': enquiry.status ?? '',
                          }),
                        style: TextStyle(
                                  color:
                                      enquiry.status.toLowerCase() == "pending"
                                          ? Colors.red
                                          : Colors.green,
                                  fontWeight: FontWeight.w500,
                                )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
