import 'package:foodplanner/auth/auth_provider.dart';
import 'package:foodplanner/models/ingredient.dart';
import 'package:foodplanner/models/pictogram.dart';
import 'package:foodplanner/services/api_config.dart';
import 'package:foodplanner/services/ingredient_services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


List<Pictogram> _decodePictograms(String body){
  final data = jsonDecode(body) as List<dynamic>;
  return data
    .map((item) => Pictogram.fromJson(item as Map<String, dynamic>))
    .toList();
}

String commaSeparate(List<String> elements) {
  return elements.join(', ');
}

Future<List<dynamic>> fetchPictograms(String name, AuthProvider authProvider, {http.Client? client}) async {
  client??=http.Client();
  final jwtToken = await authProvider.retrieveToken();
  final response = await client.get(Uri.parse('${ApiConfig.baseUrl}/api/Category/GetAll').replace(queryParameters: {'name': name}),headers:
  {
    'Content-Type' : 'application/json; charset=UTF-8',
    'Authorization' : 'Bearer $jwtToken',
    });

  if (response.statusCode == 200){
    return _decodePictograms(response.body);
  }
  else {
    throw Exception('Kunne ikke hente piktogram');
  }
}

Future<List<Pictogram>> fetchAllPictograms(AuthProvider authProvider, {http.Client? client}) async{
  client ??= http.Client();
  final jwtToken = await authProvider.retrieveToken();
  final pictograms = <Pictogram>[];

  final ingredientServices = IngredientServices(apiUrl: ApiConfig.baseUrl);

  for (var id = 1;; id++){
    final ingredient = await ingredientServices.fetchIngredient(client, authProvider, id);

    if (ingredient == null) break;
    pictograms.add(Pictogram(
      id: ingredient.id,
      name: ingredient.name,
      imageId: ingredient.foodImageId ?? 0,
    ));
  }
  return pictograms;
}

Future<List<dynamic>> fetchMajorPictograms(AuthProvider authProvider, {http.Client? client}) async {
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
