import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import 'BusinessConsultationScreen.dart';

class WantToStartBusinessScreen extends StatelessWidget {
  const WantToStartBusinessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Want To Start Your Business"),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    "How We Help You",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Complete support from company registration to digital promotion for your business success.",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                    ),
                  ),
        
                  const SizedBox(height: 20),
        
                  _buildCard(
                    "🏢",
                    "Company Registration & Consultancy",
                    "Assistance with Private Limited Company, LLP, OPC, Partnership, Proprietorship registration, PAN, TAN, bank account setup, and complete business consultancy support.",
                  ),
        
                  _buildCard(
                    "⭐",
                    "Startup & MSME Recognition",
                    "Get Udyam registration, Startup India recognition, DPIIT support, government scheme guidance, and access to subsidies, incentives, and credit guarantee benefits.",
                  ),
        
                  _buildCard(
                    "📋",
                    "GST & Compliance Support",
                    "GST registration, amendments, return filing, E-Invoice, E-Way Bill support, compliance management, and complete tax advisory guidance for smooth business operations.",
                  ),
        
                  _buildCard(
                    "💻",
                    "Digital Marketing & Promotion",
                    "Social media marketing, Facebook & Instagram promotion, Google Business setup, SEO, creative design, WhatsApp marketing, lead generation, and website/app promotion services.",
                  ),
        
                  _buildCard(
                    "📈",
                    "Business Growth Strategy",
                    "Expert guidance on government funding schemes, MSME loans, business expansion strategies, market research, branding, and customized growth solutions for your business.",
                  ),
                ],
              ),
            ),
        
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const BusinessConsultationScreen());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Apply Now",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String emoji, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}