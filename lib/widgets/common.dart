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

/// Gap between word tiles.
const double tileGap = 12;

/// One size for every tile in a row-wrapped group of [count] tiles:
/// as many per row as fit (2 to [count]), each 140–200 wide, half as tall.
/// Rows are centred, so 5 tiles on a phone sit as 2 + 2 + 1.
Size uniformTileSize(double maxWidth, int count) {
  const minW = 140.0, maxW = 200.0;
  final cols = ((maxWidth + tileGap) / (minW + tileGap)).floor().clamp(2, count);
  final w = ((maxWidth - tileGap * (cols - 1)) / cols).clamp(0.0, maxW);
  return Size(w, w * 0.5);
}

/// Big tappable word tile used in Learn and Quiz.
/// Give [width]/[height] to make every tile the same size; the word
/// shrinks to fit if it is too long, but never grows past [fontSize].
class WordTile extends StatelessWidget {
  const WordTile({
    super.key,
    required this.text,
    this.onTap,
    this.color = Colors.white,
    this.fontSize = 34,
    this.width,
    this.height,
  });

  final String text;
  final VoidCallback? onTap; // null = display only
  final Color color;
  final double fontSize;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: width, height: height, child: _tile());
  }

  Widget _tile() {
    return Material(
      color: color,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
