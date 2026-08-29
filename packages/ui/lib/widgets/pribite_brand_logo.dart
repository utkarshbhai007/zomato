import 'package:flutter/material.dart';

/// Official PriBite Brand Logo widget with asset loading & graceful typography fallback
class PriBiteBrandLogo extends StatelessWidget {
  final double height;
  final double? width;
  final BoxFit fit;
  final bool showTextFallback;

  const PriBiteBrandLogo({
    super.key,
    this.height = 36,
    this.width,
    this.fit = BoxFit.contain,
    this.showTextFallback = true,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/pribite_logo.png',
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Graceful branded fallback if asset path differs in standalone package tests
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF053B3F),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Pri',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Text(
              'Bite',
              style: TextStyle(
                color: Color(0xFFD48B17),
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: -0.5,
              ),
            ),
          ],
        );
      },
    );
  }
}
