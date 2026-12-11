import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:srankbazaar/Constant/ConstantColor.dart';
import '../Frontend/HrmsMyActivityPage.dart';

class JobSwipePage extends StatefulWidget {
  const JobSwipePage({super.key});

  @override
  State<JobSwipePage> createState() => _JobSwipePageState();
}

class _JobSwipePageState extends State<JobSwipePage> {
  final PageController _pageController = PageController();
  int selectedIndex = 0;

  void _onTabTapped(int index) {
    setState(() => selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildTab(String label, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _onTabTapped(index),
        child: Container(
          decoration: BoxDecoration(
            color: selectedIndex == index
                ? Colors.green.shade50
                : Colors.red.shade50,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(index == 0 ? 16 : 0),
              bottomLeft: Radius.circular(index == 0 ? 16 : 0),
              topRight: Radius.circular(index == 2 ? 16 : 0),
              bottomRight: Radius.circular(index == 2 ? 16 : 0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 3,
                width: 90,
                decoration: BoxDecoration(
                  color: selectedIndex == index
                      ? CustomColor.jobtopBars
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Tab row
          Row(
            children: [
              _buildTab('tab_shortlist_jobs'.tr, 0),
              _buildTab('tab_applied_jobs'.tr, 1),
              _buildTab('tab_saved_jobs'.tr, 2),
            ],
          ),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) => setState(() => selectedIndex = index),
              children: const [
                ShortListJob(),
                AppliedJobsTab(),
                SavedJobsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
