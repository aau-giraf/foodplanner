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
import 'package:foodplanner/models/pupil.dart';
import 'package:foodplanner/models/user_roles.dart';
import 'package:foodplanner/pages/pin_code.dart';
import 'package:foodplanner/routes/paths.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/services/fetch_meal.dart';
import 'package:foodplanner/services/meal_notifier.dart';
import 'package:foodplanner/services/pupil_service.dart';
import 'package:foodplanner/services/school_class_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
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
  int? _lunchBoxImageId; // Parent's photo of today's lunch box, if any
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
      await _loadLunchBoxImage(pupil.pupilId);
    }

    // Step 4: Load today's meal for this pupil.
    setState(() => _mealFuture = _loadTodaysMeal());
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

  /// Finds the photo the parent took of today's lunch box.
  /// If there is no meal today, or it has no photo, the id stays empty
  /// and the placeholder is shown.
  Future<void> _loadLunchBoxImage(int pupilId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final mealService = MealService(apiUrl: ApiConfig.baseUrl);
    final todaysMeal = await mealService.fetchMealDataTeacher(today, pupilId);

    if (!mounted) return;
    setState(() => _lunchBoxImageId = todaysMeal?.foodImageId);
  }

  /// Tells the meal service which pupil and date to show meals for.
  Future<void> _loadTodaysMeal() async {
    await MealNotifier().teacherUpdateChildId(_pupil!.pupilId);
    await MealNotifier().updateDate(DateTime.now());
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
        lunchBoxImageId: _lunchBoxImageId,
        onBack: () => GoRouter.of(context).go(TEACHER_ROOT),
        // TODO: Go to the lunch box content page once it exists.
        onShowContent: () {},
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



// 4. TEACHER VIEW


//   < Tilbage
//
//   +---------+   +-------------+   +-------------+
//   |  photo  |   | Information |   | Madpakke    |
//   +---------+   |             |   |  [preview]  |
//   Name          |             |   | [> Vis      |
//   Class         |             |   |    indhold] |
//                 +-------------+   +-------------+
//
//   [ bottom navigation bar ]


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

// Placeholders until real pupil photos and lunch box photos exist.
  static const String _profilePlaceholder = 'assets/images/Profile_Placeholder.png';
  static const String _lunchBoxPlaceholder = 'assets/images/Lunchpack.png';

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
            child: _buildLunchBoxImage(),
          ),
        ),
        const SizedBox(height: 40),
        ArrowButton(text: 'Vis indhold', onTap: onShowContent),
        const SizedBox(height: 48),
      ],
    );
  }

  /// The parent's photo of the lunch box, or the placeholder if there is none.
  Widget _buildLunchBoxImage() {
    if (lunchBoxImageId == null) {
      return Image.asset(_lunchBoxPlaceholder);
    }
    // FoodImage loads the photo from the server. If loading fails, it shows
    // the same placeholder.
    return FoodImage(
      foodImageId: lunchBoxImageId,
      width: double.infinity,
      height: double.infinity,
      borderRadius: 0,
    );
  }
}
