import 'dart:async';
import 'dart:io';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:srankbazaar/Comptech.dart';
import 'package:srankbazaar/UserRepository.dart';
import 'package:srankbazaar/CustomHelperClass/UrlHelper.dart';
import 'package:srankbazaar/CustomWidget/CachedImage.dart';
import '../../../Config/number_validation.dart';
import '../../../CustomHelperClass/CustomWidget.dart';
import '../../../CustomHelperClass/DecorationFuntion.dart';
import '../../../CustomWidget/BottomSheets.dart';
import '../../../CustomWidget/CustomDivider.dart';
import '../../../core/config.dart';
import '../../AccountSetting/BackEnd/AccountProvider.dart';
import '../../../Model/Dynamic/BusinessImage.dart';
import '../../../Model/Dynamic/BusinessModel.dart';
import '../../../Model/Dynamic/Category.dart';
import '../../../Model/Dynamic/hoursModel.dart';
import '../../../RenderWidget/CustomRender.dart';
import '../../../StateManagement/AdressProvider.dart';
import '../../../StateManagement/BusinessSubCategory.dart';
import '../../../StateManagement/FilterProvider.dart';
import '../../../StateManagement/SelecetedPayment.dart';
import '../../../StateManagement/SelectedCategory.dart';
import '../../../StateManagement/SubCategory.dart';
import '../../../StateManagement/UpdateFlowChartProvider.dart';
import '../../../service/media_recovery_service.dart';
import '../../../service/payment_recovery_service.dart';
import 'business_success_dialog.dart';

class _IndeterminatePaymentResult {
  final String message;
  const _IndeterminatePaymentResult(this.message);
}

class AddBusinessList extends StatefulWidget {
  const AddBusinessList({super.key});

  @override
  State<AddBusinessList> createState() => _AddBusinessListState();
}

