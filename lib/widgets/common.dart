import 'package:flutter/material.dart';

import '../theme.dart';

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 22});
  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            color: AppColors.star,
            size: size,
          ),
        ),
      );
}

/// Big tappable word tile used in Learn and Quiz.
class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.text,
    required this.onTap,
    this.color = Colors.white,
    this.fontSize = 34,
  });

  final String text;
  final VoidCallback onTap;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
