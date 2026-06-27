enum PaymentMethod { abaPay, acleda }

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.abaPay:
        return 'ABA Pay';
      case PaymentMethod.acleda:
        return 'ACLEDA';
    }
  }
}

class PaymentResult {
  final bool success;
  final String message;
  final String transactionId;

  const PaymentResult({
    required this.success,
    required this.message,
    required this.transactionId,
  });

  factory PaymentResult.success({required String transactionId}) {
    return PaymentResult(
      success: true,
      message: 'Payment completed successfully.',
      transactionId: transactionId,
    );
  }

  factory PaymentResult.failure(String message) {
    return PaymentResult(success: false, message: message, transactionId: '');
  }
}

class PaymentService {
  PaymentService._();

  /// Process a payment using a payment gateway.
  ///
  /// This implementation currently simulates a payment flow for the app.
  /// Replace this method with your gateway integration (Stripe, PayPal, Razorpay, etc.).
  static Future<PaymentResult> processPayment({
    required double amount,
    required String currency,
    required PaymentMethod paymentMethod,
    required String email,
    required String phone,
    required String address,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    if (amount <= 0) {
      return PaymentResult.failure('Invalid payment amount.');
    }

    final String transactionId = 'TXN-${DateTime.now().millisecondsSinceEpoch}';
    return PaymentResult.success(transactionId: transactionId);
  }
}
