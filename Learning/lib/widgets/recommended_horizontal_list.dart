import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/models/product.dart';
import 'package:go_router/go_router.dart';

class RecommendedHorizontalList extends StatelessWidget {
  final String currentProductId;

  const RecommendedHorizontalList({super.key, required this.currentProductId});

  @override
  Widget build(BuildContext context) {
    final recommended = mockProducts.where((p) => p.id != currentProductId).take(5).toList();

    return SizedBox(
      height: 240,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: recommended.length,
        itemBuilder: (context, index) {
          final product = recommended[index];
          return GestureDetector(
            onTap: () {
              context.push('/product/${product.id}', extra: product);
            },
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'product-${product.id}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.title,
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "\$${product.price.toStringAsFixed(0)}",
                          style: GoogleFonts.orbitron(fontSize: 16, color: Colors.deepPurple),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate(delay: (index * 100).ms).fadeIn(duration: 600.ms).slideX(begin: 0.4, end: 0),
          );
        },
      ),
    );
  }
}