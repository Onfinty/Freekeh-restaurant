import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _currentIndex = 0;

  final List<String> banners = [
    "https://img.freepik.com/free-vector/black-friday-sale-horizontal-banner-with-balloons-advertising-flyers_354956-968.jpg?semt=ais_hybrid&w=740&q=80",
    "https://marketplace.canva.com/EAFRXK2nmDA/2/0/1600w/canva-pink-black-and-white-modern-black-friday-banner-landscape-gWdU4iU-4wY.jpg",
    "https://img.freepik.com/free-vector/black-friday-sale-banner-with-realistic-presents-balloons_1361-2929.jpg?semt=ais_hybrid&w=740&q=80",
    "https://i.pinimg.com/736x/6f/dc/7c/6fdc7c87e0118d5f536267cfa30222f5.jpg",
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            enlargeCenterPage: true,
            viewportFraction: 0.92,
            autoPlayInterval: const Duration(seconds: 7),
            onPageChanged: (index, _) => setState(() => _currentIndex = index),
          ),
          items: banners.map((url) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.white10),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        AnimatedSmoothIndicator(
          activeIndex: _currentIndex,
          count: banners.length,
          effect: const ExpandingDotsEffect(
            dotHeight: 8,
            dotWidth: 8,
            activeDotColor: Colors.deepPurple,
            dotColor: Colors.white24,
          ),
        ),
      ],
    );
  }
}
