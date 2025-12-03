// lib/screens/profile_screen.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/providers/favorites_provider.dart';
import 'package:onfinty_store/providers/user_provider.dart';
import 'package:onfinty_store/widgets/profile_action_card.dart';
import 'package:onfinty_store/widgets/root_scaffold.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Set navigation index
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(navigationIndexProvider.notifier).state = 3;
      // watching the favorite count
    });
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          Container(
            padding: AppConstants.safeContentPadding(context),
            decoration: BoxDecoration(
              color: AppConstants.cardBg,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppConstants.radiusXLarge),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: AppConstants.spacing24),
                Text(
                  'Change Profile Picture',
                  style: AppConstants.headlineMedium(context),
                ),
                SizedBox(height: AppConstants.spacing24),
                _buildBottomSheetOption(
                  icon: Icons.photo_library,
                  title: 'Choose from Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _showFeatureSnackBar('Gallery picker would open here');
                  },
                ),
                SizedBox(height: AppConstants.spacing12),
                _buildBottomSheetOption(
                  icon: Icons.camera_alt,
                  title: 'Take a Photo',
                  onTap: () {
                    Navigator.pop(context);
                    _showFeatureSnackBar('Camera would open here');
                  },
                ),
                SizedBox(height: AppConstants.spacing12),
                _buildBottomSheetOption(
                  icon: Icons.delete_outline,
                  title: 'Remove Photo',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(userProvider.notifier).updateAvatar('');
                  },
                ),
              ],
            ),
          ).animate().slideY(
            begin: 1,
            end: 0,
            duration: 300.ms,
            curve: Curves.easeOutCubic,
          ),
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      child: Container(
        padding: EdgeInsets.all(AppConstants.spacing16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppConstants.primaryViolet),
            SizedBox(width: AppConstants.spacing16),
            Text(
              title,
              style: AppConstants.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w500,
                color: color ?? Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppConstants.bodyMedium(context)),
        backgroundColor: AppConstants.primaryViolet,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppConstants.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        ),
        title: Text('Logout', style: AppConstants.headlineMedium(context)),
        content: Text(
          'Are you sure you want to logout?',
          style: AppConstants.bodyMedium(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppConstants.labelLarge(
                context,
              ).copyWith(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(userProvider.notifier).logout();
              Navigator.pop(context);
              context.go('/home');
              _showFeatureSnackBar('Logged out successfully');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
            ),
            child: Text(
              'Logout',
              style: AppConstants.labelLarge(
                context,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    if (user == null) {
      return Scaffold(
        backgroundColor: AppConstants.darkBg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, size: 80, color: Colors.white24),
              SizedBox(height: AppConstants.spacing16),
              Text(
                'Not logged in',
                style: AppConstants.headlineMedium(context),
              ),
              SizedBox(height: AppConstants.spacing24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryViolet,
                ),
                child: Text(
                  'Go to Home',
                  style: AppConstants.labelLarge(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: AppConstants.primaryGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppConstants.radiusXLarge),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.primaryViolet.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: AppConstants.safeContentPadding(context),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _showAvatarOptions,
                        child: Stack(
                          children: [
                            Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 60,
                                    backgroundColor: Colors.white10,
                                    backgroundImage:
                                        user.avatarUrl != null &&
                                            user.avatarUrl!.isNotEmpty
                                        ? CachedNetworkImageProvider(
                                            user.avatarUrl!,
                                          )
                                        : null,
                                    child:
                                        user.avatarUrl == null ||
                                            user.avatarUrl!.isEmpty
                                        ? Text(
                                            user.name[0].toUpperCase(),
                                            style: GoogleFonts.orbitron(
                                              fontSize: 48,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          )
                                        : null,
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 600.ms)
                                .scale(
                                  begin: const Offset(0.8, 0.8),
                                  end: const Offset(1.0, 1.0),
                                  curve: Curves.elasticOut,
                                ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child:
                                  Container(
                                        padding: EdgeInsets.all(
                                          AppConstants.spacing8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppConstants.primaryViolet,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                      )
                                      .animate(delay: 400.ms)
                                      .fadeIn(duration: 400.ms)
                                      .scale(curve: Curves.elasticOut),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppConstants.spacing20),
                      Text(
                            user.name,
                            style: AppConstants.displayMedium(
                              context,
                            ).copyWith(color: Colors.white),
                            textAlign: TextAlign.center,
                          )
                          .animate(delay: 200.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                      SizedBox(height: AppConstants.spacing8),
                      Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.email,
                                size: 16,
                                color: Colors.white70,
                              ),
                              SizedBox(width: AppConstants.spacing8),
                              Flexible(
                                child: Text(
                                  user.email,
                                  style: AppConstants.bodyMedium(
                                    context,
                                  ).copyWith(color: Colors.white70),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                          .animate(delay: 300.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                      if (user.phone != null) ...[
                        SizedBox(height: AppConstants.spacing8),
                        Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.phone,
                                  size: 16,
                                  color: Colors.white70,
                                ),
                                SizedBox(width: AppConstants.spacing8),
                                Text(
                                  user.phone!,
                                  style: AppConstants.bodyMedium(
                                    context,
                                  ).copyWith(color: Colors.white70),
                                ),
                              ],
                            )
                            .animate(delay: 400.ms)
                            .fadeIn(duration: 600.ms)
                            .slideY(begin: 0.3, end: 0),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverPadding(
            padding: EdgeInsets.only(
              left: AppConstants.responsiveSpacing(
                context,
                AppConstants.spacing20,
              ),
              right: AppConstants.responsiveSpacing(
                context,
                AppConstants.spacing20,
              ),
              top: AppConstants.spacing24,
              bottom: AppConstants.bottomNavHeight + AppConstants.spacing20,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                      'Account',
                      style: AppConstants.titleLarge(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    )
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: -0.2, end: 0),
                SizedBox(height: AppConstants.spacing12),
                ProfileActionCard(
                      icon: Icons.shopping_bag_outlined,
                      title: 'My Orders',
                      subtitle: 'Track, return, or buy again',
                      showBadge: true,
                      badgeText: '3',
                      onTap: () => context.push('/orders'),
                    )
                    .animate(delay: 600.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
                ProfileActionCard(
                      icon: Icons.favorite_outline,
                      title: 'Favorites',
                      subtitle: 'Your wishlist items',
                      showBadge: true,

                      // to add the number of favorites by provider
                      badgeText: ref.watch(favoriteCounterProvider).toString(),
                      iconColor: Colors.pink,
                      onTap: () => context.push('/favorites'),
                    )
                    .animate(delay: 700.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
                ProfileActionCard(
                      icon: Icons.location_on_outlined,
                      title: 'Addresses',
                      subtitle: 'Manage shipping addresses',
                      iconColor: Colors.orange,
                      onTap: () => context.push('/addresses'),
                    )
                    .animate(delay: 800.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
                SizedBox(height: AppConstants.spacing24),
                Text(
                      'Settings',
                      style: AppConstants.titleLarge(
                        context,
                      ).copyWith(fontWeight: FontWeight.bold),
                    )
                    .animate(delay: 900.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: -0.2, end: 0),
                SizedBox(height: AppConstants.spacing12),
                ProfileActionCard(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      subtitle: 'Preferences & privacy',
                      iconColor: Colors.blue,
                      onTap: () => context.push('/settings'),
                    )
                    .animate(delay: 1000.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
                ProfileActionCard(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      subtitle: 'Get help and contact us',
                      iconColor: Colors.teal,
                      onTap: () => context.push('/support'),
                    )
                    .animate(delay: 1100.ms)
                    .fadeIn(duration: 600.ms)
                    .slideX(begin: 0.3, end: 0),
                SizedBox(height: AppConstants.spacing32),
                SizedBox(
                  width: double.infinity,
                  child:
                      ElevatedButton.icon(
                            onPressed: _handleLogout,
                            icon: const Icon(Icons.logout),
                            label: Text(
                              'Logout',
                              style: AppConstants.titleMedium(
                                context,
                              ).copyWith(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.withOpacity(0.1),
                              foregroundColor: Colors.red,
                              padding: EdgeInsets.symmetric(
                                vertical: AppConstants.spacing16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusMedium,
                                ),
                                side: BorderSide(
                                  color: Colors.red.withOpacity(0.3),
                                ),
                              ),
                            ),
                          )
                          .animate(delay: 1200.ms)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
