import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class TitledCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const TitledCard({super.key, required this.title, this.children = const []});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.lexend(fontSize: 30, color: const Color(0xFF505050))),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
