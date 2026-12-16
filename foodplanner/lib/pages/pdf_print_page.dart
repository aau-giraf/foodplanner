import 'package:flutter/material.dart';
import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:foodplanner/services/pdf_service.dart';
import 'package:pdf/pdf.dart';
import 'package:foodplanner/components/nav_bar.dart';

class PdfPrintPage extends StatefulWidget {

  const PdfPrintPage({
    super.key,
    required this.printJob,
  });
  
  final List<Pictogram> printJob;

  @override
  _PdfPrintPageState createState() => _PdfPrintPageState();
}

class _PdfPrintPageState extends State<PdfPrintPage>{
  String baseUrl = ApiConfig.baseUrl;
  int selectedSize = 1;
  bool includeText = false;
  String papirSize = 'A4';
  final authProvider = AuthProvider();
  PdfPageFormat papirFormat = PdfPageFormat.a4;

  Future<void> _createPdf() async {
    papirFormat = papirSize == 'A5' ? PdfPageFormat.a5 
                : papirSize == 'A3' ? PdfPageFormat.a3 
                : PdfPageFormat.a4;
    await createPdf(
      widget.printJob.expand((pictogram) => pictogram.tags).cast<Pictogram>().toList(),
      selectedSize,
      papirFormat,
      authProvider);
  }


  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFBF8F5),
      body:
      Padding(
        padding: const EdgeInsets.only(left: 60, top: 60),
        child:
      Row(
        children: [
          Expanded(//LEFT
            child: Column(
              children:[
                Text('Piktogram Katalog', style: GoogleFonts.lexend(fontSize: 40, color: Color(0xFF505050))),
                Container(
                  width: 368,
                  height: 1,
                  decoration: BoxDecoration(
                    color: Color(0xFF7A777E)
                  ),
                ),
                SizedBox(height: 27),
                Text('Piktogrammer til print', style: GoogleFonts.lexend(fontSize: 40, color: Color(0xFF505050))),
                SizedBox(height: 85,),
                Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 360,
                          child:
                        Text('Piktogram størrelse:', style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)))),
                        SizedBox(width: 10),
                        DropdownButton<int>(
                          value: selectedSize,
                          items: [
                            DropdownMenuItem(value: 1, child: Text('1x1',style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)))),
                            DropdownMenuItem(value: 2, child: Text('2x2',style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)))),
                            DropdownMenuItem(value: 3, child: Text('3x3',style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)))),
                            ],
                            onChanged: (value) {if (value != null) {setState(() => selectedSize = value);}},
                            )
                ,],),
                SizedBox(height: 25),
                Row(
                  children: [
                    SizedBox(
                      width: 360,
                      child:
                        Text('Piktogram med tekst:', style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)))),
                        SizedBox(width: 10),
                          IconButton(
                            onPressed: () => setState(()=> includeText = !includeText),
                            icon: Icon(
                              includeText ? Icons.check_box : Icons.check_box_outline_blank,
                              size: 33
                            )
                          )
                        
                        ],
                        ),
                SizedBox(height: 25),
                Row(
                  children: [
                    SizedBox(
                      width: 360,
                      child:
                        Text('Papirstørrelse:', style: GoogleFonts.lexend(fontSize: 28))),
                        SizedBox(width: 10),
                        DropdownButton<String>(
                          value: papirSize,
                          items: [
                            DropdownMenuItem(value: 'A5', child: Text('A5', style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)),)),
                            DropdownMenuItem(value: 'A4', child: Text('A4', style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)),)),
                            DropdownMenuItem(value: 'A3', child: Text('A3', style: GoogleFonts.lexend(fontSize: 28, color: Color(0xFF505050)),)),
                            ],
                            onChanged: (value) {if (value != null){setState(() => papirSize = value);}},
                            )],),                            
                          ],
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 66),
                          child:
                        ElevatedButton.icon(
                              onPressed: _createPdf,
                              label: Text('Gem som PDF', 
                                style: GoogleFonts.lexend(
                                  fontSize: 28, 
                                  color: Color(0xFF505050)
                                  )),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFEB755),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(12)),
                                elevation: 8,
                                shadowColor: Colors.black54,
                              ),
                            ))
                        ]
                        
                      ),
                    ),
                    const SizedBox(width: 10),
                    Transform.translate(
                      offset: const Offset(0,-40),
                      child: Container(
                        width: 1,
                        height: 617,
                        decoration: BoxDecoration(color: Color(0xFF7A777E)),
                )),
                    Expanded(//RIGHT
                      child: Column(
                        children: [

                        ],
                      ),
                    )
                  ],
                )
      ),
      bottomNavigationBar: NavBar(),
      );
  }
}