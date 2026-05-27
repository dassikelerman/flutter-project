import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(FoodFinderApp());
}

class FoodFinderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Color(0xFFFAFAFA),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: MainSearchScreen(),
    );
  }
}

class MainSearchScreen extends StatefulWidget {
  @override
  State<MainSearchScreen> createState() => _MainSearchScreenState();
}

class _MainSearchScreenState extends State<MainSearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  List<dynamic> _mealsList = [];
  bool _isSearching = false;
  String _errorText = '';

  Future<void> _searchForMeals(String keyword) async {
    final cleanQuery = keyword.trim();
    if (cleanQuery.isEmpty) return;

    setState(() {
      _isSearching = true;
      _errorText = '';
    });

    final endpoint = Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/search.php?s=$cleanQuery');

    try {
      final serverResponse = await http.get(endpoint);

      if (serverResponse.statusCode == 200) {
        final Map<String, dynamic> parsedJson =
            json.decode(serverResponse.body);
        setState(() {
          _mealsList = parsedJson['meals'] ?? [];
        });
      } else {
        setState(() {
          _errorText = 'Server error occurred (${serverResponse.statusCode})';
          _mealsList = [];
        });
      }
    } catch (exception) {
      setState(() {
        _errorText = 'Connection failed. Please check your network.';
        _mealsList = [];
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Dish Discovery',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _queryController,
                onSubmitted: _searchForMeals,
                decoration: InputDecoration(
                  hintText: 'Search dishes (e.g., chicken, chocolate)...',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search),
                    onPressed: () => _searchForMeals(_queryController.text),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _isSearching
                  ? Center(child: CircularProgressIndicator())
                  : _errorText.isNotEmpty
                      ? Center(
                          child: Text(_errorText,
                              style: TextStyle(color: Colors.red)))
                      : _mealsList.isEmpty && _queryController.text.isNotEmpty
                          ? Center(
                              child: Text(
                                  'No results found for "${_queryController.text}".'))
                          : _mealsList.isEmpty
                              ? Center(
                                  child:
                                      Text('Type a recipe and press search.'))
                              : ListView.builder(
                                  itemCount: _mealsList.length,
                                  itemBuilder: (context, index) {
                                    final meal = _mealsList[index];
                                    return Card(
                                      color: Colors.white,
                                      margin: EdgeInsets.only(bottom: 12),
                                      child: ListTile(
                                        leading: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.network(
                                            meal['strMealThumb'] ?? '',
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Icon(Icons.restaurant),
                                          ),
                                        ),
                                        title: Text(meal['strMeal'] ?? '',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        subtitle: Text(
                                            '${meal['strCategory'] ?? ''} | ${meal['strArea'] ?? ''}'),
                                        trailing: Icon(Icons.arrow_forward_ios,
                                            size: 16),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  MealDetailView(
                                                      selectedMeal: meal),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
            ),
          ],
        ),
      ),
    );
  }
}

class MealDetailView extends StatelessWidget {
  final Map<String, dynamic> selectedMeal;

  MealDetailView({required this.selectedMeal});

  List<String> _extractIngredients() {
    final List<String> gatheredIngredients = [];
    for (int index = 1; index <= 20; index++) {
      final currentIngredient = selectedMeal['strIngredient$index'];
      final currentMeasure = selectedMeal['strMeasure$index'];

      if (currentIngredient != null &&
          currentIngredient.toString().trim().isNotEmpty) {
        final measureString = (currentMeasure != null &&
                currentMeasure.toString().trim().isNotEmpty)
            ? '${currentMeasure.toString().trim()} '
            : '';
        gatheredIngredients
            .add('$measureString${currentIngredient.toString().trim()}');
      }
    }
    return gatheredIngredients;
  }

  @override
  Widget build(BuildContext context) {
    final ingredientsList = _extractIngredients();

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedMeal['strMeal'] ?? 'Details'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  selectedMeal['strMealThumb'] ?? '',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
            SizedBox(height: 24),
            Text('Ingredients:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            ...ingredientsList.map((item) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.check, size: 18, color: Colors.teal),
                      SizedBox(width: 8),
                      Expanded(
                          child: Text(item, style: TextStyle(fontSize: 16))),
                    ],
                  ),
                )),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Divider(),
            ),
            Text('Instructions:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(
              selectedMeal['strInstructions'] ?? 'No instructions available.',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
