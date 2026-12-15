import 'dart:developer' as developer;
import 'dart:convert';
import 'package:foodplanner/models/ingredient.dart';
import 'package:foodplanner/models/meal.dart';
import 'package:foodplanner/models/packed_ingredient.dart';
import 'package:http/http.dart' as http;
import '../auth/auth_provider.dart';

class MealService {
  final String apiUrl;

  MealService({required this.apiUrl});

  Future<Meal?> fetchMealData(String date) async {
   developer.log("Fetching meal data for date: $date");
    try {
      final jwtToken = await AuthProvider().retrieveToken();
      final response = await http.get(
        Uri.parse('$apiUrl/api/Meals/GetAllByUser/$date'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isEmpty) {
          return null;
        }
        final Map<String, dynamic> mealData = data[0];
        return Meal.fromJson(mealData);
      } else {
        throw Exception('Failed to load meal data');
      }
    } catch (e) {
     developer.log('Error fetching meal data: $e');
      return null;
    }
  }

  Future<Meal?> fetchMealDataTeacher(String date, int id) async {
   developer.log("Fetching meal data for date: $date");
    try {
      final jwtToken = await AuthProvider().retrieveToken();
      final response = await http.get(
        Uri.parse('$apiUrl/api/Meals/TeacherGetUserMeals/$date/$date/$id'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $jwtToken',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isEmpty) {
          return null;
        }
        final Map<String, dynamic> mealData = data[0];
        return Meal.fromJson(mealData);
      } else {
        throw Exception('Failed to load meal data');
      }
    } catch (e) {
     developer.log('Error fetching meal data: $e');
      return null;
    }
  }

  /// Returns all of one user's meals for a date, for a teacher or admin.
  /// The backend's format here doesn't match Meal.fromJson, so each Meal is
  /// built by hand with only its name, picture and ingredients.
  Future<List<Meal>> fetchAllMealsTeacher(String date, int userId) async {
    final jwtToken = await AuthProvider().retrieveToken();
    final response = await http.get(
      Uri.parse('$apiUrl/api/Meals/TeacherGetUserMeals/$date/$date/$userId'),
      headers: <String, String>{
        'Authorization': 'Bearer $jwtToken',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((meal) => Meal(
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
              ))
          .toList();
    } else if (response.statusCode == 403) {
      throw Exception('Du er ikke autherized til denne funktion');
    } else {
      throw Exception('Madpakker kunne ikke hentes');
    }
  }
}
