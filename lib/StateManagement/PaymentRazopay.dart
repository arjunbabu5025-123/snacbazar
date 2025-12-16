import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayPaymentPage extends StatefulWidget {
  final double amount;
  final String username;
  final String email;
  final String phone;

  final void Function(PaymentSuccessResponse)? onSuccess;
  final void Function(PaymentFailureResponse)? onFailure;
  final void Function(ExternalWalletResponse)? onExternalWallet;

  const RazorpayPaymentPage({
    Key? key,
    required this.amount,
    required this.username,
    required this.email,
    required this.phone,
    this.onSuccess,
    this.onFailure,
    this.onExternalWallet,
  }) : super(key: key);

  @override
  State<RazorpayPaymentPage> createState() => _RazorpayPaymentPageState();
}

class _RazorpayPaymentPageState extends State<RazorpayPaymentPage> {
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _openCheckout();
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _openCheckout() {
    var options = {
      'key': 'rzp_live_wK9GMwL3Ba7lnB', // Replace with your real Razorpay Key
      'amount': (widget.amount * 100).toInt(), // In paise
      'name': widget.username,
      'description': 'Payment for services',
      'prefill': {
        'contact': widget.phone,
        'email': widget.email,
      },
      'external': {
        'wallets': ['paytm'],
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay error: $e");
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (widget.onSuccess != null) widget.onSuccess!(response);
    Navigator.pop(context);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (widget.onFailure != null) widget.onFailure!(response);
    Navigator.pop(context);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (widget.onExternalWallet != null) widget.onExternalWallet!(response);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: SizedBox(
              height: 200,
              width: 200,
              child: Lottie.asset('assets/lottie/loder.json'))),
    );
  }
}
