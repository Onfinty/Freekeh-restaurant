import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class AnimatedLogo extends StatelessWidget {
  const AnimatedLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo "O" with rotating ring + scale + fade
        Stack(
              alignment: Alignment.center,
              children: [
                // Outer rotating ring
                Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24, width: 4),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .boxShadow(borderRadius: BorderRadius.circular(90))
                    .rotate(duration: 1.seconds, curve: Curves.linear)
                    .addEffect(
                      BlurEffect(begin: Offset(0, 0), end: Offset(5, 5)),
                    )
                    .scale(
                      duration: 9.seconds,

                      curve: Curves.easeInOut,
                      begin: const Offset(0.8, 0.8),
                      end: const Offset(1.2, 1.2),
                    ),
                    

                // Inner pulsing circle
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white10,
                  ),
                ).animate().scale(
                  duration: 2.seconds,
                  curve: Curves.easeInOut,
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.2, 1.2),
                ),

                // Main logo text
                Text(
                  'OnFiNtY',
                  style: GoogleFonts.orbitron(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 4,
                    shadows: [
                      const Shadow(
                        color: Colors.deepPurple,
                        offset: Offset(0, 0),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
              ],
            )
            .animate()
            .fadeIn(duration: 1.2.seconds)
            .scale(
              begin: const Offset(0.3, 0.3),
              end: const Offset(1.0, 1.0),
              curve: Curves.elasticOut,
            ),

        const SizedBox(height: 16),

        Text(
              'STORE',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w300,
                color: Colors.white70,
                letterSpacing: 8,
              ),
            )
            .animate(delay: 600.ms)
            .fadeIn(duration: 800.ms)
            .slideY(begin: 0.5, end: 0),
      ],
    );
  }
}
