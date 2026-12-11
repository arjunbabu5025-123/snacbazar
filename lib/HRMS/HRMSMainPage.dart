import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:srankbazaar/HRMS/Backend/Model/JobSeekerProfile.dart';

import '../../Constant/ConstantColor.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import 'Backend/JobMyActivityProvider.dart';
import 'Backend/ToggelProvider.dart';
import 'Frontend/HRMS_Home.dart';
import 'Frontend/HrmsAllJobsPage.dart';
import 'Frontend/HrmsMyActivityPage.dart';
import 'Frontend/HrmsProfilePage.dart';

class HumanResourceMainPage extends StatefulWidget {
  const HumanResourceMainPage({super.key});

  @override
  State<HumanResourceMainPage> createState() => _HumanResourceMainPageState();
}

class _HumanResourceMainPageState extends State<HumanResourceMainPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      final myjobactivity = context.read<JobMyActivityProvider>();
      try {
        await Future.wait<void>([
          userProvider.fetchSeekerUserData(),
          userProvider.fetchJobSeeker(),
          myjobactivity.fetchJobStatus(),
          myjobactivity.loadSavedJobs(),
        ]);
      } catch (e) {
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<HrmsBottomNavBarProvider>(context);
    final jobSeeker = Provider.of<UserProvider>(context);
    final jobSeekerProfile = jobSeeker.jobSeekerProfile;
    return Scaffold(
      body: Scaffold(
        body: IndexedStack(
          index: navProvider.selectedIndex,
          children: <Widget>[
            const HrmsHomePage(),
            const HrmsAllJobsPage(),
            const HrmsMyActivityPage(),
            HrmsProfilePage(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: CustomColor.jobtopBars,
          type: BottomNavigationBarType.fixed,
          currentIndex: navProvider.selectedIndex,
          onTap: (index) => navProvider.setIndex(index),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w300, fontSize: 11),
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w400, fontSize: 14),
          selectedItemColor: CustomColor.backgroundBar,
          unselectedItemColor: Colors.grey.shade200,
          items: [
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 0
                  ? Iconsax.home5
                  : Iconsax.home_1),
              label: 'home'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 1
                  ? Icons.work
                  : Icons.work_outline),
              label: 'all_jobs'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(navProvider.selectedIndex == 2
                  ? Iconsax.activity5
                  : Iconsax.activity),
              label: 'my_activity'.tr,
            ),
            BottomNavigationBarItem(
              icon: _buildProfileAvatar(jobSeekerProfile, isActive: false),
              activeIcon: _buildProfileAvatar(jobSeekerProfile, isActive: true),
              label: 'profile'.tr,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(JobSeekerProfile? profile,
      {required bool isActive}) {
    final hasImage = profile?.profilePicture?.isNotEmpty == true;
    return SizedBox(
      width: 30,
      height: 30,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: isActive
            ? BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white, // Border for active
              )
            : null,
        child: CircleAvatar(
          radius: 18,
          backgroundColor: Colors.grey.shade200,
          backgroundImage:
              hasImage ? NetworkImage(profile!.profilePicture!) : null,
          child:
              !hasImage ? const Icon(Icons.person, color: Colors.grey) : null,
        ),
      ),
    );
  }
}
