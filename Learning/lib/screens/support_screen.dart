// lib/screens/support_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Help & Support',
          style: GoogleFonts.orbitron(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(AppConstants.spacing20),
        children: [
          _buildSupportCard(
            context,
            'Contact Us',
            'Get in touch with our support team',
            Icons.email,
            Colors.blue,
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Email: onfinty@gmail.com',
                    style: AppConstants.bodyMedium(
                      context,
                    ).copyWith(color: Colors.white),
                  ),
                  backgroundColor: Colors.blue,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
          SizedBox(height: AppConstants.spacing16),
          _buildSupportCard(
            context,
            'FAQs',
            'Find answers to common questions',
            Icons.help_outline,
            Colors.orange,
            () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: AppConstants.darkBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusLarge,
                    ),
                  ),
                  title: Text(
                    'Frequently Asked Questions',
                    style: AppConstants.headlineMedium(context),
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFAQItem(
                          context,
                          'How do I track my order?',
                          'Go to My Orders and click on your order to see tracking details.',
                        ),
                        _buildFAQItem(
                          context,
                          'What is the return policy?',
                          'You can return items within 30 days of delivery.',
                        ),
                        _buildFAQItem(
                          context,
                          'How do I use a coupon?',
                          'Enter your coupon code in the cart screen before checkout.',
                        ),
                        _buildFAQItem(
                          context,
                          'Is my payment secure?',
                          'Yes, we use industry-standard encryption for all transactions.',
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close',
                        style: AppConstants.labelLarge(context),
                      ),
                    ),
                  ],
                ),
              );
            },
          ).animate(delay: 100.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
          SizedBox(height: AppConstants.spacing16),
          _buildSupportCard(
                context,
                'Live Chat',
                'Chat with us in real-time',
                Icons.chat_bubble_outline,
                Colors.green,
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Live chat coming soon!',
                        style: AppConstants.bodyMedium(
                          context,
                        ).copyWith(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              )
              .animate(delay: 200.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),
          SizedBox(height: AppConstants.spacing16),
          _buildSupportCard(
                context,
                'Call Us',
                '+1 (555) 123-4567',
                Icons.phone,
                Colors.purple,
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Available Mon-Fri, 9AM-6PM EST',
                        style: AppConstants.bodyMedium(
                          context,
                        ).copyWith(color: Colors.white),
                      ),
                      backgroundColor: Colors.purple,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              )
              .animate(delay: 300.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0),
          SizedBox(height: AppConstants.spacing32),
          Container(
                padding: EdgeInsets.all(AppConstants.spacing20),
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.support_agent,
                      size: 48,
                      color: Colors.white,
                    ),
                    SizedBox(height: AppConstants.spacing16),
                    Text(
                      'We\'re Here to Help!',
                      style: AppConstants.headlineMedium(
                        context,
                      ).copyWith(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppConstants.spacing8),
                    Text(
                      'Our support team is available 24/7 to assist you with any questions or concerns.',
                      style: AppConstants.bodyMedium(
                        context,
                      ).copyWith(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
              .animate(delay: 400.ms)
              .fadeIn(duration: 800.ms)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.0, 1.0),
              ),
        ],
      ),
    );
  }

  Widget _buildSupportCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppConstants.spacing20),
        decoration: AppConstants.cardDecoration(context),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(AppConstants.spacing16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(width: AppConstants.spacing16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppConstants.titleMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: AppConstants.spacing4),
                  Text(
                    subtitle,
                    style: AppConstants.bodySmall(
                      context,
                    ).copyWith(color: AppConstants.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppConstants.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: AppConstants.titleMedium(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppConstants.spacing8),
          Text(
            answer,
            style: AppConstants.bodyMedium(
              context,
            ).copyWith(color: AppConstants.textSecondary),
          ),
        ],
      ),
    );
  }
}
