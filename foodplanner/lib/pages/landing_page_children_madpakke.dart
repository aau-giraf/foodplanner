import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/components/arrow_button.dart';
import 'package:foodplanner/components/back_link.dart';
import 'package:foodplanner/components/image.dart';
import 'package:foodplanner/components/meal_box.dart';
import 'package:foodplanner/components/nav_bar.dart';
import 'package:foodplanner/components/titled_card.dart';
import 'package:foodplanner/config/text_styles.dart';
import 'package:foodplanner/models/ingredient.dart';
import 'package:foodplanner/models/meal.dart';
import 'package:foodplanner/models/packed_ingredient.dart';
import 'package:foodplanner/models/pupil.dart';
import 'package:foodplanner/models/user_roles.dart';
import 'package:foodplanner/pages/pin_code.dart';
import 'package:foodplanner/routes/paths.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/services/meal_notifier.dart';
import 'package:foodplanner/services/pupil_service.dart';
import 'package:foodplanner/services/school_class_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// The page that shows one pupil.
///
/// - Teachers and admins open it by tapping a pupil in the student list.
///   They see the new design: [PupilInfoTeacherView].
/// - Pupils see it as their home screen (the original meal box view).
class PupilLandingPageMadpakke extends StatefulWidget {
  /// Info about the selected pupil, passed from the student list.
  /// Only 'id' is used. It is empty when a pupil opens their own home screen.
  final Map<String, String> pupil;

  const PupilLandingPageMadpakke({super.key, required this.pupil});

  @override
  State<PupilLandingPageMadpakke> createState() =>
      _PupilLandingPageMadpakkeState();
}

class _PupilLandingPageMadpakkeState extends State<PupilLandingPageMadpakke> {
  final PupilService pupilService = PupilService(apiUrl: ApiConfig.baseUrl);

  UserRoles? _userRole; // Who is logged in
  Pupil? _pupil; // The pupil being shown
  String? _className; // The pupil's class, e.g. "1.J" (teachers/admins only)
  Meal? _lunchBox; // The pupil's lunch box for today (teachers/admins only)
  Future<void>? _mealFuture; // Loading of today's meal

  bool _hasRole(Role role) => _userRole?.hasRole(role) ?? false;
  bool get _isTeacherOrAdmin => _hasRole(Role.teacher) || _hasRole(Role.admin);

  @override
  void initState() {
    super.initState();
    _loadPage();
  }


  Future<void> _loadPage() async {
    // Step 1: Find out who is logged in.
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final role = await authProvider.retrieveRole();
    setState(() => _userRole = role);

    // Step 2: Find out which pupil to show.
    final pupil = await _fetchPupil();
    if (!mounted || pupil == null) return;
    setState(() => _pupil = pupil);

    // Step 3: Teachers/admins also see the class name and lunch box photo.
    if (_isTeacherOrAdmin) {
      await _loadClassName(pupil.classId);
      await _loadLunchBox(pupil);
    }

    // Step 4: Load today's meal for this pupil.
    // Start the loading first, then store it. setState must not get
    // a Future back, so its body is in { } instead of using =>.
    final mealFuture = _loadTodaysMeal();
    if (!mounted) return;
    setState(() {
      _mealFuture = mealFuture;
    });
  }

  /// Returns the pupil to show, depending on who is logged in.
  Future<Pupil?> _fetchPupil() async {
    if (_hasRole(Role.pupil)) {
      // A pupil sees themselves.
      return pupilService.fetchOwnChild();
    }

    if (_hasRole(Role.guardian)) {
      // A parent may have several children; show the first one.
      final children = await pupilService.fetchPupilsByParent();
      return children.isNotEmpty ? children.first : null;
    }

    if (_isTeacherOrAdmin) {
      // The student list passes the pupil's id. Other routes may not.
      final id = widget.pupil['id'];
      if (id != null && id.isNotEmpty) {
        return pupilService.getByPupilId(int.parse(id));
      }
    }

    return null;
  }

  /// The Pupil model only has a class id, so look up the class name.
  /// If the lookup fails, the class name is simply not shown.
  Future<void> _loadClassName(int classId) async {
    try {
      final classService = SchoolClassService(apiUrl: ApiConfig.baseUrl);
      final allClasses = await classService.fetchAllClasses();
      final pupilsClass =
          allClasses.where((c) => c.classId == classId).firstOrNull;

      if (!mounted) return;
      setState(() => _className = pupilsClass?.className);
    } catch (_) {
      // Ignore errors during class name loading.
    }
  }

  // Finds the pupil's lunch box for today: the parent's photo and its items.
  // If none is found, the placeholders are shown.
  
  // lunch boxes are saved under the PARENT, not the pupil, so:
  // 1. find the pupil's parents,
  // 2. get the parents' lunch boxes for today,
  // 3. pick the one with the pupil's name in it, e.g. "Sebastian's Madpakke".
  // The backend's format doesn't match Meal.fromJson, so the Meal is built by hand.
  Future<void> _loadLunchBox(Pupil pupil) async {
    try {
      final apiUrl = ApiConfig.baseUrl;
      final token = await AuthProvider().retrieveToken();
      final headers = {'Authorization': 'Bearer $token'};
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // 1. The pupil's parents.
      final parentsResponse = await http.get(
        Uri.parse('$apiUrl/api/Children/GetParentsByChildId/${pupil.pupilId}'),
        headers: headers,
      );
      final parents = jsonDecode(parentsResponse.body) as List;

      // 2. The parents' lunch boxes for today.
      final meals = [];
      for (final parent in parents) {
        final mealsResponse = await http.get(
          Uri.parse(
              '$apiUrl/api/Meals/TeacherGetUserMeals/$today/$today/${parent['id']}'),
          headers: headers,
        );
        meals.addAll(jsonDecode(mealsResponse.body) as List);
      }

      // 3. The one with the pupil's name in it.
      final firstName = pupil.firstName.toLowerCase();
      final meal = meals
          .where((m) => (m['name'] as String).toLowerCase().contains(firstName))
          .firstOrNull;
      if (meal == null || !mounted) return;

      setState(() {
        _lunchBox = Meal(
          name: meal['name'],
          foodImageId: meal['image_id'],
          ingredients: [
            for (final ingredient in meal['ingredients'])
              PackedIngredient(
                ingredient: Ingredient(
                  name: ingredient['name'],
                  foodImageId: ingredient['image_id'],
                ),
              ),
          ],
        );
      });
    } catch (_) {
      // Something went wrong: keep showing the placeholders.
    }
  }

