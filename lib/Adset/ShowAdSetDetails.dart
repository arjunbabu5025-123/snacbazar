import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import 'Model/AdsetUploadResponseModel.dart';

class ShowAdSetDetails extends StatelessWidget {
  const ShowAdSetDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final Map arguments = Get.arguments ?? {};
    final AdsetUploadResponseModel adSet = arguments['/adSet'];

    return Scaffold(
      appBar: AppBar(
        title: Text("adset_details".tr),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with rounded top corners
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: CachedImage(
                  imageUrl: adSet.link,
                  height: 200,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleValue("full_name".tr, adSet.fullname),
                    _buildTitleValue("mobile".tr, adSet.mobile),
                    _buildTitleValue("email".tr, adSet.email),
                    _buildTitleValue("company_name".tr, adSet.companyName),
                    _buildTitleValue("address".tr, adSet.address),
                    _buildTitleValue("pincode".tr, adSet.pincode),
                    _buildTitleValue("gst_number".tr,
                        adSet.gstNumber.isEmpty ? 'not_available'.tr : adSet.gstNumber),
                    _buildTitleValue("ad_type".tr, adSet.adsettype),
                    _buildTitleValue("banner_place".tr, adSet.bannerPlace),
                    _buildTitleValue("category_id".tr, adSet.bcategory),
                    _buildTitleValue("state".tr, adSet.state),
                    _buildTitleValue("district".tr, adSet.district),
                    _buildTitleValue("duration".tr, adSet.months),
                    _buildTitleValue("amount".tr, "₹${adSet.price}"),
                    _buildTitleValue("created".tr, adSet.created),
                    _buildStatusTag(adSet.status),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleValue(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 130,
              child: Text(
                "$title:",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              )),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTag(String status) {
    Color bgColor;
    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green;
        break;
      case 'pending':
        bgColor = Colors.orange;
        break;
      case 'rejected':
        bgColor = Colors.red;
        break;
      default:
        bgColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
