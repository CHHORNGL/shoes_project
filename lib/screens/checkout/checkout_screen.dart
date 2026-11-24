import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/order_item.dart';
import '../../services/payment_service.dart';
import '../../state/app_store.dart';
import '../auth/sign_in_screen.dart';
import '../auth/sign_up_screen.dart';
import 'payment_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.abaPay;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: 'example@gmail.com');
    _phoneController = TextEditingController(text: '+855 12 345 678');
    _addressController = TextEditingController(text: 'Phnom Penh, Cambodia');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String text) {
    return text.contains('@') && text.contains('.');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    const double shipping = 20.90;
    final double subtotal = store.totalPrice();
    final double total = subtotal + shipping;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact Information',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _inputField(
                controller: _emailController,
                icon: LucideIcons.mail,
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Email is required';
                  if (!_isValidEmail(text))
                    return 'Enter a valid email address';
                  return null;
                },
              ),
              _inputField(
                controller: _phoneController,
                icon: LucideIcons.phone,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.isEmpty) return 'Phone number is required';
                  if (digits.length < 8) return 'Enter a valid phone number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Address',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _inputField(
                controller: _addressController,
                icon: LucideIcons.mapPin,
                label: 'Shipping Address',
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Address is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Payment Method',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xffF4F4F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    RadioListTile<PaymentMethod>(
                      value: PaymentMethod.abaPay,
                      groupValue: _selectedPaymentMethod,
                      activeColor: Colors.blue,
                      title: Text(PaymentMethod.abaPay.displayName),
                      subtitle: const Text('ABA Mobile Wallet / Wing'),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedPaymentMethod = value;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<PaymentMethod>(
                      value: PaymentMethod.acleda,
                      groupValue: _selectedPaymentMethod,
                      activeColor: Colors.blue,
                      title: Text(PaymentMethod.acleda.displayName),
                      subtitle: const Text('ACLEDA Mobile Banking'),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedPaymentMethod = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const Spacer(),
              priceRow('Subtotal', subtotal),
              priceRow('Shipping', shipping),
              const Divider(),
              priceRow('Total', total, isBold: true),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: store.cartItems.isEmpty || _isProcessing
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please fix the checkout details.',
                                ),
                              ),
                            );
                            return;
                          }

                          if (!store.isLoggedIn) {
                            _showAuthenticationDialog(context);
                            return;
                          }

                          await _handlePayment(context, store, total);
                        },
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Pay Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePayment(
    BuildContext context,
    AppStore store,
    double total,
  ) async {
    setState(() => _isProcessing = true);

    try {
      final paymentResult = await PaymentService.processPayment(
        amount: total,
        currency: 'USD',
        paymentMethod: _selectedPaymentMethod,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (!paymentResult.success) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(paymentResult.message)));
        }
        return;
      }

      final OrderItem? order = store.placeCurrentCartOrder(totalPrice: total);
      if (order == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Your cart is empty.')));
        }
        return;
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentSuccessScreen(orderId: order.id),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Payment failed: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showAuthenticationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text(
          'To complete your purchase, please sign in or create an account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final bool? signedIn = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SignUpScreen(redirectToOnboarding: false),
                ),
              );

              if (signedIn == true) {
                final store = context.read<AppStore>();
                final subtotal = store.totalPrice();
                const double shipping = 20.90;
                await _handlePayment(context, store, subtotal + shipping);
              }
            },
            child: const Text('Create Account'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final bool? signedIn = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SignInScreen(redirectToOnboarding: false),
                ),
              );

              if (signedIn == true) {
                final store = context.read<AppStore>();
                final subtotal = store.totalPrice();
                const double shipping = 20.90;
                await _handlePayment(context, store, subtotal + shipping);
              }
            },
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          filled: true,
          fillColor: const Color(0xffF4F4F4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  static Widget priceRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '\$${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
