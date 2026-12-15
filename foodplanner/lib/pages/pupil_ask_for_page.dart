import 'package:flutter/material.dart';
import 'package:foodplanner/components/back_link.dart';
import 'package:foodplanner/components/button.dart';
import 'package:foodplanner/components/image.dart';
import 'package:foodplanner/components/nav_bar.dart';
import 'package:foodplanner/models/meal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// "Be' om": where a pupil can ask for something for their lunch box.

class PupilAskForPage extends StatefulWidget {
  final Meal? lunchBox;

  const PupilAskForPage({super.key, this.lunchBox});

  @override
  State<PupilAskForPage> createState() => _PupilAskForPageState();
}


typedef _LunchItem = ({int? foodImageId, String name});

class _PupilAskForPageState extends State<PupilAskForPage> {
  static const Color _backgroundColor = Color(0xFFFBF8F5);
  static const Color _textColor = Color(0xFF505050);
  static const Color _hintColor = Color(0xFF808080);

  static const double _tileSize = 175;
  static const double _tileGap = 39;
  static const int _placeholderTileCount = 4;

  static const double _gapBackToTiles = 87; 
  static const double _gapTilesToTitle = 98; 

  static const double _boxMaxWidth = 607;
  static const double _boxMaxHeight = 218;
  static const double _boxTileGap = 20; // Between the tiles in the box

  static const double _buttonWidth = 171; 
  static const double _buttonHeight = 47;
  static const double _buttonGap = 16; 

  final List<int> _requestedItems = [];


  List<_LunchItem> get _lunchItems {
    final ingredients = widget.lunchBox?.ingredients ?? [];

    if (ingredients.isEmpty) {
      return List.generate(
        _placeholderTileCount,
        (_) => (foodImageId: null, name: 'Madvare'),
      );
    }

    return ingredients
        .map((item) => (
              foodImageId: item.ingredient.foodImageId,
              name: item.ingredient.name,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _lunchItems;

    return Scaffold(
      backgroundColor: _backgroundColor,
      bottomNavigationBar: NavBar(currentPageIndex: 1),
      body: DefaultTextStyle(
        style: GoogleFonts.lexend(fontSize: 24, color: _textColor),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 36, 48, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackLink(onTap: _goBack),
              _buildGap(_gapBackToTiles),
              _buildIngredientList(items),
              _buildGap(_gapTilesToTitle),
              _buildRequestTitle(),
              _buildRequestRow(items),
            ],
          ),
        ),
      ),
    );
  }

  // Empty space with the Figma height. On a smaller screen the space
  // shrinks, so the page still fits above the nav bar.
  Widget _buildGap(double height) {
    return Flexible(child: SizedBox(height: height));
  }

  void _goBack() {
    GoRouter.of(context).pop();
  }

  
  Widget _buildIngredientList(List<_LunchItem> items) {
    // Positions of the items that are not in the box.
    final shownItems = [
      for (int index = 0; index < items.length; index++)
        if (!_requestedItems.contains(index)) index,
    ];

    return Center(
      child: SizedBox(
        height: _tileSize,
        child: ListView.separated(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: shownItems.length,
          itemBuilder: (context, position) =>
              _buildDraggableTile(items, shownItems[position]),
          separatorBuilder: (context, index) =>
              const SizedBox(width: _tileGap),
        ),
      ),
    );
  }

  Widget _buildDraggableTile(List<_LunchItem> items, int index) {
    final tile = _buildTile(items[index]);

    return Draggable<int>(
      data: index,
      affinity: Axis.vertical,
      feedback: Material(
        color: Colors.transparent,
        child: DefaultTextStyle(
          style: GoogleFonts.lexend(fontSize: 24, color: _textColor),
          child: tile,
        ),
      ),
      // What is left in the row while dragging: an empty space, so the
      // other tiles don't move.
      childWhenDragging: const SizedBox(width: _tileSize, height: _tileSize),
      child: tile,
    );
  }


  Widget _buildRequestTitle() {
    return Center(
      child: Text(
        'Be’ om',
        style: GoogleFonts.lexend(fontSize: 30, color: Colors.black),
      ),
    );
  }

  // The box in the middle, with the "Færdig" button to the right of it.
  // The two Expanded take the same width on each side, so the box stays
  // in the middle of the page.
  Widget _buildRequestRow(List<_LunchItem> items) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end, // Button at the bottom
      children: [
        const Expanded(child: SizedBox()),
        _buildRequestBox(items),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(
                left: _buttonGap,
                bottom: _buttonGap,
              ),
              // Only shown when there is something in the box (as in Figma).
              // FittedBox: on a narrow screen the button shrinks to fit.
              child: _requestedItems.isEmpty
                  ? const SizedBox()
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _buildDoneButton(),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoneButton() {
    return CustomButton(
      text: 'Færdig',
      customWidth: _buttonWidth,
      customHeight: _buttonHeight,
      textStyle: GoogleFonts.lexend(fontSize: 20, color: Colors.white),
      // TODO: Decide what "Færdig" does. It does nothing for now.
      onTab: () {},
    );
  }

  // The box the lunch items are dragged into.
  Widget _buildRequestBox(List<_LunchItem> items) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _boxMaxWidth,
          maxHeight: _boxMaxHeight,
        ),
        child: DragTarget<int>(
          onAcceptWithDetails: (details) => _addToRequest(details.data),
          builder: (context, candidateItems, rejectedItems) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: _textColor, width: 1.5),
              ),
              child: _requestedItems.isEmpty
                  ? _buildRequestHint()
                  : _buildRequestedItems(items),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestHint() {
    return Center(
      child: Text(
        'Placer en eller flere\nmadvare her',
        textAlign: TextAlign.center,
        style: GoogleFonts.lexend(fontSize: 28, color: _hintColor),
      ),
    );
  }


  Widget _buildRequestedItems(List<_LunchItem> items) {
    return Center(
      child: SizedBox(
        height: _tileSize,
        child: ListView.separated(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemCount: _requestedItems.length,
          itemBuilder: (context, position) {
            final index = _requestedItems[position];
            return GestureDetector(
              onTap: () => _removeFromRequest(index),
              child: _buildTile(items[index]),
            );
          },
          separatorBuilder: (context, position) =>
              const SizedBox(width: _boxTileGap),
        ),
      ),
    );
  }

  // Each item can only be in the box once.
  void _addToRequest(int index) {
    if (_requestedItems.contains(index)) return;
    setState(() {
      _requestedItems.add(index);
    });
  }

  void _removeFromRequest(int index) {
    setState(() {
      _requestedItems.remove(index);
    });
  }


  // A square picture with the name at the bottom. Same size in the top row
  // and in the box.
  Widget _buildTile(_LunchItem item) {
    return Container(
      width: _tileSize,
      height: _tileSize,
      decoration: BoxDecoration(border: Border.all(color: _textColor)),
      child: Stack(
        children: [
          FoodImage(
            foodImageId: item.foodImageId,
            width: _tileSize,
            height: _tileSize,
            borderRadius: 0,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(item.name, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}
