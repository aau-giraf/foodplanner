import 'package:flutter/material.dart';
import 'package:foodplanner/components/back_link.dart';
import 'package:foodplanner/components/button.dart';
import 'package:foodplanner/components/image.dart';
import 'package:foodplanner/components/nav_bar.dart';
import 'package:foodplanner/models/meal.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// "Be' om": where a pupil can ask for something for their lunch box.
// The pupil drags lunch items from the row at the top into the box below.
class PupilAskForPage extends StatefulWidget {
  final Meal? lunchBox;

  const PupilAskForPage({super.key, this.lunchBox});

  @override
  State<PupilAskForPage> createState() => _PupilAskForPageState();
}

// One lunch item: its picture and its name.
typedef _LunchItem = ({int? foodImageId, String name});

class _PupilAskForPageState extends State<PupilAskForPage> {
  // Colours
  static const Color _backgroundColor = Color(0xFFFBF8F5);
  static const Color _textColor = Color(0xFF505050);
  static const Color _hintColor = Color(0xFF808080);
  static const Color _titleColor = Color(0xFF000000);
  static const Color _buttonTextColor = Color(0xFFFFFFFF);

  static const double _tileSize = 175;

  TextStyle get _tileTextStyle =>
      GoogleFonts.lexend(fontSize: 24, color: _textColor);

  late final List<_LunchItem> _items = _loadLunchItems();

  final List<int> _requestedItems = [];

  List<_LunchItem> _loadLunchItems() {
    final ingredients = widget.lunchBox?.ingredients ?? [];

    if (ingredients.isEmpty) {
      return List.generate(
        4,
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
    return Scaffold(
      backgroundColor: _backgroundColor,
      bottomNavigationBar: NavBar(currentPageIndex: 1),
      body: DefaultTextStyle(
        style: _tileTextStyle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 36, 48, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackLink(onTap: _goBack),
              _buildGap(87),
              _buildIngredientList(),
              _buildGap(98),
              _buildRequestTitle(),
              _buildRequestRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGap(double height) {
    return Flexible(child: SizedBox(height: height));
  }

  void _goBack() {
    GoRouter.of(context).pop();
  }

  Widget _buildIngredientList() {
    final shownItems = [
      for (int index = 0; index < _items.length; index++)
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
              _buildDraggableTile(shownItems[position]),
          separatorBuilder: (context, position) => const SizedBox(width: 39),
        ),
      ),
    );
  }

  Widget _buildDraggableTile(int index) {
    final tile = _buildTile(_items[index]);

    return Draggable<int>(
      data: index,
      // A drag only starts when the finger moves up or down, so moving
      // sideways still scrolls the row.
      affinity: Axis.vertical,
      // The tile that follows the finger. It is drawn on top of the page,
      // outside the page's text style, so the style is set again here.
      feedback: Material(
        color: Colors.transparent,
        child: DefaultTextStyle(style: _tileTextStyle, child: tile),
      ),
      childWhenDragging: const SizedBox(width: _tileSize, height: _tileSize),
      child: tile,
    );
  }

  Widget _buildRequestTitle() {
    return Center(
      child: Text(
        'Be’ om',
        style: GoogleFonts.lexend(fontSize: 30, color: _titleColor),
      ),
    );
  }

  Widget _buildRequestRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(child: SizedBox()),
        _buildRequestBox(),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 16),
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

  Widget _buildRequestBox() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 607, maxHeight: 218),
        child: DragTarget<int>(
          onAcceptWithDetails: (details) => _addToRequest(details.data),
          builder: (context, _, __) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: _textColor, width: 1.5),
              ),
              child: _requestedItems.isEmpty
                  ? _buildRequestHint()
                  : _buildRequestedItems(),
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

  Widget _buildRequestedItems() {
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
              child: _buildTile(_items[index]),
            );
          },
          separatorBuilder: (context, position) => const SizedBox(width: 20),
        ),
      ),
    );
  }

  Widget _buildDoneButton() {
    return CustomButton(
      text: 'Færdig',
      customWidth: 171,
      customHeight: 47,
      textStyle: GoogleFonts.lexend(fontSize: 20, color: _buttonTextColor),
      // TODO: Decide what "Færdig" does. It does nothing for now.
      onTab: () {},
    );
  }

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
