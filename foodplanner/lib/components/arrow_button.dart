import 'package:flutter/material.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:google_fonts/google_fonts.dart';

/// Orange full-width button from the Figma redesign:
///
///   +--------------------------------+
///   |  >        Vis indhold          |
///   +--------------------------------+
///
/// The chevron sits at the left edge and the text is centred.
/// The text scales down on narrow screens instead of overflowing.
class ArrowButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const ArrowButton({super.key, required this.text, required this.onTap});


  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFE9923),
          foregroundColor: const Color(0xFFF5F5F5),
          elevation: 0, // flat, no shadow
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10), // rounded corners
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Chevron at the left edge.
            Align(
              alignment: Alignment.centerLeft,
              child: SFIcon(
                SFIcons.sf_chevron_forward,
                fontSize: 28,
                color: const Color(0xFFF5F5F5),
              ),
            ),
            // Text in the middle (with room for the chevron on both sides).
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  style: GoogleFonts.lexend(
                    fontSize: 26,
                    color: const Color(0xFFF5F5F5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
