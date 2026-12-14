import 'package:flutter/material.dart';
import 'package:foodplanner/components/back_link.dart';
import 'package:foodplanner/components/image.dart';
import 'package:foodplanner/components/nav_bar.dart';
import 'package:foodplanner/models/meal.dart';
import 'package:foodplanner/routes/paths.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Show Lunchbox": the photo of a pupil's lunch box and what is in it.
///
/// Opened from "Vis indhold" on the pupil page, which hands over the
/// lunch box. If there is none, placeholders are shown.
class PupilLandingPageSeMadpakke extends StatelessWidget {
  final Meal? lunchBox;

  const PupilLandingPageSeMadpakke({super.key, this.lunchBox});

  static const Color _backgroundColor = Color(0xFFFBF8F5);
  static const Color _textColor = Color(0xFF505050);
  static const Color _orange = Color(0xFFFE9923);
  static const Color _buttonTextColor = Color(0xFFF5F5F5);


  static const double _tileSize = 175;
  static const double _tileGap = 43;
  static const int _placeholderTileCount = 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      bottomNavigationBar: NavBar(currentPageIndex: 1),
      body: DefaultTextStyle(
        style: GoogleFonts.lexend(fontSize: 24, color: _textColor),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 40, 48, 40),
          child: Stack(
            children: [
              // Left and middle: back link, lunch box photo, ingredients.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BackLink(onTap: () => _goBack(context)),
                  const SizedBox(height: 24),
                  Expanded(child: Center(child: _buildLunchBoxPhoto())),
                  const SizedBox(height: 40),
                  Center(child: _buildIngredientTiles()),
                ],
              ),

              // Top right: the two orange buttons.
              Align(
                alignment: Alignment.topRight,
                child: _buildActionButtons(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Back to the pupil page. If the page was opened directly
  /// (nothing to go back to), go to the student list instead.
  void _goBack(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(TEACHER_ROOT);
    }
  }

  // ---------------------------------------------------------------------------
  // LUNCH BOX PHOTO
  // ---------------------------------------------------------------------------

  /// The parent's photo of the lunch box, or a placeholder if there is none.
  Widget _buildLunchBoxPhoto() {
    final photoId = lunchBox?.foodImageId;

    return AspectRatio(
      aspectRatio: 490 / 460, // Figma proportions
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: _textColor)),
        // FoodImage shows its own placeholder if there is no photo,
        // while loading, or if loading fails.
        child: FoodImage(
          foodImageId: photoId,
          width: double.infinity,
          height: double.infinity,
          borderRadius: 0,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INGREDIENT TILES
  // ---------------------------------------------------------------------------

  /// One tile per item in the lunch box. Without a lunch box (or with an
  /// empty one), placeholder tiles are shown instead.
  Widget _buildIngredientTiles() {
    final items = lunchBox?.ingredients ?? [];

    final List<Widget> tiles;
    if (items.isEmpty) {
      tiles = List.generate(
        _placeholderTileCount,
        (_) => _buildTile(foodImageId: null, name: 'Madvare'),
      );
    } else {
      tiles = items
          .map((item) => _buildTile(
                foodImageId: item.ingredient.foodImageId,
                name: item.ingredient.name,
              ))
          .toList();
    }

    // Wrap puts tiles on a new line if there are too many for one row.
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: _tileGap,
      runSpacing: 24,
      children: tiles,
    );
  }

  /// A square picture with the name at the bottom.
  Widget _buildTile({required int? foodImageId, required String name}) {
    return Container(
      width: _tileSize,
      height: _tileSize,
      decoration: BoxDecoration(border: Border.all(color: _textColor)),
      child: Stack(
        children: [
          FoodImage(
            foodImageId: foodImageId,
            width: _tileSize,
            height: _tileSize,
            borderRadius: 0,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(name, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUTTONS
  // ---------------------------------------------------------------------------

  /// "Tilføj madvare" and "Be' om", centred under each other.
  Widget _buildActionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // TODO: Decide where these buttons lead.
        _buildOrangeButton(text: 'Tilføj madvare', width: 252, onTap: () {}),
        const SizedBox(height: 14),
        _buildOrangeButton(text: 'Be’ om', width: 150, onTap: () {}),
      ],
    );
  }

  Widget _buildOrangeButton({
    required String text,
    required double width,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: width,
      height: 61,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _orange,
          foregroundColor: _buttonTextColor,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          text,
          style: GoogleFonts.lexend(fontSize: 24, color: _buttonTextColor),
        ),
      ),
    );
  }
}
