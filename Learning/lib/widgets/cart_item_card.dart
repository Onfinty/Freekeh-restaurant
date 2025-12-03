// lib/widgets/cart_item_card.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/models/cart_item.dart';

class CartItemCard extends StatefulWidget {
  final CartItem cartItem;
  final VoidCallback onRemove;
  final Function(int) onQuantityChanged;

  const CartItemCard({
    super.key,
    required this.cartItem,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  bool _isRemoving = false;

  void _handleRemove() {
    setState(() => _isRemoving = true);
    Future.delayed(const Duration(milliseconds: 400), widget.onRemove);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.cartItem.product;
    final totalPrice = widget.cartItem.totalPrice;

    return AnimatedScale(
      scale: _isRemoving ? 0.9 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: AnimatedOpacity(
        opacity: _isRemoving ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          height: 135,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            boxShadow: [
              BoxShadow(
                color: AppConstants.primaryViolet.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // الصورة
              Hero(
                tag: 'cart-${product.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    width: 100,
                    height: 135,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: Colors.white10),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.title,
                              style: AppConstants.titleMedium(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            color: Colors.redAccent,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: _handleRemove,
                          ),
                        ],
                      ),

                      Text(
                        AppConstants.formatPrice(product.price),
                        style: AppConstants.bodyMedium(context).copyWith(
                          color: AppConstants.primaryViolet,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppConstants.primaryViolet.withOpacity(0.4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _qtyBtn(Icons.remove, () {
                                  if (widget.cartItem.quantity > 1) {
                                    widget.onQuantityChanged(widget.cartItem.quantity - 1);
                                  }
                                }),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  child: Text(
                                    '${widget.cartItem.quantity}',
                                    style: AppConstants.numberText(context).copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ).animate(key: ValueKey(widget.cartItem.quantity))
                                    .scale(duration: 200.ms, curve: Curves.easeOutBack),
                                ),
                                _qtyBtn(Icons.add, () {
                                  widget.onQuantityChanged(widget.cartItem.quantity + 1);
                                }),
                              ],
                            ),
                          ),

                          Text(
                            AppConstants.formatPrice(totalPrice),
                            style: AppConstants.priceText(context, fontSize: 19).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ).animate(key: ValueKey(totalPrice))
                            .fadeIn(duration: 300.ms)
                            .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.2, end: 0);
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppConstants.primaryViolet.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: AppConstants.primaryViolet),
      ),
    );
  }
}