import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../service/payment_recovery_service.dart';

class RazorpayPaymentPage extends StatefulWidget {
  final double amount;
  final String username;
  final String email;
  final String phone;
  final String? razorpayKey;
  final String? orderId;
  final String? adsetId;
  final int? amountInPaise;
  final String currency;
  final String description;
  final bool enableExternalWallets;

  final void Function(PaymentSuccessResponse)? onSuccess;
  final void Function(PaymentFailureResponse)? onFailure;
  final void Function(ExternalWalletResponse)? onExternalWallet;

  const RazorpayPaymentPage({
    super.key,
    required this.amount,
    required this.username,
    required this.email,
    required this.phone,
    this.razorpayKey,
    this.orderId,
    this.adsetId,
    this.amountInPaise,
    this.currency = 'INR',
    this.description = 'Payment for services',
    this.enableExternalWallets = true,
    this.onSuccess,
    this.onFailure,
    this.onExternalWallet,
  });

  @override
  State<RazorpayPaymentPage> createState() => _RazorpayPaymentPageState();
}

class _RazorpayPaymentPageState extends State<RazorpayPaymentPage>
    with WidgetsBindingObserver {
  late Razorpay _razorpay;
  bool _completed = false;
  bool _checkoutOpened = false;
  Timer? _resyncTimer;

  @override
  void initState() {
    super.initState();
    PaymentRecoveryService.instance.setCheckoutUiActive(true);
    WidgetsBinding.instance.addObserver(this);
    _razorpay = Razorpay();
    _attachListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openCheckout();
      }
    });
  }

  void _attachListeners() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _checkoutOpened &&
        !_completed &&
        mounted) {
      // If MainActivity was recreated during UPI app switch, re-registering
      // listeners triggers razorpay_flutter's internal resync() for pendingReply.
      _resyncTimer?.cancel();
      _resyncTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted || _completed) return;
        _razorpay.clear();
        _attachListeners();
      });
    }
  }

  @override
  void dispose() {
    _resyncTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    PaymentRecoveryService.instance.setCheckoutUiActive(false);
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout() {
    final Map<String, dynamic> options = {
      'key': (widget.razorpayKey != null && widget.razorpayKey!.isNotEmpty)
          ? widget.razorpayKey!
          : 'rzp_live_wK9GMwL3Ba7lnB',
      'amount': widget.amountInPaise ?? (widget.amount * 100).toInt(),
      'currency': widget.currency,
      'name': widget.username.isNotEmpty ? widget.username : 'SrankBazaar',
      'description': widget.description,
      'prefill': {
        'contact': widget.phone,
        'email': widget.email,
      },
    };

    if (widget.enableExternalWallets) {
      options['external'] = {
        'wallets': ['paytm'],
      };
    }

    if (widget.orderId != null && widget.orderId!.isNotEmpty) {
      options['order_id'] = widget.orderId!;
    }

    try {
      _checkoutOpened = true;
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay error: $e");
      _completeWithFailure(PaymentFailureResponse(0, e.toString(), null));
    }
  }

  void _completeWithFailure(PaymentFailureResponse response) {
    if (_completed) return;
    _completed = true;
    _resyncTimer?.cancel();
    PaymentRecoveryService.instance.setCheckoutUiActive(false);
    if (widget.adsetId != null && widget.adsetId!.isNotEmpty) {
      final status = response.code == Razorpay.PAYMENT_CANCELLED
          ? PaymentRecoveryService.statusCancelled
          : PaymentRecoveryService.statusFailed;
      unawaited(
        PaymentRecoveryService.instance.markPaymentOutcome(
          PaymentRecoveryService.adsetKey(widget.adsetId!),
          status: status,
          failureReason: response.message ?? 'Payment failed (${response.code})',
        ),
      );
    }
    widget.onFailure?.call(response);
    if (mounted) {
      Navigator.pop(context, response);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (_completed) return;
    _completed = true;
    _resyncTimer?.cancel();
    PaymentRecoveryService.instance.setCheckoutUiActive(false);
    if (widget.adsetId != null &&
        widget.adsetId!.isNotEmpty &&
        (response.paymentId ?? '').isNotEmpty) {
      unawaited(
        PaymentRecoveryService.instance.markPaymentCredentialsReceived(
          PaymentRecoveryService.adsetKey(widget.adsetId!),
          paymentId: response.paymentId!,
          orderId: response.orderId,
          signature: response.signature,
        ),
      );
    }
    widget.onSuccess?.call(response);
    if (mounted) {
      Navigator.pop(context, response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _completeWithFailure(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (_completed) return;
    _completed = true;
    _resyncTimer?.cancel();
    widget.onExternalWallet?.call(response);
    if (mounted) {
      Navigator.pop(context, response);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _completed) return;
        _completeWithFailure(
          PaymentFailureResponse(
            Razorpay.PAYMENT_CANCELLED,
            'Payment cancelled by user.',
            null,
          ),
        );
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 160,
                  width: 160,
                  child: Lottie.asset('assets/lottie/loder.json'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Processing payment...\nPlease wait while we confirm with Razorpay.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () {
                    _completeWithFailure(
                      PaymentFailureResponse(
                        Razorpay.PAYMENT_CANCELLED,
                        'Payment cancelled by user.',
                        null,
                      ),
                    );
                  },
                  child: const Text('Cancel & Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
