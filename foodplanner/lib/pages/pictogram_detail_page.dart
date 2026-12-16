import 'package:flutter/material.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:foodplanner/services/pictogram_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class PictogramDetailPage extends StatefulWidget{
  const PictogramDetailPage({
    super.key, 
    required this.pictogram, 
    required this.printJob
  });

  final Pictogram pictogram;
  final List<Pictogram> printJob;

  @override
  _PictogramDetailPageState createState() => _PictogramDetailPageState();
}

class _PictogramDetailPageState extends State<PictogramDetailPage> {

late final Pictogram pictogram;
late final List<Pictogram> printJob;
final List<Pictogram> additions = [];

  @override
  void initState(){
    super.initState();
  }

  @override
  void dispose(){
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFBF8F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 36),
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
                  Padding(
                    padding: const EdgeInsets.only(left: 60),
                    child:
                      Container(
                        width: 368,
                        height: 1,
                        decoration: BoxDecoration(
                          color: Color(0xFF7A777E)
                        ),
                      )
                  ),
                  Text(widget.pictogram.name, style: GoogleFonts.lexend(fontSize: 40)),
                  Text('Tryk for at tilføje til print',style: GoogleFonts.lexend(fontSize: 28)),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await addToPrintListAndReturn(printJob, additions);
                      if (!context.mounted) return;
                      context.pop();
                    }, 
                    label: Text('Tilføj og Vælg Flere', style: GoogleFonts.lexend(fontSize: 28))),
                  ElevatedButton.icon(
                    onPressed: (){
                      context.push('/print', extra: widget.printJob);
                    },
                    label: Text('Print Nu', style: GoogleFonts.lexend(fontSize: 28))
                  )
                ],
              ),

            ],
          )
          ),
      )
    );
  }
}