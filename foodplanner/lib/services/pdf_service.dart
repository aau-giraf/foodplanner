import 'dart:convert';
import 'dart:typed_data';
import 'package:foodplanner/models/pictogram.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:http/http.dart' as http;


Future<http.Response> fetchImage(int id, AuthProvider authProvider, {http.Client? client}) async {
  client??=http.Client();
  final jwtToken = await authProvider.retrieveToken();
  final response = await client.get(Uri.parse('${ApiConfig.baseUrl}/api/Images/GetFoodImage/{$id}'), headers:{
  'Content-Type': 'application/json; charset=UTF-8',
  'Authorization': 'Bearer $jwtToken'
});

if (response.statusCode == 200){
  final data = jsonDecode(response.body);
  return data;
}
else {
  throw Exception('Kunne ikke hente piktogram for print');
}
}



Future<Uint8List> createPdf(List<Pictogram> pictograms, int imageSizeCM, PdfPageFormat formatSize, AuthProvider authProvider, {http.Client? client, bool incldueText = false}) async {   
  final pdf = pw.Document();
  List<dynamic> images = [];
  for (var i=0;i<pictograms.length;i++){
    images.add(fetchImage(pictograms[i].id, authProvider));
  }

  double imageSizePixel = 118.11 * imageSizeCM;

  pdf.addPage(
    pw.MultiPage(
      pageFormat: formatSize,
      build: (_) => [
        pw.Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var i = 0; i < images.length; i++)
            pw.SizedBox(
              width: imageSizePixel,
              height: imageSizePixel,
              child: pw.Column(
                children: [
                  pw.Expanded(
                    child: pw.Image(images[i],fit: pw.BoxFit.contain,)
                    ),
                    if (incldueText)
                      pw.Text(pictograms[i].name, textAlign: pw.TextAlign.center)
                    ,
                ]
              )
            )
          ]
        )
      ]
    )
  );
  return pdf.save();
    
}