  /// Tells the meal service which pupil and date to show meals for.
  Future<void> _loadTodaysMeal() async {
    await MealNotifier().teacherUpdateChildId(_pupil!.pupilId);
    await MealNotifier().updateDate(DateTime.now());
  }

  /// "Vis indhold": opens the page that shows what is in the lunch box.
  /// The lunch box is handed over with `extra`, so it isn't loaded twice.
  void _openLunchBoxContent() {
    // push (not go) so "Tilbage" can return to this page.
    GoRouter.of(context).push('/children_se_madpakke', extra: _lunchBox);
  }

  // 2. CHOOSE WHICH SCREEN TO SHOW


  @override
  Widget build(BuildContext context) {
    // Still finding out who is logged in.
    if (_userRole == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Teachers and admins: the new Figma design.
    if (_isTeacherOrAdmin) {
      return PupilInfoTeacherView(
        fullName:
            _pupil == null ? '' : '${_pupil!.firstName} ${_pupil!.lastName}',
        className: _className,
        lunchBoxImageId: _lunchBox?.foodImageId,
        onBack: () => GoRouter.of(context).go(TEACHER_ROOT),
        onShowContent: _openLunchBoxContent,
      );
    }

    // Everyone else (pupils): the original home screen.
    return _buildPupilHomeScreen();
  }

  
  // 3. PUPIL HOME SCREEN (original design, unchanged)
 

  Widget _buildPupilHomeScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          '${_pupil?.firstName} ${_pupil?.lastName}',
          style: AppTextStyles.headline4,
        ),
        actions: [
          IconButton(
            icon: SFIcon(SFIcons.sf_lock_fill),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PinCode()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: FutureBuilder(
                      future: _mealFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return ReusableMealBox();
                        }
                        return CircularProgressIndicator();
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class PupilInfoTeacherView extends StatelessWidget {
  final String fullName;
  final String? className;
  final int? lunchBoxImageId; // null = no photo, show the placeholder
  final VoidCallback onBack;
  final VoidCallback onShowContent;

  const PupilInfoTeacherView({
    super.key,
    required this.fullName,
    this.className,
    this.lunchBoxImageId,
    required this.onBack,
    required this.onShowContent,
  });

  static const Color _backgroundColor = Color(0xFFFBF8F5);
  static const Color _textColor = Color(0xFF505050);

  // Placeholder until real pupil photos exist.
  static const String _profilePlaceholder = 'assets/images/Profile_Placeholder.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      bottomNavigationBar: NavBar(currentPageIndex: 1),
      body: DefaultTextStyle(
        style: GoogleFonts.lexend(fontSize: 40, color: _textColor),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 40, 48, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackLink(onTap: onBack),
              const SizedBox(height: 40),
              // The three columns share the width 20 : 21 : 21, which gives
              // the Figma sizes (photo ~276 wide, cards ~344 wide).
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 20, child: _buildPupilColumn()),
                    const SizedBox(width: 48),
                    Expanded(flex: 21, child: _buildInformationCard()),
                    const SizedBox(width: 48),
                    Expanded(flex: 21, child: _buildMadpakkeCard()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Left column: photo, name and class.
  Widget _buildPupilColumn() {
    return Padding(
      // Lines the photo and name up with the word "Tilbage".
      padding: const EdgeInsets.only(left: BackLink.textIndent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: 1, // square
              child: Image.asset(_profilePlaceholder), //TODO: Replace with real pupil photo once it exists.
            ),
          ),
          const SizedBox(height: 16),
          Text(fullName),
          if (className != null) Text(className!),
        ],
      ),
    );
  }

  /// Middle card. Empty for now.
  Widget _buildInformationCard() {
    return const TitledCard(title: 'Information');
  }

  /// Right card: lunch box preview and "Vis indhold" button.
  Widget _buildMadpakkeCard() {
    return TitledCard(
      title: 'Madpakke',
      children: [
        Flexible(
          child: AspectRatio(
            aspectRatio: 322 / 300,
            // Thin border, same as on the Madpakke content page.
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: _textColor)),
              child: _buildLunchBoxImage(),
            ),
          ),
        ),
        const SizedBox(height: 40),
        ArrowButton(text: 'Vis indhold', onTap: onShowContent),
        const SizedBox(height: 48),
      ],
    );
  }

  /// The parent's photo of the lunch box. FoodImage shows its own
  /// placeholder if there is no photo, while loading, or if loading fails.
  Widget _buildLunchBoxImage() {
    return FoodImage(
      foodImageId: lunchBoxImageId,
      width: double.infinity,
      height: double.infinity,
      borderRadius: 0,
    );
  }
}
