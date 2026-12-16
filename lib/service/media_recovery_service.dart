import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../Adset/AdsetProvider/AdsetProvider.dart';
import '../HRMS/Backend/HRSMProfileUpdate.dart';
import '../Route/RoutesNames.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Screens/UpdateProfile.dart';
import '../StateManagement/UpdateFlowChartProvider.dart';
import '../UserRepository.dart';

class MediaRecoveryContext {
  static const String addBusinessLogo = 'add_business_logo';
  static const String addBusinessGallery = 'add_business_gallery';
  static const String addBusinessProduct = 'add_business_product';
  static const String editBusinessProduct = 'edit_business_product';
  static const String updateProfile = 'update_profile';
  static const String adsetUpload = 'adset_upload';
  static const String hrmsEditProfile = 'hrms_edit_profile';
  static const String hrmsProfile = 'hrms_profile';
}

class RecoveredMediaResult {
  final String contextTag;
  final List<String> filePaths;
  final bool isFromCropper;
  final Map<String, dynamic> extra;

  const RecoveredMediaResult({
    required this.contextTag,
    required this.filePaths,
    required this.isFromCropper,
    this.extra = const <String, dynamic>{},
  });
}

class MediaRecoveryService {
  MediaRecoveryService._();
  static final MediaRecoveryService instance = MediaRecoveryService._();

  bool _isRecovering = false;

  Future<void> markPendingMediaContext(
    String contextTag, {
    Map<String, dynamic>? extra,
  }) async {
    try {
      final payload = <String, dynamic>{
        'context': contextTag,
        'timestamp': DateTime.now().toIso8601String(),
        if (extra != null) 'extra': extra,
      };
      await UserRepository.setPendingMediaContextJson(jsonEncode(payload));
    } catch (e) {
      debugPrint('markPendingMediaContext error: $e');
    }
  }

  Future<void> clearPendingMediaContext() async {
    await UserRepository.clearPendingMediaContextJson();
  }

  /// Discards any cached native result after a normal in-process ImageCropper
  /// or ImagePicker return so it cannot leak into a subsequent screen.
  Future<void> discardNativeCropperCache() async {
    try {
      await ImageCropper().recoverImage();
    } catch (_) {}
  }

  Future<void> discardNativePickerCache() async {
    try {
      await ImagePicker().retrieveLostData();
    } catch (_) {}
  }

  /// Inspects pending media context and retrieves any lost files from Android
  /// ImagePicker or ImageCropper after process death / activity recreation.
  Future<RecoveredMediaResult?> consumeLostMedia({
    Set<String>? allowedContexts,
  }) async {
    try {
      final raw = UserRepository.getPendingMediaContextJson();
      if (raw == null || raw.isEmpty) {
        return null;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clearPendingMediaContext();
        return null;
      }

      final contextTag = decoded['context']?.toString() ?? '';
      if (contextTag.isEmpty) {
        await clearPendingMediaContext();
        return null;
      }
      if (allowedContexts != null && !allowedContexts.contains(contextTag)) {
        return null;
      }

      final extraRaw = decoded['extra'];
      final extra = extraRaw is Map
          ? extraRaw.map((k, v) => MapEntry(k.toString(), v))
          : <String, dynamic>{};

      // 1. Check ImageCropper native recovery first (user may have died in UCropActivity)
      try {
        final CroppedFile? cropped = await ImageCropper().recoverImage();
        if (cropped != null &&
            cropped.path.isNotEmpty &&
            File(cropped.path).existsSync()) {
          await clearPendingMediaContext();
          await discardNativePickerCache();
          return RecoveredMediaResult(
            contextTag: contextTag,
            filePaths: [cropped.path],
            isFromCropper: true,
            extra: extra,
          );
        }
      } catch (e) {
        debugPrint('ImageCropper.recoverImage error: $e');
      }

      // 2. Check ImagePicker native lost data (camera or gallery)
      try {
        final LostDataResponse response =
            await ImagePicker().retrieveLostData();
        if (!response.isEmpty) {
          final paths = <String>[];
          if (response.files != null && response.files!.isNotEmpty) {
            for (final f in response.files!) {
              if (f.path.isNotEmpty && File(f.path).existsSync()) {
                paths.add(f.path);
              }
            }
          } else if (response.file != null &&
              response.file!.path.isNotEmpty &&
              File(response.file!.path).existsSync()) {
            paths.add(response.file!.path);
          }

          if (paths.isNotEmpty) {
            await clearPendingMediaContext();
            return RecoveredMediaResult(
              contextTag: contextTag,
              filePaths: paths,
              isFromCropper: false,
              extra: extra,
            );
          }
        }
      } catch (e) {
        debugPrint('ImagePicker.retrieveLostData error: $e');
      }

      await clearPendingMediaContext();
      return null;
    } catch (e) {
      debugPrint('MediaRecoveryService.consumeLostMedia error: $e');
      await clearPendingMediaContext();
      return null;
    }
  }

