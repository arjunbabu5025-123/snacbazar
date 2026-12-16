import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:srankbazaar/SrankBazaar.dart';
import '../service/media_recovery_service.dart';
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

    if (args == null || args['userprofile'] == null) {
      throw Exception("UserProfile argument missing");
    }

    _updatedProfile = args['userprofile'];

    final recoveredPath = args['/recoveredImagePath']?.toString();
    final recoveredFromCropper = args['/recoveredFromCropper'] == true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (recoveredPath != null &&
          recoveredPath.isNotEmpty &&
          File(recoveredPath).existsSync()) {
        await _applyRecoveredProfileImage(
          recoveredPath,
          isFromCropper: recoveredFromCropper,
        );
        return;
      }
      final lost = await MediaRecoveryService.instance.consumeLostMedia(
        allowedContexts: const {MediaRecoveryContext.updateProfile},
      );
      if (lost != null && lost.filePaths.isNotEmpty && mounted) {
        await _applyRecoveredProfileImage(
          lost.filePaths.first,
          isFromCropper: lost.isFromCropper,
        );
      }
    });
  }

  Future<void> _applyRecoveredProfileImage(
    String path, {
    required bool isFromCropper,
  }) async {
    try {
      List<int>? bytes;
      if (isFromCropper) {
        bytes = await File(path).readAsBytes();
      } else {
        bytes = await _cropImage(path);
      }
      if (bytes != null && mounted) {
        setState(() {
          profilePictureBase64 = bytes;
        });
      }
    } catch (e) {
      debugPrint('Profile image recovery error: $e');
    } finally {
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  // 🔥 FULL SCREEN IMAGE PREVIEW
  void _showFullScreenImage(ImageProvider imageProvider) {
    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Image(
                  image: imageProvider,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> saveProfilePicture() async {
    final imagePicker = ImagePicker();
    await MediaRecoveryService.instance.markPendingMediaContext(
      MediaRecoveryContext.updateProfile,
      extra: {
        'profilePicture': _updatedProfile.profilePicture,
        'name': _updatedProfile.name,
        'email': _updatedProfile.email,
        'mobile': _updatedProfile.mobile,
        'address': _updatedProfile.address,
        'occupation': _updatedProfile.occupation,
      },
    );
    try {
      if (!mounted) return;
      final pickedFile = await showDialog<XFile>(
        context: context,
        builder: (context) => CustomImageSourceDialog(imagePicker),
      );

      if (pickedFile != null) {
        final croppedImage = await _cropImage(pickedFile.path);
        if (croppedImage != null && mounted) {
          setState(() {
            profilePictureBase64 = croppedImage;
          });
        }
      }
    } catch (e) {
      debugPrint('saveProfilePicture error: $e');
    } finally {
      await MediaRecoveryService.instance.clearPendingMediaContext();
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  Future<List<int>?> _cropImage(String filePath) async {
    final CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: filePath,
      maxWidth: 1024,
      maxHeight: 1024,
      compressQuality: 80,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'crop_image'.tr,
          toolbarColor: Colors.green,
          toolbarWidgetColor: Colors.white,
        ),
        IOSUiSettings(
          title: 'crop_image'.tr,
        ),
      ],
    );

    if (croppedFile != null) {
      return await croppedFile.readAsBytes();
    }
    return null;
  }

  Widget buildProfilePicture() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        InkWell(
          onTap: () {
            ImageProvider? imageProvider;

            if (profilePictureBase64 != null &&
                profilePictureBase64!.isNotEmpty) {
              imageProvider =
                  MemoryImage(Uint8List.fromList(profilePictureBase64!));
            } else if (_updatedProfile.profilePicture.isNotEmpty) {
              imageProvider =
                  NetworkImage(_updatedProfile.profilePicture);
            }

            if (imageProvider != null) {
              _showFullScreenImage(imageProvider);
            }
          },
          child: profilePictureBase64 != null &&
              profilePictureBase64!.isNotEmpty
              ? CircleAvatar(
            radius: 50,
            backgroundImage:
            MemoryImage(Uint8List.fromList(profilePictureBase64!)),
          )
              : _updatedProfile.profilePicture.isNotEmpty
              ? CircleAvatar(
            radius: 50,
            backgroundImage:
            NetworkImage(_updatedProfile.profilePicture),
          )
              : CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey.shade300,
            child: const Icon(Icons.camera_alt, size: 40),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: saveProfilePicture,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.green,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      progress.show();

      final response = await SrankBazaar.editProfile(
        updatedProfile: UserProfileUpdate(
          name: _updatedProfile.name,
          email: _updatedProfile.email,
          mobile: _updatedProfile.mobile,
          address: _updatedProfile.address,
          occupation: _updatedProfile.occupation,
        ),
        profilePictureBytes: profilePictureBase64,
      );

      progress.hide();

      if (response != null) {
        final data = jsonDecode(response.body);

        if (data['status'] == '200') {
          showCustomSnackBar("✅", "profile_updated".tr);

          Provider.of<UserProvider>(context, listen: false)
              .fetchUserData(localUpdate: true);

          Navigator.pop(context);
        } else {
          showCustomSnackBar("❌", data['message'] ?? "update_failed".tr);
        }
      }
    }
  }

  Widget _buildTextField({
    required String initialValue,
    required String label,
    required IconData icon,
    required FormFieldSetter<String> onSaved,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.w600,
          ),
          floatingLabelStyle: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
          icon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (val) =>
        val == null || val.isEmpty ? "required_field".tr : null,
        onSaved: onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("profile_update".tr),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              buildProfilePicture(),
              const SizedBox(height: 20),
              _buildTextField(
                initialValue: _updatedProfile.name,
                label: "name".tr,
                icon: Icons.person,
                onSaved: (val) => _updatedProfile.name = val!,
              ),
              _buildTextField(
                initialValue: _updatedProfile.address,
                label: "address".tr,
                icon: Icons.home,
                onSaved: (val) => _updatedProfile.address = val!,
              ),
              _buildTextField(
                initialValue: _updatedProfile.occupation,
                label: "occupation".tr,
                icon: Icons.work,
                onSaved: (val) => _updatedProfile.occupation = val!,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(Colors.green),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  )
                ),
                onPressed: _submitForm,
                child: Text("update".tr,style: TextStyle(color: Colors.black),),
              ),
            ],
          ),
        ),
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
      title: Text("select_upload_type".tr,style: TextStyle(color: Colors.green),),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.image,color: Colors.green),
            title: Text("gallery".tr,style: TextStyle(color: Colors.green),),
            onTap: () async {
              try {
                final pickedFile = await imagePicker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 75,
                  maxWidth: 1280,
                  maxHeight: 1280,
                );
                if (context.mounted) {
                  Navigator.of(context).pop(pickedFile);
                }
              } catch (e) {
                debugPrint('Gallery pick error: $e');
                if (context.mounted) {
                  Navigator.of(context).pop(null);
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt,color: Colors.green),
            title: Text("camera".tr,style: TextStyle(color: Colors.green),),
            onTap: () async {
              try {
                final pickedFile = await imagePicker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 75,
                  maxWidth: 1280,
                  maxHeight: 1280,
                );
                if (context.mounted) {
                  Navigator.of(context).pop(pickedFile);
                }
              } catch (e) {
                debugPrint('Camera pick error: $e');
                if (context.mounted) {
                  Navigator.of(context).pop(null);
                }
              }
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