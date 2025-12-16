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
        title: const Text("AdSet Details"),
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
                    _buildTitleValue("Full Name", adSet.fullname),
                    _buildTitleValue("Mobile", adSet.mobile),
                    _buildTitleValue("Email", adSet.email),
                    _buildTitleValue("Company Name", adSet.companyName),
                    _buildTitleValue("Address", adSet.address),
                    _buildTitleValue("Pincode", adSet.pincode),
                    _buildTitleValue("GST Number",
                        adSet.gstNumber.isEmpty ? 'N/A' : adSet.gstNumber),
                    _buildTitleValue("Ad Type", adSet.adsettype),
                    _buildTitleValue("Banner Place", adSet.bannerPlace),
                    _buildTitleValue("Category ID", adSet.bcategory),
                    _buildTitleValue("State", adSet.state),
                    _buildTitleValue("District", adSet.district),
                    _buildTitleValue("Duration", adSet.months),
                    _buildTitleValue("Amount", "₹${adSet.price}"),
                    _buildTitleValue("Created", adSet.created),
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