  /// Called from MainPage after cold start / process death to restore the user's
  /// pending screen, form values, and lost Camera/Gallery/Cropper image.
  Future<void> recoverAndNavigateFromMain(BuildContext context) async {
    if (_isRecovering) return;
    _isRecovering = true;
    try {
      final result = await consumeLostMedia();
      if (result == null || result.filePaths.isEmpty || !context.mounted) {
        return;
      }

      switch (result.contextTag) {
        case MediaRecoveryContext.addBusinessLogo:
        case MediaRecoveryContext.addBusinessGallery:
        case MediaRecoveryContext.addBusinessProduct:
        case MediaRecoveryContext.editBusinessProduct:
          final flowProvider =
              Provider.of<UpdateFlowProvider>(context, listen: false);
          await flowProvider.restoreDraftSnapshot(context);
          if (!context.mounted) return;
          Get.toNamed(
            Routes.addBusinessList,
            arguments: {
              '/restoreDraft': true,
              '/recoveredMediaContext': result.contextTag,
              '/recoveredMediaPaths': result.filePaths,
              '/recoveredFromCropper': result.isFromCropper,
            },
          );
          break;

        case MediaRecoveryContext.updateProfile:
          final userProvider =
              Provider.of<UserProvider>(context, listen: false);
          if (userProvider.user == null) {
            await userProvider.fetchUserData(localUpdate: false);
          }
          if (!context.mounted) return;
          final user = userProvider.user;
          final profile = UserProfile(
            profilePicture: user?.profilePicture ??
                result.extra['profilePicture']?.toString() ??
                '',
            name: user?.name ?? result.extra['name']?.toString() ?? '',
            email: user?.email ?? result.extra['email']?.toString() ?? '',
            mobile: user?.mobile ?? result.extra['mobile']?.toString() ?? '',
            address:
                user?.address ?? result.extra['address']?.toString() ?? '',
            occupation: user?.occupation ??
                result.extra['occupation']?.toString() ??
                '',
          );
          Get.toNamed(
            Routes.myProfile,
            arguments: {
              'userprofile': profile,
              '/recoveredImagePath': result.filePaths.first,
              '/recoveredFromCropper': result.isFromCropper,
            },
          );
          break;

        case MediaRecoveryContext.adsetUpload:
          final adsetProvider =
              Provider.of<AdsetProvider>(context, listen: false);
          await adsetProvider.restoreDraftSnapshot();
          adsetProvider.setRecoveredImage(File(result.filePaths.first));
          if (!context.mounted) return;
          Get.toNamed(Routes.adsetUpload);
          break;

        case MediaRecoveryContext.hrmsEditProfile:
        case MediaRecoveryContext.hrmsProfile:
          final seekerProvider =
              Provider.of<JobSeekerProfileProvider>(context, listen: false);
          seekerProvider.setImagePath(result.filePaths.first);
          if (!context.mounted) return;
          Get.toNamed(Routes.humanResource);
          break;
      }
    } catch (e) {
      debugPrint('recoverAndNavigateFromMain error: $e');
    } finally {
      _isRecovering = false;
    }
  }
}
