import 'package:blood_bank/models/city.dart';
import 'package:blood_bank/services/city_services.dart';
import 'package:flutter/material.dart';
import 'package:blood_bank/utils/loading_indicator.dart';

class ListCityScreen extends StatefulWidget {
  const ListCityScreen({super.key});

  @override
  _ListCityScreenState createState() => _ListCityScreenState();
}

class _ListCityScreenState extends State<ListCityScreen> {
  final CityService _cityService = CityService();
  final TextEditingController _cityController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return LoadingIndicator(
      isLoading: _isLoading,
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: const Text('Cities'),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.add,
                color: Colors.white,
              ),
              onPressed: () => _showAddCityDialog(),
            ),
          ],
        ),
        body: FutureBuilder<List<City>>(
          future: _cityService.getAllCities(), // <- use the Future method
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No cities available'));
            }

            return ListView.separated(
              itemCount: snapshot.data!.length,
              separatorBuilder: (context, index) => const Divider(color: Colors.grey),
              itemBuilder: (context, index) {
                var city = snapshot.data![index];
                return ListTile(
                  title: Text(city.name, style: const TextStyle(color: Colors.black)),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red[800]),
                    onPressed: () => _confirmDeleteCity(city.id, city.name),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showAddCityDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New City'),
          content: TextField(
            controller: _cityController,
            decoration: const InputDecoration(hintText: 'Enter city name'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (_cityController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('City name cannot be empty.'),
                    backgroundColor: Colors.red,
                  ));
                  return;
                }
                setState(() => _isLoading = true);
                _cityService.addCity(_cityController.text.trim()).then((_) {
                  Navigator.of(context).pop();
                  _cityController.clear();
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Failed to add city: $error'),
                    backgroundColor: Colors.red,
                  ));
                }).whenComplete(() => setState(() => _isLoading = false));
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteCity(String id, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete City'),
          content: Text('Are you sure you want to delete $name?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _isLoading = true);
                _cityService.deleteCity(id).then((_) {
                  Navigator.of(context).pop();
                }).catchError((error) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Failed to delete city: $error'),
                    backgroundColor: Colors.red,
                  ));
                }).whenComplete(() => setState(() => _isLoading = false));
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}
