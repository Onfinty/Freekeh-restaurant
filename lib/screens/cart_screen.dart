// lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:freekeh/models/product.dart';
import 'package:freekeh/providers/cart_provider.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartTotalProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'السلة',
          style: TextStyle(
            fontFamily: 'ReemKufi',
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (cart.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text(
                      'تفريغ السلة',
                      style: TextStyle(fontFamily: 'ReemKufi'),
                      textAlign: TextAlign.center,
                    ),
                    content: const Text(
                      'هل أنت متأكد من تفريغ السلة؟',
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
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('تفريغ'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: cart.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 120,
                    color: Colors.grey[300],
                  ).animate().scale(duration: 600.ms),
                  const SizedBox(height: 24),
                  Text(
                    'السلة فارغة',
                    style: TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 12),
                  Text(
                    'أضف بعض المنتجات الرائعة',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text(
                      'العودة للقائمة',
                      style: TextStyle(
                        fontFamily: 'ReemKufi',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ).animate().scale(delay: 600.ms),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return _CartItemCard(
                        item: item,
                        index: index,
                      )
                          .animate()
                          .fadeIn(delay: (index * 100).ms)
                          .slideX(begin: 0.2);
                    },
                  ),
                ),

                // ملخص الطلب
                Container(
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
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        // المجموع الفرعي
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'المجموع الفرعي',
                              style: TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '${totalPrice.toInt()} ج.م',
                              style: const TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // رسوم التوصيل
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'رسوم التوصيل',
                              style: TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              totalPrice >= 200 ? 'مجاناً' : '20 ج.م',
                              style: TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: totalPrice >= 200
                                    ? Colors.green
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),

                        if (totalPrice < 200)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'أضف ${(200 - totalPrice).toInt()} ج.م للحصول على توصيل مجاني',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[700],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        const Divider(height: 24),

                        // المجموع الكلي
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'المجموع الكلي',
                              style: TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            ),
                            Text(
                              '${(totalPrice + (totalPrice >= 200 ? 0 : 20)).toInt()} ج.م',
                              style: const TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // زر إتمام الطلب
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              context.push('/checkout');
                            },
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
                              'إتمام الطلب',
                              style: TextStyle(
                                fontFamily: 'ReemKufi',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartItemCard extends ConsumerWidget {
  final CartItem item;
  final int index;

  const _CartItemCard({
    required this.item,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // الصورة
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                item.product.imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 90,
                    height: 90,
                    color: AppTheme.primaryLight,
                    child: const Icon(
                      Icons.restaurant,
                      color: AppTheme.primary,
                      size: 40,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            // المعلومات
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.title,
                    style: const TextStyle(
                      fontFamily: 'ReemKufi',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // الإضافات
                  if (item.selectedAddons.isNotEmpty)
                    Text(
                      item.selectedAddons.map((a) => a.name).join(', '),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 8),

                  // السعر والكمية
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${item.totalPrice.toInt()} ج.م',
                        style: const TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),

                      // تحكم الكمية
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.remove,
                                size: 18,
                                color: AppTheme.primary,
                              ),
                              onPressed: () {
                                if (item.quantity > 1) {
                                  ref
                                      .read(cartProvider.notifier)
                                      .updateQuantity(index, item.quantity - 1);
                                } else {
                                  // حذف المنتج
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text(
                                        'حذف المنتج',
                                        style: TextStyle(fontFamily: 'ReemKufi'),
                                        textAlign: TextAlign.center,
                                      ),
                                      content: const Text(
                                        'هل تريد حذف هذا المنتج من السلة؟',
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
                                            ref
                                                .read(cartProvider.notifier)
                                                .removeFromCart(index);
                                            context.pop();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                          ),
                                          child: const Text('حذف'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              },
                            ),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '${item.quantity}',
                                style: const TextStyle(
                                  fontFamily: 'ReemKufi',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add,
                                size: 18,
                                color: AppTheme.primary,
                              ),
                              onPressed: () {
                                ref
                                    .read(cartProvider.notifier)
                                    .updateQuantity(index, item.quantity + 1);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}