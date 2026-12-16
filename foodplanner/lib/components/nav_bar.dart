import 'package:flutter/material.dart';
import 'package:flutter_sficon/flutter_sficon.dart';
import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/config/colors.dart';
import 'package:foodplanner/models/user_roles.dart';
import 'package:go_router/go_router.dart';

class NavBar extends StatefulWidget {
  int currentPageIndex;

  NavBar({super.key, this.currentPageIndex = 1});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  static const _labelColor = Color.fromRGBO(122, 119, 126, 1);
  static const _selectedIconColor = Color.fromRGBO(245, 245, 245, 1);
  static const _backgroundColor = Color.fromRGBO(245, 245, 245, 1);
  static const _indicatorColor = Color.fromRGBO(254, 195, 119, 1);

  final List<Widget> _destinations = [
    NavigationDestination(
      selectedIcon: SFIcon(SFIcons.sf_message_fill, color: _selectedIconColor),
      icon: SFIcon(SFIcons.sf_message),
      label: 'Feedback',
    ),
    NavigationDestination(
      selectedIcon: SFIcon(SFIcons.sf_photo_fill, color: _selectedIconColor),
      icon: SFIcon(SFIcons.sf_photo),
      label: 'Piktogrammer',
    ),
    NavigationDestination(
      selectedIcon: SFIcon(SFIcons.sf_fork_knife, color: _selectedIconColor),
      icon: SFIcon(SFIcons.sf_fork_knife),
      label: 'Madpakke',
    ),
    NavigationDestination(
      selectedIcon: SFIcon(SFIcons.sf_person_fill, color: _selectedIconColor),
      icon: SFIcon(SFIcons.sf_person),
      label: 'Profile',
    ),
    NavigationDestination(
      selectedIcon:
          SFIcon(SFIcons.sf_gearshape_fill, color: _selectedIconColor),
      icon: SFIcon(SFIcons.sf_gearshape),
      label: 'Indstillinger',
    ),
  ];

  void _selectDestination(int index, bool isTeacher, BuildContext context) {
    setState(() => widget.currentPageIndex = index);

    final routes = isTeacher
        ? ['/feedback', '/pictogram-catalog', '/teacher', '/profile', '/settings']
        : ['/', '/profile', '/profile', '/settings'];
    if (index >= 0 && index < routes.length) {
      GoRouter.of(context).go(routes[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomGap = (MediaQuery.sizeOf(context).height * 0.0225)
        .clamp(12.0, 24.0)
        .toDouble();

    return FutureBuilder(
      future: AuthProvider().retrieveRole(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final isTeacher = snapshot.data?.hasRole(Role.teacher) ?? false;
        final isPictogramPage = GoRouterState.of(context).uri.path == '/pictogram-catalog';
        final selectedIndex = isPictogramPage
            ? (isTeacher ? 1 : 0)
            : isTeacher
                ? (widget.currentPageIndex == 0
                    ? 0
                    : widget.currentPageIndex + 1)
                : widget.currentPageIndex;

        return Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: SizedBox(
            width: 1336,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomGap),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    labelTextStyle: const WidgetStatePropertyAll<TextStyle>(
                      TextStyle(
                        fontFamily: 'Lexend',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _labelColor,
                      ),
                    ),
                    iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
                      (states) => states.contains(WidgetState.selected)
                          ? null
                          : const IconThemeData(color: _labelColor),
                    ),
                  ),
                  child: NavigationBar(
                    height: 92,
                    backgroundColor: _backgroundColor,
                    onDestinationSelected: (index) =>
                        _selectDestination(index, isTeacher, context),
                    indicatorColor: _indicatorColor,
                    selectedIndex: selectedIndex,
                    destinations:
                        isTeacher ? _destinations : _destinations.sublist(1),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
