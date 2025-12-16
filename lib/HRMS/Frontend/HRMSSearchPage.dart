// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../Constant/ConstantColor.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Backend/Model/JobSeeker.dart';
import '../Layout/JobList.dart';

class Hrmssearchpage extends StatefulWidget {
  const Hrmssearchpage({super.key});

  @override
  State<Hrmssearchpage> createState() => _HrmssearchpageState();
}

class _HrmssearchpageState extends State<Hrmssearchpage> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: true);

    // 🔁 Update search list only when query changes
    final List<JobModel> searchResults = userProvider.jobSearch;

    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: AppBar(
        backgroundColor: CustomColor.jobtopBars,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Container(
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new_outlined,
                    color: CustomColor.jobtopBars, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                    userProvider.updateJobSearch(value); // 🔍 Correct usage
                  },
                  cursorColor: Colors.green,
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Search jobs...',
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: searchResults.isEmpty
          ? const Center(child: Text("No matching jobs found."))
          : ListView.builder(
              padding: const EdgeInsets.all(0),
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                final data = searchResults[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                    onTap: () {
                      Get.toNamed('/showJobDetails', arguments: {
                        "/job": data,
                      });
                    },
                    child: JobCardWidget(
                      jobTitle: data.jobTitle,
                      companyName: data.companyName,
                      salary: (data.monthlySalaryFrom != null)
                          ? '${data.monthlySalaryFrom}-${data.monthlySalaryTo} /M'
                          : 'Not disclosed',
                      location: '${data.district} | ${data.state}',
                      experience:
                          '${data.yearsOfExperience != 0 ? '${data.yearsOfExperience} years' : 'Fresher'}',
                      vacancy: '${data.noOfOpening} vacancy',
                      jobId: data.jobId.toString(),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
