import 'package:flutter/material.dart';
import 'package:foodplanner/components/image.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:google_fonts/google_fonts.dart';

class PictogramTile extends StatelessWidget {
  final Pictogram pictogram;
  final VoidCallback onTap;

  const PictogramTile({
    super.key,
    required this.pictogram,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFFFBF8F5),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFF505050)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FoodImage(
                foodImageId: pictogram.imageId,
                width: 90,
                height: 90,
                borderRadius: 8,
              ),
              const SizedBox(height: 6),
              Text(
                style: GoogleFonts.lexend(fontSize: 18),
                pictogram.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      )
    );
  }
}