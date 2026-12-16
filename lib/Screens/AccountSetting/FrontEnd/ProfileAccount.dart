import 'package:srankbazaar/Comptech.dart';
import '../../../CustomWidget/BottomSheets.dart';
import '../../../CustomWidget/CustomDivider.dart';
import '../../../Model/Dynamic/User.dart';
import '../../../Model/Dynamic/UserProfile.dart';
import '../../../RenderWidget/BadgeCount.dart';
import '../../../RenderWidget/CustomRender.dart';
import '../BackEnd/AccountProvider.dart';

class ProfileAccount extends StatefulWidget {
  final User user;
  const ProfileAccount({super.key, required this.user});

  @override
  State<ProfileAccount> createState() => _ProfileAccountState();
}

class _ProfileAccountState extends State<ProfileAccount> {
  bool _isExpanded = false; // track expand/collapse

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 12, 8),
          child: Row(
            children: [
              GestureDetector( // 🔥 ADDED
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => Dialog(
                      backgroundColor: Colors.transparent,
                      child: InteractiveViewer( // 🔥 ADDED (zoom support)
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: user.profilePicture != null &&
                              user.profilePicture.isNotEmpty
                              ? Image.network(
                            user.profilePicture,
                            fit: BoxFit.contain,
                          )
                              : Image.asset(
                            "assets/images/7309681.jpg",
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: 22,
                  backgroundImage: user.profilePicture != null &&
                          user.profilePicture.isNotEmpty
                      ? ResizeImage(
                          NetworkImage(user.profilePicture),
                          width: 132,
                        )
                      : ResizeImage(
                          const AssetImage("assets/images/7309681.jpg"),
                          width: 132,
                        ) as ImageProvider,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      user.name.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, size: 22),
                      color: Colors.black,
                      onPressed: () {
                        Get.toNamed('/account/myProfile', arguments: {
                          'userprofile': UserProfile(
                            profilePicture: user.profilePicture,
                            name: user.name,
                            email: user.email,
                            mobile: user.mobile,
                            occupation: user.occupation,
                            address: user.address,
                          )
                        });
                      },
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 32,
                    width: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                    ),
                  ),
                  if (user.occupation.isEmpty)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: BadgeCount(count: 2),
                    ),
                ],
              ).onTap(() {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              }),
            ],
          ),
        ),
        const Divider(height: 1),

        // 🔹 Contact Row
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: [
                const SizedBox(
                  height: 34,
                  width: 34,
                  child:
                      FaIcon(FontAwesomeIcons.contactCard, color: Colors.black),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '+91 ${user.mobile} ',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          checkVerified(user.mobile)
                        ],
                      ),
                      const SizedBox(height: 5),
                      buildEmailStatus(context, user),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomDivider(),
                SizedBox(
                  height: 8,
                ),
                Row(
                  children: [
                    const Icon(Icons.home, size: 20, color: Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        user.address,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.work, size: 20, color: Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        user.occupation,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          crossFadeState: _isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }

  Widget buildEmailStatus(BuildContext context, User user) {
    bool idOtp = true;
    if (user.email.isEmpty) {
      return Row(
        children: [
          const Icon(Icons.email_outlined, color: Colors.black87, size: 18),
          const SizedBox(width: 7),
          Text(
            'add_your_email'.tr,
            style: TextStyle(
              color: Colors.green.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ).onTap(() {
        final emailController = TextEditingController();
        String? errorText;
        onSheetShowContents(
          context,
          StatefulBuilder(builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SranKText(
                  TxtName: 'add_your_email'.tr,
                  Txtsize: 18,
                  TxtColor: Colors.green.shade600,
                ),
                const SizedBox(height: 10),
                FromTextField(
                  prefixIcon: Icons.email,
                  autofocus: true,
                  controller: emailController,
                  hintText: 'enter_Email'.tr,
                  errorText: errorText,
                ),
                const SizedBox(height: 12),
                SrankButton1(
                    text: 'save_Email'.tr,
                    onPressed: () async {
                      final email = emailController.text.trim();
                      if (email.isEmpty) {
                        setState(() => errorText = 'enterEmailId'.tr);
                      } else if (!isValidEmail(email)) {
                        setState(() => errorText = 'enter_a_valid_Email_ID'.tr);
                      } else {
                        setState(() => errorText = null);
                        await SrankBazaar.editProfile(
                          updatedProfile: UserProfileUpdate(
                            name: user.name,
                            email: email,
                            mobile: user.mobile,
                            address: user.address,
                            occupation: user.occupation,
                          ),
                        );

                        Navigator.pop(context);
                        Provider.of<UserProvider>(context, listen: false)
                            .fetchUserData(localUpdate: true);
                      }
                    }),
              ],
            );
          }),
        );
      });
    }

    // 2️⃣ Email exists but not verified → show "Verify your email"
    if (user.emailVerifiedAt.isEmpty) {
      return Row(
        children: [
          Text(
            user.email,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(
            width: 8,
          ),
          const Icon(Icons.warning_amber_rounded,
              color: Colors.amber, size: 18),
          const SizedBox(width: 2),
          Text(
            "verify".tr,
            style: TextStyle(
              color: Colors.amber.shade800,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ).onTap(() {
        showEmailOtpBottomSheet(
            context: context, user: user, idOtp: idOtp, showMess: true);
      });
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left side: Email + Verified badge
        Flexible(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  user.email,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/verified.png',
                    height: 14,
                    width: 14,
                    cacheWidth: 48,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'verified'.tr,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Right side: Edit Icon
        Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Icon(
            FontAwesomeIcons.edit.data,
            color: Colors.green.shade600,
            size: 16,
          ).onTap(() async {
            showEmailOtpBottomSheet(
              context: context,
              user: user,
              idOtp: idOtp,
              showMess: false,
            );
          }),
        ),
      ],
    );
  }

  void showEmailOtpBottomSheet({
    required BuildContext context,
    required User user,
    required bool idOtp,
    required bool showMess,
  }) {
    final emailController = TextEditingController(text: user.email);
    final pinController = TextEditingController();
    String? errorText;
    bool fieldEnable = false;
    String otp = generate4DigitOtp();

    onSheetShowContents(
      context,
      StatefulBuilder(builder: (context, setState) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SranKText(
              TxtName: idOtp
                  ? showMess
                      ? 'verify_Your_Email'.tr
                      : "update_Email".tr
                  : 'enter_OTP'.tr,
              Txtsize: 18,
              TxtColor: Colors.green.shade600,
            ),
            const SizedBox(height: 8),

            SranKText(
              textlength: 80,
              TxtName: idOtp
                  ? "click_the_pen".tr
                  : "an_OTP_sent\n     ${emailController.text}".tr,
              Txtsize: 14,
              TxtColor: Colors.blue.shade800,
              Txtfontweight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            if (idOtp)
              Row(
                children: [
                  Expanded(
                    child: FromTextField(
                      prefixIcon: Icons.email,
                      controller: emailController,
                      hintText: "enter_your_email".tr,
                      errorText: errorText,
                      enabled: fieldEnable,
                    ),
                  ),
                  if (!fieldEnable)
                    GestureDetector(
                      onTap: () {
                        setState(() => fieldEnable = true);
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: SrankIcon(icon: Icons.edit),
                      ),
                    ),
                ],
              ),
            // 🔹 OTP Field
            if (!idOtp)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Material(
                  color: Colors.transparent,
                  child: Pinput(
                    length: 4,
                    autofocus: true,
                    controller: pinController,
                    focusNode: FocusNode(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'enter_OTP'.tr;
                      }
                      return null;
                    },
                    onCompleted: (pin) async {
                      if (pin == otp) {
                        await SrankBazaar.editProfile(
                          updatedProfile: UserProfileUpdate(
                            name: user.name,
                            email: emailController.text,
                            mobile: user.mobile,
                            address: user.address,
                            occupation: user.occupation,
                          ),
                          verifyEmail: "true",
                        );

                        Provider.of<UserProvider>(context, listen: false)
                            .fetchUserData(localUpdate: true);

                        Navigator.pop(context);
                        showCustomSnackBar(
                            '✅ verified'.tr, 'OTP_verified'.tr);
                      } else {
                        showCustomSnackBar('❌ error'.tr, 'incorrect_OTP'.tr);
                      }
                    },
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // 🔹 Send OTP button
            if (idOtp)
              SrankButton1(
                text: showMess ? 'send_Email_OTP'.tr : "update_Email".tr,
                onPressed: () async {
                  final mail = emailController.text.trim();

                  if (mail.isEmpty) {
                    setState(() => errorText = 'enterEmailId'.tr);
                  } else if (!isValidEmail(mail)) {
                    setState(() => errorText = 'enter_a_valid_Email_ID'.tr);
                  } else {
                    if (user.emailVerifiedAt.isNotEmpty && user.email == mail) {
                      Navigator.pop(context);
                      showCustomSnackBar(
                          '✅ verified'.tr, 'email_already_verified'.tr);
                      return;
                    }
                    setState(() => errorText = null);
                    setState(() => idOtp = false);

                    await SrankBazaar.verifyEmailOtp(
                      email: mail,
                      otp: otp,
                      message: "one_Step_Away".tr,
                    );
                  }
                },
              ),
          ],
        );
      }),
    );
  }
}

Widget checkVerified(String value, {VoidCallback? onTap}) {
  if (value.isNotEmpty) {
    return Row(
      children: [
        SizedBox(
          height: 15,
          child: Image.asset('assets/verified.png', cacheWidth: 48),
        ),
        const SizedBox(width: 4),
        Text(
          'verified'.tr,
          style: TextStyle(
            fontSize: 10,
            color: Colors.green,
          ),
        ),
      ],
    );
  } else {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            height: 15,
            child: Image.asset('assets/warning.png', cacheWidth: 48),
          ),
          const SizedBox(width: 4),
          Text(
            'tap_to_Verify'.tr,
            style: TextStyle(
              fontSize: 12,
              color: Colors.amberAccent.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
