import 'dart:convert';
import 'package:srankbazaar/CustomWidget/Modern.dart';
import 'package:srankbazaar/bittudev.dart';
import '../../Comptech.dart';
import '../../RenderWidget/CustomRender.dart';
import '../../StateManagement/StateProvider.dart';
import '../Backend/JobHiringAddProfile.dart';
import '../Backend/Model/JobHiringModel.dart';
import '../Layout/PdfViewer.dart';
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
            DateTime.tryParse(jobData!.applicationDeadline) ?? DateTime.now());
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
          TxtName: stateProvider.pageTitle ?? 'job_hire'.tr,
          TxtColor: CustomColor.backgroundBar,
          Txtsize: 18,
          Txtfontweight: FontWeight.bold,
        ),
        widget: ModerContainer(
          child: SranKText(
            TxtName:
                'hire_smarter_tagline'.tr,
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
                      TxtName: 'basic_job_details'.tr,
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),
            SranKText(TxtName: 'job_title_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.userTag.data,
              controller: profileProvider.jobTitleController,
              hintText: 'job_title'.tr,
              errorText: profileProvider.jobTitleError,
              keyboardType: TextInputType.text,
              autofillHints: const [
                AutofillHints.jobTitle, // ✅ Complete address
              ],
            ),
            const SizedBox(height: 10),
            SranKText(
                TxtName: 'job_category_required'.tr, Txtsize: textSize, textlength: 50),
            _buildBusinessTypeDropdown(),
            if (profileProvider.validateJobCategory)
              SranKText(
                TxtName: 'at_least_one_job_category'.tr,
                Txtfontweight: FontWeight.normal,
                Txtsize: 12,
                textlength: 100,
                TxtColor: Colors.red.shade800,
              ),
            const SizedBox(height: 10),
            buildMultiSelectChips(
              label: 'job_type_required'.tr,
              options: ['full_time'.tr, 'part_time'.tr, 'internship'.tr, 'freelance'.tr],
              selectedList: profileProvider.selectedJobType == null
                  ? []
                  : [profileProvider.selectedJobType!],
              onToggle: profileProvider.toggleJobType,
              errorText: profileProvider.jobTypeError,
            ),

            buildMultiSelectChips(
              label: 'shift_type_required'.tr,
              options: ['day'.tr, 'night'.tr],
              selectedList: profileProvider.selectedShiftTypes,
              onToggle: profileProvider.toggleShiftType,
              errorText: profileProvider.shiftTypeError,
            ),

            buildMultiSelectChips(
              label: 'work_location_type_required'.tr,
              options: ['work_from_office'.tr, 'work_from_home'.tr, 'field_job'.tr],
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
                          Text("select_state_required".tr),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: stateProvider.selectedState,
                            hint: Text("choose_state".tr),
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
                          Text("select_district_required".tr),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: stateProvider.selectedDistrict,
                            hint: Text("choose_district".tr),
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
                TxtName: 'office_address_required'.tr,
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.house.data,
              controller: profileProvider.officeAddressController,
              hintText: 'office_address'.tr,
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
                      TxtName: 'compensation'.tr,
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),

            buildMultiSelectChips(
              label: 'payment_type_required'.tr,
              options: ['fixed_only'.tr, 'incentive'.tr, 'fixed_plus_incentive'.tr],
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
                      prefixIcon: FontAwesomeIcons.indianRupeeSign.data,
                      controller: profileProvider.minSalaryController,
                      hintText: 'minimum_salary'.tr,
                      errorText: profileProvider.minSalaryError,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Hrmstextfields(
                      keyboardType: TextInputType.number,
                      prefixIcon: FontAwesomeIcons.indianRupeeSign.data,
                      controller: profileProvider.maxSalaryController,
                      hintText: 'maximum_salary'.tr,
                      errorText: profileProvider.maxSalaryError,
                    ),
                  ),
                ],
              ),
            if (profileProvider.selectedPayType == "Incentive" ||
                profileProvider.selectedPayType == "Fixed + Incentive")
              Hrmstextfields(
                keyboardType: TextInputType.number,
                prefixIcon: FontAwesomeIcons.indianRupeeSign.data,
                controller: profileProvider.incentiveController,
                hintText: 'incentive'.tr,
                errorText: profileProvider.incentiveError,
              ),

            SizedBox(
              height: 15,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildMultiSelectChips(
                  label: 'additional_perks_required'.tr,
                  options: [
                    'annual_bonus'.tr,
                    'pf'.tr,
                    'mobile_allowance'.tr,
                    'esi'.tr,
                    'internet_allowance'.tr,
                    'health_insurance'.tr,
                    'food_meals'.tr,
                    'overtime_pay'.tr,
                    'travel_allowance'.tr,
                    'laptop'.tr,
                    'petrol_allowance'.tr,
                    'accommodations'.tr,
                    'five_days_working'.tr,
                    'other'.tr,
                  ],
                  selectedList: profileProvider.selectedPerks,
                  onToggle: profileProvider.togglePerk,
                  errorText: profileProvider.perksError,
                ),
                if (profileProvider.selectedPerks.contains("Other"))
                  Hrmstextfields(
                    prefixIcon: FontAwesomeIcons.trophy.data,
                    controller: profileProvider.otherPerkController,
                    hintText: 'specify_other_perk'.tr,
                    errorText: profileProvider.incentiveError,
                  ),
              ],
            ),

            SizedBox(
              height: 15,
            ),

            buildMultiSelectChips(
              label: 'total_experience_required'.tr,
              options: [
                'any_experience'.tr,
                'fresher'.tr,
                'experienced'.tr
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
                prefixIcon: FontAwesomeIcons.listNumeric.data,
                controller: profileProvider.experienceController,
                hintText: 'experience'.tr,
                errorText: profileProvider.incentiveError,
                keyboardType: TextInputType.number,
              ),

            buildMultiSelectChips(
              label: 'candidate_qualification_required'.tr,
              options: [
                'uneducated'.tr,
                'below_10th'.tr,
                'tenth_pass'.tr,
                'twelfth_pass'.tr,
                'under_graduate'.tr,
                'post_graduate'.tr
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
              label: 'gender_required'.tr,
              options: ['male'.tr, 'female'.tr, 'other'.tr],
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
                TxtName: 'number_of_openings'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.listOl.data,
              controller: profileProvider.OpeningApplicationController,
              hintText: 'Eg:-10',
              keyboardType: TextInputType.number,
            ),

            buildMultiSelectChips(
              label: 'known_language_required'.tr,
              options: ['english'.tr, 'hindi'.tr, 'other'.tr],
              selectedList: profileProvider.selectedLanguages,
              onToggle: profileProvider.toggleLanguage,
              errorText: profileProvider.languageError,
            ),

            if (profileProvider.selectedLanguages.contains("Other"))
              Hrmstextfields(
                prefixIcon: FontAwesomeIcons.language.data,
                controller: profileProvider.otherLanguageController,
                hintText: 'Eg:-Punjabi,...',
                errorText: profileProvider.otherLanguageError,
              ),
            SizedBox(
              height: 10,
            ),
            SranKText(
                TxtName: 'candidate_skills_required'.tr,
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
              label: 'contact_type_required'.tr,
              options: ['call'.tr, 'message'.tr, 'whatsapp_only'.tr],
              selectedList: profileProvider.selectedContactTypes,
              onToggle: profileProvider.toggleContactType,
              errorText: profileProvider.contactTypeError,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'job_description_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.fileLines.data,
              controller: profileProvider.jobDescController,
              hintText: 'job_description'.tr,
              errorText: profileProvider.jobDescError,
              maxLines: 2,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'working_time_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.clock.data,
              controller: profileProvider.workingTimeController,
              hintText: 'E:g-10 AM -06 PM',
              errorText: profileProvider.workTimeError,
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'interview_time_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.clock.data,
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
                        prefixIcon: FontAwesomeIcons.indianRupeeSign.data,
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
                      TxtName: 'about_company'.tr,
                      TxtColor: CustomColor.jobbackgroundBar,
                    ),
                    color: CustomColor.jobtopBars)
              ],
            ),
            const SizedBox(
              height: 15,
            ),

            SranKText(
                TxtName: 'company_name_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.building.data,
              controller: profileProvider.officeNameController,
              hintText: 'Eg:- xyz Pvt Ltd.',
              errorText: profileProvider.compoanyNameError,
            ),
            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'contact_person_profile_required'.tr,
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.name,
              prefixIcon: FontAwesomeIcons.user.data,
              controller: profileProvider.contactPersonController,
              hintText: 'eg:- John (HR)',
              errorText: profileProvider.contactPersonError,
              autofillHints: const [AutofillHints.name],
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(TxtName: 'email_id_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.emailAddress,
              prefixIcon: FontAwesomeIcons.envelope.data,
              controller: profileProvider.emailController,
              hintText: 'email_id'.tr,
              errorText: profileProvider.emailError,
              autofillHints: const [AutofillHints.email],
            ),

            const SizedBox(
              height: 15,
            ),
            SranKText(
                TxtName: 'phone_number_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.number,
              prefixIcon: FontAwesomeIcons.phone.data,
              controller: profileProvider.phoneController,
              hintText: 'phone_number'.tr,
              errorText: profileProvider.phoneError,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),

            SranKText(
                TxtName: 'whatsapp_number_required'.tr, Txtsize: textSize, textlength: 50),
            Hrmstextfields(
              keyboardType: TextInputType.number,
              prefixIcon: FontAwesomeIcons.whatsapp.data,
              controller: profileProvider.whatsappController,
              hintText: 'whatsapp_number'.tr,
              errorText: profileProvider.whatsappError,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                FilteringTextInputFormatter.digitsOnly,
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            SranKText(
                TxtName: 'company_full_address_required'.tr,
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.house.data,
              controller: profileProvider.companyAddressController,
              hintText: 'company_full_address'.tr,
              errorText: profileProvider.companyAddressErrorMess,
              maxLines: 3,
            ),

            SranKText(
                TxtName: 'company_website_url'.tr,
                Txtsize: textSize,
                textlength: 50),
            Hrmstextfields(
              prefixIcon: FontAwesomeIcons.globe.data,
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
                            TxtName: 'social_media_link'.tr,
                            Txtsize: textSize,
                            textlength: 100),
                        Column(
                          children: [
                            SranKText(
                              TxtName: 'do_you_continue'.tr,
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
                            prefixIcon: FontAwesomeIcons.instagram.data,
                            controller: profileProvider.instagramController,
                            hintText: 'instagram_profile_link'.tr,
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.facebook.data,
                            controller: profileProvider.facebookController,
                            hintText: 'facebook_profile_link'.tr,
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.linkedinIn.data,
                            controller: profileProvider.linkedinController,
                            hintText: 'linkedin_profile_link'.tr,
                            keyboardType: TextInputType.url,
                            autofillHints: const [AutofillHints.url],
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.xTwitter.data,
                            controller: profileProvider.twitterController,
                            hintText: 'twitter_profile_link'.tr,
                          ),
                          Hrmstextfields(
                            prefixIcon: FontAwesomeIcons.youtube.data,
                            controller: profileProvider.youtubeController,
                            hintText: 'youtube_profile_link'.tr,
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
                        'oops'.tr,
                        'required_fields_note'.tr,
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
                                ? "yes".tr
                                : "no".tr,
                        dayShift:
                            profileProvider.selectedShiftTypes.contains('Day')
                                ? "yes".tr
                                : "no".tr,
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
                  text: stateProvider.pageTitle ?? 'job_post'.tr,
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
                            Center(
                              child: Text(
                                "select_skills".tr,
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
                                      hintText: "enter_skills".tr,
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
                                    text: 'update'.tr,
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
            TxtName: 'application_deadline_required'.tr, Txtsize: 14, textlength: 50),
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
                      : "select_application_deadline".tr,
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
                    hint: Text("choose_category".tr),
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
