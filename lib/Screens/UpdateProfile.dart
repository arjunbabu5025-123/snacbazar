import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../CustomWidget/ProgressBarCustom.dart';
import '../CustomWidget/SrankIconsButton.dart';
import '../CustomWidget/SrankText.dart';
import '../Model/Dynamic/UserProfile.dart';
import '../RenderWidget/CustomRender.dart';
import 'AccountSetting/BackEnd/AccountProvider.dart';

class UpdateProfileForm extends StatefulWidget {
  const UpdateProfileForm({super.key});

  @override
  State<UpdateProfileForm> createState() => _UpdateProfileFormState();
}

class _UpdateProfileFormState extends State<UpdateProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late UserProfile _updatedProfile;
  List<int>? profilePictureBase64;

  final progress = Progressbar();

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _updatedProfile = args['userprofile'];
  }

  Future<void> saveProfilePicture() async {
    final imagePicker = ImagePicker();
    final pickedFile = await showDialog<XFile>(
      context: context,
      builder: (context) => CustomImageSourceDialog(imagePicker),
    );

    if (pickedFile != null) {
      final croppedImage = await _cropImage(pickedFile.path);
      if (croppedImage != null) {
        setState(() {
          profilePictureBase64 = croppedImage;
        });
      }
    }
  }

  Future<List<int>?> _cropImage(String filePath) async {
    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: filePath,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), // Square crop
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'crop_image'.tr,
          toolbarColor: Colors.green,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: 'crop_image'.tr,
          aspectRatioLockEnabled: false,
        ),
      ],
    );

    if (croppedFile != null) {
      final bytes = await croppedFile.readAsBytes();
      return bytes;
    }
    return null;
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState?.save();
      final progress = Progressbar();
      progress.show();
      final response = await SrankBazaar.editProfile(
          updatedProfile: UserProfileUpdate(
            name: _updatedProfile.name,
            email: _updatedProfile.email,
            mobile: _updatedProfile.mobile,
            address: _updatedProfile.address,
            occupation: _updatedProfile.occupation,
          ),
          profilePictureBytes: profilePictureBase64);
      print(response!.body);
      final data = jsonDecode(response!.body);
      if (data['status'] == '200') {
        progress.hide();
        showCustomSnackBar("✅", "profile_updated".tr);
        Provider.of<UserProvider>(context, listen: false)
            .fetchUserData(localUpdate: true);
        Navigator.of(context).pop(false);
      } else {
        showCustomSnackBar("❌", data['message'] ?? "update_failed".tr);
      }
      progress.hide();
    }
  }

  Widget buildProfilePicture() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        if (profilePictureBase64 != null && profilePictureBase64!.isNotEmpty)
          CircleAvatar(
            radius: 40,
            backgroundImage:
                MemoryImage(Uint8List.fromList(profilePictureBase64!)),
          )
        else if (_updatedProfile.profilePicture.isNotEmpty &&
            Uri.tryParse(_updatedProfile.profilePicture)?.hasAbsolutePath ==
                true)
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage(_updatedProfile.profilePicture),
          )
        else
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.shade300,
            child: const Icon(Icons.camera_alt, size: 40),
          ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: saveProfilePicture,
            child: Container(
              padding: const EdgeInsets.all(4.0),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.green,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      SrankIcon(
                        icon: Icons.arrow_back_ios_new,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      Text(
                        "profile_update".tr,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: InkWell(
                              onTap: saveProfilePicture,
                              child: buildProfilePicture(),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SranKText(
                                TxtName: "userEmailId".tr,
                                Txtsize: 12,
                                Txtfontweight: FontWeight.w400,
                              ),
                              SranKText(
                                TxtName: _updatedProfile.email,
                                Txtsize: 14,
                              ),
                              const SizedBox(height: 10),
                              SranKText(
                                TxtName: "userMobNum".tr,
                                Txtsize: 12,
                                Txtfontweight: FontWeight.w400,
                              ),
                              SranKText(
                                TxtName: _updatedProfile.mobile,
                                Txtsize: 14,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    initialValue: _updatedProfile.name,
                    label: 'name'.tr,
                    icon: Icons.person,
                    onSaved: (val) => _updatedProfile.name = val!,
                    validator: (val) =>
                        val!.isEmpty ? 'Please enter your name' : null,
                  ),
                  _buildTextField(
                    initialValue: _updatedProfile.address,
                    label: 'address'.tr,
                    icon: Icons.home,
                    onSaved: (val) => _updatedProfile.address = val!,
                    validator: (val) =>
                        val!.isEmpty ? 'Please enter your address' : null,
                  ),
                  _buildTextField(
                    initialValue: _updatedProfile.occupation,
                    label: 'occupation'.tr,
                    icon: Icons.work,
                    onSaved: (val) => _updatedProfile.occupation = val!,
                    validator: (val) =>
                        val!.isEmpty ? 'Please enter your occupation' : null,
                  ),
                  ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.black),
                    onPressed: _submitForm,
                    child: Text('update'.tr),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String initialValue,
    required String label,
    required IconData icon,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
              color: Colors.green, fontSize: 20, fontWeight: FontWeight.bold),
          icon: Icon(icon, color: Colors.black),
          border: const OutlineInputBorder(),
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }
}

class CustomImageSourceDialog extends StatelessWidget {
  final ImagePicker imagePicker;

  const CustomImageSourceDialog(this.imagePicker, {super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('select_upload_type'.tr,
          style: TextStyle(color: Colors.green)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.image, color: Colors.green),
            title: Text('gallery'.tr),
            onTap: () async {
              final pickedFile =
                  await imagePicker.pickImage(source: ImageSource.gallery);
              Navigator.of(context).pop(pickedFile);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: Colors.green),
            title: Text('camera'.tr),
            onTap: () async {
              final pickedFile =
                  await imagePicker.pickImage(source: ImageSource.camera);
              Navigator.of(context).pop(pickedFile);
            },
          ),
        ],
      ),
    );
  }
}

class UserProfile {
  String profilePicture;
  String name;
  String email;
  String mobile;
  String address;
  String occupation;

  UserProfile({
    required this.profilePicture,
    required this.name,
    required this.email,
    required this.mobile,
    required this.address,
    required this.occupation,
  });
}
