// splash screen

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:freekeh/core/app_theme.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 7), () {
      if (mounted) {
        context.goNamed('home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryLight,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              "فريـــــــكـة",
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 70,
                fontWeight: FontWeight.bold,

                color: AppTheme.primary,
              ),
            ).animate().fade(duration: 2070.ms),
          ),
          Text(
                "اصـل الاكـل السوري",
                style: TextStyle(
                  fontSize: 15,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              )
              .animate()
              .fade(duration: 1020.ms)
              .slideY(duration: 1.seconds, curve: Curves.bounceOut),
        ],
      ),
    );
  }
}
