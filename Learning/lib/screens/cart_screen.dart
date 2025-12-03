// lib/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/providers/cart_state.dart';
import 'package:onfinty_store/services/hive_service.dart';
import 'package:onfinty_store/widgets/cart_item_card.dart';
import 'package:onfinty_store/widgets/root_scaffold.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen>
    with SingleTickerProviderStateMixin {
  bool _isCheckingOut = false;
  bool _isSummaryExpanded = true;
  final TextEditingController _couponController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(navigationIndexProvider.notifier).state = 2;
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _couponController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSummary() {
    setState(() {
      _isSummaryExpanded = !_isSummaryExpanded;
      if (_isSummaryExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
      // Clamp the drag offset
      _dragOffset = _dragOffset.clamp(
        -50.0,
        MediaQuery.of(context).size.height * 0.35,
      );
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final threshold = MediaQuery.of(context).size.height * 0.15;

    if (_dragOffset > threshold) {
      // Dragged down significantly, collapse
      setState(() {
        _isSummaryExpanded = false;
        _dragOffset = 0;
      });
      _animationController.reverse();
    } else if (_dragOffset < -threshold) {
      // Dragged up significantly, expand
      setState(() {
        _isSummaryExpanded = true;
        _dragOffset = 0;
      });
      _animationController.forward();
    } else {
      // Return to current state
      setState(() {
        _dragOffset = 0;
      });
    }
  }

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final coupon = HiveService.getCoupon(code);
    if (coupon.isEmpty) {
      _showSnackBar('Invalid coupon code', Colors.red);
      return;
    }

    if (coupon['used'] == true) {
      _showSnackBar('This coupon has already been used', Colors.orange);
      return;
    }

    ref.read(appliedCouponProvider.notifier).state = code;
    _showSnackBar('Coupon applied! ${coupon['discount']}% off', Colors.green);
  }

  void _removeCoupon() {
    ref.read(appliedCouponProvider.notifier).state = null;
    _couponController.clear();
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(milliseconds: 1500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleCheckout() async {
    final appliedCoupon = ref.read(appliedCouponProvider);

    setState(() => _isCheckingOut = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    setState(() => _isCheckingOut = false);

    if (appliedCoupon != null) {
      await HiveService.markCouponUsed(appliedCoupon);
      ref.read(appliedCouponProvider.notifier).state = null;
    }

    _showSnackBar("Order placed successfully! 🎉", Colors.green);
    ref.read(cartProvider.notifier).clearCart();
    _couponController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(subtotalProvider);
    final deliveryFee = ref.watch(deliveryFeeProvider);
    final discount = ref.watch(discountProvider);
    final total = ref.watch(totalProvider);
    final itemCount = ref.watch(itemCountProvider);
    final appliedCoupon = ref.watch(appliedCouponProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppConstants.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Shopping Cart',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppConstants.getTextColor(context),
          ),
        ),
        centerTitle: true,
        actions: [
          if (cart.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_sweep_rounded,
                    color: Colors.red,
                    size: 22,
                  ),
                ),
                onPressed: _showClearDialog,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: cart.isEmpty
            ? _buildEmptyCart()
            : _buildCartContent(
                cart,
                subtotal,
                deliveryFee,
                discount,
                total,
                itemCount,
                appliedCoupon,
                isDark,
                screenHeight,
              ),
      ),
    );
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.getCardColor(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Clear Cart?',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppConstants.getTextColor(context),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to remove all items from your cart? This action cannot be undone.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppConstants.getSecondaryTextColor(context),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppConstants.getSecondaryTextColor(context),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                AppConstants.primaryViolet.withOpacity(0.2),
                                AppConstants.primaryViolet.withOpacity(0.05),
                              ],
                            ),
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 70,
                            color: AppConstants.primaryViolet,
                          ),
                        )
                        .animate()
                        .fadeIn(duration: 800.ms)
                        .scale(
                          begin: const Offset(0.5, 0.5),
                          end: const Offset(1.0, 1.0),
                          curve: Curves.elasticOut,
                        ),
                    const SizedBox(height: 32),
                    Text(
                          'Your Cart is Empty',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.getTextColor(context),
                          ),
                          textAlign: TextAlign.center,
                        )
                        .animate(delay: 300.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 16),
                    Text(
                      'Looks like you haven\'t added\nanything to your cart yet',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: AppConstants.getSecondaryTextColor(context),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ).animate(delay: 500.ms).fadeIn(duration: 600.ms),
                    const SizedBox(height: 48),
                    ElevatedButton(
                          onPressed: () => context.go('/home'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryViolet,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 18,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                            shadowColor: AppConstants.primaryViolet.withOpacity(
                              0.4,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.shopping_bag_rounded, size: 22),
                              const SizedBox(width: 12),
                              Text(
                                'Start Shopping',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 700.ms)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartContent(
    cart,
    double subtotal,
    double deliveryFee,
    double discount,
    double total,
    int itemCount,
    String? appliedCoupon,
    bool isDark,
    double screenHeight,
  ) {
    return Stack(
      children: [
        // Cart items list
        Column(
          children: [
            // Items count header
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppConstants.primaryViolet.withOpacity(0.15),
                    AppConstants.primaryViolet.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppConstants.primaryViolet.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryViolet,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${cart.length} ${cart.length == 1 ? 'Item' : 'Items'} in Cart',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppConstants.getTextColor(context),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),

            // Cart items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: 200,
                ),
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final cartItem = cart[index];
                  return CartItemCard(
                    key: ValueKey(cartItem.product.id),
                    cartItem: cartItem,
                    onRemove: () => ref
                        .read(cartProvider.notifier)
                        .removeItem(cartItem.product.id),
                    onQuantityChanged: (newQuantity) => ref
                        .read(cartProvider.notifier)
                        .updateQuantity(cartItem.product.id, newQuantity),
                  ).animate(delay: (index * 50).ms);
                },
              ),
            ),
          ],
        ),

        // Collapsible bottom summary sheet
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onVerticalDragUpdate: _onVerticalDragUpdate,
            onVerticalDragEnd: _onVerticalDragEnd,
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                final screenHeight = MediaQuery.of(context).size.height;
                final collapsedOffset = screenHeight * 0.35;
                final animatedOffset = _isSummaryExpanded
                    ? 0.0
                    : collapsedOffset;

                return Transform.translate(
                  offset: Offset(0, animatedOffset + _dragOffset),
                  child: child,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppConstants.getCardColor(context),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Toggle handle
                    GestureDetector(
                      onTap: _toggleSummary,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 50,
                              height: 5,
                              decoration: BoxDecoration(
                                color: AppConstants.getSecondaryTextColor(
                                  context,
                                ).withOpacity(0.3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isSummaryExpanded
                                      ? Icons.keyboard_arrow_down_rounded
                                      : Icons.keyboard_arrow_up_rounded,
                                  color: AppConstants.primaryViolet,
                                  size: 28,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isSummaryExpanded
                                      ? 'Hide Summary'
                                      : 'Show Summary',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.primaryViolet,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Summary content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        children: [
                          // Coupon section
                          if (appliedCoupon == null)
                            _buildCouponInput()
                          else
                            _buildAppliedCoupon(appliedCoupon),
                          const SizedBox(height: 20),

                          // Price breakdown
                          _buildSummaryRow('Subtotal', subtotal),
                          const SizedBox(height: 12),
                          _buildSummaryRow('Delivery Fee', deliveryFee),
                          if (discount > 0) ...[
                            const SizedBox(height: 12),
                            _buildSummaryRow(
                              'Discount',
                              -discount,
                              isDiscount: true,
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Container(
                              height: 1,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    AppConstants.getSecondaryTextColor(
                                      context,
                                    ).withOpacity(0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          _buildSummaryRow('Total', total, isTotal: true),
                          const SizedBox(height: 20),

                          // Checkout button
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: _isCheckingOut
                                  ? null
                                  : _handleCheckout,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.primaryViolet,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: AppConstants
                                    .primaryViolet
                                    .withOpacity(0.6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 8,
                                shadowColor: AppConstants.primaryViolet
                                    .withOpacity(0.4),
                              ),
                              child: _isCheckingOut
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.shopping_bag_rounded,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'Proceed to Checkout',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCouponInput() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppConstants.primaryViolet.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppConstants.primaryViolet.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _couponController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppConstants.getTextColor(context),
              ),
              decoration: InputDecoration(
                hintText: 'Enter coupon code',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppConstants.getSecondaryTextColor(context),
                ),
                prefixIcon: Icon(
                  Icons.local_offer_rounded,
                  color: AppConstants.primaryViolet,
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ),
          ElevatedButton(
            onPressed: _applyCoupon,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryViolet,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Apply',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppliedCoupon(String code) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.15),
            Colors.green.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.green, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Coupon Applied',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  code,
                  style: GoogleFonts.robotoMono(
                    fontSize: 15,
                    color: Colors.green.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.green,
              size: 22,
            ),
            onPressed: _removeCoupon,
            style: IconButton.styleFrom(
              backgroundColor: Colors.green.withOpacity(0.1),
              padding: const EdgeInsets.all(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (isDiscount)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.discount_rounded,
                  color: Colors.green,
                  size: 16,
                ),
              ),
            if (isDiscount) const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: isTotal ? 18 : 15,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                color: isDiscount
                    ? Colors.green.shade700
                    : (isTotal
                          ? AppConstants.getTextColor(context)
                          : AppConstants.getSecondaryTextColor(context)),
              ),
            ),
          ],
        ),
        Text(
              AppConstants.formatPrice(amount.abs()),
              style: GoogleFonts.robotoMono(
                fontSize: isTotal ? 22 : 15,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                color: isDiscount
                    ? Colors.green.shade700
                    : (isTotal
                          ? AppConstants.primaryViolet
                          : AppConstants.getTextColor(context)),
                letterSpacing: 0.5,
              ),
            )
            .animate(key: ValueKey(amount))
            .fadeIn(duration: 300.ms)
            .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1.0, 1.0),
              curve: Curves.easeOutBack,
            ),
      ],
    );
  }
}
