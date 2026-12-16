import 'package:intl/intl.dart';

import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../CustomWidget/BottomSheets.dart';
import '../StateManagement/PaymentRazopay.dart';
import '../service/payment_recovery_service.dart';
import 'AdsetProvider/AdsetProviderHome.dart';
import 'Model/AdsetUploadResponseModel.dart';

class AdsetHistoryPage extends StatefulWidget {
  const AdsetHistoryPage({super.key});

  @override
  State<AdsetHistoryPage> createState() => _AdsetHistoryPageState();
}

class _AdsetHistoryPageState extends State<AdsetHistoryPage> {
  String selectedFilter = "all";

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await context.read<Adsetproviderhome>().adsetHistory();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final adsetProvider = Provider.of<Adsetproviderhome>(context);
    final List<AdsetUploadResponseModel> adsetList =
        adsetProvider.adsetHistoryPage;

    final filteredList = adsetList.where((ad) {
      if (selectedFilter == "all") return true;
      return ad.status.toLowerCase() == selectedFilter.toLowerCase();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("adset_history".tr),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilterChips(),
            Expanded(
              child: adsetProvider.adsetHistoryProgress
                  ? const Center(child: PlatformProgress())
                  : filteredList.isEmpty
                      ? Center(child: Text("no_adset_found".tr))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final ad = filteredList[index];
                            return _buildAdCard(adsetProvider, context, ad)
                                .onTap(() {
                              Get.toNamed('/showAdSetDetails',
                                  arguments: {"/adSet": ad});
                            });
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  ///------------------------------
  /// FILTER CHIPS
  ///------------------------------
  Widget _buildFilterChips() {
    final filters = [
      "all",
      "pending",
      "approved",
      "published",
      "expired"
    ];

    return Wrap(
      spacing: 2,
      children: filters.map((filter) {
        final isSelected = selectedFilter == filter;

        return ChoiceChip(
          showCheckmark: false,
          label: Text(filter.tr),
          selected: isSelected,
          selectedColor: Colors.green,
          backgroundColor: Colors.grey.shade200,
          labelStyle: TextStyle(
            fontSize: 10,
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => setState(() => selectedFilter = filter),
        );
      }).toList(),
    );
  }

  ///------------------------------
  /// AD CARD
  ///------------------------------
  Widget _buildAdCard(Adsetproviderhome adset, BuildContext context,
      AdsetUploadResponseModel ad) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedImage(
                  imageUrl: ad.link,
                  width: 100,
                  height: 100,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ad.bannerPlace,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text("Ad Type: ${ad.adsettype}"),
                    Text("Duration: ${ad.months}"),
                    Text("Amount: ₹${ad.price}"),
                    Text("Date: ${ad.created}"),
                  ],
                ),
              ),
              _buildStatusTag(ad.status),
            ],
          ),

          /// APPROVED → SHOW PAYMENT BOX
          if (ad.status.toLowerCase() == "approved")
            _buildPaymentBox(adset, ad),
        ],
      ),
    );
  }

  ///------------------------------
  /// STATUS TAG
  ///------------------------------
  Widget _buildStatusTag(String status) {
    Color bgColor;

    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green;
        break;
      case 'pending':
        bgColor = Colors.orange;
        break;
      case 'published':
        bgColor = Colors.blue;
        break;
      case 'expired':
        bgColor = Colors.red;
        break;
      default:
        bgColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  ///------------------------------
  /// PAYMENT BOX
  ///------------------------------
  Widget _buildPaymentBox(
      Adsetproviderhome adset, AdsetUploadResponseModel ad) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("ad_approved".tr,
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text("complete_payment_publish".tr,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              onSheetShowContents(
                context,
                billing(context, adset, ad),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            child: Text(
              "pay_now".tr,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  ///------------------------------
  /// BILLING SHEET
  ///------------------------------
  Widget billing(BuildContext context, Adsetproviderhome adset,
      AdsetUploadResponseModel ad) {
    final double price = double.tryParse(ad.price) ?? 0;
    final double cgst = price * 0.09;
    final double sgst = price * 0.09;
    final double total = price + cgst + sgst;
    final currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("billing_details".tr,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green)),
          const Divider(height: 20, thickness: 1.2),
          _billingRow("company_name".tr, ad.companyName),
          _billingRow("email".tr, ad.email),
          _billingRow("mobile".tr, ad.mobile),
          _billingRow("ad_type".tr, ad.adsettype),
          _billingRow("banner_location".tr, ad.bannerPlace),
          _billingRow("duration".tr, "${ad.months} Months".tr),
          const Divider(height: 24, thickness: 1),
          _billingRow("base_price".tr, currency.format(price)),
          _billingRow("cgst".tr, currency.format(cgst)),
          _billingRow("sgst".tr, currency.format(sgst)),
          const Divider(height: 24, thickness: 1.2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("total_amount".tr,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(
                currency.format(total),
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.teal),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: ElevatedButton.icon(
              onPressed: () async {
                final localKey = PaymentRecoveryService.adsetKey(ad.id);
                await PaymentRecoveryService.instance.recordPendingAdsetPayment(
                  adsetId: ad.id,
                  userId: ad.userId,
                  payerName: ad.fullname,
                  amount: total.toString(),
                );
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RazorpayPaymentPage(
                      amount: total,
                      username: ad.fullname,
                      email: ad.email,
                      phone: ad.mobile,
                      adsetId: ad.id,
                      onSuccess: (res) async {
                        final paymentId = res.paymentId ?? '';
                        final orderId = res.orderId ?? '';
                        final saved = await PaymentRecoveryService.instance
                            .saveAndCompleteAdsetPayment(
                          localKey: localKey,
                          adsetId: ad.id,
                          userId: ad.userId,
                          name: ad.fullname,
                          amount: total.toString(),
                          paymentId: paymentId,
                          razorpayId: orderId,
                          adsetProvider: adset,
                        );

                        if (saved) {
                          Get.snackbar("wow".tr, "payment_successful".tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.green.shade100,
                              colorText: Colors.green.shade900);
                        } else {
                          Get.snackbar(
                            "Pending Verification",
                            "Payment received ($paymentId). Syncing with server...",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.orange.shade100,
                            colorText: Colors.orange.shade900,
                          );
                        }
                      },
                      onFailure: (res) {
                        Get.snackbar("payment_failed".tr,
                            res.message ?? "something_wrong".tr,
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red.shade100,
                            colorText: Colors.red.shade900);
                      },
                      onExternalWallet: (res) {
                        Get.snackbar("external_wallet_selected".tr,
                            "You selected: ${res.walletName}",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.orange.shade100,
                            colorText: Colors.orange.shade900);
                      },
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.payment),
              label: Text("pay_now".tr),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4),
            ),
          )
        ],
      ),
    );
  }

  Widget _billingRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
