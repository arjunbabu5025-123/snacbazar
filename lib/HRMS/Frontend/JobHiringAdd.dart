import 'dart:convert';
import 'package:srankbazaar/CustomWidget/Modern.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../Comptech.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../StateManagement/StateProvider.dart';
import '../Backend/JobHiringAddProfile.dart';
import '../Backend/Model/JobHiringModel.dart';
import '../Layout/AppbarLayout.dart';
import '../Layout/CustomLayout.dart';
import '../Layout/HRMSTextFields.dart';
import 'package:http/http.dart' as http;

class Jobhiringadd extends StatefulWidget {
  const Jobhiringadd({super.key});

  @override
  State<Jobhiringadd> createState() => _JobhiringaddState();
}

class _JobhiringaddState extends State<Jobhiringadd> {
  JobModelHire? jobData;
  final progress = Progressbar();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jobSeeker = Provider.of<UserProvider>(context, listen: false);
      jobSeeker.fetchAllSkills();
      final profileProvider =
          Provider.of<JobProfileProvider>(context, listen: false);

      final stateProvider = Provider.of<StateProvider>(context, listen: false);
      profileProvider.clearTextField();
      stateProvider.clearState();
      final args = Get.arguments ?? {};
      if (args.containsKey('/title')) {
        stateProvider.setPageTitle(args['/title']);
      }
      jobData = args['/data'];
      if (jobData != null) {
        profileProvider.jobTitleController.setText(jobData!.jobTitle);
        profileProvider.setSelectedJobCategory(jobData!.jobCategory);
        profileProvider.setJobType(jobData!.jobType);
        List<String> shifts = [];
        if (jobData!.dayShift == "Yes") shifts.add("Day");
        if (jobData!.nightShift == "Yes") shifts.add("Night");
        profileProvider.setShiftTypes(shifts);
        profileProvider.setWorkType(jobData!.workLocationType);
        stateProvider.setSelectedState(jobData!.state);
        stateProvider.setSelectedDistrict(jobData!.district);
        profileProvider.officeAddressController.setText(jobData!.fullAddress);
        profileProvider.setPayType(jobData!.paymentType);
        profileProvider.minSalaryController
            .setText(jobData!.monthlySalaryFrom.replaceAll('₹', ''));
        profileProvider.maxSalaryController
            .setText(jobData!.monthlySalaryTo.replaceAll('₹', ''));
        profileProvider.incentiveController
            .setText(jobData!.incentiveValue.replaceAll('₹', ''));
        profileProvider.setPerks(
            jobData!.additionalPerks.split(',').map((e) => e.trim()).toList(),
            other: jobData!.otherPerks);
        profileProvider.setExperienceType(jobData!.totalExperience);
        profileProvider.experienceController
            .setText('${jobData!.yearsOfExperience}');
        profileProvider.setQualification(jobData!.qualification);
        profileProvider.setGender(jobData!.gender);
        profileProvider.OpeningApplicationController.setText(
            jobData!.noOfOpening.toString());
        profileProvider.setLanguages(
            jobData!.language.split(',').map((e) => e.trim()).toList(),
            otherValue: jobData!.otherLanguage);
        profileProvider.setContactTypes(jobData!.candidateWayToContact
            .split(',')
            .map((e) => e.trim())
            .toList());
        profileProvider.jobDescController.setText(jobData!.description);
        profileProvider.workingTimeController.setText(jobData!.jobTime);
        profileProvider.interviewTimeController.setText(jobData!.interviewTime);
        profileProvider.setApplicationDeadline(
            DateTime.parse(jobData!.applicationDeadline));
        profileProvider.consuyancyFeeFunc(parseYesNo(jobData!.chargeFees));
        profileProvider.chargesFeeController.setText(jobData!.chargeFeeAmount);
        profileProvider.officeNameController.setText(jobData!.companyName);
        profileProvider.contactPersonController
            .setText(jobData!.contactPersonName);
        profileProvider.emailController.setText(jobData!.companyEmail);
        profileProvider.phoneController
            .setText(jobData!.phoneNumber.toString());
        profileProvider.whatsappController
            .setText(jobData!.companyWhatsappNumber);
        profileProvider.companyAddressController.setText(jobData!.fullAddress);
        profileProvider.companyUrlController.setText(jobData!.companyWebsite);

        profileProvider.instagramController.setText(jobData!.companyInstagram);
        profileProvider.facebookController.setText(jobData!.companyFacebook);
        profileProvider.linkedinController.setText(jobData!.companyLinkedin);
        profileProvider.twitterController.setText(jobData!.companyTwitter);
        profileProvider.youtubeController.setText(jobData!.companyYoutube);
        profileProvider.setSkills(
            jobData!.skills.split(',').map((e) => e.trim()).toList());

        return;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double textSize = 14;
    final profileProvider = Provider.of<JobProfileProvider>(context);
    final stateProvider = Provider.of<StateProvider>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: buildCustomAppBar(
        size: 90,
        context: context,
        message: SranKText(
          textlength: 50,
          TxtName: stateProvider.pageTitle ?? 'Job Hire',
          TxtColor: CustomColor.backgroundBar,
          Txtsize: 18,
          Txtfontweight: FontWeight.bold,
        ),
        widget: ModerContainer(
          child: SranKText(
            TxtName:
                'Hire Smarter with SrankBazaar – Post Jobs for Free & Find Local Talent Fast!',
            Txtsize: 12,
            textlength: 100,
            TxtColor: Colors.grey[700]!,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ModerContainer(
                    child: SranKText(
                      TxtName: 'Basic Job Details',
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),
            SranKText(TxtName: 'Job Title*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.userTag,
              controller: profileProvider.jobTitleController,
              hintText: 'Job Title',
              errorText: profileProvider.jobTitleError,
              keyboardType: TextInputType.text,
              autofillHints: const [
                AutofillHints.jobTitle, // ✅ Complete address
              ],
            ),
            const SizedBox(height: 10),
            SranKText(
                TxtName: 'Job Category*', Txtsize: textSize, textlength: 50),
            _buildBusinessTypeDropdown(),
            if (profileProvider.validateJobCategory)
              SranKText(
                TxtName: 'Atleast one selected Job Category',
                Txtfontweight: FontWeight.normal,
                Txtsize: 12,
                textlength: 100,
                TxtColor: Colors.red.shade800,
              ),
            const SizedBox(height: 10),
            buildMultiSelectChips(
              label: 'Job Type*',
              options: ['Full Time', 'Part Time', 'Internship', 'Freelance'],
              selectedList: profileProvider.selectedJobType == null
                  ? []
                  : [profileProvider.selectedJobType!],
              onToggle: profileProvider.toggleJobType,
              errorText: profileProvider.jobTypeError,
            ),

            buildMultiSelectChips(
              label: 'Shift Type*',
              options: ['Day', 'Night'],
              selectedList: profileProvider.selectedShiftTypes,
              onToggle: profileProvider.toggleShiftType,
              errorText: profileProvider.shiftTypeError,
            ),

            buildMultiSelectChips(
              label: 'Work Location Type*',
              options: ['Work From Office', 'Work From Home', 'Field Job'],
              selectedList: profileProvider.selectedWorkType == null
                  ? []
                  : [profileProvider.selectedWorkType!],
              onToggle: profileProvider.toggleWorkType,
              errorText: profileProvider.workTypeError,
            ),
            const SizedBox(
              height: 10,
            ),
            stateProvider.states.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Select State*"),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: stateProvider.selectedState,
                            hint: const Text("Choose a state"),
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              errorText: stateProvider.stateError,
                            ),
                            items: stateProvider.states
                                .map((state) => DropdownMenuItem(
                                      value: state.state,
                                      child: Text(state.state),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              stateProvider.setSelectedState(value);
                            },
                          ),
                        ],
                      )),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Select District*"),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: stateProvider.selectedDistrict,
                            hint: const Text("Choose a district"),
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              errorText: stateProvider.districtError,
                            ),
                            items: stateProvider.districts
                                .map((district) => DropdownMenuItem(
                                      value: district,
                                      child: Text(district),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              stateProvider.setSelectedDistrict(value);
                            },
                          ),
                        ],
                      )),
                    ],
                  ),
            SizedBox(
              height: 10,
            ),
            SranKText(
                TxtName: '🏢Office Address*',
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.house,
              controller: profileProvider.officeAddressController,
              hintText: 'Office Address',
              errorText: profileProvider.officeAddressError,
              maxLines: 3,
              keyboardType: TextInputType.streetAddress,
              autofillHints: const [
                AutofillHints.fullStreetAddress, // ✅ Complete address
                AutofillHints.streetAddressLine1,
                AutofillHints.streetAddressLine2,
                AutofillHints.postalCode,
                AutofillHints.sublocality,
                AutofillHints.countryName,
              ],
            ),

            SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ModerContainer(
                    child: SranKText(
                      TxtName: 'Compensation',
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),

            buildMultiSelectChips(
              label: '💰Payment Type*',
              options: ['Fixed Only', 'Incentive', 'Fixed + Incentive'],
              selectedList: profileProvider.selectedPayType == null
                  ? []
                  : [profileProvider.selectedPayType!],
              onToggle: profileProvider.togglePayType,
              errorText: profileProvider.payTypeError,
            ),

            if (profileProvider.selectedPayType == "Fixed Only" ||
                profileProvider.selectedPayType == "Fixed + Incentive")
              Row(
                children: [
                  Expanded(
                    child: Hrmstextfields(
                      keyboardType: TextInputType.number,
                      prefixIcon: FontAwesomeIcons.indianRupeeSign,
                      controller: profileProvider.minSalaryController,
                      hintText: 'Minimum Salary',
                      errorText: profileProvider.minSalaryError,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Hrmstextfields(
                      keyboardType: TextInputType.number,
                      prefixIcon: FontAwesomeIcons.indianRupeeSign,
                      controller: profileProvider.maxSalaryController,
                      hintText: 'Maximum Salary',
                      errorText: profileProvider.maxSalaryError,
                    ),
                  ),
                ],
              ),
            if (profileProvider.selectedPayType == "Incentive" ||
                profileProvider.selectedPayType == "Fixed + Incentive")
              Hrmstextfields(
                keyboardType: TextInputType.number,
                prefixIcon: FontAwesomeIcons.indianRupeeSign,
                controller: profileProvider.incentiveController,
                hintText: 'Incentive',
                errorText: profileProvider.incentiveError,
              ),

            SizedBox(
              height: 15,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildMultiSelectChips(
                  label: '🎁Additional Perks*',
                  options: [
                    'Annual Bonus',
                    'PF',
                    'Mobile Allowance',
                    'ESI',
                    'Internet Allowance',
                    'Health Insurance',
                    'Food Meals',
                    'Over Time Pay',
                    'Travel Allowance',
                    'Laptop',
                    'Petrol Allowance',
                    'Accommadations',
                    '5 Days Working',
                    'Other',
                  ],
                  selectedList: profileProvider.selectedPerks,
                  onToggle: profileProvider.togglePerk,
                  errorText: profileProvider.perksError,
                ),
                if (profileProvider.selectedPerks.contains("Other"))
                  Hrmstextfields(
                    prefixIcon: FontAwesomeIcons.trophy,
                    controller: profileProvider.otherPerkController,
                    hintText: 'Specify Other Perk',
                    errorText: profileProvider.incentiveError,
                  ),
              ],
            ),

            SizedBox(
              height: 15,
            ),

            buildMultiSelectChips(
              label: '💰Total Experience*',
              options: [
                'Any',
                'Fresher',
                'Experienced'
              ], // 🔁 Fixed spelling here
              selectedList: profileProvider.selectedExperienceType == null
                  ? []
                  : [profileProvider.selectedExperienceType!],
              onToggle: profileProvider.toggleExperienceType,
              errorText: profileProvider.experienceError,
            ),
            if (profileProvider.selectedExperienceType ==
                "Experienced") // 🔁 Fixed here too
              Hrmstextfields(
                prefixIcon: FontAwesomeIcons.listNumeric,
                controller: profileProvider.experienceController,
                hintText: 'Experience',
                errorText: profileProvider.incentiveError,
                keyboardType: TextInputType.number,
              ),

            buildMultiSelectChips(
              label: '💰Candidate Qualification*',
              options: [
                'Uneducated',
                'Below 10th',
                '10th Pass',
                '12th Pass',
                'Under Graduate',
                'Post Graduate'
              ],
              selectedList: profileProvider.selectedQualification == null
                  ? []
                  : [
                      profileProvider.selectedQualification!
                    ], // Single selection list
              onToggle: profileProvider.toggleQualification,
              errorText: profileProvider.qualificationError,
            ),

            buildMultiSelectChips(
              label: '💰Gender*',
              options: ['Male', 'Female', 'Other'],
              selectedList: profileProvider.selectedGender == null
                  ? []
                  : [profileProvider.selectedGender!], // Single selection
              onToggle: profileProvider.toggleGender,
              errorText: profileProvider.genderError,
            ),
            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: '🏢No. Of Opening', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.listOl,
              controller: profileProvider.OpeningApplicationController,
              hintText: 'Eg:-10',
              keyboardType: TextInputType.number,
            ),

            buildMultiSelectChips(
              label: '💰Known Language*',
              options: ['English', 'Hindi', 'Other'],
              selectedList: profileProvider.selectedLanguages,
              onToggle: profileProvider.toggleLanguage,
              errorText: profileProvider.languageError,
            ),

            if (profileProvider.selectedLanguages.contains("Other"))
              Hrmstextfields(
                prefixIcon: FontAwesomeIcons.language,
                controller: profileProvider.otherLanguageController,
                hintText: 'Eg:-Punjabi,...',
                errorText: profileProvider.otherLanguageError,
              ),
            SizedBox(
              height: 10,
            ),
            SranKText(
                TxtName: 'Candidate Skills*',
                Txtsize: textSize,
                textlength: 50),
            Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: listSkills(skillsToString(profileProvider.selectedSkills),
                  addCallBackShow: true,
                  onAdd: () => showSkillSelectorSheet(context)),
            ),

            SizedBox(
              height: 10,
            ),
            buildMultiSelectChips(
              label: 'Contact Type*',
              options: ['Call', 'Message', 'WhatsApp Only'],
              selectedList: profileProvider.selectedContactTypes,
              onToggle: profileProvider.toggleContactType,
              errorText: profileProvider.contactTypeError,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'Job Description*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.fileLines,
              controller: profileProvider.jobDescController,
              hintText: 'Job Description',
              errorText: profileProvider.jobDescError,
              maxLines: 2,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'Working Time*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.clock,
              controller: profileProvider.workingTimeController,
              hintText: 'E:g-10 AM -06 PM',
              errorText: profileProvider.workTimeError,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'Interview Time*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.clock,
              controller: profileProvider.interviewTimeController,
              hintText: 'Eg:-11 AM -06 PM',
              errorText: profileProvider.interViewTimeError,
            ),

            _applicationDeadline(context, profileProvider),
            const SizedBox(
              height: 15,
            ),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey, // Border color
                  width: 1.0, // Border width
                ),
                borderRadius:
                    BorderRadius.circular(8), // Optional: Rounded corners
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SranKText(
                            TxtName:
                                'Do you charge any consultancy\n or service fees from Job Seekers?',
                            Txtsize: textSize,
                            textlength: 100),
                        Column(
                          children: [
                            SranKText(
                              TxtName: 'if Applicable  ',
                              Txtsize: 11,
                            ),
                            Checkbox(
                                activeColor: CustomColor.jobtopBars,
                                value: (profileProvider.consuyancyFee),
                                onChanged: (value) {
                                  profileProvider.consuyancyFeeFunc(value!);
                                }),
                          ],
                        )
                      ],
                    ),
                    if (profileProvider.consuyancyFee)
                      Hrmstextfields(
                        prefixIcon: FontAwesomeIcons.indianRupeeSign,
                        controller: profileProvider.chargesFeeController,
                        hintText: 'Charge Amount',
                        errorText: profileProvider.otherLanguageError,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ModerContainer(
                    child: SranKText(
                      TxtName: 'About Your Company',
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),

            SranKText(
                TxtName: 'Company Name*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.building,
              controller: profileProvider.officeNameController,
              hintText: 'Eg:- xyz Pvt Ltd.',
              errorText: profileProvider.compoanyNameError,
            ),
            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'Contact Person Profile*',
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.name,
              prefixIcon: FontAwesomeIcons.user,
              controller: profileProvider.contactPersonController,
              hintText: 'eg:- John (HR)',
              errorText: profileProvider.contactPersonError,
              autofillHints: const [AutofillHints.name],
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(TxtName: '️Email Id*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.emailAddress,
              prefixIcon: FontAwesomeIcons.envelope,
              controller: profileProvider.emailController,
              hintText: 'Email Id',
              errorText: profileProvider.emailError,
              autofillHints: const [AutofillHints.email],
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'Phone Number*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.number,
              prefixIcon: FontAwesomeIcons.phone,
              controller: profileProvider.phoneController,
              hintText: 'Phone Number',
              errorText: profileProvider.phoneError,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),

            SranKText(
                TxtName: 'Whatsapp Number*', Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.number,
              prefixIcon: FontAwesomeIcons.whatsapp,
              controller: profileProvider.whatsappController,
              hintText: 'Whatsapp Number',
              errorText: profileProvider.whatsappError,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            SranKText(
                TxtName: 'Company Full Address*',
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.house,
              controller: profileProvider.companyAddressController,
              hintText: 'Company Full Address',
              errorText: profileProvider.companyAddressErrorMess,
              maxLines: 3,
            ),

            SranKText(
                TxtName: 'Company Website Url',
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.globe,
              controller: profileProvider.companyUrlController,
              hintText: 'eg:- www.xyz.com',
              keyboardType: TextInputType.url,
              autofillHints: const [AutofillHints.url],
            ),

            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey, // Border color
                  width: 1.0, // Border width
                ),
                borderRadius:
                    BorderRadius.circular(8), // Optional: Rounded corners
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SranKText(
                            TxtName: 'Provide Social Media Link',
                            Txtsize: textSize,
                            textlength: 100),
                        Column(
                          children: [
                            SranKText(
                              TxtName: 'Do You Continue',
                              Txtsize: 11,
                            ),
                            Checkbox(
                                activeColor: CustomColor.jobtopBars,
                                value: (profileProvider.socailMedia),
                                onChanged: (value) {
                                  profileProvider.socailMediaFun(value!);
                                }),
                          ],
                        )
                      ],
                    ),
                    if (profileProvider.socailMedia)
                      Column(
                        children: [
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.instagram,
                            controller: profileProvider.instagramController,
                            hintText: 'Instagram profile Link',
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.facebook,
                            controller: profileProvider.facebookController,
                            hintText: 'Facebook profile Link',
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.linkedinIn,
                            controller: profileProvider.linkedinController,
                            hintText: 'LinkedIn profile Link',
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.xTwitter,
                            controller: profileProvider.twitterController,
                            hintText: 'Twitter profile Link',
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.youtube,
                            controller: profileProvider.youtubeController,
                            hintText: 'Youtube profile Link',
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                width: double.infinity,
                child: ModernButton(
                  onPressed: () async {
                    final isValid = profileProvider.validateAllFields();
                    final isValidState = stateProvider.validate();

                    if (!isValid || !isValidState) {
                      showCustomSnackBar(
                        'Oops!',
                        'All (* marked) fields are required',
                        color: Colors.red.shade700,
                      );
                      return;
                    }

                    progress.show();

                    try {
                      final job = JobModelHire(
                        jobId: jobData?.jobId ?? 0,
                        srankId: UserRepository.getSUID()!,
                        companyName: profileProvider.officeNameController.text,
                        jobCategory: profileProvider.selectedJobCategory!,
                        nightShift:
                            profileProvider.selectedShiftTypes.contains('Night')
                                ? "Yes"
                                : "No",
                        dayShift:
                            profileProvider.selectedShiftTypes.contains('Day')
                                ? "Yes"
                                : "No",
                        workLocationType: profileProvider.selectedWorkType!,
                        paymentType: profileProvider.selectedPayType!,
                        incentiveValue:
                            profileProvider.incentiveController.text,
                        additionalPerks:
                            skillsToString(profileProvider.selectedPerks),
                        otherPerks: profileProvider.otherPerkController.text,
                        qualification: profileProvider.selectedQualification!,
                        gender: profileProvider.selectedGender!,
                        language:
                            skillsToString(profileProvider.selectedLanguages),
                        otherLanguage:
                            profileProvider.otherLanguageController.text,
                        chargeFees:
                            profileProvider.consuyancyFee ? 'Yes' : 'No',
                        chargeFeeAmount:
                            profileProvider.chargesFeeController.text,
                        candidateWayToContact: skillsToString(
                            profileProvider.selectedContactTypes),
                        companyEmail: profileProvider.emailController.text,
                        companyWhatsappNumber:
                            profileProvider.whatsappController.text,
                        companyWebsite:
                            profileProvider.companyUrlController.text,
                        companyFacebook:
                            profileProvider.facebookController.text,
                        companyTwitter: profileProvider.twitterController.text,
                        companyLinkedin:
                            profileProvider.linkedinController.text,
                        companyInstagram:
                            profileProvider.instagramController.text,
                        companyYoutube: profileProvider.youtubeController.text,
                        jobTitle: profileProvider.jobTitleController.text,
                        description: profileProvider.jobDescController.text,
                        location: profileProvider.officeAddressController.text,
                        state: stateProvider.selectedState!,
                        district: stateProvider.selectedDistrict!,
                        totalExperience:
                            profileProvider.selectedExperienceType!,
                        yearsOfExperience: int.tryParse(
                                profileProvider.experienceController.text) ??
                            0,
                        monthlySalaryFrom:
                            profileProvider.minSalaryController.text,
                        monthlySalaryTo:
                            profileProvider.maxSalaryController.text,
                        skills: skillsToString(profileProvider.selectedSkills),
                        workingTime: profileProvider.workingTimeController.text,
                        jobType: profileProvider.selectedJobType!,
                        jobTime: profileProvider.workingTimeController.text,
                        interviewTime:
                            profileProvider.interviewTimeController.text,
                        postedAt: DateTime.now().toIso8601String(),
                        applicationDeadline:
                            "${profileProvider.applicationDeadline!.year}-${profileProvider.applicationDeadline!.month}-${profileProvider.applicationDeadline!.day}",
                        totalApplications: int.tryParse(profileProvider
                                .OpeningApplicationController.text) ??
                            0,
                        contactPersonName:
                            profileProvider.contactPersonController.text,
                        fullAddress:
                            profileProvider.companyAddressController.text,
                        phoneNumber: int.tryParse(
                                profileProvider.phoneController.text) ??
                            0,
                        noOfOpening: int.tryParse(profileProvider
                                .OpeningApplicationController.text) ??
                            0,
                        createdAt: DateTime.now().toIso8601String(),
                      );

                      // -------------------------------
                      // ADD / EDIT API
                      // -------------------------------
                      http.Response? response;

                      if (jobData?.jobId == null) {
                        response = await SrankBazaar.jobAdd(job);
                      } else {
                        response = await SrankBazaar.jobEdit(job);
                      }

                      if (response == null) {
                        progress.hide();
                        showCustomSnackBar(
                          'Error!',
                          'Server did not respond',
                          color: Colors.red.shade700,
                        );
                        return;
                      }
                      print(response.body);
                      print(response.statusCode);
                      final responseData = json.decode(response.body);

                      final bool success = response.statusCode == 200 ||
                          responseData['status'] == true;

                      if (success) {
                        progress.hide();
                        showUpdateSnackBar(
                          context,
                          "🎊 ${responseData['message']} 🎊",
                        );
                        await context.read<JobProfileProvider>().fetchJobHire();
                        Navigator.of(context).pop();
                      } else {
                        progress.hide();
                        showCustomSnackBar(
                          'Sorry!!',
                          responseData['error'] ?? 'Something went wrong',
                          color: Colors.red.shade700,
                        );
                      }
                    } catch (e) {
                      progress.hide();
                      showCustomSnackBar(
                        'Error!',
                        e.toString(),
                        color: Colors.red.shade700,
                      );
                    }
                  },
                  text: stateProvider.pageTitle ?? 'Job Post',
                ),
              ),
            ),
            const SizedBox(height: 30), // For floating button space
          ],
        ),
      ),
    );
  }

  Future<void> _selectDeadline(
      BuildContext context, JobProfileProvider provider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)), // default tomorrow
      firstDate: DateTime.now(), // today's date
      lastDate:
          DateTime.now().add(Duration(days: 365)), // optional: within 1 year
    );
    if (picked != null) {
      provider.setApplicationDeadline(picked);
    }
  }

  void showSkillSelectorSheet(BuildContext context) {
    final jobSeeker = Provider.of<UserProvider>(context, listen: false);
    final scrollController = DraggableScrollableController();
    TextEditingController searchController = TextEditingController();
    List<String> tempSelected = [];
    List<String> filteredSkills = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<JobProfileProvider>(
          builder: (context, profileProvider, _) {
            tempSelected = [...profileProvider.selectedSkills];
            filteredSkills = [...jobSeeker.allSkills];

            return StatefulBuilder(
              builder: (context, setModalState) {
                // 📦 Listen to keyboard visibility changes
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
                    filteredSkills =
                        input.isNotEmpty && matches.isEmpty ? [input] : matches;
                  });
                }

                return DraggableScrollableSheet(
                  controller: scrollController,
                  expand: false,
                  initialChildSize: 0.45,
                  maxChildSize: 0.95,
                  minChildSize: 0.3,
                  builder: (_, sheetScrollController) => SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: SingleChildScrollView(
                        controller: sheetScrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: Text(
                                "Select Skills",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: searchController,
                                    onChanged: filterSkills,
                                    decoration: InputDecoration(
                                      hintText: "Enter skills...",
                                      prefixIcon: const Icon(Icons.search),
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 100,
                                  child: ModernButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      profileProvider.setSkills(tempSelected);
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

                                      isSelected
                                          ? tempSelected.remove(skill)
                                          : tempSelected.add(skill);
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
                );
              },
            );
          },
        );
      },
    );
  }

  Column _applicationDeadline(
      BuildContext context, JobProfileProvider profileProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SranKText(
            TxtName: 'Application Deadline*', Txtsize: 14, textlength: 50),
        GestureDetector(
          onTap: () => _selectDeadline(context, profileProvider),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                )
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  profileProvider.applicationDeadline != null
                      ? "${profileProvider.applicationDeadline!.day}/${profileProvider.applicationDeadline!.month}/${profileProvider.applicationDeadline!.year}"
                      : "📅 Select Application Deadline",
                  style: TextStyle(fontSize: 16),
                ),
                Icon(Icons.calendar_today, size: 20, color: Colors.blue),
              ],
            ),
          ),
        ),
        if (profileProvider.applicationDeadlineError != null)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 8),
            child: Text(
              profileProvider.applicationDeadlineError!,
              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildBusinessTypeDropdown() {
    return Consumer<JobProfileProvider>(
      builder: (context, provider, child) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              height: 50,
              width: double.infinity,
              child: InputDecorator(
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  border: InputBorder.none,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: provider.selectedJobCategory,
                    hint: const Text("Choose a category"),
                    isExpanded: true,
                    items: provider.jobCategory.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        provider.setSelectedJobCategory(value);
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
