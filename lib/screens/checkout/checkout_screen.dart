import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/order_item.dart';
import '../../state/app_store.dart';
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
          icon: const Icon(Icons.arrow_back),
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
                icon: Icons.email,
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Email is required';
                  if (!_isValidEmail(text)) return 'Enter a valid email address';
                  return null;
                },
              ),
              _inputField(
                controller: _phoneController,
                icon: Icons.phone,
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
                icon: Icons.location_on,
                label: 'Shipping Address',
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Address is required';
                  }
                  return null;
                },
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
                  onPressed: store.cartItems.isEmpty
                      ? null
                      : () {
                          if (!_formKey.currentState!.validate()) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fix the checkout details.'),
                              ),
                            );
                            return;
                          }

                          final OrderItem? order =
                              context.read<AppStore>().placeCurrentCartOrder(
                                    totalPrice: total,
                                  );

                          if (order == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Your cart is empty.'),
                              ),
                            );
                            return;
                          }

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentSuccessScreen(orderId: order.id),
                            ),
                          );
                        },
                  child: const Text('Payment'),
                ),
              ),
            ],
          ),
        ),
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
