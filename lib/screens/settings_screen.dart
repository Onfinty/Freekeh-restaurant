// lib/screens/settings_screen.dart

// ignore_for_file: invalid_use_of_protected_member

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:freekeh/services/hive_service.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? userName;
  String? userPhone;
  String? lastAddress;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    setState(() {
      userName = HiveService.getUserName();
      userPhone = HiveService.getLastPhone();
      lastAddress = HiveService.getLastAddress();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartItemCountProvider);
    final favoritesCount = ref.watch(favoritesProvider).length;
    final ordersCount = ref.watch(ordersProvider).length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'الإعدادات',
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات المستخدم
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userName ?? 'مرحباً بك',
                    style: const TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (userPhone != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      userPhone!,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.2),

            const SizedBox(height: 24),

            // إحصائيات
            const Text(
              'إحصائياتك',
              style: TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.onPrimaryContainer,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'في السلة',
                    cartCount.toString(),
                    Icons.shopping_cart,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'المفضلة',
                    favoritesCount.toString(),
                    Icons.favorite,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'الطلبات',
                    ordersCount.toString(),
                    Icons.receipt_long,
                    Colors.green,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.2),

            const SizedBox(height: 24),

            // البيانات المحفوظة
            const Text(
              'بياناتك المحفوظة',
              style: TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.onPrimaryContainer,
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 12),

            _buildSettingsItem(
              'الاسم',
              userName ?? 'غير محفوظ',
              Icons.person_outline,
              () => _editUserName(),
            ).animate().fadeIn(delay: 500.ms),

            const SizedBox(height: 12),

            _buildSettingsItem(
              'رقم الهاتف',
              userPhone ?? 'غير محفوظ',
              Icons.phone_outlined,
              () => _editPhone(),
            ).animate().fadeIn(delay: 600.ms),

            const SizedBox(height: 12),

            _buildSettingsItem(
              'آخر عنوان توصيل',
              lastAddress ?? 'غير محفوظ',
              Icons.location_on_outlined,
              () => _editAddress(),
            ).animate().fadeIn(delay: 700.ms),

            const SizedBox(height: 24),

            // إجراءات خطيرة
            const Text(
              'إدارة البيانات',
              style: TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.onPrimaryContainer,
              ),
            ).animate().fadeIn(delay: 800.ms),
            const SizedBox(height: 12),

            _buildDangerItem(
              'مسح السلة',
              'حذف جميع المنتجات من السلة',
              Icons.delete_outline,
              () => _clearCart(),
            ).animate().fadeIn(delay: 900.ms),

            const SizedBox(height: 12),

            _buildDangerItem(
              'مسح المفضلة',
              'حذف جميع المنتجات المفضلة',
              Icons.favorite_border,
              () => _clearFavorites(),
            ).animate().fadeIn(delay: 1000.ms),

            const SizedBox(height: 12),

            _buildDangerItem(
              'مسح سجل الطلبات',
              'حذف جميع الطلبات السابقة',
              Icons.history,
              () => _clearOrders(),
            ).animate().fadeIn(delay: 1100.ms),

            const SizedBox(height: 12),

            _buildDangerItem(
              'مسح جميع البيانات',
              'حذف كل بياناتك من التطبيق',
              Icons.warning_outlined,
              () => _clearAllData(),
              isExtreme: true,
            ).animate().fadeIn(delay: 1200.ms),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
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
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'ReemKufi',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined, color: AppTheme.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerItem(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isExtreme = false,
  }) {
    final color = isExtreme ? Colors.red[700]! : Colors.orange[700]!;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  void _editUserName() {
    final controller = TextEditingController(text: userName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تعديل الاسم',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'الاسم الجديد',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await HiveService.saveUserName(controller.text);
                setState(() => userName = controller.text);
                if (mounted) context.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _editPhone() {
    final controller = TextEditingController(text: userPhone);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تعديل رقم الهاتف',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'رقم الهاتف الجديد',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await HiveService.saveLastPhone(controller.text);
                setState(() => userPhone = controller.text);
                if (mounted) context.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _editAddress() {
    final controller = TextEditingController(text: lastAddress);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تعديل العنوان',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'العنوان الجديد',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await HiveService.saveLastAddress(controller.text);
                setState(() => lastAddress = controller.text);
                if (mounted) context.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _clearCart() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'مسح السلة',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'هل أنت متأكد من مسح جميع المنتجات من السلة؟',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم مسح السلة')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }

  void _clearFavorites() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'مسح المفضلة',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'هل أنت متأكد من مسح جميع المنتجات المفضلة؟',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await HiveService.saveFavorites({});
              // ignore: invalid_use_of_visible_for_testing_member
              ref.read(favoritesProvider.notifier).state = {};
              if (mounted) {
                context.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم مسح المفضلة')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }

  void _clearOrders() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'مسح الطلبات',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'هل أنت متأكد من مسح جميع الطلبات السابقة؟',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(ordersProvider.notifier).clearOrders();
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم مسح الطلبات')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          '⚠️ تحذير',
          style: TextStyle(fontFamily: 'ReemKufi'),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'هذا الإجراء سيحذف جميع بياناتك بشكل نهائي:\n• السلة\n• المفضلة\n• الطلبات\n• البيانات الشخصية\n\nهل أنت متأكد تماماً؟',
          textAlign: TextAlign.center,
          style: TextStyle(height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await HiveService.clearAllData();
              ref.read(cartProvider.notifier).clearCart();
              // ignore: invalid_use_of_visible_for_testing_member
              ref.read(favoritesProvider.notifier).state = {};
              ref.read(ordersProvider.notifier).clearOrders();
              setState(() {
                userName = null;
                userPhone = null;
                lastAddress = null;
              });
              if (mounted) {
                context.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم مسح جميع البيانات')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
            ),
            child: const Text('مسح نهائي'),
          ),
        ],
      ),
    );
  }
}