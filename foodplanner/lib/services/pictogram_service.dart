import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


String commaSeparate(List<String> elements) {
  return elements.join(', ');
}

Future<Pictogram> fetchPictograms(String name, AuthProvider authProvider, {http.Client? client}) async {
  client??=http.Client();
  final jwtToken = await authProvider.retrieveToken();
  final response = await client.get(Uri.parse('${ApiConfig.baseUrl}/api/Category/GetAll').replace(queryParameters: {'name': name}),headers:
  {
    'Content-Type' : 'application/json; charset=UTF-8',
    'Authorization' : 'beare $jwtToken'
    });

  if (response.statusCode == 200){
    final data = jsonDecode(response.body);
    return data;
  }
  else {
    throw Exception('Kunne ikke hente piktogram');
  }
}

Future<List<Pictogram>> fetchAllPictograms(AuthProvider authProvider, {http.Client? client}) async {
  client??=http.Client();
  final jwtToken = await authProvider.retrieveToken();
  final response = await client.get(Uri.parse('${ApiConfig.baseUrl}/api/Category/GetAll'), headers: {
    'Content-Type' : 'application/json; charset=UTF-8',
    'Authorization' : 'beare $jwtToken'
  });

  if (response.statusCode == 200){
    final data = jsonDecode(response.body);
    return data;
  }
  else {
    throw Exception('Kunne ikke hente piktogrammer');
  }
}

Future<List<Pictogram>> fetchMajorPictograms(AuthProvider authProvider, {http.Client? client}) async {
  final pictograms = await fetchAllPictograms(authProvider, client: client);
  final seenNames = <String>{};

  return pictograms.where((pictogram) {
    final comparisonName = pictogram.name.trim().toLowerCase();
    return seenNames.add(comparisonName);
  }).toList();
}

Future<List<Pictogram>> addToPrintListAndReturn (List<Pictogram> printJob, List<Pictogram> additions) async {
  printJob.addAll(additions);
  return printJob;
}
