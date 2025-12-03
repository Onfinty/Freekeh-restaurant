// lib/screens/checkout_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:freekeh/services/hive_service.dart';
import 'package:go_router/go_router.dart';

enum DeliveryOption { delivery, pickup }

enum PaymentMethod { cash, card, wallet }

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  DeliveryOption _deliveryOption = DeliveryOption.delivery;
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  // تحميل البيانات المحفوظة
  void _loadSavedData() {
    final savedName = HiveService.getUserName();
    final savedPhone = HiveService.getLastPhone();
    final savedAddress = HiveService.getLastAddress();
    final savedPayment = HiveService.getPreferredPayment();

    if (savedName != null) _nameController.text = savedName;
    if (savedPhone != null) _phoneController.text = savedPhone;
    if (savedAddress != null) _addressController.text = savedAddress;
    if (savedPayment != null) {
      switch (savedPayment) {
        case 'cash':
          _paymentMethod = PaymentMethod.cash;
          break;
        case 'card':
          _paymentMethod = PaymentMethod.card;
          break;
        case 'wallet':
          _paymentMethod = PaymentMethod.wallet;
          break;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitOrder() async {
    if (_formKey.currentState!.validate()) {
      final cart = ref.read(cartProvider);
      final totalPrice = ref.read(cartTotalProvider);
      final deliveryFee = totalPrice >= 200 ? 0 : 20;

      // حفظ بيانات المستخدم
      await HiveService.saveUserName(_nameController.text);
      await HiveService.saveLastPhone(_phoneController.text);
      if (_deliveryOption == DeliveryOption.delivery) {
        await HiveService.saveLastAddress(_addressController.text);
      }
      await HiveService.savePreferredPayment(_paymentMethod.toString().split('.').last);

      final order = Order(
        id: 'ORD${DateTime.now().millisecondsSinceEpoch}',
        items: List.from(cart),
        total: totalPrice + deliveryFee,
        orderTime: DateTime.now(),
        deliveryAddress:
            _deliveryOption == DeliveryOption.delivery ? _addressController.text : null,
        phoneNumber: _phoneController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      ref.read(ordersProvider.notifier).addOrder(order);
      ref.read(cartProvider.notifier).clearCart();

      context.go('/order-success', extra: order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartTotalProvider);
    final deliveryFee = totalPrice >= 200 ? 0 : 20;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'إتمام الطلب',
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // خيارات التوصيل
              _buildSectionTitle('طريقة الاستلام'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDeliveryOption(
                      DeliveryOption.delivery,
                      'توصيل',
                      Icons.delivery_dining,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDeliveryOption(
                      DeliveryOption.pickup,
                      'استلام من المطعم',
                      Icons.storefront,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 24),

              // معلومات العميل
              _buildSectionTitle('معلوماتك'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _nameController,
                label: 'الاسم الكامل',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'من فضلك أدخل اسمك';
                  }
                  return null;
                },
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _phoneController,
                label: 'رقم الهاتف',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'من فضلك أدخل رقم الهاتف';
                  }
                  if (value.length < 11) {
                    return 'رقم الهاتف غير صحيح';
                  }
                  return null;
                },
              ).animate().fadeIn(delay: 300.ms),

              if (_deliveryOption == DeliveryOption.delivery) ...[
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _addressController,
                  label: 'عنوان التوصيل',
                  icon: Icons.location_on_outlined,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'من فضلك أدخل عنوان التوصيل';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 400.ms),
              ],

              const SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: 'ملاحظات إضافية (اختياري)',
                icon: Icons.note_outlined,
                maxLines: 2,
              ).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: 24),

              // طريقة الدفع
              _buildSectionTitle('طريقة الدفع'),
              const SizedBox(height: 12),
              _buildPaymentOption(
                PaymentMethod.cash,
                'الدفع عند الاستلام',
                Icons.money,
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 12),
              _buildPaymentOption(
                PaymentMethod.card,
                'بطاقة ائتمان',
                Icons.credit_card,
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 12),
              _buildPaymentOption(
                PaymentMethod.wallet,
                'محفظة إلكترونية',
                Icons.account_balance_wallet,
              ).animate().fadeIn(delay: 800.ms),

              const SizedBox(height: 24),

              // ملخص الطلب
              _buildSectionTitle('ملخص الطلب'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildOrderRow('عدد المنتجات', '${cart.length}'),
                    const Divider(height: 20),
                    _buildOrderRow('المجموع الفرعي', '${totalPrice.toInt()} ج.م'),
                    const SizedBox(height: 8),
                    _buildOrderRow(
                      'رسوم التوصيل',
                      deliveryFee == 0 ? 'مجاناً' : '$deliveryFee ج.م',
                      valueColor: deliveryFee == 0 ? Colors.green : null,
                    ),
                    const Divider(height: 20),
                    _buildOrderRow(
                      'المجموع الكلي',
                      '${(totalPrice + deliveryFee).toInt()} ج.م',
                      isTotal: true,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.2),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 0,
              ),
              child: const Text(
                'تأكيد الطلب',
                style: TextStyle(
                  fontFamily: 'ReemKufi',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ).animate().slideY(begin: 0.5),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'ReemKufi',
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppTheme.onPrimaryContainer,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildDeliveryOption(
    DeliveryOption option,
    String label,
    IconData icon,
  ) {
    final isSelected = _deliveryOption == option;
    return GestureDetector(
      onTap: () => setState(() => _deliveryOption = option),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppTheme.primary,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppTheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    PaymentMethod method,
    String label,
    IconData icon,
  ) {
    final isSelected = _paymentMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = method),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.primaryLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppTheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'ReemKufi',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTheme.primary : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppTheme.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? AppTheme.primary : Colors.black87,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: valueColor ?? (isTotal ? AppTheme.primary : Colors.black87),
          ),
        ),
      ],
    );
  }
}