class _AddBusinessListState extends State<AddBusinessList>
    with WidgetsBindingObserver {
  final progress = Progressbar();
  bool _isSubmitting = false;
  bool _isSubmittingStep = false;

  late final Razorpay _razorpay;
  Completer<dynamic>? _paymentCompleter;
  Timer? _resyncTimer;
  Timer? _resumeFallbackTimer;
  BuildContext? _loaderDialogContext;
  bool _isLoaderVisible = false;
  bool _leftAppDuringCheckout = false;
  String? _activeOrderId;

  int? goto;
  BusinessModel? business;
  BusinessTiming? businessHour;
  List<BusinessImage>? businessImg;
  List<BusinessService>? businessServ;
  List<BusinessProduct>? businessPro;

  final FocusNode phoneFocus = FocusNode();
  final FocusNode otpFocus = FocusNode();
  final FocusNode tagLineFocus = FocusNode();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _razorpay = Razorpay();
    _attachRazorpayListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<UpdateFlowProvider>(context, listen: false);
      final categoryProvider =
          Provider.of<CategoryProvider>(context, listen: false);
      final SelectType =
          Provider.of<AddBusinessCategory>(context, listen: false);
      SelectType.unlockBusinessType();
      final args = Get.arguments ?? {};
      categoryProvider.setAddShow();
      provider.ClearVerification();

      if (args is Map && args['/restoreDraft'] == true) {
        await provider.restoreDraftSnapshot(context);
        if (!mounted) return;
        final recoveredCtx = args['/recoveredMediaContext']?.toString();
        final recoveredPaths = args['/recoveredMediaPaths'];
        final fromCropper = args['/recoveredFromCropper'] == true;
        if (recoveredCtx != null &&
            recoveredPaths is List &&
            recoveredPaths.isNotEmpty) {
          await _applyRecoveredMedia(
            context,
            provider,
            contextTag: recoveredCtx,
            paths: recoveredPaths.map((e) => e.toString()).toList(),
            isFromCropper: fromCropper,
          );
        }
        return;
      }

      if (args.containsKey('/data')) {
        provider.resetControllers();
        provider.setPageTitle('add_service'.tr);
        provider.goToStep(0);
        SelectType.lockToServiceProvider();
        provider.initializeDefaultBusinessHours();
        resetAllProviders(context);
        final selectedCategories = List.generate(
          1,
          (i) => CategoryModel(
            id: '147',
            categoryName: 'skilled-professional-services',
          ),
        );
        categoryProvider.setSelectedCategories(selectedCategories,
            addShow: false);
        return;
      }

      if (args.isEmpty) {
        provider.resetControllers();
        provider.goToStep(0);
        provider.initializeDefaultBusinessHours();
        resetAllProviders(context);
        // Check if Android recreated this route directly after picker/cropper kill.
        final lost = await MediaRecoveryService.instance.consumeLostMedia(
          allowedContexts: const {
            MediaRecoveryContext.addBusinessLogo,
            MediaRecoveryContext.addBusinessGallery,
            MediaRecoveryContext.addBusinessProduct,
            MediaRecoveryContext.editBusinessProduct,
          },
        );
        if (lost != null && lost.filePaths.isNotEmpty && mounted) {
          await provider.restoreDraftSnapshot(context);
          if (!mounted) return;
          await _applyRecoveredMedia(
            context,
            provider,
            contextTag: lost.contextTag,
            paths: lost.filePaths,
            isFromCropper: lost.isFromCropper,
          );
        }
        return;
      }
      goto = args['/goto'];
      business = args['/business'];
      businessHour = args['/businessHour'];
      businessImg = args['/businessImg'];
      businessServ = args['/businessServ'];
      businessPro = args['/businessPro'];

      if (args.containsKey('/title')) {
        provider.setBusinessId(business!.businessId!);
        provider.setPageTitle(args['/title']);
        provider.goToStep(goto!);
      }

      if (business != null) {
        if (stringToBool(business!.emailVerifed)) {
          provider.verifyedEmail();
        }
        provider.businessNameController.text = business!.businessName ?? '';
        Provider.of<AddBusinessCategory>(context, listen: false)
            .setBusinessType(business!.businessType ?? '');
        provider.personNameController.text = business!.contactPersonName ?? '';
        provider.businessEmailController.text = business!.email ?? '';
        provider.businessPhoneController.text = business!.mobileNumber ?? '';
        provider.businesswhatAppController.text =
            business!.whatsappNumber ?? '';
        provider.pincodeController.text = business!.pincode ?? '';
        provider.stateController.text = business!.state ?? '';
        provider.cityController.text = business!.district ?? '';
        provider.houseNoController.text = business!.fullAddress ?? '';
        provider.roadNameController.text = business!.area ?? '';
        provider.estdController.text = business!.yearOfEstablishment ?? '';
        provider.tagLineController.text = business!.tagLine ?? '';
        provider.descController.text = business!.description ?? '';
        provider.webNameController.text = business!.website ?? '';

        final rawIds = (business!.businessCategoryId ?? '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final rawNames = (business!.businessCategoryName ?? '')
            .split(',')
            .map((e) => e.trim())
            .toList();

        final selectedCategories = List.generate(
          rawIds.length,
          (i) => CategoryModel(
            id: rawIds[i],
            categoryName: i < rawNames.length ? rawNames[i] : '',
          ),
        );
        categoryProvider.setSelectedCategories(selectedCategories);

        final idList = (business!.businessSubCategoryId ?? '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final nameList = (business!.businessSubCategoryName ?? '')
            .split(',')
            .map((e) => e.trim())
            .toList();

        final subCategoryProvider =
            Provider.of<SelectedSubCategoryProvider>(context, listen: false);
        Provider.of<SelectedSubCategoryProvider>(context, listen: false)
            .clearSelectedSubCategories();
        for (int i = 0; i < idList.length && i < nameList.length; i++) {
          final category = Category(
            id: idList[i],
            categoryName: nameList[i],
            categoryImage: '',
            parentCategory: '',
            haveChild: '',
            searchText: '',
            metaDescription: '',
            title: '',
            alt: '',
          );
          subCategoryProvider.addSubCategory(category);
        }
        final paymentModeProvider =
            Provider.of<PaymentModeProvider>(context, listen: false);
        if (business!.modePayment != null &&
            business!.modePayment!.isNotEmpty) {
          paymentModeProvider
              .setSelectedModesFromString(business!.modePayment!);
        }
      }
      if (businessHour != null) {
        provider.setBusinessTimingFromModel(businessHour!);
      }
    });
  }

  void resetAllProviders(BuildContext context) {
    Provider.of<PaymentModeProvider>(context, listen: false)
        .setSelectedModesFromString('COD');
    Provider.of<CategoryProvider>(context, listen: false).DeleteAll();
    Provider.of<SelectedSubCategoryProvider>(context, listen: false)
        .clearSelectedSubCategories();
    Provider.of<AddBusinessCategory>(context, listen: false)
        .setBusinessType('Select Business Type');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateFlowProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: CustomColor.backgroundBar,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                          provider.removeBusinessId();
                        },
                        child:
                            SrankIcon(icon: Icons.arrow_back_ios_new_outlined)),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SranKText(TxtName: provider.pageTitle!),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                // Step indicator
                if (false)
                  // ignore: dead_code
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize
                              .min, // Ensures the row doesn't take full width
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children:
                              List.generate(provider.steps.length - 1, (index) {
                            final color = index == provider.step
                                ? Colors.green.shade500
                                : (index < provider.step
                                    ? Colors.grey.shade900
                                    : Colors.black);
                            return GestureDetector(
                              onTap: () => provider.jumpToStep(index),
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: SizedBox(
                                  width: 75,
                                  child: Column(
                                    children: [
                                      SranKText(
                                        TxtName: provider.steps[index],
                                        Txtfontweight: provider.step == index
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        Txtsize: 14,
                                        TxtColor: color,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                if (false)
                  // ignore: dead_code
                  SizedBox(
                    height: 15,
                  ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SranKText(
                        TxtColor: Colors.green,
                        TxtName: addListBusinessMess[provider.step].tr,
                        textlength: 100,
                        Txtsize: 18,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: _buildStepContent(context, provider),
                  ),
                ),
              ],
            ),
          ),
          persistentFooterButtons: [
            backNextButtons(
              nextText: 'submit'.tr ?? provider.steps[provider.step + 1],
              backText:
                  provider.step == 0 ? "" : provider.steps[provider.step - 1],
              backShow: provider.step != 0,
              onBack: () {
                provider.previousStep();
              },
              onNext: () async {
                switch (provider.step) {
                  case 0:
                    _submitBusinessDetails(provider);
                    break;
                  case 1:
                    _SubmitOpeningHours(provider);
                    break;
                  case 2:
                    _SubmitUploadPhoto(provider);
                    break;
                  case 3:
                    _SubmitBusinessService(provider);
                    break;
                  default:
                    print("Invalid step");
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _attachRazorpayListeners() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onRazorpayExternalWallet);
  }

  void _onRazorpaySuccess(PaymentSuccessResponse response) {
    debugPrint(
      'RZP_SUCCESS: paymentId=${response.paymentId} orderId=${response.orderId}',
    );
    _resyncTimer?.cancel();
    _resumeFallbackTimer?.cancel();
    unawaited(UserRepository.clearPendingRazorpayNativeReply());
    final orderId = (response.orderId != null && response.orderId!.isNotEmpty)
        ? response.orderId!
        : (_activeOrderId ?? '');
    if (orderId.isNotEmpty && (response.paymentId ?? '').isNotEmpty) {
      unawaited(
        PaymentRecoveryService.instance.markPaymentCredentialsReceived(
          PaymentRecoveryService.businessKey(orderId),
          paymentId: response.paymentId!,
          orderId: orderId,
          signature: response.signature,
        ),
      );
    }
    if (_paymentCompleter != null && !_paymentCompleter!.isCompleted) {
      _paymentCompleter!.complete(response);
    }
  }

  void _onRazorpayError(PaymentFailureResponse response) {
    final errMap = response.error;
    debugPrint(
      'RZP_ERROR: code=${response.code} message=${response.message} '
      'reason=${errMap?['reason']} step=${errMap?['step']} source=${errMap?['source']}',
    );
    _resyncTimer?.cancel();
    _resumeFallbackTimer?.cancel();
    unawaited(UserRepository.clearPendingRazorpayNativeReply());
    if (_paymentCompleter != null && !_paymentCompleter!.isCompleted) {
      _paymentCompleter!.complete(response);
    }
  }

  void _onRazorpayExternalWallet(ExternalWalletResponse response) {
    debugPrint('RZP_EXTERNAL_WALLET: wallet=${response.walletName}');
    _resyncTimer?.cancel();
    _resumeFallbackTimer?.cancel();
    unawaited(UserRepository.clearPendingRazorpayNativeReply());
    if (_paymentCompleter != null && !_paymentCompleter!.isCompleted) {
      _paymentCompleter!.complete(response);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint(
      'RZP_LIFECYCLE: state=$state hasPending=${_paymentCompleter != null && !_paymentCompleter!.isCompleted}',
    );
    if (state == AppLifecycleState.resumed &&
        _paymentCompleter != null &&
        !_paymentCompleter!.isCompleted &&
        mounted) {
      // Poll Razorpay's native pendingReply across short intervals on resume
      // because UPI confirmation/onActivityResult can lag slightly behind onResume.
      const delaysMs = <int>[250, 450, 700, 1000, 1500, 2000];
      _scheduleProgressiveResync(0, delaysMs);

      _resumeFallbackTimer?.cancel();
      _resumeFallbackTimer = Timer(const Duration(seconds: 8), () async {
        if (!mounted ||
            _paymentCompleter == null ||
            _paymentCompleter!.isCompleted) {
          return;
        }
        final activeId = _activeOrderId ?? '';
        if (activeId.isNotEmpty) {
          final saved = await PaymentRecoveryService.instance
              .getSavedBusinessCredentials(activeId);
          if (saved != null &&
              (saved['paymentId'] ?? '').isNotEmpty &&
              _paymentCompleter != null &&
              !_paymentCompleter!.isCompleted) {
            _paymentCompleter!.complete(
              PaymentSuccessResponse(
                saved['paymentId'],
                saved['orderId'],
                saved['signature'],
                null,
              ),
            );
            return;
          }
        }
        if (_paymentCompleter != null && !_paymentCompleter!.isCompleted) {
          _paymentCompleter!.complete(
            const _IndeterminatePaymentResult(
              'Could not confirm return status from Razorpay checkout yet. Please retry verification or check if the amount was debited.',
            ),
          );
        }
      });
    } else if (state == AppLifecycleState.paused) {
      if (_paymentCompleter != null && !_paymentCompleter!.isCompleted) {
        _leftAppDuringCheckout = true;
      }
      _resyncTimer?.cancel();
      _resumeFallbackTimer?.cancel();
    }
  }

  void _scheduleProgressiveResync(int attempt, List<int> delaysMs) {
    if (!mounted ||
        attempt >= delaysMs.length ||
        _paymentCompleter == null ||
        _paymentCompleter!.isCompleted) {
      return;
    }
    _resyncTimer?.cancel();
    _resyncTimer = Timer(Duration(milliseconds: delaysMs[attempt]), () async {
      if (!mounted ||
          _paymentCompleter == null ||
          _paymentCompleter!.isCompleted) {
        return;
      }
      try {
        const channel = MethodChannel('razorpay_flutter');
        final dynamic pending = await channel.invokeMethod<dynamic>('resync');
        debugPrint(
            'RZP_RESYNC attempt=${attempt + 1}: hasReply=${pending != null}');
        if (!mounted ||
            _paymentCompleter == null ||
            _paymentCompleter!.isCompleted) {
          return;
        }
        if (pending is Map) {
          final int? type = pending['type'] as int?;
          final Map<dynamic, dynamic> data =
              (pending['data'] as Map<dynamic, dynamic>?) ??
                  <dynamic, dynamic>{};
          if (type == 0) {
            _onRazorpaySuccess(PaymentSuccessResponse.fromMap(data));
            return;
          } else if (type == 1) {
            _onRazorpayError(PaymentFailureResponse.fromMap(data));
            return;
          } else if (type == 2) {
            _onRazorpayExternalWallet(ExternalWalletResponse.fromMap(data));
            return;
          }
        }
      } catch (e) {
        debugPrint('RZP_RESYNC error: $e');
      }
      _scheduleProgressiveResync(attempt + 1, delaysMs);
    });
  }

  @override
  void dispose() {
    _resyncTimer?.cancel();
    _resumeFallbackTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    PaymentRecoveryService.instance.setCheckoutUiActive(false);
    _razorpay.clear();
    phoneFocus.dispose();
    otpFocus.dispose();
    tagLineFocus.dispose();
    super.dispose();
  }

  void _showBlockingLoader(String message) {
    if (!mounted || _isLoaderVisible) return;
    if (Get.isDialogOpen ?? false) {
      progress.hide();
    }
    _isLoaderVisible = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (dialogCtx) {
        _loaderDialogContext = dialogCtx;
        return PopScope(
          canPop: false,
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _loaderDialogContext = null;
      _isLoaderVisible = false;
    });
  }

  void _hideBlockingLoader() {
    final ctx = _loaderDialogContext;
    _loaderDialogContext = null;
    _isLoaderVisible = false;
    if (ctx != null && ctx.mounted) {
      Navigator.of(ctx, rootNavigator: true).pop();
    }
  }

  Future<dynamic> _openDirectRazorpayCheckout({
    required BusinessPaymentOrderResponse orderRes,
    required String username,
    required String email,
    required String phone,
    required String businessName,
  }) async {
    _resyncTimer?.cancel();
    _resumeFallbackTimer?.cancel();
    final completer = Completer<dynamic>();
    _paymentCompleter = completer;

    final digitsOnlyPhone = phone.replaceAll(RegExp(r'\D'), '');
    final normalizedPhone = digitsOnlyPhone.length > 10
        ? digitsOnlyPhone.substring(digitsOnlyPhone.length - 10)
        : digitsOnlyPhone;
    final cleanKey = orderRes.key!.trim();
    final cleanOrderId = orderRes.orderId!.trim();
    final cleanCurrency = orderRes.currency.trim().isNotEmpty
        ? orderRes.currency.trim().toUpperCase()
        : 'INR';
    final rawDesc = 'Business Listing Fee ($businessName)'
        .replaceAll(RegExp(r'[\r\n]+'), ' ')
        .trim();
    final safeDesc = rawDesc.length > 200 ? rawDesc.substring(0, 200) : rawDesc;
    final cleanEmail = email.trim();

    final prefill = <String, String>{};
    if (normalizedPhone.length >= 10) {
      prefill['contact'] = normalizedPhone;
    }
    if (cleanEmail.contains('@')) {
      prefill['email'] = cleanEmail;
    }

    final Map<String, dynamic> options = {
      'key': cleanKey,
      'amount': orderRes.amount!,
      'currency': cleanCurrency,
      'order_id': cleanOrderId,
      'name': 'SrankBazaar',
      'description': safeDesc,
      if (prefill.isNotEmpty) 'prefill': prefill,
    };

    debugPrint(
      'RZP_OPEN: orderId=$cleanOrderId amount=${orderRes.amount} currency=$cleanCurrency keyPrefix=${cleanKey.length >= 8 ? cleanKey.substring(0, 8) : cleanKey}',
    );

    _activeOrderId = cleanOrderId;
    _leftAppDuringCheckout = false;
    PaymentRecoveryService.instance.setCheckoutUiActive(true);
    // Free cached decoded bitmaps before CheckoutActivity + external UPI app
    // launch to minimize low-RAM lmkd kills on 3-4 GB Android devices.
    PaintingBinding.instance.imageCache.clear();
    try {
      _razorpay.open(options);
    } catch (e) {
      if (!completer.isCompleted) {
        completer.complete(PaymentFailureResponse(0, e.toString(), null));
      }
    }

    try {
      return await completer.future;
    } finally {
      PaymentRecoveryService.instance.setCheckoutUiActive(false);
      _activeOrderId = null;
      _resyncTimer?.cancel();
      _resumeFallbackTimer?.cancel();
      if (identical(_paymentCompleter, completer)) {
        _paymentCompleter = null;
      }
    }
  }

  void _navigateToMyBusiness() {
    navigateToMyBusinessAfterListing();
  }

  Future<void> _showPaymentErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    bool isWarning = false,
  }) async {
    if (!mounted) return;
    final Color accentColor =
        isWarning ? Colors.orange.shade800 : Colors.red.shade700;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              isWarning ? Icons.info_outline : Icons.error_outline,
              color: accentColor,
              size: 24,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSessionExpiredDialog(
    BuildContext context, {
    String? paymentId,
    String? orderId,
  }) async {
    if (!mounted) return;
    final refLine = (paymentId != null && paymentId.isNotEmpty)
        ? '\n\nPayment ID: $paymentId${orderId != null && orderId.isNotEmpty ? '\nOrder ID: $orderId' : ''}'
        : '';
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.red.shade700, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Session Expired',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Your login session expired. Please login again.$refLine',
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              AuthStore.token = null;
              await UserRepository.doLogout();
              if (mounted) {
                Get.offAllNamed(Routes.login);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text('Login Again'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitBusinessDetails(UpdateFlowProvider provider) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    try {
      final provider = context.read<UpdateFlowProvider>();
      final categoryProvider = context.read<CategoryProvider>();
      final isSelectSubCategory =
          context.read<SelectedSubCategoryProvider>().selectedSubCategories;
      final isSelectedCategory = categoryProvider.selectedCategories;
      final subCategoryProvider = context.read<SubCategory>();
      final bool isNewBusiness = business == null;
      final bool isValid = provider.validateBusinessForm(
        isNewBusiness,
        categoryProvider,
        subCategoryProvider,
        isSelectSubCategory,
        true,
        requireBrochure: isNewBusiness,
      );
      final pay = Provider.of<PaymentModeProvider>(context, listen: false)
          .selectedModes;
      final categoryProvid =
          Provider.of<AddBusinessCategory>(context, listen: false);
      final bool isVali = categoryProvid.validateBusinessType();

      if (!(isValid &&
          pay.isNotEmpty &&
          (provider.emailVerifiedLator || provider.emailVerified) &&
          isVali)) {
        progress.hide();
        showCustomSnackBar('Ohh No!', 'Please FillUp Required Fields',
            color: Colors.red.shade700);
        return;
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final addressProvider =
          Provider.of<AddressProvider>(context, listen: false);
      if (userProvider.user == null) {
        await userProvider.fetchUserData();
        if (!mounted) return;
      }
      if (userProvider.user == null) {
        showCustomSnackBar(
          'Session Required',
          'Please login again before adding a business.',
          color: Colors.red.shade700,
        );
        return;
      }

      final Map<String, String> businessData = {
        "businessName": provider.businessNameController.text.trim(),
        "isSelectCategoryId":
            isSelectedCategory.map((e) => e.id.toString()).join(','),
        "isSelectCategoryName":
            isSelectedCategory.map((e) => e.categoryName).join(','),
        "isSelectSubCategoryId": isSelectSubCategory.map((e) => e.id).join(','),
        "isSelectSubCategoryName":
            isSelectSubCategory.map((e) => e.categoryName).join(','),
        "businessType": categoryProvid.businessType,
        "personName": provider.personNameController.text.trim(),
        "phone": provider.businessPhoneController.text.trim(),
        "whatApps": provider.businesswhatAppController.text.trim(),
        "email": provider.businessEmailController.text.trim(),
        "email_verified": provider.emailVerified ? "1" : "0",
        "address": provider.houseNoController.text.trim(),
        "area": provider.roadNameController.text.trim(),
        "city": provider.cityController.text.trim(),
        "state": provider.stateController.text.trim(),
        "pinCode": provider.pincodeController.text.trim(),
        "tagLine": provider.tagLineController.text.trim(),
        "description": provider.descController.text.trim(),
        "establish": provider.estdController.text.trim(),
        "payments": formatModes(pay),
        "website": provider.webNameController.text.trim(),
      };

      // ==============================
      // EDIT EXISTING BUSINESS FLOW
      // ==============================
      if (!isNewBusiness) {
        progress.show();
        try {
          final String businessId =
              provider.businessId ?? business!.businessId ?? '';
          final response = await SrankBazaar.addBusinessList(
            provider,
            businessId,
            businessData,
            addressProvider,
            userProvider.user!,
          );
          debugPrint('addBusinessList result: status=${response?.statusCode}');

          final success = response != null && response.statusCode == 200;
          if (success) {
            await userProvider.fetchBusinessList(forceRefresh: true);
            progress.hide();
            showCustomSnackBar("Wow ", 'Details saved successfully!');
            if (mounted) {
              _navigateToMyBusiness();
            }
          } else {
            progress.hide();
            showCustomSnackBar(
              'Failed',
              'Business could not be updated (${response?.statusCode ?? "No response"})',
              color: Colors.red.shade700,
            );
          }
        } finally {
          progress.hide();
        }
        return;
      }

      // ==============================
      // NEW BUSINESS FLOW:
      // Step 3 (Draft) -> Step 4 (₹1 Order) -> Step 5 (Razorpay) -> Step 6 (Verify) / Step 7 (Failed)
      // ==============================
      final String? sessionToken = SrankBazaar.accessToken;
      if (sessionToken == null || sessionToken.isEmpty) {
        if (mounted) {
          await _showSessionExpiredDialog(context);
        }
        return;
      }

      // Step 3: Save Business Draft
      _showBlockingLoader('Saving business draft...');
      final draftRes = await SrankBazaar.createBusinessDraft(
        file: provider,
        data: businessData,
        addressProvider: addressProvider,
        user: userProvider.user!,
        overrideToken: sessionToken,
      );
      if (!draftRes.success || draftRes.draftToken == null) {
        _hideBlockingLoader();
        if (draftRes.statusCode == 401) {
          if (mounted) {
            await _showSessionExpiredDialog(context);
          }
          return;
        }
        final msg = draftRes.message ??
            'Could not save business draft (${draftRes.statusCode}). Business was not added.';
        showCustomSnackBar('Draft Failed', msg, color: Colors.red.shade700);
        if (mounted) {
          await _showPaymentErrorDialog(
            context,
            title: 'Draft Save Failed',
            message: msg,
          );
        }
        return;
      }

      if (draftRes.businessId != null && draftRes.businessId!.isNotEmpty) {
        await provider.setBusinessId(draftRes.businessId!);
      }
      provider.setDraftToken(draftRes.draftToken);

      final existingForDraft = await PaymentRecoveryService.instance
          .getLatestBusinessPaymentByDraft(draftRes.draftToken!);
      if (existingForDraft != null && mounted) {
        final existingStatus = existingForDraft['status']?.toString() ?? '';
        final existingOrderId = existingForDraft['order_id']?.toString() ?? '';
        final existingPaymentId =
            existingForDraft['payment_id']?.toString() ?? '';
        final existingSig = existingForDraft['signature']?.toString() ?? '';
        final existingKey = existingForDraft['local_key']?.toString() ?? '';

        if (existingStatus == PaymentRecoveryService.statusPaid) {
          _hideBlockingLoader();
          await userProvider.fetchBusinessList(forceRefresh: true);
          if (mounted) {
            await showBusinessStep1CompleteDialog(
              context,
              orderId: existingOrderId,
            );
          }
          return;
        }

        if (existingStatus == PaymentRecoveryService.statusVerifying &&
            existingOrderId.isNotEmpty &&
            existingPaymentId.isNotEmpty) {
          final verifyExisting = await PaymentRecoveryService.instance
              .verifyAndCompleteBusinessPayment(
            localKey: existingKey,
            orderId: existingOrderId,
            paymentId: existingPaymentId,
            signature: existingSig,
            overrideToken: sessionToken,
            userProvider: userProvider,
            flowProvider: provider,
          );
          _hideBlockingLoader();
          if (verifyExisting != null && verifyExisting.success && mounted) {
            await showBusinessStep1CompleteDialog(
              context,
              orderId: existingOrderId,
            );
            return;
          }
        }

        if (existingStatus ==
                PaymentRecoveryService.statusPendingVerification &&
            existingOrderId.isNotEmpty) {
          _hideBlockingLoader();
          final proceedRetry = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (dialogCtx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Previous Payment Unconfirmed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              content: Text(
                'An earlier payment attempt (Order: $existingOrderId) returned without confirmation.\n\n'
                'If money was already deducted from your bank/UPI app, tap "Keep Safe" to avoid paying twice and contact support.\n'
                'Only tap "Retry New Payment" if you confirmed no money was deducted.',
                style: const TextStyle(fontSize: 13.5, height: 1.4),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: const Text('Keep Safe'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade800,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Retry New Payment'),
                ),
              ],
            ),
          );
          if (proceedRetry != true || !mounted) {
            return;
          }
          _showBlockingLoader('Creating payment order...');
        }
      }

      // Step 4: Create Payment Order (₹1)
      final orderRes = await SrankBazaar.createBusinessPaymentOrder(
        draftToken: draftRes.draftToken!,
        overrideToken: sessionToken,
      );
      _hideBlockingLoader();

      if (!orderRes.success ||
          orderRes.key == null ||
          orderRes.orderId == null ||
          orderRes.amount == null) {
        if (orderRes.statusCode == 401) {
          if (mounted) {
            await _showSessionExpiredDialog(context);
          }
          return;
        }
        final msg = orderRes.message ??
            'Could not create payment order (${orderRes.statusCode}). Business was not added.';
        showCustomSnackBar('Order Failed', msg, color: Colors.red.shade700);
        if (mounted) {
          await _showPaymentErrorDialog(
            context,
            title: 'Payment Order Failed',
            message: msg,
          );
        }
        return;
      }

      if (orderRes.businessId != null && orderRes.businessId!.isNotEmpty) {
        await provider.setBusinessId(orderRes.businessId!);
      }

      if (!mounted) return;

      final previousOrderRow = await PaymentRecoveryService.instance
          .getBusinessPaymentByOrderId(orderRes.orderId!);
      final String prevStatus = previousOrderRow?['status']?.toString() ?? '';
      final String prevPaymentId =
          previousOrderRow?['payment_id']?.toString() ?? '';
      final String prevSig = previousOrderRow?['signature']?.toString() ?? '';

      if (prevStatus == PaymentRecoveryService.statusPaid && mounted) {
        await userProvider.fetchBusinessList(forceRefresh: true);
        if (mounted) {
          await showBusinessStep1CompleteDialog(
            context,
            orderId: orderRes.orderId!,
          );
        }
        return;
      }

      if (prevStatus == PaymentRecoveryService.statusVerifying &&
          prevPaymentId.isNotEmpty &&
          prevSig.isNotEmpty &&
          mounted) {
        _showBlockingLoader('Verifying payment...');
        final verifyPrev = await PaymentRecoveryService.instance
            .verifyAndCompleteBusinessPayment(
          localKey: PaymentRecoveryService.businessKey(orderRes.orderId!),
          orderId: orderRes.orderId!,
          paymentId: prevPaymentId,
          signature: prevSig,
          overrideToken: sessionToken,
          userProvider: userProvider,
          flowProvider: provider,
        );
        _hideBlockingLoader();
        if (verifyPrev != null && verifyPrev.success && mounted) {
          await showBusinessStep1CompleteDialog(
            context,
            orderId: orderRes.orderId!,
          );
          return;
        }
      }

      final bool wasPreviouslyUnconfirmedOrder =
          prevStatus == PaymentRecoveryService.statusPendingVerification;

      // Persist form snapshot + pending payment record BEFORE opening Razorpay/UPI
      await provider.saveDraftSnapshot(context);
      await PaymentRecoveryService.instance.recordPendingBusinessPayment(
        orderId: orderRes.orderId!,
        draftToken: draftRes.draftToken!,
        businessId:
            orderRes.businessId ?? draftRes.businessId ?? provider.businessId,
        userId: userProvider.user!.srankId,
        payerName: provider.personNameController.text.trim().isNotEmpty
            ? provider.personNameController.text.trim()
            : userProvider.user!.name,
        amount: orderRes.amount!,
        currency: orderRes.currency,
        razorpayKey: orderRes.key!,
      );

      if (!mounted) return;

      // Step 5: Open Razorpay Checkout directly (no intermediate blank screen)
      final dynamic paymentResult = await _openDirectRazorpayCheckout(
        orderRes: orderRes,
        username: provider.personNameController.text.trim().isNotEmpty
            ? provider.personNameController.text.trim()
            : userProvider.user!.name,
        email: provider.businessEmailController.text.trim(),
        phone: provider.businessPhoneController.text.trim(),
        businessName: provider.businessNameController.text.trim(),
      );

      if (!mounted) return;

      if (paymentResult is! PaymentSuccessResponse) {
        if (paymentResult is _IndeterminatePaymentResult) {
          await PaymentRecoveryService.instance.markPaymentOutcome(
            PaymentRecoveryService.businessKey(orderRes.orderId!),
            status: PaymentRecoveryService.statusPendingVerification,
            failureReason: paymentResult.message,
          );
          await _showPaymentErrorDialog(
            context,
            title: 'Payment Return Pending',
            message:
                '${paymentResult.message}\n\nOrder ID: ${orderRes.orderId}\nYour business draft is saved. Do not pay twice if amount was debited.',
            isWarning: true,
          );
          return;
        }

        final bool isUncertainPostUpiReturn = _leftAppDuringCheckout &&
            paymentResult is PaymentFailureResponse &&
            (paymentResult.code == Razorpay.PAYMENT_CANCELLED ||
                paymentResult.code == Razorpay.UNKNOWN_ERROR);

        if (isUncertainPostUpiReturn) {
          final reason = (paymentResult.message ?? '').trim().isNotEmpty
              ? paymentResult.message!
              : 'Checkout closed or showed an error after external UPI return (${paymentResult.code}).';
          await PaymentRecoveryService.instance.markPaymentOutcome(
            PaymentRecoveryService.businessKey(orderRes.orderId!),
            status: PaymentRecoveryService.statusPendingVerification,
            failureReason: reason,
          );
          unawaited(
            SrankBazaar.recordBusinessPaymentFailure(
              orderId: orderRes.orderId!,
              failureReason: reason,
              overrideToken: sessionToken,
            ),
          );
          await _showPaymentErrorDialog(
            context,
            title: 'Payment Confirmation Pending',
            message:
                'Razorpay closed or reported an interruption after returning from UPI.\n\nOrder ID: ${orderRes.orderId}\nYour business draft is safely saved. If your amount was deducted, please verify with support before retrying payment.',
            isWarning: true,
          );
          return;
        }

        if (wasPreviouslyUnconfirmedOrder &&
            paymentResult is PaymentFailureResponse &&
            paymentResult.code != Razorpay.PAYMENT_CANCELLED) {
          final reason = (paymentResult.message ?? '').trim().isNotEmpty
              ? paymentResult.message!
              : 'Unable to reopen Razorpay checkout for an unconfirmed order.';
          await PaymentRecoveryService.instance.markPaymentOutcome(
            PaymentRecoveryService.businessKey(orderRes.orderId!),
            status: PaymentRecoveryService.statusPendingVerification,
            failureReason: reason,
          );
          await _showPaymentErrorDialog(
            context,
            title: 'Previous Order Confirmation Pending',
            message:
                'Order ID ${orderRes.orderId} already has an earlier unconfirmed UPI/Razorpay attempt and could not be reopened ($reason).\n\nIf amount was debited earlier, your payment is not lost—please contact support to confirm this order rather than paying again.',
            isWarning: true,
          );
          return;
        }

        final String failureReason = paymentResult is PaymentFailureResponse
            ? (paymentResult.message ??
                'Payment failed (${paymentResult.code})')
            : 'Payment cancelled by user';

        final String localStatus = (paymentResult is PaymentFailureResponse &&
                paymentResult.code != Razorpay.PAYMENT_CANCELLED)
            ? PaymentRecoveryService.statusFailed
            : PaymentRecoveryService.statusCancelled;

        await PaymentRecoveryService.instance.markPaymentOutcome(
          PaymentRecoveryService.businessKey(orderRes.orderId!),
          status: localStatus,
          failureReason: failureReason,
        );

        // Step 7: Record failed/cancelled attempt only for explicit gateway failure/cancellation.
        unawaited(
          SrankBazaar.recordBusinessPaymentFailure(
            orderId: orderRes.orderId!,
            failureReason: failureReason,
            overrideToken: sessionToken,
          ),
        );

        final String failureMsg = paymentResult is PaymentFailureResponse
            ? '${paymentResult.message ?? 'Payment failed.'}\n\nYour business draft is saved, but your business was not added yet. Please retry the ₹1 payment.'
            : 'Payment was cancelled.\n\nYour business draft is saved. Please complete the ₹1 payment to submit your business.';
        showCustomSnackBar(
          'Payment Failed',
          'Payment not completed. Business was not added.',
          color: Colors.red.shade700,
        );
        await _showPaymentErrorDialog(
          context,
          title: 'Payment Failed',
          message: failureMsg,
        );
        return;
      }

      // Step 6: Verify Payment API (deduplicated & persisted via PaymentRecoveryService)
      final String verifyOrderId =
          (paymentResult.orderId != null && paymentResult.orderId!.isNotEmpty)
              ? paymentResult.orderId!
              : orderRes.orderId!;
      BusinessPaymentVerifyResponse? verifyRes;
      Future<void> runVerifyAttempt() async {
        _showBlockingLoader('Verifying payment...');
        verifyRes = await PaymentRecoveryService.instance
            .verifyAndCompleteBusinessPayment(
          localKey: PaymentRecoveryService.businessKey(verifyOrderId),
          orderId: verifyOrderId,
          paymentId: paymentResult.paymentId ?? '',
          signature: paymentResult.signature ?? '',
          overrideToken: sessionToken,
          userProvider: userProvider,
          flowProvider: provider,
        );
        _hideBlockingLoader();
      }

      await runVerifyAttempt();
      if (!mounted) return;

      if (verifyRes != null &&
          !verifyRes!.success &&
          (verifyRes!.statusCode == 0 || verifyRes!.statusCode >= 500)) {
        final retry = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogCtx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Network / Server Delay',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            content: const Text(
              'Your payment succeeded, but server verification timed out or hit a network issue.\n\nTap "Retry Verification" to confirm without paying again.',
              style: TextStyle(fontSize: 13.5, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: const Text('Later'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogCtx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry Verification'),
              ),
            ],
          ),
        );
        if (retry == true && mounted) {
          await runVerifyAttempt();
        }
      }

      if (verifyRes == null || !verifyRes!.success) {
        if (verifyRes == null) {
          return;
        }
        if (verifyRes!.statusCode == 401) {
          if (mounted) {
            await _showSessionExpiredDialog(
              context,
              paymentId: paymentResult.paymentId,
              orderId: verifyOrderId,
            );
          }
          return;
        }
        if (verifyRes!.statusCode == 404) {
          final notFoundMsg = verifyRes!.message ?? 'Payment order not found.';
          showCustomSnackBar(
            'Order Not Found',
            notFoundMsg,
            color: Colors.red.shade700,
          );
          if (mounted) {
            await _showPaymentErrorDialog(
              context,
              title: 'Order Not Found',
              message: notFoundMsg,
            );
          }
          return;
        }
        if (verifyRes!.statusCode == 422) {
          const pendingMsg =
              'Payment check ho raha hai, support se sampark karein.';
          showCustomSnackBar(
            'Payment Verification Pending',
            pendingMsg,
            color: Colors.orange.shade800,
          );
          if (mounted) {
            await _showPaymentErrorDialog(
              context,
              title: 'Payment Verification Pending',
              message: pendingMsg,
              isWarning: true,
            );
          }
          return;
        }
        final msg = verifyRes!.message ??
            'Payment verification failed (${verifyRes!.statusCode}). Business was not added.';
        showCustomSnackBar(
          'Verification Failed',
          msg,
          color: Colors.red.shade700,
        );
        if (mounted) {
          await _showPaymentErrorDialog(
            context,
            title: 'Payment Verification Failed',
            message: msg,
          );
        }
        return;
      }

      _hideBlockingLoader();

      if (!mounted) return;

      await showBusinessStep1CompleteDialog(
        context,
        orderId: verifyOrderId,
      );
    } finally {
      _hideBlockingLoader();
      _isSubmitting = false;
    }
  }

  Future<void> _SubmitOpeningHours(UpdateFlowProvider provider) async {
    final days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];

    // helper to format in HH:mm
    String to24h(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    final flags = <String>[];
    final openStrs = <String>[];
    final closeStrs = <String>[];

    for (var day in days) {
      final data = provider.businessHours[day]!;
      final isOpen = data['isOpen'] as bool;
      final ot = data['open'] as TimeOfDay?;
      final ct = data['close'] as TimeOfDay?;
      flags.add(isOpen ? 'Open' : 'Close');
      if (!isOpen || provider.timeMode == '24hours') {
        openStrs.add('');
        closeStrs.add('');
      } else {
        openStrs.add(ot != null ? to24h(ot) : '');
        closeStrs.add(ct != null ? to24h(ct) : '');
      }
    }

    final payload = <String, String>{
      "data_o_c": provider.timeMode == '24hours' ? "1" : "0",
      "business_id": provider.businessId!,
      'mon_open_close_twentyfour': flags[0],
      'tue_open_close_twenty': flags[1],
      'wed_open_close_twenty': flags[2],
      'thur_open_close_twenty': flags[3],
      'fri_open_close_twenty': flags[4],
      'sat_open_close_twenty': flags[5],
      'sun_open_close_twenty': flags[6],
      'mon_opentime': openStrs[0],
      'mon_closetime': closeStrs[0],
      'tue_opentime': openStrs[1],
      'tue_closetime': closeStrs[1],
      'web_opentime': openStrs[2], // fixed key
      'wed_closetime': closeStrs[2],
      'thur_opentime': openStrs[3],
      'thur_closetime': closeStrs[3],
      'fri_opentime': openStrs[4],
      'fri_closetime': closeStrs[4],
      'sat_opentime': openStrs[5],
      'sat_closetime': closeStrs[5],
      'sun_opentime': openStrs[6],
      'sun_closetime': closeStrs[6],
    };

    if (_isSubmittingStep) return;
    _isSubmittingStep = true;
    progress.show();
    try {
      final response = await SrankBazaar.addBusinessTime(payload);
      final success = response != null && response.statusCode == 200;
      progress.hide();
      if (success) {
        showCustomSnackBar('Wow!', 'Hours saved successfully!');
        if (mounted) {
          _navigateToMyBusiness();
        }
      } else {
        showCustomSnackBar(
          'Failed',
          'Could not save business hours (${response?.statusCode ?? "No response"})',
          color: Colors.red.shade700,
        );
      }
    } finally {
      _isSubmittingStep = false;
      progress.hide();
    }
  }

  Future<void> _SubmitUploadPhoto(UpdateFlowProvider provider) async {
    if (_isSubmittingStep) return;
    _isSubmittingStep = true;
    try {
      if (provider.selectedImages.isEmpty) {
        provider.nextStep();
        return;
      }
      progress.show();
      final res = await SrankBazaar.addBusinessImageUpload(provider);

      if (res != null && res.statusCode == 200) {
        showCustomSnackBar('Wow!', 'Photos Upload Successfully!');
        if (mounted) {
          _navigateToMyBusiness();
        }
      } else {
        showCustomSnackBar(
          'Failed',
          'Photos upload failed (${res?.statusCode ?? "No response"})',
          color: Colors.red.shade700,
        );
      }
    } finally {
      _isSubmittingStep = false;
      progress.hide(); // 🔥 ONLY HERE
    }
  }

  // ignore: non_constant_identifier_names
  Future<void> _SubmitBusinessService(UpdateFlowProvider provider) async {
    if (_isSubmittingStep) return;
    _isSubmittingStep = true;
    bool hasData = false;
    String snackMessage = "";

    try {
      // ======== CHECK SERVICES ========
      if (provider.selectedServices.isNotEmpty) {
        hasData = true;
        progress.show();
        final serviceResponse = await SrankBazaar.addBusinessServices(provider);
        progress.hide();

        if (serviceResponse?.statusCode == 200) {
          snackMessage = "services_updated".tr;
        } else {
          showCustomSnackBar("oops".tr, "failed_update_services".tr,
              color: Colors.red);
          return; // stop if services fail
        }
      }

      // ======== ADD PRODUCTS (IF ANY) ========
      if (provider.products.isNotEmpty) {
        hasData = true;
        progress.show();
        final productResponse = await SrankBazaar.addBusinessProduct(provider);
        progress.hide();

        if (productResponse != null && productResponse.statusCode == 200) {
          snackMessage = snackMessage.isEmpty
              ? "Products Updated"
              : "Services & Products Updated";
        } else {
          showCustomSnackBar("oops".tr, "Failed to save products",
              color: Colors.red);
          return; // stop if product save fails
        }
      }

      // ======== IF BOTH EMPTY ========
      if (!hasData) {
        snackMessage = "No services or products added";
      }

      provider.selectedServices.clear();
      provider.products.clear();
      await provider.removeBusinessId();

      if (snackMessage.isNotEmpty) {
        showCustomSnackBar("Wow!", snackMessage);
      }
      if (mounted) {
        _navigateToMyBusiness();
      }
    } finally {
      _isSubmittingStep = false;
      progress.hide();
    }
  }

  Widget _buildStepContent(BuildContext context, UpdateFlowProvider provider) {
    switch (provider.step) {
      case 0:
        return _BusinessInfo(context, provider);
      case 1:
        return _BusinessHours(context, provider);
      case 2:
        return _BusinessProfileUpload(context, provider);
      case 3:
        return _BusinessServices(context, provider);
      // case 4:
      //   return _BusinessProduct(context, provider);
      // case 5:
      //   return _buildSummaryStep(provider);
      default:
        return Center(child: Text("Invalid Step"));
    }
  }

  // ---------------------_Seteper Page
  Widget _BusinessInfo(
    BuildContext context,
    UpdateFlowProvider provider,
  ) {
    double textSize = 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SranKText(
              TxtName: 'add_business_name_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.businessNameController,
              hintText: "add_business_name".tr,
              prefixIcon: Icons.business_center_outlined,
              errorText: provider.fieldErrors['businessName'],
            ),

            SranKText(
              TxtName: 'select_business_type_required'.tr,
              Txtsize: textSize,
            ),
            SizedBox(
              height: 2,
            ),
            _buildBusinessTypeDropdown(),
            SizedBox(
              height: 10,
            ),
            SranKText(
              TxtName: 'select_category_required'.tr,
              Txtsize: textSize,
            ),
            SizedBox(
              height: 2,
            ),
            SelectCategoryWidget(
              controller: provider.businessCategoryController,
            ),
            SelectedSubCategory(),
            Visibility(
              visible: provider.fieldErrors['subCategory'] != null,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 6),
                child: SranKText(
                  TxtName: provider.fieldErrors['subCategory'] ?? '',
                  Txtsize: 11,
                  Txtfontweight: FontWeight.normal,
                  textlength: 100,
                  TxtColor: Colors.red,
                ),
              ),
            ),
            SizedBox(
              height: 15,
            ),
            SranKText(
              TxtName: 'person_name_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.personNameController,
              hintText: "person_name".tr,
              prefixIcon: Icons.person_outline,
              errorText: provider.fieldErrors['personName'],
              keyboardType: TextInputType.name,
              autofillHints: const [AutofillHints.name],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SranKText(
                  TxtName: 'business_email_required'.tr,
                  Txtsize: textSize,
                ),
                Row(
                  children: [
                    Expanded(
                      child: FromTextField(
                        controller: provider.businessEmailController,
                        hintText: "business_email".tr,
                        prefixIcon: Icons.email_outlined,
                        errorText: provider.fieldErrors['email'],
                        keyboardType: TextInputType.emailAddress,
                        enabled: provider.emailTextVisible,
                        autofillHints: const [AutofillHints.email],
                      ),
                    ),
                    const SizedBox(width: 8),
                    provider.emailTextVisible
                        ? ElevatedButton.icon(
                            onPressed: () {
                              provider.showEmailVerificationField();
                              otpFocus.requestFocus();
                            },
                            icon: const Icon(Icons.verified_user,
                                size: 18, color: Colors.white),
                            label: Text(
                              'verify'.tr,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          )
                        : Icon(
                            provider.emailVerified
                                ? Icons.verified
                                : Icons.lock_clock,
                            color: provider.emailVerified
                                ? Colors.green
                                : Colors.orange,
                            size: 30,
                          ),
                  ],
                ),
                Consumer<UpdateFlowProvider>(
                  builder: (context, provider, child) {
                    if (!provider.emailVerificationVisible) {
                      return const SizedBox();
                    }

                    return Column(
                      children: [
                        Row(
                          children: [
                            const SizedBox(height: 8),
                            Expanded(
                              child: FromTextField(
                                focusNode: otpFocus,
                                controller: provider.emailOtpController,
                                hintText: "enter_OTP".tr,
                                prefixIcon: Icons.lock_outline,
                                errorText: provider.fieldErrors['otp'],
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(4),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                provider.verifyEmailOtp(
                                  provider.emailOtpController.text.trim(),
                                );
                                print(provider.emailVerified);
                                if (provider.emailVerified) {
                                  phoneFocus.requestFocus();
                                }
                              },
                              icon: const Icon(
                                Icons.verified_user,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: Text(
                                'validate'.tr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "otp_not_received".tr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () {
                                provider.verifyLaterOtp();
                                phoneFocus.requestFocus();
                              },
                              icon: const Icon(Icons.watch_later, size: 16),
                              label: Text(
                                "verify_later".tr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor:
                                    CustomColor.primaryColor.shade700,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                if (!provider.emailVerificationVisible &&
                    provider.fieldErrors['otp'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, bottom: 8.0),
                    child: Text(
                      provider.fieldErrors['otp']!,
                      style:
                          TextStyle(color: Colors.red.shade700, fontSize: 12),
                    ),
                  ),
              ],
            ),
            SranKText(
              TxtName: 'business_phone_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              focusNode: phoneFocus,
              controller: provider.businessPhoneController,
              hintText: "business_phone".tr,
              prefixIcon: Icons.phone_android_outlined,
              errorText: provider.fieldErrors['phone'],
              keyboardType: TextInputType.phone,
              inputFormatters: [
                PhoneNumberFormatter(), // <-- important
              ],
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            Row(
              children: [
                SranKText(
                  TxtName: 'business_whatsapp_required'.tr,
                  Txtsize: textSize,
                  textlength: 100,
                ),
                Checkbox(
                  value: provider.sameAsMobile,
                  onChanged: (value) {
                    provider.toggleSameAsMobile(value!);
                    if (value) {
                      provider.businesswhatAppController.text =
                          provider.businessPhoneController.text;
                    }
                  },
                ),
              ],
            ),

            FromTextField(
              controller: provider.businesswhatAppController,
              hintText: "business_whatsapp".tr,
              prefixIcon: FontAwesomeIcons.whatsapp.data,
              errorText: provider.fieldErrors['whatapp'],
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [
                PhoneNumberFormatter(), // <-- important
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SranKText(
                  TxtName: 'full_address_required'.tr,
                  Txtsize: textSize,
                ),
                SranKText(
                  TxtName: 'address_change_info'.tr,
                  Txtsize: 13,
                  TxtColor: Colors.orange.shade800,
                  textlength: 100,
                ),
              ],
            ),
            // -------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 1.8,
                  child: Column(
                    children: [
                      FromTextField(
                        autofillHints: const [AutofillHints.postalCode],
                        controller: provider.pincodeController,
                        hintText: "pincode".tr,
                        prefixIcon: FontAwesomeIcons.mapPin.data,
                        errorText: provider.fieldErrors['pincode'],
                        keyboardType: TextInputType.number,
                        onChanged: (st) async {
                          if (st.length == 6) {
                            final result =
                                await SrankBazaar.getDistrictState(pinCode: st);
                            if (!mounted ||
                                provider.pincodeController.text != st) {
                              return;
                            }
                            if (result != null) {
                              provider.stateController
                                  .setText('${result['state']}');
                              provider.cityController
                                  .setText('${result['district']}');
                            }
                          }
                        },
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(6),
                          FilteringTextInputFormatter.allow(RegExp(r'.*')),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 65,
                  height: 45,
                  child: useMyLocationButton(onPressed: () {
                    final place =
                        Provider.of<AddressProvider>(context, listen: false)
                            .placemark;
                    if (place == null) {
                      showCustomSnackBar(
                        'Location',
                        'Location is not available yet. Please enter address manually.',
                        color: Colors.orange.shade700,
                      );
                      return;
                    }
                    provider.pincodeController.setText(place.postalCode ?? '');
                    provider.stateController
                        .setText(place.administrativeArea ?? '');
                    provider.cityController.setText(
                        place.subAdministrativeArea ?? place.locality ?? '');
                    final streetParts = [place.street, place.locality]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(', ');
                    provider.roadNameController.setText(streetParts);
                  }),
                )
              ],
            ),
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.stateController,
                            hintText: "state_required".tr,
                            errorText: provider.fieldErrors['state'],
                            autofillHints: const [AutofillHints.addressState],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 25,
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FromTextField(
                            controller: provider.cityController,
                            hintText: "city_required".tr,
                            errorText: provider.fieldErrors['city'],
                            autofillHints: const [AutofillHints.addressCity],
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
            FromTextField(
              controller: provider.houseNoController,
              hintText: "house_Required".tr,
              errorText: provider.fieldErrors['house'],
              autofillHints: const [AutofillHints.fullStreetAddress],
            ),
            FromTextField(
              controller: provider.roadNameController,
              hintText: "road_Required".tr,
              errorText: provider.fieldErrors['road'],
              autofillHints: const [AutofillHints.sublocality],
            ),
            SranKText(
              TxtName: 'established_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              enabled: false,
              controller: provider.estdController,
              hintText: "established".tr,
              prefixIcon: FontAwesomeIcons.hourglassStart.data,
              keyboardType: TextInputType.number,
              inputFormatters: [
                LengthLimitingTextInputFormatter(4),
                FilteringTextInputFormatter.digitsOnly,
              ],
            ).onTap(() {
              showYearPickerDialog(
                context: context,
                controller: provider.estdController,
                endYear: 2026, // only up to year 2026
              );
              tagLineFocus.requestFocus();
            }),
            SranKText(
              TxtName: 'tagline_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              focusNode: tagLineFocus,
              controller: provider.tagLineController,
              hintText: "tagline".tr,
              prefixIcon: FontAwesomeIcons.bullhorn.data,
              maxLines: 2,
            ),
            SranKText(
              TxtName: 'descriptions_required'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.descController,
              hintText: "descriptions".tr,
              prefixIcon: FontAwesomeIcons.fileAlt.data,
              errorText: provider.fieldErrors['description'],
              maxLines: provider.decSize,
            ),
            SranKText(
              TxtName: 'website_optional'.tr,
              Txtsize: textSize,
            ),
            FromTextField(
              controller: provider.webNameController,
              hintText: "website_placeholder".tr,
              prefixIcon: Icons.web,
              errorText: provider.fieldErrors['website'],
              maxLines: 1,
              autofillHints: const [AutofillHints.url],
            ),
            SranKText(
              TxtName: 'payment_mode_required'.tr,
              Txtsize: textSize,
              textlength: 100,
            ),
            SizedBox(
              height: 10,
            ),
            paymentModeGroupedSelector(context),

            Text(
              'upload_logo_optional'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _pickLogo(context, provider),
              child: provider.logoImage == null
                  ? Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: const Icon(Icons.add_a_photo,
                          color: Colors.green, size: 30),
                    )
                  : Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(provider.logoImage!.path),
                            width: 100,
                            height: 100,
                            cacheWidth: 300,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => provider.removeLogo(),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 20),
            Text(
              business == null
                  ? 'Upload Brochure PDF * (Max 10 MB)'
                  : 'upload_brochure_optional'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => _pickBrochure(context, provider),
              child: provider.brochureFile == null
                  ? Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: provider.fieldErrors['brochure'] != null
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          business == null
                              ? 'Select Brochure PDF (Max 10 MB)'
                              : 'select_brochure'.tr,
                          style: TextStyle(
                              color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              provider.brochureFile!.path
                                  .split(RegExp(r'[/\\]'))
                                  .last,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => provider.removeBrochure(),
                          ),
                        ],
                      ),
                    ),
            ),
            if (provider.fieldErrors['brochure'] != null)
              Padding(
                padding: const EdgeInsets.only(left: 12.0, top: 6.0),
                child: Text(
                  provider.fieldErrors['brochure']!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ],
    );
  }

  Widget _BusinessHours(BuildContext context, UpdateFlowProvider provider) {
    final days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday"
    ];

    String formatTime(TimeOfDay? time) {
      if (time == null) return '--:--';
      return time.format(context); // Format time as `HH:mm`
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Text("custom_time".tr),
                selected: provider.timeMode == 'custom',
                selectedColor: Colors.green.shade300,
                onSelected: (_) => provider.setTimeMode('custom'),
                backgroundColor: Colors.green.shade50,
                labelStyle: TextStyle(
                  color: provider.timeMode == 'custom'
                      ? Colors.white
                      : Colors.green,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: Text("24_hours".tr),
                selected: provider.timeMode == '24hours',
                selectedColor: Colors.green.shade300,
                onSelected: (_) => provider.setTimeMode('24hours'),
                backgroundColor: Colors.green.shade50,
                labelStyle: TextStyle(
                  color: provider.timeMode == '24hours'
                      ? Colors.white
                      : Colors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ...days.map((day) {
          final data = provider.businessHours[day]!;
          final isOpen = data["isOpen"] as bool;
          final openingTime = data["open"] as TimeOfDay?;
          final closingTime = data["close"] as TimeOfDay?;

          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day label + switch
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                    Switch(
                      value: isOpen,
                      activeColor: Colors.green,
                      onChanged: (value) =>
                          provider.toggleDayStatus(day, value),
                    ),
                  ],
                ),

                // If open, show either custom pickers or 24-hour indicator
                if (isOpen) ...[
                  const SizedBox(height: 6),
                  if (provider.timeMode == '24hours')
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(
                        'Open 24 Hours',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        // Open time picker
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                _selectTime(context, day, "open", provider),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.green.shade400),
                              ),
                              child: Text(
                                "Open: ${formatTime(openingTime)}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Close time picker
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                _selectTime(context, day, "close", provider),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: Colors.green.shade400),
                              ),
                              child: Text(
                                "Close: ${formatTime(closingTime)}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _BusinessProfileUpload(
      BuildContext context, UpdateFlowProvider provider) {
    final existingImages = businessImg ?? []; // Handle null safely
    final totalImages = existingImages.length + provider.selectedImages.length;
    final canAddMore = totalImages < 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'upload_photos_required'.tr,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        // Existing Images
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: existingImages.map((image) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedImage(
                    imageUrl: image.businessImage,
                    width: 100,
                    height: 100,
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      businessImg!.remove(image);
                      setState(() {});
                    },
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        // Selected Images and Add Button
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ...provider.selectedImages.map((image) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(image.path),
                      width: 100,
                      height: 100,
                      cacheWidth: 300,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => provider.removeImage(image),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              );
            }),

            // Add Image Button
            if (canAddMore)
              GestureDetector(
                onTap: () => _pickImage(context, provider),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: const Icon(Icons.add, color: Colors.green, size: 30),
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _BusinessServices(BuildContext context, UpdateFlowProvider provider) {
    final services = businessServ ?? [];
    final products = businessPro ?? [];

    return Stack(
      children: [
        /// =======================
        /// MAIN CONTENT
        /// =======================
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildServiceHeader(
                buttonText: provider.selectedServices.isEmpty
                    ? 'add_service'.tr
                    : 'add_more_services'.tr,
                onTap: () => _openServiceSheet(context, provider),
              ),

              if (provider.selectedServices.isNotEmpty)
                _buildServiceList(provider),

              const SizedBox(height: 12),

              if (services.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final service = services[index];

                    return Container(
                      decoration: serviceItemDecoration,
                      child: ListTile(
                        leading: const Icon(Icons.work, color: Colors.green),
                        title: Text(
                          service.serviceName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: (service.servicePrice).isNotEmpty
                            ? Text('₹${service.servicePrice}')
                            : Text('no_fee'.tr),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            /// EDIT
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  size: 20, color: Colors.green),
                              onPressed: () {
                                final nameCtrl = TextEditingController(
                                    text: service.serviceName);
                                final feeCtrl = TextEditingController(
                                    text: service.servicePrice);

                                onSheetShowContents(
                                  context,
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'update_service'.tr,
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 16),
                                        SranKText(
                                            TxtName: 'service_name_required'.tr,
                                            Txtsize: 14),
                                        FromTextField(
                                          controller: nameCtrl,
                                          hintText: "service_name".tr,
                                          prefixIcon:
                                              FontAwesomeIcons.briefcase.data,
                                        ),
                                        const SizedBox(height: 14),
                                        SranKText(
                                            TxtName: 'service_fee_optional'.tr,
                                            Txtsize: 14),
                                        FromTextField(
                                          controller: feeCtrl,
                                          hintText: "service_fee".tr,
                                          keyboardType: TextInputType.number,
                                          prefixIcon: FontAwesomeIcons.tag.data,
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: Text('cancel'.tr),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: SrankButton(
                                                  text: 'update'.tr,
                                                  onPressed: () async {
                                                    bool success =
                                                        await SrankBazaar
                                                            .editBusinessService(
                                                      serviceId:
                                                          service.serviceId,
                                                      serviceName:
                                                          nameCtrl.text.trim(),
                                                      servicePrice:
                                                          feeCtrl.text.trim(),
                                                    );

                                                    if (success) {
                                                      // 🔥 LIST UPDATE
                                                      businessServ![index]
                                                              .serviceName =
                                                          nameCtrl.text.trim();
                                                      businessServ![index]
                                                              .servicePrice =
                                                          feeCtrl.text.trim();
                                                      setState(() {
                                                        Get.back(
                                                            result:
                                                                businessServ);
                                                      });
                                                      // 🔥 UPDATED LIST RETURN

                                                      showCustomSnackBar(
                                                        'success'.tr,
                                                        'service_updated_success'
                                                            .tr,
                                                        color: Colors.green,
                                                      );
                                                    }
                                                  }),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            /// DELETE
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  size: 20, color: Colors.red),
                              onPressed: () {
                                UrlHelper.confirmAndRun(
                                  customAsset: 'assets/warning-pop-up.webp',
                                  context: context,
                                  action: () async {
                                    bool success =
                                        await SrankBazaar.deleteService(
                                            service.serviceId);
                                    if (success) {
                                      setState(() {
                                        businessServ!.removeAt(
                                            index); // remove from list
                                      });
                                      showCustomSnackBar(
                                        'success'.tr,
                                        'service_deleted_success'.tr,
                                        color: Colors.green,
                                      );
                                    } else {
                                      showCustomSnackBar(
                                        'error'.tr,
                                        'failed_delete_service'.tr,
                                        color: Colors.red,
                                      );
                                    }
                                  },
                                  title: "delete_service".tr, // Dialog title
                                  message: "delete_service_confirm"
                                      .tr, // Dialog message
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 25),

              /// =======================
              /// PRODUCTS HEADER
              /// =======================
              buildServiceHeader(
                title: 'products'.tr,
                subtitle: 'add_products_info'.tr,
                buttonText: provider.products.isEmpty
                    ? 'add_product'.tr
                    : 'add_more_products'.tr,
                onTap: () => _openProductSheet(context, provider),
              ),

              if (provider.products.isNotEmpty) _buildProductList(provider),

              const SizedBox(height: 12),

              /// =======================
              /// SERVER PRODUCTS
              /// =======================
              if (products.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return Container(
                      decoration: serviceItemDecoration,
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: (product.productImage).startsWith('http')
                              ? Image.network(
                                  product.productImage,
                                  width: 45,
                                  height: 45,
                                  cacheWidth: 135,
                                  cacheHeight: 135,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _imagePlaceholder(),
                                )
                              : Image.file(
                                  File(product.productImage),
                                  width: 45,
                                  height: 45,
                                  cacheWidth: 150,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        title: Text(
                          product.productName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '₹${product.productMrp ?? ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.green, size: 20),
                                onPressed: () {
                                  TextEditingController productName =
                                      TextEditingController(
                                          text: product.productName);
                                  TextEditingController productDesc =
                                      TextEditingController(
                                          text: product.productDesc);
                                  TextEditingController productMrp =
                                      TextEditingController(
                                          text: product.productMrp);
                                  TextEditingController productDiscount =
                                      TextEditingController(
                                          text: product.productDiscount);

                                  File?
                                      selectedImageFile; // user-selected image

                                  onSheetShowContents(
                                    context,
                                    StatefulBuilder(
                                      builder: (context, setModalState) =>
                                          Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: SingleChildScrollView(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'update_product'.tr,
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              const SizedBox(height: 16),
                                              SranKText(
                                                  TxtName:
                                                      'product_name_required'
                                                          .tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productName,
                                                hintText: "product_name".tr,
                                                prefixIcon: FontAwesomeIcons
                                                    .briefcase.data,
                                              ),
                                              SranKText(
                                                  TxtName: 'description'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productDesc,
                                                hintText: "description".tr,
                                                prefixIcon: FontAwesomeIcons
                                                    .alignLeft.data,
                                              ),
                                              SranKText(
                                                  TxtName: 'price'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                controller: productMrp,
                                                hintText: "price".tr,
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                              SranKText(
                                                  TxtName:
                                                      'discount_percent'.tr,
                                                  Txtsize: 14),
                                              FromTextField(
                                                inputFormatters: [
                                                  LengthLimitingTextInputFormatter(
                                                      2),
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                ],
                                                controller: productDiscount,
                                                keyboardType:
                                                    TextInputType.number,
                                                hintText: 'discount'.tr,
                                              ),
                                              SranKText(
                                                  TxtName:
                                                      'product_image_required'
                                                          .tr,
                                                  Txtsize: 14),
                                              const SizedBox(height: 6),
                                              Stack(
                                                children: [
                                                  Container(
                                                    width: 100,
                                                    height: 100,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                          color: Colors.green),
                                                      image: DecorationImage(
                                                        image:
                                                            getImageProviderFromString(
                                                          selectedImageFile
                                                                  ?.path ??
                                                              product
                                                                  .productImage,
                                                        ),
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    child: (selectedImageFile ==
                                                                null &&
                                                            (product
                                                                .productImage
                                                                .isEmpty))
                                                        ? const Icon(
                                                            Icons.add_a_photo,
                                                            color: Colors.green,
                                                            size: 30)
                                                        : null,
                                                  ),
                                                  Positioned(
                                                    top: 0,
                                                    right: 0,
                                                    child: Material(
                                                      color: Colors.transparent,
                                                      child: InkWell(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                        onTap: () async {
                                                          await provider
                                                              .saveDraftSnapshot(
                                                                  context);
                                                          await MediaRecoveryService
                                                              .instance
                                                              .markPendingMediaContext(
                                                            MediaRecoveryContext
                                                                .editBusinessProduct,
                                                            extra: {
                                                              'productId':
                                                                  product
                                                                      .productId,
                                                            },
                                                          );
                                                          try {
                                                            final pickedFile =
                                                                await ImagePicker()
                                                                    .pickImage(
                                                              source:
                                                                  ImageSource
                                                                      .gallery,
                                                              imageQuality: 70,
                                                              maxWidth: 1280,
                                                              maxHeight: 1280,
                                                            );
                                                            if (pickedFile !=
                                                                null) {
                                                              setModalState(() {
                                                                selectedImageFile =
                                                                    File(pickedFile
                                                                        .path);
                                                              });
                                                            }
                                                          } catch (e) {
                                                            debugPrint(
                                                                'Edit product image pick error: $e');
                                                          } finally {
                                                            await MediaRecoveryService
                                                                .instance
                                                                .clearPendingMediaContext();
                                                            await MediaRecoveryService
                                                                .instance
                                                                .discardNativePickerCache();
                                                          }
                                                        },
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(6),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.white,
                                                            shape:
                                                                BoxShape.circle,
                                                            border: Border.all(
                                                                color: Colors
                                                                    .green),
                                                          ),
                                                          child: const Icon(
                                                              Icons.edit,
                                                              size: 18,
                                                              color:
                                                                  Colors.green),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: OutlinedButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context),
                                                      child: Text('cancel'.tr),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: SrankButton(
                                                      text: 'update'.tr,
                                                      onPressed: () async {
                                                        // 🔹 First call API
                                                        bool success =
                                                            await SrankBazaar
                                                                .editBusinessProduct(
                                                          productId:
                                                              product.productId,
                                                          productName:
                                                              productName.text
                                                                  .trim(),
                                                          productDesc:
                                                              productDesc.text
                                                                  .trim(),
                                                          productMrp:
                                                              double.tryParse(
                                                                      productMrp
                                                                          .text
                                                                          .trim()) ??
                                                                  0,
                                                          productDiscount:
                                                              double.tryParse(
                                                                      productDiscount
                                                                          .text
                                                                          .trim()) ??
                                                                  0,
                                                          productDprice: ((double.tryParse(
                                                                      productMrp
                                                                          .text
                                                                          .trim()) ??
                                                                  0) *
                                                              (1 -
                                                                  ((double.tryParse(productDiscount
                                                                              .text
                                                                              .trim()) ??
                                                                          0) /
                                                                      100))),
                                                          productQuantity:
                                                              int.parse(product
                                                                  .productQuantity
                                                                  .trim()),
                                                          productImage:
                                                              selectedImageFile,
                                                          imageUpdate:
                                                              selectedImageFile !=
                                                                      null
                                                                  ? 1
                                                                  : 0,
                                                        );

                                                        // 🔹 Update local only if API succeeds
                                                        if (success) {
                                                          businessPro![index]
                                                                  .productName =
                                                              productName.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productDesc =
                                                              productDesc.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productMrp =
                                                              productMrp.text
                                                                  .trim();
                                                          businessPro![index]
                                                                  .productDiscount =
                                                              productDiscount
                                                                  .text
                                                                  .trim();
                                                          if (selectedImageFile !=
                                                              null) {
                                                            businessPro![index]
                                                                    .productImage =
                                                                selectedImageFile!
                                                                    .path;
                                                          }

                                                          setState(() {
                                                            Get.back(
                                                                result:
                                                                    businessPro);
                                                          });

                                                          showCustomSnackBar(
                                                              'success'.tr,
                                                              'product_updated_success'
                                                                  .tr,
                                                              color:
                                                                  Colors.green);
                                                        } else {
                                                          showCustomSnackBar(
                                                              'error'.tr,
                                                              'Failed to update product'
                                                                  .tr,
                                                              color:
                                                                  Colors.red);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red, size: 20),
                              onPressed: () {
                                UrlHelper.confirmAndRun(
                                  customAsset: 'assets/warning-pop-up.webp',
                                  context: context,
                                  action: () async {
                                    bool success =
                                        await SrankBazaar.deleteProduct(
                                            product.productId);
                                    if (success) {
                                      setState(() {
                                        businessPro!.removeAt(
                                            index); // remove from list
                                      });
                                      showCustomSnackBar(
                                        'success'.tr,
                                        'product_deleted_success'.tr,
                                        color: Colors.green,
                                      );
                                    } else {
                                      showCustomSnackBar(
                                        'error'.tr,
                                        'failed_delete_product'.tr,
                                        color: Colors.red,
                                      );
                                    }
                                  },
                                  title: "delete_product".tr, // Dialog title
                                  message: "delete_product_confirm"
                                      .tr, // Dialog message
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 45,
      height: 45,
      color: Colors.grey.shade200,
      child: const Icon(Icons.image, color: Colors.grey),
    );
  }

  void _openServiceSheet(BuildContext context, UpdateFlowProvider provider) {
    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Text(
              'add_service'.tr,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            /// Service Name
            SranKText(TxtName: 'service_name_required'.tr, Txtsize: 14),
            FromTextField(
              controller: provider.businessServicesController,
              hintText: "service_name".tr,
              prefixIcon: FontAwesomeIcons.briefcase.data,
            ),

            const SizedBox(height: 14),

            /// Service Fee
            SranKText(TxtName: 'service_fee_optional'.tr, Txtsize: 14),
            FromTextField(
              controller: provider.businessFeeController,
              hintText: "service_fee".tr,
              prefixIcon: FontAwesomeIcons.tag.data,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 24),

            /// Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('cancel'.tr),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SrankButton(
                    text: 'add'.tr,
                    onPressed: () {
                      final name =
                          provider.businessServicesController.text.trim();
                      final fee = provider.businessFeeController.text.trim();

                      if (name.isEmpty) {
                        showCustomSnackBar(
                          'ohh_no'.tr,
                          'service_name_required_error'.tr,
                          color: Colors.red,
                        );
                        return;
                      }

                      provider.addService(
                        serviceName: name,
                        serviceFee: fee,
                      );

                      provider.businessServicesController.clear();
                      provider.businessFeeController.clear();

                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _openProductSheet(BuildContext context, UpdateFlowProvider provider) {
    onSheetShowContents(
      context,
      Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'add_product'.tr,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SranKText(TxtName: 'product_name_required'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductNameController,
                hintText: "product_name".tr,
                prefixIcon: FontAwesomeIcons.briefcase.data,
              ),
              SranKText(TxtName: 'description'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductDescController,
                hintText: "description".tr,
                prefixIcon: FontAwesomeIcons.alignLeft.data,
              ),
              SranKText(TxtName: 'price'.tr, Txtsize: 14),
              FromTextField(
                controller: provider.businessProductFeeController,
                hintText: "price".tr,
                keyboardType: TextInputType.number,
              ),
              SranKText(TxtName: 'discount_percent'.tr, Txtsize: 14),
              FromTextField(
                inputFormatters: [
                  LengthLimitingTextInputFormatter(2),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                controller: provider.businessProductDiscountController,
                keyboardType: TextInputType.number,
                hintText: 'discount'.tr,
              ),
              SranKText(TxtName: 'product_image_required'.tr, Txtsize: 14),
              Consumer<UpdateFlowProvider>(
                builder: (context, provider, _) {
                  return GestureDetector(
                    onTap: () async =>
                        await _pickProductImage(context, provider),
                    child: provider.productImage == null
                        ? Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green),
                            ),
                            child: const Icon(Icons.add_a_photo,
                                color: Colors.green, size: 30),
                          )
                        : Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(provider.productImage!.path),
                                  width: 100,
                                  height: 100,
                                  cacheWidth: 300,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: provider.removesetProductImage,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close,
                                        color: Colors.white, size: 20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('cancel'.tr),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SrankButton(
                      text: 'add'.tr,
                      onPressed: () {
                        if (provider.businessProductNameController.text
                                .trim()
                                .isEmpty ||
                            provider.productImage == null) {
                          showCustomSnackBar(
                            'oh_no'.tr,
                            'productNameImageRequired'.tr,
                            color: Colors.red,
                          );
                          return;
                        }

                        provider.addProduct(
                          productName:
                              provider.businessProductNameController.text,
                          productDescription:
                              provider.businessProductDescController.text,
                          productPrice:
                              provider.businessProductFeeController.text,
                          productDiscount:
                              provider.businessProductDiscountController.text,
                          productImagePath: provider.productImage!.path,
                        );

                        provider.removesetProductImage();
                        provider.businessProductNameController.clear();
                        provider.businessProductDescController.clear();
                        provider.businessProductFeeController.clear();
                        provider.businessProductDiscountController.clear();

                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickProductImage(
      BuildContext context, UpdateFlowProvider provider) async {
    await provider.saveDraftSnapshot(context);
    await MediaRecoveryService.instance
        .markPendingMediaContext(MediaRecoveryContext.addBusinessProduct);
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1280,
        maxHeight: 1280,
      );

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await _cropImageWithConfig(
          pickedFile.path,
          title: 'cropLogo'.tr,
          maxWidth: 1080,
          maxHeight: 1080,
          compressQuality: 80,
        );

        if (croppedFile != null) {
          provider.setProductImage(
              XFile(croppedFile.path)); // Pass cropped image to provider
          await provider.saveDraftSnapshot(context);
        }
      }
    } catch (e) {
      debugPrint('Error picking product image: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('imagePickCropFailed'.tr)),
        );
      }
    } finally {
      await MediaRecoveryService.instance.clearPendingMediaContext();
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  Widget _buildServiceList(UpdateFlowProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.selectedServices.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final service = provider.selectedServices[index];
        return Container(
          decoration: serviceItemDecoration,
          child: ListTile(
            leading: const Icon(Icons.work, color: Colors.green),
            title: Text(service['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: service['fee']?.isNotEmpty == true
                ? Text('₹${service['fee']}')
                : Text('no_fee'.tr),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => provider.removeService(service['name'] ?? ''),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductList(UpdateFlowProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final product = provider.products[index];
        return Container(
          decoration: serviceItemDecoration,
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(product['image']),
                width: 45,
                height: 45,
                cacheWidth: 150,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(product['name'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '₹${product['price']}  •  ${product['discount']}% off',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => provider.removeProduct(index),
            ),
          ),
        );
      },
    );
  }

  Widget paymentModeGroupedSelector(BuildContext context) {
    final provider = Provider.of<PaymentModeProvider>(context);

    Widget buildGroup(String title, List<String> items,
        {bool showSelectAll = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold)),
              if (showSelectAll)
                TextButton(
                  onPressed: () => provider.toggleGroup(items),
                  child: Text(
                    provider.isGroupSelected(items)
                        ? "unselectAll".tr
                        : "selectAll".tr,
                    style:
                        TextStyle(color: Colors.green.shade500, fontSize: 11),
                  ),
                ),
            ],
          ),
          ...items.map((mode) {
            final isSelected = provider.isSelected(mode);
            return ListTile(
              title: Text(mode, style: const TextStyle(fontSize: 12)),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : Icon(Icons.circle_outlined),
              onTap: () => provider.toggleMode(mode),
            );
          }),
          const CustomDivider(),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildGroup("💵Cash", provider.cash),
          Row(
            children: [
              SizedBox(
                width: 140,
                child: buildGroup("🏦UPI", provider.upi, showSelectAll: true),
              ),
              const SizedBox(width: 15),
              SizedBox(
                width: 160,
                child: buildGroup("💳Online", provider.online,
                    showSelectAll: true),
              ),
            ],
          ),

          // ← Add this error message
          if (provider.selectedModes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 4),
              child: Text(
                'selectPaymentMode'.tr,
                style: TextStyle(color: Colors.red.shade700, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  Widget useMyLocationButton({required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blueAccent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.symmetric(horizontal: 4),
      ),
      icon: Icon(Icons.my_location, size: 18),
      label: Text(
        "useLocation".tr,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildBusinessTypeDropdown() {
    return Consumer<AddBusinessCategory>(
      builder: (context, categoryProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              ignoring: categoryProvider
                  .isLockedToServiceProvider, // 👈 Disable interaction if locked
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.transparent,
                  ),
                ),
                height: 50,
                width: double.infinity,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    border: InputBorder.none,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: categoryProvider.businessType,
                      isExpanded: true,
                      isDense: true,
                      items: categoryProvider.businessTypeList.map((item) {
                        return DropdownMenuItem<String>(
                          value: item['value'],
                          child: Text(item['title']!),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          categoryProvider.setBusinessType(newValue);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (categoryProvider.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 4),
                child: Text(
                  categoryProvider.errorText!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _selectTime(BuildContext context, String day, String type,
      UpdateFlowProvider provider) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: Colors.green,
            colorScheme: ColorScheme.light(primary: Colors.green),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.updateBusinessHour(day, type, picked);
    }
  }

  Future<CroppedFile?> _cropImageWithConfig(
    String sourcePath, {
    required String title,
    int maxWidth = 1080,
    int maxHeight = 1080,
    int compressQuality = 80,
  }) async {
    return await ImageCropper().cropImage(
      sourcePath: sourcePath,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      compressQuality: compressQuality,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: Colors.green,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: Colors.green,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: title,
          aspectRatioLockEnabled: false,
        ),
      ],
    );
  }

  Future<void> _applyRecoveredMedia(
    BuildContext context,
    UpdateFlowProvider provider, {
    required String contextTag,
    required List<String> paths,
    required bool isFromCropper,
  }) async {
    if (paths.isEmpty) return;
    final firstPath = paths.first;
    if (!File(firstPath).existsSync()) return;

    try {
      if (contextTag == MediaRecoveryContext.addBusinessLogo) {
        final finalPath = isFromCropper
            ? firstPath
            : (await _cropImageWithConfig(
                  firstPath,
                  title: 'cropLogo'.tr,
                  maxWidth: 1024,
                  maxHeight: 1024,
                  compressQuality: 85,
                ))
                    ?.path ??
                firstPath;
        provider.setLogo(XFile(finalPath));
        if (mounted) {
          await provider.saveDraftSnapshot(context);
        }
      } else if (contextTag == MediaRecoveryContext.addBusinessGallery) {
        for (final path in paths) {
          final totalImages =
              (businessImg?.length ?? 0) + provider.selectedImages.length;
          if (totalImages >= 5) break;
          if (!File(path).existsSync()) continue;
          final finalPath = isFromCropper
              ? path
              : (await _cropImageWithConfig(
                    path,
                    title: 'cropImage'.tr,
                    maxWidth: 1080,
                    maxHeight: 1080,
                    compressQuality: 80,
                  ))
                      ?.path ??
                  path;
          provider.addImage(XFile(finalPath));
        }
        if (mounted) {
          await provider.saveDraftSnapshot(context);
        }
      } else if (contextTag == MediaRecoveryContext.addBusinessProduct) {
        final finalPath = isFromCropper
            ? firstPath
            : (await _cropImageWithConfig(
                  firstPath,
                  title: 'cropLogo'.tr,
                  maxWidth: 1080,
                  maxHeight: 1080,
                  compressQuality: 80,
                ))
                    ?.path ??
                firstPath;
        provider.setProductImage(XFile(finalPath));
        if (mounted) {
          await provider.saveDraftSnapshot(context);
          _openProductSheet(context, provider);
        }
      }
      if (mounted) {
        showCustomSnackBar(
          'Recovered',
          'Your selected image has been restored.',
          color: Colors.green.shade700,
        );
      }
    } catch (e) {
      debugPrint('_applyRecoveredMedia error: $e');
    } finally {
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  Future<void> _pickImage(
      BuildContext context, UpdateFlowProvider provider) async {
    final ImagePicker picker = ImagePicker();
    await provider.saveDraftSnapshot(context);
    await MediaRecoveryService.instance
        .markPendingMediaContext(MediaRecoveryContext.addBusinessGallery);

    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1280,
        maxHeight: 1280,
      );

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await _cropImageWithConfig(
          pickedFile.path,
          title: 'cropImage'.tr,
          maxWidth: 1080,
          maxHeight: 1080,
          compressQuality: 80,
        );

        if (croppedFile != null) {
          provider.addImage(
              XFile(croppedFile.path)); // Add cropped image to your provider
          await provider.saveDraftSnapshot(context);
        }
      }
    } catch (e) {
      debugPrint("Image pick/crop error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('imagePickCropFailed'.tr)),
        );
      }
    } finally {
      await MediaRecoveryService.instance.clearPendingMediaContext();
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  Future<void> _pickLogo(
      BuildContext context, UpdateFlowProvider provider) async {
    await provider.saveDraftSnapshot(context);
    await MediaRecoveryService.instance
        .markPendingMediaContext(MediaRecoveryContext.addBusinessLogo);
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        final CroppedFile? croppedFile = await _cropImageWithConfig(
          pickedFile.path,
          title: 'cropLogo'.tr,
          maxWidth: 1024,
          maxHeight: 1024,
          compressQuality: 85,
        );

        if (croppedFile != null) {
          provider.setLogo(XFile(croppedFile.path));
          await provider.saveDraftSnapshot(context);
        }
      }
    } catch (e) {
      debugPrint('Error picking logo: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('logoPickCropFailed'.tr)),
        );
      }
    } finally {
      await MediaRecoveryService.instance.clearPendingMediaContext();
      await MediaRecoveryService.instance.discardNativeCropperCache();
      await MediaRecoveryService.instance.discardNativePickerCache();
    }
  }

  Future<void> _pickBrochure(
      BuildContext context, UpdateFlowProvider provider) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );

      if (result != null &&
          result.files.isNotEmpty &&
          result.files.single.path != null) {
        final String path = result.files.single.path!;
        if (!path.toLowerCase().endsWith('.pdf')) {
          showCustomSnackBar(
            'Invalid File',
            'Only PDF files are allowed for brochure.',
            color: Colors.red.shade700,
          );
          return;
        }
        final int sizeBytes = await File(path).length();
        if (sizeBytes > 10 * 1024 * 1024) {
          showCustomSnackBar(
            'File Too Large',
            'Brochure PDF must be 10 MB or less.',
            color: Colors.red.shade700,
          );
          return;
        }
        final pickedFile = XFile(path);
        provider.setBrochure(pickedFile);
        provider.clearFieldError('brochure');
      }
    } catch (e) {
      debugPrint('Error picking brochure: $e');
    }
  }
}
