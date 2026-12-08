import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// To line content up with the word (not the arrow), give it
/// [BackLink.textIndent] as left padding.
class BackLink extends StatelessWidget {
  final VoidCallback onTap;
  final String text;

  const BackLink({super.key, required this.onTap, this.text = 'Tilbage'});

  static const double _arrowWidth = 27;
  static const double _arrowHeight = 50;
  static const double _gap = 24; // between arrow and text

  /// Distance from the left edge of the link to the start of the text.
  static const double textIndent = _arrowWidth + _gap;

  static const Color _color = Color(0xFF505050);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Thin arrow. Drawn by hand, because the icon fonts are too bold.
          CustomPaint(
            size: const Size(_arrowWidth, _arrowHeight),
            painter: _ArrowPainter(),
          ),
          const SizedBox(width: _gap),
          // Thin line just below the text, as in Figma.
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _color, width: 1)),
            ),
            child: Text(
              text,
              style: GoogleFonts.lexend(fontSize: 42, color: _color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a thin "<" that fills its box.
class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BackLink._color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final arrow = Path()
      ..moveTo(size.width - 2, 2) // top right
      ..lineTo(2, size.height / 2) // middle left (the point)
      ..lineTo(size.width - 2, size.height - 2); // bottom right

    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
