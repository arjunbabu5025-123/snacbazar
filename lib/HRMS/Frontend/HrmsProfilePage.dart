import 'dart:convert';
import 'package:iconsax/iconsax.dart';
import 'package:srankbazaar/UserRepository.dart';
import '../../../CustomWidget/Modern.dart';
import '../../Comptech.dart';
import '../../CustomHelperClass/UserNumberFormatterDOB.dart';
import '../../CustomWidget/BottomSheets.dart';
import '../../CustomWidget/DropDownSelection.dart';
import '../../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Backend/EditProfielFunction.dart';
import '../Backend/HRSMProfileUpdate.dart';
import '../Backend/Model/JobSeekerProfile.dart';
import '../Layout/AppbarLayout.dart';
import '../Layout/CustomLayout.dart';
import '../Layout/HRMSTextFields.dart';
import '../Layout/progrssbar.dart';

class HrmsProfilePage extends StatefulWidget {
  const HrmsProfilePage({super.key});

  @override
  State<HrmsProfilePage> createState() => _HrmsProfilePageState();
}

class _HrmsProfilePageState extends State<HrmsProfilePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jobSeeker = Provider.of<UserProvider>(context, listen: false);
      jobSeeker.fetchAllSkills();
    });
  }

  @override
  Widget build(BuildContext context) {
    double textSize = 14;
    final jobSeeker = Provider.of<UserProvider>(context);
    final jobSeekerProfile = jobSeeker.jobSeekerProfile;
    final userDetail = jobSeeker.user;

    if (userDetail == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (jobSeekerProfile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: SizedBox(
          height: 280,
          child: ProfileCard(
            name: userDetail.name,
            email: userDetail.email,
            phone: userDetail.mobile,
            imageUrl: userDetail.profilePicture,
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final suid = UserRepository.getSUID();
            if (suid == null) return;

            final response = await SrankBazaar.hrmsUserCreate(
              srankId: suid,
              fullName: userDetail.name,
              email: userDetail.email,
              phoneNo: userDetail.mobile,
            );

            if (response != null && response.statusCode == 200) {
              jobSeeker.fetchSeekerUserData();
            } else {}
          },
          icon: const Icon(FontAwesomeIcons.add, color: Colors.white),
          label: const Text(
            "Create Profile",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          backgroundColor: const Color(0xFF0052CC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: CustomColor.backgroundBar,
      appBar: buildCustomAppBar(
        size: 50,
        context: context,
        message: SranKText(
          textlength: 60,
          TxtName: 'Profile',
          TxtColor: CustomColor.backgroundBar,
        ),
        widget: Container(),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProfileCompletionWidget(progress: calculateProfileProgress(jobSeekerProfile),),
            buildResumeNote(jobSeekerProfile),
            SizedBox(
              height: 6,
            ),
            modernConatiner(
                widget: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: (jobSeekerProfile.profilePicture != null &&
                          jobSeekerProfile.profilePicture!.isNotEmpty)
                      ? NetworkImage(jobSeekerProfile.profilePicture!)
                      : null,
                  child: (jobSeekerProfile.profilePicture == null ||
                          jobSeekerProfile.profilePicture!.isEmpty)
                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                      : null,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 15,
                    ),
                    SranKText(
                      TxtName: '${jobSeekerProfile.fullName}',
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    SranKText(
                      TxtName: '${jobSeekerProfile.phoneNo}',
                      Txtfontweight: FontWeight.w400,
                      Txtsize: 16,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    SranKText(
                      TxtName:
                          '${jobSeekerProfile.preferredDistrict ?? "N/A"} | ${jobSeekerProfile.preferredState ?? "N/A"}',
                      Txtfontweight: FontWeight.w500,
                      Txtsize: 16,
                    ),
                  ],
                ),
                editButton(
                  onTap: () {
                    final jobSeeker =
                        Provider.of<UserProvider>(context, listen: false);
                    final profileProvider =
                        Provider.of<JobSeekerProfileProvider>(context,
                            listen: false);

                    showEditProfileSheet(
                      context: context,
                      jobSeekerProfile: jobSeeker.jobSeekerProfile!,
                      profileProvider: profileProvider,
                      onProfileUpdated: () {
                        jobSeeker.fetchSeekerUserData();
                      },
                    );
                  },
                ),
              ],
            )),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Title Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.solidAddressBook,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          SizedBox(width: 8),
                          SranKText(
                            TxtName: "Personal Information",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: Iconsax.user_edit4,
                        onTap: () {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            final jobSeeker = Provider.of<UserProvider>(context,
                                listen: false);
                            jobSeeker.fetchAllSkills();
                            final provider =
                                Provider.of<JobSeekerProfileProvider>(context,
                                    listen: false);
                            provider.setInitialData(
                              email: jobSeekerProfile.email,
                              gender: jobSeekerProfile.gender,
                              dob: jobSeekerProfile.dob,
                            );
                          });
                          onSheetShowContents(
                            context,
                            Consumer<JobSeekerProfileProvider>(
                              builder: (context, profileProvider, _) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Header
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            SranKText(
                                                TxtName: "Update Information"),
                                            GestureDetector(
                                              onTap: () =>
                                                  Navigator.pop(context),
                                              child: SrankIcon(
                                                icon: Icons.clear,
                                                color: CustomColor.jobtopBars,
                                              ),
                                            ),
                                          ],
                                        ),

                                        // Email
                                        SranKText(
                                            TxtName: 'Email',
                                            Txtsize: textSize),
                                        Hrmstextfields(
                                          errorText: profileProvider
                                              .fieldErrors['email'],
                                          hintText: 'Email',
                                          controller: profileProvider
                                              .userEmailController,
                                        ),

                                        // Gender
                                        Material(
                                          color: Colors.transparent,
                                          child: buildMultiSelectChips(
                                            label: '💰 Gender*',
                                            options: [
                                              'Male',
                                              'Female',
                                              'Other'
                                            ],
                                            selectedList: profileProvider
                                                        .selectedGender ==
                                                    null
                                                ? []
                                                : [
                                                    profileProvider
                                                        .selectedGender!
                                                  ],
                                            onToggle: profileProvider
                                                .toggleGender, // ✅ user action only
                                            errorText:
                                                profileProvider.errorMessGender,
                                          ),
                                        ),

                                        // DOB
                                        SranKText(
                                            TxtName: 'Birthday',
                                            Txtsize: textSize),
                                        Hrmstextfields(
                                          inputFormatters: [
                                            UserNumberFormatter(),
                                          ],
                                          keyboardType: TextInputType.number,
                                          hintText: 'YYYY-MM-DD',
                                          controller:
                                              profileProvider.dobController,
                                          errorText:
                                              profileProvider.errorMessDOB,
                                        ),

                                        const SizedBox(height: 16),

                                        // Submit
                                        Center(
                                          child: SizedBox(
                                            height: 40,
                                            width: 100,
                                            child: ModernButton(
                                              text: 'Update',
                                              onPressed: () async {
                                                final emailValid =
                                                    profileProvider
                                                        .validateEmailField();
                                                final genderValid =
                                                    profileProvider
                                                        .validateGenderField();
                                                final dobValid = profileProvider
                                                    .validateDOBField();

                                                if (!emailValid ||
                                                    !genderValid ||
                                                    !dobValid) {
                                                  return; // ❌ Stop submit
                                                }

                                                final profile =
                                                    JobSeekerProfile(
                                                  srankId:
                                                      UserRepository.getSUID()
                                                          .toString(),
                                                  email: profileProvider
                                                      .userEmailController.text
                                                      .trim(),
                                                  gender: profileProvider
                                                      .selectedGender,
                                                  dob: profileProvider
                                                      .dobController.text,
                                                );

                                                final response =
                                                    await SrankBazaar
                                                        .hrmsUserDetailsUpdate(
                                                  jobSeekerProfile: profile,
                                                );

                                                if (response != null &&
                                                    response.statusCode ==
                                                        200) {
                                                  showUpdateSnackBar(context,
                                                      "🎊 Information Updated 🎊");
                                                  jobSeeker
                                                      .fetchSeekerUserData();
                                                  Navigator.pop(context);
                                                } else {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          '❌ Failed to update profile'),
                                                    ),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  /// Info items
                  InfoItem(label: 'Email', value: '${jobSeekerProfile.email}'),
                  InfoItem(
                      label: 'Gender', value: '${jobSeekerProfile.gender}'),
                  InfoItem(label: 'Birthday', value: '${jobSeekerProfile.dob}'),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.language,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          SizedBox(width: 8),
                          SranKText(
                            TxtName: "Language",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: Iconsax.global_edit,
                        onTap: () {
                          onSheetShowContents(
                            context,
                            Consumer<JobSeekerProfileProvider>(
                              builder: (context, profileProvider, _) {
                                profileProvider.languageController.text =
                                    jobSeekerProfile.languagesKnown!;
                                profileProvider.otherLanguageController.text =
                                    jobSeekerProfile
                                                .otherLanguages?.isNotEmpty ==
                                            true
                                        ? jobSeekerProfile.otherLanguages!
                                        : "N/A";

                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            SranKText(
                                                TxtName: "Update Language"),
                                            GestureDetector(
                                              onTap: () =>
                                                  Navigator.pop(context),
                                              child: SrankIcon(
                                                  icon: Icons.clear,
                                                  color:
                                                      CustomColor.jobtopBars),
                                            ),
                                          ],
                                        ),
                                        SranKText(
                                          TxtName: 'Language',
                                          Txtsize: textSize,
                                        ),
                                        Hrmstextfields(
                                          hintText: 'Eg: Hindi,English',
                                          controller: profileProvider
                                              .languageController,
                                          errorText:
                                              profileProvider.languageError,
                                        ),
                                        // SranKText(
                                        //   TxtName: 'Other Language',
                                        //   Txtsize: textSize,
                                        // ),
                                        // Hrmstextfields(
                                        //   hintText: 'Eg: Hindi,English',
                                        //   controller: profileProvider
                                        //       .otherLanguageController,
                                        //   errorText: profileProvider
                                        //       .otherLanguageError,
                                        // ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                                height: 40,
                                                width: 100,
                                                child: ModernButton(
                                                  text: 'Update',
                                                  onPressed: () async {
                                                    // ✅ Validate first
                                                    if (!profileProvider
                                                        .validateLanguageField()) {
                                                      return;
                                                    }

                                                    final profile =
                                                        JobSeekerProfile(
                                                      srankId: UserRepository
                                                              .getSUID()
                                                          .toString(),
                                                      languagesKnown:
                                                          profileProvider
                                                              .languageController
                                                              .text
                                                              .trim(),
                                                      otherLanguages:
                                                          profileProvider
                                                              .otherLanguageController
                                                              .text
                                                              .trim(),
                                                    );

                                                    final response =
                                                        await SrankBazaar
                                                            .hrmsUserDetailsUpdate(
                                                      jobSeekerProfile: profile,
                                                    );

                                                    if (response != null &&
                                                        response.statusCode ==
                                                            200) {
                                                      final body =
                                                          await response.stream
                                                              .bytesToString();
                                                      final data =
                                                          jsonDecode(body);

                                                      if (data['status'] ==
                                                          true) {
                                                        showUpdateSnackBar(
                                                          context,
                                                          "🎊 Language Updated 🎊",
                                                        );
                                                        jobSeeker
                                                            .fetchSeekerUserData();
                                                        Navigator.pop(context);
                                                      }
                                                    } else {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                              '❌ Failed to update profile'),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                )),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  InfoItem(
                      label: 'Known Languages',
                      value: '${jobSeekerProfile.languagesKnown}'),
                  // InfoItem(
                  //     label: 'Others Languages',
                  //     value: '${jobSeekerProfile.otherLanguages}'),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            // modernConatiner(
            //   widget: Consumer<JobSeekerProfileProvider>(
            //     builder: (context, jobAboutProvider, _) {
            //       return Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           // Header Row with Icon and Edit Button
            //           Row(
            //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //             children: [
            //               Row(
            //                 children: [
            //                   SrankIcon(
            //                     icon: FontAwesomeIcons.infoCircle,
            //                     iconSize: 25,
            //                     color: CustomColor.jobtopBars,
            //                   ),
            //                   SizedBox(width: 8),
            //                   SranKText(
            //                     TxtName: "About",
            //                     Txtsize: 16,
            //                     Txtfontweight: FontWeight.w600,
            //                   ),
            //                 ],
            //               ),
            //               editButton(
            //                 iconData: Icons.edit_note,
            //                 onTap: () {
            //                   // Show bottom sheet to update About
            //                   onSheetShowContents(
            //                     context,
            //                     Consumer<JobSeekerProfileProvider>(
            //                       builder: (context, profileProvider, _) {
            //                         profileProvider.aboutController.text =
            //                             jobAboutProvider.jobAbout ?? '';
            //                         return Padding(
            //                           padding: const EdgeInsets.all(8.0),
            //                           child: SingleChildScrollView(
            //                             child: Column(
            //                               crossAxisAlignment:
            //                                   CrossAxisAlignment.start,
            //                               children: [
            //                                 // Header Row
            //                                 Row(
            //                                   mainAxisAlignment:
            //                                       MainAxisAlignment
            //                                           .spaceBetween,
            //                                   children: [
            //                                     SranKText(
            //                                         TxtName: "Update About"),
            //                                     GestureDetector(
            //                                       onTap: () =>
            //                                           Navigator.pop(context),
            //                                       child: SrankIcon(
            //                                         icon: Icons.clear,
            //                                         color:
            //                                             CustomColor.jobtopBars,
            //                                       ),
            //                                     ),
            //                                   ],
            //                                 ),
            //
            //                                 SizedBox(height: 12),
            //
            //                                 SranKText(
            //                                   TxtName:
            //                                       'Write Something About You',
            //                                   Txtsize: textSize,
            //                                   textlength: 50,
            //                                 ),
            //
            //                                 Hrmstextfields(
            //                                   maxLines: 3,
            //                                   hintText:
            //                                       'Write something about yourself...',
            //                                   controller: profileProvider
            //                                       .aboutController,
            //                                   errorText:
            //                                       profileProvider.aboutError,
            //                                 ),
            //
            //                                 SizedBox(height: 16),
            //
            //                                 Row(
            //                                   mainAxisAlignment:
            //                                       MainAxisAlignment.center,
            //                                   children: [
            //                                     SizedBox(
            //                                       height: 40,
            //                                       width: 100,
            //                                       child: ModernButton(
            //                                         text: 'Update',
            //                                         onPressed: () async {
            //                                           if (!profileProvider
            //                                               .aboutLanguageField()) {
            //                                             return;
            //                                           }
            //
            //                                           final newAbout =
            //                                               profileProvider
            //                                                   .aboutController
            //                                                   .text
            //                                                   .trim();
            //                                           if (newAbout.isNotEmpty) {
            //                                             await jobAboutProvider
            //                                                 .setJobAbout(
            //                                                     newAbout);
            //                                             showUpdateSnackBar(
            //                                               context,
            //                                               "🎊 About Updated 🎊",
            //                                             );
            //                                             Navigator.pop(context);
            //                                           } else {}
            //                                         },
            //                                       ),
            //                                     ),
            //                                   ],
            //                                 ),
            //                               ],
            //                             ),
            //                           ),
            //                         );
            //                       },
            //                     ),
            //                   );
            //                 },
            //               ),
            //             ],
            //           ),
            //
            //           // About Text Section
            //           Padding(
            //             padding: const EdgeInsets.symmetric(
            //                 horizontal: 10, vertical: 8),
            //             child: SranKText(
            //               textlength: 1000,
            //               TxtName: jobAboutProvider.jobAbout ??
            //                   'No About Info Added.',
            //               Txtsize: 14,
            //               Txtfontweight: FontWeight.w300,
            //             ),
            //           ),
            //         ],
            //       );
            //     },
            //   ),
            // ),
            // SizedBox(
            //   height: 10,
            // ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.briefcase,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          SizedBox(width: 8),
                          SranKText(
                            TxtName: "Experiences",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: Iconsax.card_edit,
                        onTap: () {
                          final profileProvider =
                              Provider.of<JobSeekerProfileProvider>(context,
                                  listen: false);

                          profileProvider.experienceController.text =
                              '${jobSeekerProfile.yearsExperience}';
                          profileProvider.companyNameController.text =
                              '${jobSeekerProfile.companyName}';
                          profileProvider.jobTitleController.text =
                              '${jobSeekerProfile.jobTitle}';
                          profileProvider.salaryController.text =
                              '${jobSeekerProfile.monthlySalary}';
                          profileProvider.setexpertStatusStatus(
                              '${jobSeekerProfile.experience}');
                          profileProvider.setCurrentWorkingStatus(
                              '${jobSeekerProfile.currentlyWorking}');
                          onSheetShowContents(
                            context,
                            Consumer<JobSeekerProfileProvider>(
                              builder: (context, profileProvider, _) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        /// Top Bar
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            SranKText(
                                                TxtName: "Update Experiences"),
                                            GestureDetector(
                                              onTap: () =>
                                                  Navigator.pop(context),
                                              child: SrankIcon(
                                                  icon: Icons.clear,
                                                  color:
                                                      CustomColor.jobtopBars),
                                            ),
                                          ],
                                        ),

                                        /// Are you experienced?
                                        SranKText(
                                            TxtName: 'Are You Experienced?',
                                            Txtsize: textSize,
                                            textlength: 50),
                                        CustomDropdown(
                                          value: profileProvider.expertStatus,
                                          options:
                                              profileProvider.expertOptions,
                                          onChanged: (String? data) {
                                            profileProvider
                                                .setexpertStatusStatus(data);
                                          },
                                        ),

                                        SizedBox(height: 10),

                                        if (profileProvider.expertStatus
                                                .toString()
                                                .toLowerCase() ==
                                            'yes')
                                          CustomConatinerBorder(
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SranKText(
                                                      TxtName:
                                                          'Total Work Experience',
                                                      Txtsize: textSize,
                                                      textlength: 50),
                                                  Hrmstextfields(
                                                    inputFormatters: [
                                                      LengthLimitingTextInputFormatter(
                                                          2),
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                    ],
                                                    keyboardType:
                                                        TextInputType.number,
                                                    hintText:
                                                        'Total Work Experience Year',
                                                    controller: profileProvider
                                                        .experienceController,
                                                    errorText: profileProvider
                                                        .experienceError,
                                                  ),
                                                  SranKText(
                                                      TxtName: 'Company Name',
                                                      Txtsize: textSize,
                                                      textlength: 50),
                                                  Hrmstextfields(
                                                    hintText: 'Company Name',
                                                    controller: profileProvider
                                                        .companyNameController,
                                                    errorText: profileProvider
                                                        .companyNameError,
                                                  ),
                                                  SranKText(
                                                      TxtName: 'Job Title',
                                                      Txtsize: textSize,
                                                      textlength: 50),
                                                  Hrmstextfields(
                                                    hintText: 'Job Title',
                                                    controller: profileProvider
                                                        .jobTitleController,
                                                    errorText: profileProvider
                                                        .jobTitleError,
                                                  ),
                                                  SranKText(
                                                      TxtName: 'Current Salary',
                                                      Txtsize: textSize,
                                                      textlength: 50),
                                                  Hrmstextfields(
                                                    keyboardType:
                                                        TextInputType.number,
                                                    hintText: 'Current Salary',
                                                    controller: profileProvider
                                                        .salaryController,
                                                    errorText: profileProvider
                                                        .salaryError,
                                                  ),
                                                  SranKText(
                                                      TxtName:
                                                          'Current Working',
                                                      Txtsize: textSize,
                                                      textlength: 50),
                                                  CustomDropdown(
                                                    value: profileProvider
                                                        .currentWorkingStatus,
                                                    options: profileProvider
                                                        .workingOptions,
                                                    onChanged: (String? data) {
                                                      profileProvider
                                                          .setCurrentWorkingStatus(
                                                              data);
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                        /// Update Button
                                        SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              height: 40,
                                              width: 100,
                                              child: ModernButton(
                                                text: 'Update',
                                                onPressed: () async {
                                                  if (!profileProvider
                                                      .validateExperienceSection())
                                                    return;
                                                  final isExperienced =
                                                      profileProvider
                                                              .expertStatus
                                                              .toString()
                                                              .toLowerCase() ==
                                                          'yes';
                                                  final profile =
                                                      JobSeekerProfile(
                                                    srankId:
                                                        UserRepository.getSUID()
                                                            .toString(),
                                                    experience: profileProvider
                                                        .expertStatus
                                                        .toString(),
                                                    yearsExperience: isExperienced
                                                        ? int.tryParse(
                                                            profileProvider
                                                                .experienceController
                                                                .text)
                                                        : 0,
                                                    companyName: isExperienced
                                                        ? profileProvider
                                                            .companyNameController
                                                            .text
                                                        : "",
                                                    jobTitle: isExperienced
                                                        ? profileProvider
                                                            .jobTitleController
                                                            .text
                                                        : "",
                                                    monthlySalary: isExperienced
                                                        ? int.tryParse(
                                                            profileProvider
                                                                .salaryController
                                                                .text)
                                                        : 0,
                                                    currentlyWorking: isExperienced
                                                        ? profileProvider
                                                            .currentWorkingStatus
                                                        : "",
                                                  );

                                                  final response =
                                                      await SrankBazaar
                                                          .hrmsUserDetailsUpdate(
                                                    jobSeekerProfile: profile,
                                                  );

                                                  if (response != null &&
                                                      response.statusCode ==
                                                          200) {
                                                    final body = await response
                                                        .stream
                                                        .bytesToString();
                                                    final data =
                                                        jsonDecode(body);
                                                    if (data['status'] ==
                                                        true) {
                                                      showUpdateSnackBar(
                                                        context,
                                                        "🎊 Experiences Updated 🎊",
                                                      );
                                                      jobSeeker
                                                          .fetchSeekerUserData();
                                                      Navigator.pop(context);
                                                    }
                                                  } else {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      const SnackBar(
                                                          content: Text(
                                                              '❌ Failed to update profile')),
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  jobSeekerProfile.experience?.toLowerCase() == 'yes'
                      ? InfoItem(
                          label: 'Total Work Experience',
                          value: '${jobSeekerProfile.yearsExperience} years',
                        )
                      : Container(),

                  // Experience Level
                  InfoItem(
                    label: 'Experience Level',
                    value: jobSeekerProfile.experience?.toLowerCase() == 'yes'
                        ? 'Experienced'
                        : 'Fresher',
                  ),

// Experience Details - Only if experienced
                  if (jobSeekerProfile.experience?.toLowerCase() == 'yes')
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left Column
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InfoItem(
                                    label: 'Current Salary',
                                    value: '${jobSeekerProfile.monthlySalary}'),
                                InfoItem(
                                  label: 'Current Working',
                                  value: jobSeekerProfile
                                              .currentlyWorking?.isNotEmpty ==
                                          true
                                      ? jobSeekerProfile.currentlyWorking!
                                      : 'N/A',
                                ),
                              ],
                            ),
                            // Right Column
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (jobSeekerProfile.companyName?.isNotEmpty ==
                                    true)
                                  InfoItem(
                                      label: 'Company Name',
                                      value: jobSeekerProfile.companyName!),
                                if (jobSeekerProfile.jobTitle?.isNotEmpty ==
                                    true)
                                  InfoItem(
                                      label: 'Job Title',
                                      value: jobSeekerProfile.jobTitle!),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.tools,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          SizedBox(width: 8),
                          SranKText(
                            TxtName: "Skills",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: FontAwesomeIcons.solidEdit,
                        onTap: () => showSkillSelectorSheet(context, jobSeeker),
                      ),
                    ],
                  ),
                  listSkills(jobSeekerProfile.candidateSkills.toString())
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Row with Icon & Edit
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.graduationCap,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          const SizedBox(width: 8),
                          const SranKText(
                            TxtName: "Education",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: FontAwesomeIcons.solidEdit,
                        onTap: () {
                          Consumer<JobSeekerProfileProvider>(
                            builder: (context, profileProvider, _) {
                              profileProvider.seteducationStatusStatus(
                                  jobSeekerProfile.education);
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      /// Sheet Title Row
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const SranKText(
                                              TxtName: "Update Education"),
                                          GestureDetector(
                                            onTap: () => Navigator.pop(context),
                                            child: SrankIcon(
                                                icon: Icons.clear,
                                                color: CustomColor.jobtopBars),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      /// Dropdown
                                      const SranKText(
                                          TxtName: 'Education', Txtsize: 14),
                                      const SizedBox(height: 6),
                                      CustomDropdown(
                                        value: profileProvider.educationStatus,
                                        options:
                                            profileProvider.educationOptions,
                                        onChanged: (String? data) {
                                          profileProvider
                                              .seteducationStatusStatus(data);
                                        },
                                      ),

                                      const SizedBox(height: 20),

                                      /// Update Button
                                      Center(
                                        child: SizedBox(
                                          height: 40,
                                          width: 100,
                                          child: ModernButton(
                                            text: 'Update',
                                            onPressed: () async {
                                              final suid =
                                                  UserRepository.getSUID();
                                              if (suid == null) return;

                                              final profile = JobSeekerProfile(
                                                srankId: suid.toString(),
                                                education: profileProvider
                                                    .educationStatus,
                                              );

                                              final response = await SrankBazaar
                                                  .hrmsUserDetailsUpdate(
                                                jobSeekerProfile: profile,
                                              );

                                              if (response != null &&
                                                  response.statusCode == 200) {
                                                final body = await response
                                                    .stream
                                                    .bytesToString();
                                                final data = jsonDecode(body);
                                                if (data['status'] == true) {
                                                  showUpdateSnackBar(context,
                                                      "🎓 Education Updated 🎓");
                                                  Provider.of<UserProvider>(
                                                          context,
                                                          listen: false)
                                                      .fetchSeekerUserData();
                                                  Navigator.pop(context);
                                                }
                                              } else {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                      content: Text(
                                                          '❌ Failed to update education')),
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          onSheetShowContents(context,
                              Consumer<JobSeekerProfileProvider>(
                            builder: (context, profileProvider, _) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      /// Sheet Title Row
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const SranKText(
                                              TxtName: "Update Education"),
                                          GestureDetector(
                                            onTap: () => Navigator.pop(context),
                                            child: SrankIcon(
                                                icon: Icons.clear,
                                                color: CustomColor.jobtopBars),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      /// Dropdown
                                      const SranKText(
                                          TxtName: 'Education', Txtsize: 14),
                                      const SizedBox(height: 6),
                                      CustomDropdown(
                                        value: profileProvider.educationStatus,
                                        options:
                                            profileProvider.educationOptions,
                                        onChanged: (String? data) {
                                          profileProvider
                                              .seteducationStatusStatus(data);
                                        },
                                      ),
                                      if (profileProvider.errorEducation != null)
                                        Text(
                                          profileProvider.errorEducation!,
                                          style: TextStyle(color: Colors.red.shade700, fontSize: 11),
                                        ),
                                      const SizedBox(height: 20),

                                      /// Update Button
                                      Center(
                                        child: SizedBox(
                                          height: 40,
                                          width: 100,
                                          child: ModernButton(
                                            text: 'Update',
                                            onPressed: () async {
                                              if (!profileProvider.validateEducationField()) return;
                                              final suid =
                                                  UserRepository.getSUID();
                                              if (suid == null) return;

                                              final profile = JobSeekerProfile(
                                                srankId: suid.toString(),
                                                education: profileProvider
                                                    .educationStatus,
                                              );

                                              final response = await SrankBazaar
                                                  .hrmsUserDetailsUpdate(
                                                jobSeekerProfile: profile,
                                              );

                                              if (response != null &&
                                                  response.statusCode == 200) {
                                                final body = await response
                                                    .stream
                                                    .bytesToString();
                                                final data = jsonDecode(body);
                                                if (data['status'] == true) {
                                                  showUpdateSnackBar(context,
                                                      "🎓 Education Updated 🎓");
                                                  Provider.of<UserProvider>(
                                                          context,
                                                          listen: false)
                                                      .fetchSeekerUserData();
                                                  Navigator.pop(context);
                                                }
                                              } else {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                      content: Text(
                                                          '❌ Failed to update education')),
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ));
                        },
                      ),
                    ],
                  ),

                  // Education Display Value
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: SranKText(
                      TxtName: jobSeekerProfile.education?.isNotEmpty == true
                          ? jobSeekerProfile.education!
                          : "No education info provided",
                      Txtsize: 16,
                      Txtfontweight: FontWeight.w500,
                      textlength: 100,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Top Row: Resume Label & Edit Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.filePdf,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          const SizedBox(width: 8),
                          SranKText(
                            TxtName: "Resume",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: FontAwesomeIcons.filePen,
                        onTap: () {
                          onSheetShowContents(
                            context,
                            Consumer<JobSeekerProfileProvider>(
                              builder: (context, profileProvider, _) {
                                final fileName = profileProvider.resumeName;

                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        /// Sheet Header
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const SranKText(
                                                TxtName: "Update Resume"),
                                            GestureDetector(
                                              onTap: () =>
                                                  Navigator.pop(context),
                                              child: SrankIcon(
                                                icon: Icons.clear,
                                                color: CustomColor.jobtopBars,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),

                                        /// Upload Area
                                        const SranKText(
                                            TxtName: 'Resume', Txtsize: 14),
                                        const SizedBox(height: 6),
                                        GestureDetector(
                                          onTap: () =>
                                              pickResumeWithProvider(context),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 14,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: Colors.grey.shade400),
                                              color: Colors.grey.shade100,
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.upload_file,
                                                    color: Colors.blue),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    fileName
                                                                ?.trim()
                                                                .isNotEmpty ==
                                                            true
                                                        ? fileName!
                                                        : "Upload Resume (PDF/DOC)",
                                                    style: TextStyle(
                                                      color: fileName
                                                                  ?.trim()
                                                                  .isNotEmpty ==
                                                              true
                                                          ? Colors.black
                                                          : Colors.grey,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                                const Icon(
                                                    Icons.arrow_forward_ios,
                                                    size: 16,
                                                    color: Colors.grey),
                                              ],
                                            ),
                                          ),
                                        ),
                                        if (profileProvider.resumeError != null)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 6, left: 4),
                                            child: Text(
                                              profileProvider.resumeError!,
                                              style: const TextStyle(
                                                color: Colors.red,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),

                                        const SizedBox(height: 20),

                                        /// Update Button
                                        Center(
                                          child: SizedBox(
                                            height: 40,
                                            width: 100,
                                            child: ModernButton(
                                              text: 'Update',
                                              onPressed: () async {
                                                // ❌ Stop if resume not uploaded
                                                if (!profileProvider.validateResume()) return;



                                                final suid =
                                                    UserRepository.getSUID();
                                                if (suid == null) return;

                                                final profile =
                                                    JobSeekerProfile(
                                                        id: jobSeekerProfile
                                                            .id!,
                                                        srankId:
                                                            suid.toString());

                                                final response =
                                                    await SrankBazaar
                                                        .hrmsUserDetailsUpdate(
                                                  jobSeekerProfile: profile,
                                                  cvFilePath: profileProvider
                                                      .resumePath,
                                                );

                                                if (response != null &&
                                                    response.statusCode ==
                                                        200) {
                                                  Navigator.pop(context);
                                                  showUpdateSnackBar(context,
                                                      "🎊 CV Updated 🎊");
                                                  Provider.of<UserProvider>(
                                                          context,
                                                          listen: false)
                                                      .fetchSeekerUserData();
                                                } else {}
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  /// Resume Status Display
                  jobSeekerProfile.resumeFile != null &&
                          jobSeekerProfile.resumeFile!.isNotEmpty
                      ? GestureDetector(
                          onTap: () =>
                              openFileUrl(jobSeekerProfile.resumeFile!),
                          child: Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: SranKText(
                              TxtName:
                                  extractFileName(jobSeekerProfile.resumeFile!),
                              Txtsize: 16,
                              Txtfontweight: FontWeight.w500,
                              TxtColor: CustomColor.jobtopBars,
                              textlength: 60,
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: SranKText(
                            TxtName: 'Upload Resume',
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w500,
                            TxtColor: CustomColor.jobtopBars,
                          ),
                        ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            modernConatiner(
              widget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Top Row: Resume Label & Edit Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SrankIcon(
                            icon: FontAwesomeIcons.filePdf,
                            iconSize: 25,
                            color: CustomColor.jobtopBars,
                          ),
                          const SizedBox(width: 8),
                          SranKText(
                            TxtName: "Create Resume",
                            Txtsize: 16,
                            Txtfontweight: FontWeight.w600,
                          ),
                        ],
                      ),
                      editButton(
                        iconData: FontAwesomeIcons.add,
                        onTap: () {
                          final jobSeeker =
                              Provider.of<UserProvider>(context, listen: false);
                          final jobSeekerProfile = jobSeeker.jobSeekerProfile;
                          if (jobSeekerProfile != null) {
                            buildResumePdfPreview(context, jobSeekerProfile);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("⚠️ Profile data not found")),
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
            SizedBox(
              height: 15,
            )
          ],
        ),
      ),
    );
  }


  double calculateProfileProgress(JobSeekerProfile profile) {
    int filled = 0;
    int total = 0;

    void check(dynamic value) {
      total++;
      if (value != null) {
        if (value is String && value.trim().isNotEmpty) {
          filled++;
        } else if (value is int) {
          filled++;
        } else if (value is List && value.isNotEmpty) {
          filled++;
        }
      }
    }

    // ✅ Important profile fields only
    check(profile.fullName);
    check(profile.email);
    check(profile.phoneNo);
    check(profile.whatsappNo);
    check(profile.dob);
    check(profile.gender);
    check(profile.education);
    check(profile.experience);
    check(profile.yearsExperience);
    check(profile.currentlyWorking);
    check(profile.jobTitle);
    check(profile.companyName);
    check(profile.monthlySalary);
    check(profile.candidateSkills);
    check(profile.preferredState);
    check(profile.preferredDistrict);
    check(profile.preferredCity);
    check(profile.languagesKnown);
    check(profile.preferredLocation);
    check(profile.resumeFile);
    check(profile.profilePicture);

    if (total == 0) return 0.0;

    return (filled / total).clamp(0.0, 1.0);
  }


  Future<String?> pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    return pickedFile?.path;
  }

  Future<void> pickResumeWithProvider(BuildContext context) async {
    final file = await pickSingleFile(
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (file != null) {
      Provider.of<JobSeekerProfileProvider>(context, listen: false)
          .setResume(file.name, file.path!);
    }
  }

  Widget buildResumeNote(JobSeekerProfile? jobSeekerProfile) {
    final bool shouldShowNote =
        (jobSeekerProfile?.resumeFile?.trim().isEmpty ?? true);

    if (!shouldShowNote) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3E0), Color(0xFFFFF8E1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Important!",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Your profile is incomplete. Please upload your resume to continue.",
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showSkillSelectorSheet(BuildContext context, UserProvider jobSeeker) {
  TextEditingController searchController = TextEditingController();
  final scrollController = DraggableScrollableController();
  List<String> tempSelected = [];
  List<String> filteredSkills = [];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Consumer<JobSeekerProfileProvider>(
        builder: (context, profileProvider, _) {
          tempSelected = [...profileProvider.selectedSkills];
          filteredSkills = [...jobSeeker.allSkills];

          return StatefulBuilder(
            builder: (context, setModalState) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                MediaQuery.of(context).viewInsets.bottom > 0
                    ? scrollController.animateTo(
                        0.95,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      )
                    : scrollController.animateTo(
                        0.45,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
              });

              void filterSkills(String query) {
                final input = query.trim();
                final matches = jobSeeker.allSkills
                    .where((skill) =>
                        skill.toLowerCase().contains(input.toLowerCase()))
                    .toList();

                setModalState(() {
                  if (input.isNotEmpty && matches.isEmpty) {
                    filteredSkills = [input];
                  } else {
                    filteredSkills = matches;
                  }
                });
              }
              return DraggableScrollableSheet(
                controller: scrollController,
                expand: false,
                initialChildSize: 0.45,
                maxChildSize: 0.95,
                minChildSize: 0.3,
                builder: (_, scrollController) => SafeArea(
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: Text(
                                "Select Skills",
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                    child: Hrmstextfields(
                                      onChanged: filterSkills,
                                        controller: searchController,
                                        hintText: "Enter skills...")),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 100,
                                  child: ModernButton(
                                    onPressed: () async {
                                      profileProvider.setSkills(tempSelected);

                                      final userId = UserRepository.getSUID();
                                      if (userId == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content:
                                                  Text('User ID not found')),
                                        );
                                        return;
                                      }

                                      final profile = JobSeekerProfile(
                                        srankId: userId.toString(),
                                        candidateSkills: profileProvider
                                            .selectedSkills
                                            .join(','),
                                      );

                                      final response = await SrankBazaar
                                          .hrmsUserDetailsUpdate(
                                        jobSeekerProfile: profile,
                                      );

                                      if (response != null &&
                                          response.statusCode == 200) {
                                        final body = await response.stream
                                            .bytesToString();
                                        final data = jsonDecode(body);
                                        if (data['status'] == true) {
                                          showUpdateSnackBar(
                                              context, "🎊 Skills Updated 🎊");
                                          jobSeeker.fetchSeekerUserData();
                                          Navigator.pop(context);
                                        }
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  '❌ Failed to update profile')),
                                        );
                                      }
                                    },
                                    text: 'Update',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: filteredSkills.map((skill) {
                                final isSelected = tempSelected.contains(skill);
                                return GestureDetector(
                                  onTap: () {
                                    setModalState(() {
                                      if (!jobSeeker.allSkills
                                          .contains(skill)) {
                                        jobSeeker.allSkills.add(skill);
                                      }

                                      if (isSelected) {
                                        tempSelected.remove(skill);
                                      } else {
                                        tempSelected.add(skill);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 14),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.blue.shade50
                                          : Colors.grey.shade100,
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.grey.shade400,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      skill,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isSelected
                                            ? Colors.blue.shade700
                                            : Colors.black87,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

class InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const InfoItem({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SranKText(
            TxtName: label,
            Txtsize: 14,
            Txtfontweight: FontWeight.w300,
          ),
          SizedBox(height: 2),
          SranKText(
            TxtName: value,
            Txtsize: 13,
            Txtfontweight: FontWeight.w500,
            textlength: 100,
          )
        ],
      ),
    );
  }
}
