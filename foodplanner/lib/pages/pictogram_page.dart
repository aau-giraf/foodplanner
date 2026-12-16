import 'package:flutter/material.dart';
import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/components/search_field.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/services/pictogram_service.dart';
import 'package:foodplanner/services/user_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:foodplanner/components/pictogram_tile.dart';
import 'package:provider/provider.dart';

class PictogramPage extends StatefulWidget{
  const PictogramPage({
    super.key
  });

  @override
  _PictogramPageState createState() => _PictogramPageState();
}

class _PictogramPageState extends State<PictogramPage> {
  final UserService userService = UserService(apiUrl: ApiConfig.baseUrl);
  dynamic _user;
List<Pictogram> allPictograms = [];
List<Pictogram> filteredPictograms = [];
List<Pictogram> majorPictograms = [];
List<Pictogram> printJob = [];
TextEditingController searchController = TextEditingController();
int selectedIndex = 0;
static const double viewportWidth = 1118;
static const double viewportHeight = 468;
static const double gap = 23;
static const int columnsVisible = 7;

final tileWidth = (viewportWidth - gap * (columnsVisible -1)) / columnsVisible;

  @override
  initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _loadPictograms(authProvider);
  }

String? _loadError;

Future<void> _loadPictograms(AuthProvider authProvider) async {
  try {
  final major = await fetchMajorPictograms(authProvider);
  final all = await fetchAllPictograms(authProvider);
  

  if (!mounted) return;

  setState(() {
    majorPictograms = major as List<Pictogram>;
    allPictograms = all as List<Pictogram>;
    filteredPictograms = majorPictograms;
  });
  } catch (error, stackTrace){
    debugPrint('Failed to load pictograms: $error');
    debugPrintStack(stackTrace: stackTrace);

    if (!mounted) return;

    setState(() {
      _loadError = 'Kunne ikke loade piktogrammer, prøv igen';
    });
  }
}


void _filterPictograms(String query) {
  final normalizedQuery = query.trim().toLowerCase();

  setState(() {
    filteredPictograms = majorPictograms
      .where((pictogram) => 
        pictogram.name.toLowerCase().contains(normalizedQuery))
      .toList();
  });
}

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFBF8F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 36, left: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 60),
                    child: 
                      Text('Piktogram Katalog', style: GoogleFonts.lexend(fontSize: 40, color: Color(0xFF505050)))
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 662,
                    height: 47,
                    child: SearchField(
                      controller: searchController,
                      hintText: 'Søg efter Madvare',
                      onChanged: _filterPictograms,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 22, top: 15),
                        child:
                        Material(
                          color: Color(0xFFFBF8F5),
                          elevation: 8,
                          borderRadius: BorderRadius.circular(12),
                          shadowColor: Colors.black54,
                          child:
                          ToggleButtons(
                            constraints: const BoxConstraints(minHeight: 35),
                            borderColor: Color(0xFF7A777E),
                            borderRadius: BorderRadius.circular(12),
                            selectedColor: Color(0xFF505050),
                            fillColor: Color(0xFFFEB755),
                            selectedBorderColor: Color(0xFF7A777E),
                            isSelected: List.generate(6, (index) => index == selectedIndex),
                            onPressed: (index) {setState(() => selectedIndex = index);},
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Alle', style: GoogleFonts.lexend(fontSize: 20))
                                ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Frugt & Grønt', style: GoogleFonts.lexend(fontSize: 20))
                                ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Brød', style: GoogleFonts.lexend(fontSize: 20))
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Mejeri', style: GoogleFonts.lexend(fontSize: 20))
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Pålæg', style: GoogleFonts.lexend(fontSize: 20))
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Andet', style: GoogleFonts.lexend(fontSize: 20))
                              )
                            ],
                          )
                        )   
                    ),
                    SizedBox(height: 15),
                    Container(
                      width: 1152,
                      height: 1,
                      decoration: BoxDecoration(
                        color: Color(0xFF7A777E)
                      ),
                    ),
                  ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    width: viewportWidth,
                    height: viewportHeight,
                    child: _loadError != null
                      ? Center(child: Text(_loadError!))
                      : GridView.builder(
                      scrollDirection: Axis.horizontal,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisExtent: tileWidth,
                        mainAxisSpacing: gap,
                        crossAxisSpacing: gap,
                      ),
                      itemCount: filteredPictograms.length,
                      itemBuilder: (context, index) {
                        return PictogramTile(
                          pictogram: filteredPictograms[index],
                          onTap: () => context.push(
                            '/pictogram-catalog/detail',
                            extra: {
                              'pictogram': filteredPictograms[index],
                              'printJob' : printJob
                              },
                            )
                          );
                      },
                    )
                  )
                ],
              ), 
            ],
          )
        ),
      ),
    );
  }
  
}