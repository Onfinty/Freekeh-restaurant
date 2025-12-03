// lib/constants/app_constants.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppConstants {
  // Spacing System
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;

  // Border Radius
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 20.0;
  static const double radiusXLarge = 24.0;
  static const double radiusRound = 30.0;

  // Elevation
  static const double elevationLow = 4.0;
  static const double elevationMedium = 8.0;
  static const double elevationHigh = 12.0;

  // Colors
  static const Color primaryViolet = Color(0xFF7E57C2);
  static const Color secondaryViolet = Color(0xFF512DA8);
  static const Color accentPurple = Color(0xFFE040FB);
  
  // Light Theme Colors
  static const Color lightBg = Color(0xFFF5F5F5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  
  // Dark Theme Colors
  static const Color darkBg = Color(0xFF121212);
  static const Color darkCardBg = Color(0xFF1E1E1E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryViolet, secondaryViolet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [primaryViolet, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Theme-aware colors
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkBg : lightBg;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkCardBg : cardBg;
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : textPrimary;
  }

  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : textSecondary;
  }

  // Text Styles - Theme Aware
  static TextStyle displayLarge(BuildContext context) => GoogleFonts.orbitron(
        fontSize: _responsiveFontSize(context, 32),
        fontWeight: FontWeight.bold,
        height: 1.2,
        color: getTextColor(context),
      );

  static TextStyle displayMedium(BuildContext context) => GoogleFonts.orbitron(
        fontSize: _responsiveFontSize(context, 28),
        fontWeight: FontWeight.bold,
        height: 1.2,
        color: getTextColor(context),
      );

  static TextStyle headlineLarge(BuildContext context) => GoogleFonts.orbitron(
        fontSize: _responsiveFontSize(context, 24),
        fontWeight: FontWeight.bold,
        color: getTextColor(context),
      );

  static TextStyle headlineMedium(BuildContext context) => GoogleFonts.orbitron(
        fontSize: _responsiveFontSize(context, 20),
        fontWeight: FontWeight.bold,
        color: getTextColor(context),
      );

  static TextStyle titleLarge(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 18),
        fontWeight: FontWeight.w600,
        color: getTextColor(context),
      );

  static TextStyle titleMedium(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 16),
        fontWeight: FontWeight.w600,
        color: getTextColor(context),
      );

  static TextStyle bodyLarge(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 16),
        height: 1.6,
        color: getTextColor(context),
      );

  static TextStyle bodyMedium(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 14),
        height: 1.5,
        color: getTextColor(context),
      );

  static TextStyle bodySmall(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 12),
        height: 1.4,
        color: getSecondaryTextColor(context),
      );

  static TextStyle labelLarge(BuildContext context) => GoogleFonts.poppins(
        fontSize: _responsiveFontSize(context, 14),
        fontWeight: FontWeight.w500,
        color: getTextColor(context),
      );

  // Price text style
  static TextStyle priceText(BuildContext context, {double fontSize = 18}) => GoogleFonts.robotoMono(
        fontSize: _responsiveFontSize(context, fontSize),
        fontWeight: FontWeight.bold,
        color: primaryViolet,
      );

  // Number text style
  static TextStyle numberText(BuildContext context, {double fontSize = 16}) => GoogleFonts.robotoMono(
        fontSize: _responsiveFontSize(context, fontSize),
        fontWeight: FontWeight.w600,
        color: getTextColor(context),
      );

  // Responsive font size calculation
  static double _responsiveFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.textScaleFactorOf(context);
    
    double scale = 1.0;
    if (width < 360) {
      scale = 0.85;
    } else if (width > 600) {
      scale = 1.1;
    }
    
    return baseSize * scale * textScaleFactor.clamp(0.8, 1.2);
  }

  // Responsive spacing
  static double responsiveSpacing(BuildContext context, double baseSpacing) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseSpacing * 0.8;
    } else if (width > 600) {
      return baseSpacing * 1.2;
    }
    return baseSpacing;
  }

  // Grid calculations
  static int getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 2;
    if (width < 900) return 3;
    return 4;
  }

  // Safe padding
  static EdgeInsets safeHorizontalPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: responsiveSpacing(context, spacing16),
    );
  }

  static EdgeInsets safeContentPadding(BuildContext context) {
    return EdgeInsets.all(responsiveSpacing(context, spacing16));
  }

  // Theme-aware box decoration
  static BoxDecoration cardDecoration(
    BuildContext context, {
    Gradient? gradient,
    double borderRadius = radiusMedium,
    bool withShadow = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BoxDecoration(
      color: gradient == null ? getCardColor(context) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isDark 
            ? Colors.white.withOpacity(0.1) 
            : Colors.grey.shade200,
        width: 1,
      ),
      boxShadow: withShadow
          ? [
              BoxShadow(
                color: primaryViolet.withOpacity(isDark ? 0.2 : 0.1),
                blurRadius: elevationMedium,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }

  // Bottom navigation height
  static double bottomNavHeight = 80.0;

  // Format price with overflow protection
  static String formatPrice(double price) {
    if (price >= 1000000) {
      return '\$${(price / 1000000).toStringAsFixed(1)}M';
    } else if (price >= 1000) {
      return '\$${(price / 1000).toStringAsFixed(1)}K';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  // Format number with overflow protection
  static String formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}