import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../Adset/AdsetProvider/AdsetProviderHome.dart';
import '../Database/DBHelper.dart';
import '../RenderWidget/CustomRender.dart';
import '../Route/RoutesNames.dart';
import '../Screens/AccountSetting/BackEnd/AccountProvider.dart';
import '../Screens/BusinessHome/Addbusiness/business_success_dialog.dart';
import '../SrankBazaar.dart';
import '../StateManagement/UpdateFlowChartProvider.dart';
import '../UserRepository.dart';

class PaymentRecoveryService {
  PaymentRecoveryService._();
  static final PaymentRecoveryService instance = PaymentRecoveryService._();

  static const String typeBusinessListing = 'business_listing';
  static const String typeAdset = 'adset';

  static const String statusPending = 'pending';
  static const String statusVerifying = 'verifying';
  static const String statusPendingVerification = 'pending_verification';
  static const String statusPaid = 'paid';
  static const String statusFailed = 'failed';
  static const String statusCancelled = 'cancelled';
  static const String statusDismissed = 'dismissed';

  bool _isCheckoutUiActive = false;
  bool _isReconciling = false;
  final Set<String> _inFlightKeys = <String>{};
  final Set<String> _promptedKeysThisSession = <String>{};

  bool get isCheckoutUiActive => _isCheckoutUiActive;

  void setCheckoutUiActive(bool active) {
    _isCheckoutUiActive = active;
  }

  static String businessKey(String orderId) => '$typeBusinessListing:$orderId';
  static String adsetKey(String adsetId) => '$typeAdset:$adsetId';

  Future<Map<String, dynamic>?> getLatestBusinessPaymentByDraft(
    String draftToken,
  ) async {
    return DBHelper.getInstance.getLatestPendingPaymentByDraftToken(draftToken);
  }

  Future<Map<String, dynamic>?> getBusinessPaymentByOrderId(
    String orderId,
  ) async {
    if (orderId.isEmpty) return null;
    return DBHelper.getInstance.getPendingPaymentByKey(businessKey(orderId));
  }

  Future<Map<String, String>?> getSavedBusinessCredentials(String orderId) async {
    if (orderId.isEmpty) return null;
    final row = await DBHelper.getInstance.getPendingPaymentByKey(
      businessKey(orderId),
    );
    if (row == null) return null;
    final paymentId = row['payment_id']?.toString() ?? '';
    final signature = row['signature']?.toString() ?? '';
    if (paymentId.isEmpty) return null;
    return <String, String>{
      'orderId': row['order_id']?.toString() ?? orderId,
      'paymentId': paymentId,
      'signature': signature,
      'status': row['status']?.toString() ?? '',
    };
  }

