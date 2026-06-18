import 'package:flutter/material.dart';
import '../BusinessHome/BusinessConsultationScreen.dart';
import '../BusinessHome/WantToStartBusinessScreen.dart';
import 'government_support_data.dart';
import 'widgets/scheme_card_widget.dart';

class GovernmentSupportScreen extends StatefulWidget {
  const GovernmentSupportScreen({super.key});

  @override
  State<GovernmentSupportScreen> createState() =>
      _GovernmentSupportScreenState();
}

class _GovernmentSupportScreenState
    extends State<GovernmentSupportScreen> {

  int expandedIndex = -1;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Government Support",
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Hero Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff0EA5E9),
                      Color(0xff2563EB),
                    ],
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.rocket_launch,
                      color: Colors.white,
                      size: 50,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Government Support for Startups & MSMEs",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Comprehensive Funding Schemes, Grants & Government Initiatives Available Across India",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
        
              const SizedBox(height: 20),
        
              // Statistics
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.4,
                  children: const [
                    _StatCard(
                      title: "10",
                      subtitle: "Startup Schemes",
                    ),
                    _StatCard(
                      title: "8",
                      subtitle: "MSME Programs",
                    ),
                    _StatCard(
                      title: "₹10,000+",
                      subtitle: "Crore Funding Support",
                    ),
                    _StatCard(
                      title: "28+",
                      subtitle: "States Covered",
                    ),
                  ],
                ),
              ),
        
              const SizedBox(height: 12),
        
              // Schemes List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(
                    startupSchemes.length,
                        (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: SchemeCard(
                        scheme: startupSchemes[index],
                        isExpanded: expandedIndex == index,
                        onExpansionChanged: (value) {
                          setState(() {
                            expandedIndex = value ? index : -1;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),
        
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff0EA5E9),
                      Color(0xff2563EB),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Unsure Which Startup Scheme Fits Your Business?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Our expert advisors can evaluate your startup and recommend the most suitable funding schemes tailored to your business model and stage.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.7,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WantToStartBusinessScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Get Expert Consultation",
                          style: TextStyle(
                            color: Color(0xff0EA5E9),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
        
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "MSME Funding Programs",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff0F172A),
                    ),
                  ),
                ),
              ),
        
              const SizedBox(height: 30),
        
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(
                    msmeSchemes.length,
                        (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: SchemeCard(
                        scheme: msmeSchemes[index],
                        isExpanded: expandedIndex == (100 + index),
                        onExpansionChanged: (value) {
                          setState(() {
                            expandedIndex = value ? (100 + index) : -1;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),
        
              const SizedBox(height: 30),
        
        
        
              // Ready to Grow Your MSME?
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff0EA5E9),
                      Color(0xff06B6D4),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Ready to Grow Your MSME?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Connect with our business consultants to identify the perfect government scheme for your enterprise and accelerate your growth.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WantToStartBusinessScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xff0284C7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Talk to an Expert",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        
              const SizedBox(height: 30),
        
              // State Government Support
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "State Government Support Programs",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
        
              const SizedBox(height: 16),
        
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.05),
                      blurRadius: 8,
                    )
                  ],
                ),
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.8,
                      color: Color(0xff475569),
                    ),
                    children: [
                      TextSpan(
                        text: "Almost every state in India offers ",
                      ),
                      TextSpan(
                        text: "comprehensive startup and MSME support programs",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black
                        ),
                      ),
                      TextSpan(
                        text:
                        " including seed funding, interest subsidies on loans, capital grants, incubation center access, patent reimbursement, marketing assistance, and infrastructure benefits. The specific schemes, funding amounts, and eligibility criteria vary by state.\n\n",
                      ),
                      TextSpan(
                        text: "Action Required: ",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black
                        ),
                      ),
                      TextSpan(
                        text:
                        "Contact your state's Startup Cell, MSME Department, or Industry Department to learn about state-specific programs available in your region. Many states provide additional support on top of central government schemes.",
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xff0EA5E9),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
            ),
          )
        ],
      ),
    );
  }
}

Widget _buildStateCard(
    String title,
    String desc,
    ) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 8,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xff0F172A),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          desc,
          style: const TextStyle(
            fontSize: 15,
            height: 1.7,
            color: Color(0xff475569),
          ),
        ),
      ],
    ),
  );
}