  Future<void> recordPendingBusinessPayment({
    required String orderId,
    required String draftToken,
    String? businessId,
    required String userId,
    required String payerName,
    required int amount,
    required String currency,
    required String razorpayKey,
  }) async {
    final now = DateTime.now().toIso8601String();
    await DBHelper.getInstance.upsertPendingPayment({
      'local_key': businessKey(orderId),
      'payment_type': typeBusinessListing,
      'order_id': orderId,
      'draft_token': draftToken,
      'business_id': businessId ?? '',
      'adset_id': '',
      'user_id': userId,
      'payer_name': payerName,
      'amount': amount.toString(),
      'currency': currency,
      'razorpay_key': razorpayKey,
      'payment_id': '',
      'signature': '',
      'status': statusPending,
      'failure_reason': '',
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> recordPendingAdsetPayment({
    required String adsetId,
    required String userId,
    required String payerName,
    required String amount,
    String? orderId,
    String? razorpayKey,
  }) async {
    final now = DateTime.now().toIso8601String();
    await DBHelper.getInstance.upsertPendingPayment({
      'local_key': adsetKey(adsetId),
      'payment_type': typeAdset,
      'order_id': orderId ?? '',
      'draft_token': '',
      'business_id': '',
      'adset_id': adsetId,
      'user_id': userId,
      'payer_name': payerName,
      'amount': amount,
      'currency': 'INR',
      'razorpay_key': razorpayKey ?? '',
      'payment_id': '',
      'signature': '',
      'status': statusPending,
      'failure_reason': '',
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> markPaymentCredentialsReceived(
    String localKey, {
    required String paymentId,
    String? orderId,
    String? signature,
  }) async {
    await DBHelper.getInstance.updatePendingPaymentStatus(
      localKey,
      status: statusVerifying,
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
    );
  }

  Future<void> markPaymentOutcome(
    String localKey, {
    required String status,
    String? failureReason,
  }) async {
    await DBHelper.getInstance.updatePendingPaymentStatus(
      localKey,
      status: status,
      failureReason: failureReason,
    );
  }

  /// Verifies a business listing payment against the backend with duplicate
  /// execution protection and persisted state cleanup on confirmation.
  Future<BusinessPaymentVerifyResponse?> verifyAndCompleteBusinessPayment({
    required String localKey,
    required String orderId,
    required String paymentId,
    required String signature,
    String? overrideToken,
    UserProvider? userProvider,
    UpdateFlowProvider? flowProvider,
  }) async {
    if (orderId.trim().isEmpty ||
        paymentId.trim().isEmpty ||
        signature.trim().isEmpty) {
      return const BusinessPaymentVerifyResponse(
        success: false,
        statusCode: 400,
        message: 'Missing Razorpay verification credentials.',
      );
    }
    if (_inFlightKeys.contains(localKey)) {
      return null;
    }

    final existing = await DBHelper.getInstance.getPendingPaymentByKey(localKey);
    if (existing != null && existing['status'] == statusPaid) {
      return BusinessPaymentVerifyResponse(
        success: true,
        statusCode: 200,
        message: 'Payment already verified.',
        businessId: existing['business_id']?.toString(),
      );
    }

    _inFlightKeys.add(localKey);
    try {
      await markPaymentCredentialsReceived(
        localKey,
        paymentId: paymentId,
        orderId: orderId,
        signature: signature,
      );

      final verifyRes = await SrankBazaar.verifyBusinessListingPayment(
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        razorpaySignature: signature,
        overrideToken: overrideToken,
      );

      if (verifyRes.success) {
        await DBHelper.getInstance.updatePendingPaymentStatus(
          localKey,
          status: statusPaid,
        );
        await UserRepository.setPendingBusinessSuccessOrder(orderId);
        await UserRepository.clearBusinessIdAdd();
        await UserRepository.clearPendingDraftToken();
        await UserRepository.clearPendingBusinessDraftJson();
        if (flowProvider != null) {
          await flowProvider.removeBusinessId();
          flowProvider.clearDraftToken();
        }
        await userProvider?.fetchBusinessList(forceRefresh: true);
      } else if (verifyRes.statusCode == 422) {
        await DBHelper.getInstance.updatePendingPaymentStatus(
          localKey,
          status: statusPendingVerification,
          failureReason: verifyRes.message ?? 'Verification pending (422)',
        );
      } else if (verifyRes.statusCode == 401 ||
          verifyRes.statusCode == 0 ||
          verifyRes.statusCode >= 500) {
        // Keep verifying status with saved payment_id + signature so network
        // return or re-login can retry verification without paying again.
        await DBHelper.getInstance.updatePendingPaymentStatus(
          localKey,
          status: statusVerifying,
          failureReason: verifyRes.message ??
              'Verification retry needed (${verifyRes.statusCode})',
        );
      } else {
        await DBHelper.getInstance.updatePendingPaymentStatus(
          localKey,
          status: statusPendingVerification,
          failureReason: verifyRes.message ??
              'Verification failed (${verifyRes.statusCode})',
        );
      }

      return verifyRes;
    } finally {
      _inFlightKeys.remove(localKey);
    }
  }

  /// Saves an Adset payment to the backend with duplicate protection.
  Future<bool> saveAndCompleteAdsetPayment({
    required String localKey,
    required String adsetId,
    required String userId,
    required String name,
    required String amount,
    required String paymentId,
    required String razorpayId,
    Adsetproviderhome? adsetProvider,
  }) async {
    if (_inFlightKeys.contains(localKey)) {
      return false;
    }

    final existing = await DBHelper.getInstance.getPendingPaymentByKey(localKey);
    if (existing != null && existing['status'] == statusPaid) {
      return true;
    }

    _inFlightKeys.add(localKey);
    try {
      final safeOrderId = razorpayId.isNotEmpty ? razorpayId : paymentId;
      await markPaymentCredentialsReceived(
        localKey,
        paymentId: paymentId,
        orderId: safeOrderId,
      );

      final saved = await SrankBazaar.savePayment(
        adsetId: adsetId,
        userId: userId,
        name: name,
        amount: amount,
        paymentId: paymentId,
        razorpayId: safeOrderId,
        sendConfirmationEmail: (pId, oId) =>
            SrankBazaar.sendConfirmationEmail(pId, oId),
      );

      if (saved) {
        await DBHelper.getInstance.updatePendingPaymentStatus(
          localKey,
          status: statusPaid,
        );
        await adsetProvider?.adsetHistory();
        return true;
      }

      await DBHelper.getInstance.updatePendingPaymentStatus(
        localKey,
        status: statusPendingVerification,
        failureReason: 'Backend save_payment.php did not return 200',
      );
      return false;
    } finally {
      _inFlightKeys.remove(localKey);
    }
  }

  /// Checks Razorpay's native pendingReply and reconciles any persisted pending
  /// payments on cold start or app resume when no checkout UI is active.
  Future<void> reconcilePendingPayments(
    BuildContext context, {
    bool isColdStart = false,
  }) async {
    if (_isCheckoutUiActive || _isReconciling) return;
    if (UserRepository.getSUID() == null || SrankBazaar.accessToken == null) {
      return;
    }

    _isReconciling = true;
    try {
      final pendingSuccessOrder =
          UserRepository.getPendingBusinessSuccessOrder();
      if (pendingSuccessOrder != null &&
          pendingSuccessOrder.isNotEmpty &&
          context.mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.fetchBusinessList(forceRefresh: true);
        if (context.mounted) {
          await showBusinessStep1CompleteDialog(
            context,
            orderId: pendingSuccessOrder,
          );
        }
      }

      var activeRows = await DBHelper.getInstance.getActivePendingPayments();
      if (activeRows.isEmpty || !context.mounted) return;

      bool handledNative = await _tryConsumeNativeResync(context, activeRows);
      if (!handledNative && context.mounted) {
        // Native onActivityResult / pendingReply can occasionally land slightly
        // after AppLifecycleState.resumed when CheckoutActivity closes.
        for (final delayMs in const <int>[300, 700]) {
          await Future<void>.delayed(Duration(milliseconds: delayMs));
          if (!context.mounted || _isCheckoutUiActive) return;
          handledNative = await _tryConsumeNativeResync(context, activeRows);
          if (handledNative) break;
        }
      }

      if (!context.mounted) return;
      activeRows = await DBHelper.getInstance.getActivePendingPayments();
      if (activeRows.isEmpty) return;

      for (final row in activeRows) {
        if (!context.mounted) return;
        final type = row['payment_type']?.toString() ?? '';
        if (type == typeBusinessListing) {
          await _reconcileBusinessRow(context, row, isColdStart: isColdStart);
        } else if (type == typeAdset) {
          await _reconcileAdsetRow(context, row, isColdStart: isColdStart);
        }
      }
    } catch (e) {
      debugPrint('PaymentRecoveryService.reconcilePendingPayments error: $e');
    } finally {
      _isReconciling = false;
    }
  }

  Future<bool> _tryConsumeNativeResync(
    BuildContext context,
    List<Map<String, dynamic>> activeRows,
  ) async {
    try {
      await UserRepository.reloadPrefs();
      const channel = MethodChannel('razorpay_flutter');
      dynamic pending = await channel.invokeMethod<dynamic>('resync');

      if (pending is! Map) {
        final rawNative = UserRepository.getPendingRazorpayNativeReply();
        if (rawNative != null && rawNative.isNotEmpty) {
          pending = _decodePersistedNativeReply(rawNative);
        }
      }

      if (pending is! Map) return false;

      final int? type = pending['type'] as int?;
      final Map<dynamic, dynamic> data =
          (pending['data'] as Map<dynamic, dynamic>?) ?? <dynamic, dynamic>{};

      if (type == 0) {
        final res = PaymentSuccessResponse.fromMap(data);
        final paymentId = res.paymentId ?? '';
        final orderId = res.orderId ?? '';
        final signature = res.signature ?? '';
        if (paymentId.isEmpty) return false;

        final matched = _matchRowForNativeReply(activeRows, orderId);
        if (matched == null) return false;

        final localKey = matched['local_key'].toString();
        final paymentType = matched['payment_type']?.toString() ?? '';

        await UserRepository.clearPendingRazorpayNativeReply();

        if (paymentType == typeBusinessListing && context.mounted) {
          final userProvider =
              Provider.of<UserProvider>(context, listen: false);
          final flowProvider =
              Provider.of<UpdateFlowProvider>(context, listen: false);
          final effectiveOrderId = orderId.isNotEmpty
              ? orderId
              : (matched['order_id']?.toString() ?? '');
          final verifyRes = await verifyAndCompleteBusinessPayment(
            localKey: localKey,
            orderId: effectiveOrderId,
            paymentId: paymentId,
            signature: signature,
            userProvider: userProvider,
            flowProvider: flowProvider,
          );
          if (verifyRes != null && verifyRes.success && context.mounted) {
            await showBusinessStep1CompleteDialog(
              context,
              orderId: effectiveOrderId,
            );
          } else if (verifyRes != null &&
              (verifyRes.statusCode == 0 ||
                  verifyRes.statusCode >= 500 ||
                  verifyRes.statusCode == 422) &&
              context.mounted &&
              !_promptedKeysThisSession.contains(localKey)) {
            _promptedKeysThisSession.add(localKey);
            await _showVerifyRetryDialog(
              context,
              localKey: localKey,
              orderId: effectiveOrderId,
              paymentId: paymentId,
              signature: signature,
              userProvider: userProvider,
              flowProvider: flowProvider,
            );
          }
          return true;
        } else if (paymentType == typeAdset && context.mounted) {
          final adsetProvider =
              Provider.of<Adsetproviderhome>(context, listen: false);
          final saved = await saveAndCompleteAdsetPayment(
            localKey: localKey,
            adsetId: matched['adset_id']?.toString() ?? '',
            userId: matched['user_id']?.toString() ?? '',
            name: matched['payer_name']?.toString() ?? '',
            amount: matched['amount']?.toString() ?? '0',
            paymentId: paymentId,
            razorpayId: orderId.isNotEmpty
                ? orderId
                : (matched['order_id']?.toString() ?? ''),
            adsetProvider: adsetProvider,
          );
          if (saved && context.mounted) {
            showCustomSnackBar(
              'Payment Confirmed',
              'Your Adset payment has been saved.',
              color: Colors.green.shade700,
            );
          }
          return true;
        }
      } else if (type == 1) {
        final failure = PaymentFailureResponse.fromMap(data);
        final matched = _matchRowForNativeReply(activeRows, '');
        if (matched == null) return false;
        await UserRepository.clearPendingRazorpayNativeReply();
        final localKey = matched['local_key'].toString();
        final status = failure.code == Razorpay.PAYMENT_CANCELLED
            ? statusCancelled
            : statusFailed;
        await markPaymentOutcome(
          localKey,
          status: status,
          failureReason: failure.message ?? 'Payment failed (${failure.code})',
        );
        if (matched['payment_type'] == typeBusinessListing) {
          final orderId = matched['order_id']?.toString() ?? '';
          if (orderId.isNotEmpty) {
            unawaited(
              SrankBazaar.recordBusinessPaymentFailure(
                orderId: orderId,
                failureReason:
                    failure.message ?? 'Payment failed (${failure.code})',
              ),
            );
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('PaymentRecoveryService._tryConsumeNativeResync: $e');
      return false;
    }
  }

  Map<String, dynamic>? _decodePersistedNativeReply(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      final isSuccess = decoded['isSuccess'] == true;
      final resultCode = decoded['resultCode'] as int? ?? 0;
      if (isSuccess && resultCode == 1) {
        final paymentId = decoded['razorpay_payment_id']?.toString() ?? '';
        final orderId = decoded['razorpay_order_id']?.toString() ?? '';
        final signature = decoded['razorpay_signature']?.toString() ?? '';
        if (paymentId.isEmpty) return null;
        return <String, dynamic>{
          'type': 0,
          'data': <String, dynamic>{
            'razorpay_payment_id': paymentId,
            'razorpay_order_id': orderId,
            'razorpay_signature': signature,
          },
        };
      }
      final errDesc = decoded['errorDescription']?.toString() ?? '';
      return <String, dynamic>{
        'type': 1,
        'data': <String, dynamic>{
          'code': resultCode == 0 ? Razorpay.PAYMENT_CANCELLED : Razorpay.UNKNOWN_ERROR,
          'message': errDesc.isNotEmpty
              ? errDesc
              : 'Payment cancelled or failed ($resultCode)',
        },
      };
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? _matchRowForNativeReply(
    List<Map<String, dynamic>> activeRows,
    String orderId,
  ) {
    if (activeRows.isEmpty) return null;
    if (orderId.isNotEmpty) {
      for (final row in activeRows) {
        if (row['order_id']?.toString() == orderId) {
          return row;
        }
      }
    }
    return activeRows.first;
  }

  Future<void> _reconcileBusinessRow(
    BuildContext context,
    Map<String, dynamic> row, {
    required bool isColdStart,
  }) async {
    final localKey = row['local_key']?.toString() ?? '';
    final orderId = row['order_id']?.toString() ?? '';
    final paymentId = row['payment_id']?.toString() ?? '';
    final signature = row['signature']?.toString() ?? '';

    if (localKey.isEmpty || orderId.isEmpty) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final flowProvider =
        Provider.of<UpdateFlowProvider>(context, listen: false);

    // If Razorpay already gave us paymentId & signature before app died,
    // complete backend verification automatically.
    if (paymentId.isNotEmpty && signature.isNotEmpty) {
      final res = await verifyAndCompleteBusinessPayment(
        localKey: localKey,
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
        userProvider: userProvider,
        flowProvider: flowProvider,
      );
      if (res != null && res.success && context.mounted) {
        await showBusinessStep1CompleteDialog(
          context,
          orderId: orderId,
        );
        return;
      }
      // Transient failure while credentials are already captured -> let user
      // retry backend verification directly without re-paying.
      if (res != null &&
          (res.statusCode == 0 || res.statusCode >= 500 || res.statusCode == 422) &&
          context.mounted &&
          !_promptedKeysThisSession.contains(localKey)) {
        _promptedKeysThisSession.add(localKey);
        await _showVerifyRetryDialog(
          context,
          localKey: localKey,
          orderId: orderId,
          paymentId: paymentId,
          signature: signature,
          userProvider: userProvider,
          flowProvider: flowProvider,
        );
        return;
      }
      if (res != null && res.statusCode == 401) {
        return;
      }
    }

    // Without payment_id/signature (process died inside Google Pay) and without
    // a backend GET payment-status endpoint, never mark paid automatically.
    await DBHelper.getInstance.updatePendingPaymentStatus(
      localKey,
      status: statusPendingVerification,
      failureReason: 'App terminated during external UPI/Google Pay checkout',
    );

    if (!context.mounted || _promptedKeysThisSession.contains(localKey)) {
      return;
    }
    _promptedKeysThisSession.add(localKey);

    await _showBusinessRecoveryDialog(
      context,
      localKey: localKey,
      orderId: orderId,
      flowProvider: flowProvider,
    );
  }

  Future<void> _reconcileAdsetRow(
    BuildContext context,
    Map<String, dynamic> row, {
    required bool isColdStart,
  }) async {
    final localKey = row['local_key']?.toString() ?? '';
    final adsetId = row['adset_id']?.toString() ?? '';
    final paymentId = row['payment_id']?.toString() ?? '';
    final orderId = row['order_id']?.toString() ?? '';

    if (localKey.isEmpty || adsetId.isEmpty) return;

    final adsetProvider =
        Provider.of<Adsetproviderhome>(context, listen: false);

    if (paymentId.isNotEmpty) {
      final saved = await saveAndCompleteAdsetPayment(
        localKey: localKey,
        adsetId: adsetId,
        userId: row['user_id']?.toString() ?? '',
        name: row['payer_name']?.toString() ?? '',
        amount: row['amount']?.toString() ?? '0',
        paymentId: paymentId,
        razorpayId: orderId,
        adsetProvider: adsetProvider,
      );
      if (saved && context.mounted) {
        showCustomSnackBar(
          'Payment Confirmed',
          'Your Adset payment has been verified and saved.',
          color: Colors.green.shade700,
        );
        return;
      }
    }

    // Check existing fetch_adset.php backend list to see if backend already
    // recorded paymentStatus as paid / published.
    await adsetProvider.adsetHistory();
    final matched = adsetProvider.adsetHistoryPage.where((a) => a.id == adsetId);
    if (matched.isNotEmpty) {
      final ad = matched.first;
      final pStatus = ad.paymentStatus.trim().toLowerCase();
      final status = ad.status.trim().toLowerCase();
      if (pStatus == 'paid' ||
          pStatus == '1' ||
          pStatus == 'success' ||
          status == 'published') {
        await markPaymentOutcome(localKey, status: statusPaid);
        if (context.mounted) {
          showCustomSnackBar(
            'Payment Confirmed',
            'Your Adset payment is confirmed on the server.',
            color: Colors.green.shade700,
          );
        }
        return;
      }
    }

    await DBHelper.getInstance.updatePendingPaymentStatus(
      localKey,
      status: statusPendingVerification,
      failureReason: 'App terminated during external UPI/Google Pay checkout',
    );

    if (!context.mounted || _promptedKeysThisSession.contains(localKey)) {
      return;
    }
    _promptedKeysThisSession.add(localKey);

    await _showAdsetRecoveryDialog(
      context,
      localKey: localKey,
      adsetId: adsetId,
    );
  }

  Future<void> _showVerifyRetryDialog(
    BuildContext context, {
    required String localKey,
    required String orderId,
    required String paymentId,
    required String signature,
    required UserProvider userProvider,
    required UpdateFlowProvider flowProvider,
  }) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Verify Pending Payment',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Your payment (Payment ID: $paymentId) was received from Razorpay, '
          'but server verification could not complete yet due to a network or server delay.\n\n'
          'Tap "Verify Payment" to confirm without paying again.',
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
            },
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              if (!context.mounted) return;
              final retryRes = await verifyAndCompleteBusinessPayment(
                localKey: localKey,
                orderId: orderId,
                paymentId: paymentId,
                signature: signature,
                userProvider: userProvider,
                flowProvider: flowProvider,
              );
              if (!context.mounted) return;
              if (retryRes != null && retryRes.success) {
                await showBusinessStep1CompleteDialog(
                  context,
                  orderId: orderId,
                );
              } else {
                showCustomSnackBar(
                  'Verification Pending',
                  retryRes?.message ??
                      'Still unable to reach server. Please check your connection and try again.',
                  color: Colors.orange.shade800,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Verify Payment'),
          ),
        ],
      ),
    );
  }

  Future<void> _showBusinessRecoveryDialog(
    BuildContext context, {
    required String localKey,
    required String orderId,
    required UpdateFlowProvider flowProvider,
  }) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pending Payment Recovery',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Your business listing payment (Order: $orderId) was interrupted when the app closed during Google Pay / UPI.\n\n'
          'Your business draft is safely saved. If money was not deducted or you want to resume submission, tap "Resume Draft". If money was already deducted, please verify with support before paying again.',
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await markPaymentOutcome(localKey, status: statusDismissed);
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
            },
            child: const Text('Dismiss'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              if (!context.mounted) return;
              await flowProvider.restoreDraftSnapshot(context);
              Get.toNamed(
                Routes.addBusinessList,
                arguments: {'/restoreDraft': true},
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Resume Draft'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAdsetRecoveryDialog(
    BuildContext context, {
    required String localKey,
    required String adsetId,
  }) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pending Adset Payment',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Your Adset payment (Ad ID: $adsetId) was interrupted when the app closed during Google Pay / UPI, and the server still shows it unpaid.\n\n'
          'Please check Adset History or contact support if your UPI amount was debited.',
          style: const TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await markPaymentOutcome(localKey, status: statusDismissed);
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
            },
            child: const Text('Dismiss'),
          ),
          ElevatedButton(
            onPressed: () async {
              await markPaymentOutcome(localKey, status: statusDismissed);
              if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              Get.toNamed(Routes.adsetHistory);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Adset History'),
          ),
        ],
      ),
    );
  }
}
