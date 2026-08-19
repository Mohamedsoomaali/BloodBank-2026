import 'package:blood_bank/models/city.dart';
import 'package:blood_bank/services/city_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddRequestFormScreen extends StatefulWidget {
  const AddRequestFormScreen({super.key});

  @override
  _AddRequestFormScreenState createState() => _AddRequestFormScreenState();
}

class _AddRequestFormScreenState extends State<AddRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false; // This will control the loading indicator
  TextEditingController patientNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController hospitalNameController = TextEditingController();
  DateTime? requestDate;
  String? selectedCity;
  String? selectedBloodType;
  List<City> cities = [];

  final List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  // Load Cities from CityService
  void _loadCities() async {
    setState(() => _isLoading = true);
    try {
      cities = await CityService().getAllCities();
      if (cities.isNotEmpty) {
        setState(() {
          selectedCity = cities.first.name; // Set the first city as default
        });
      }
    } catch (e) {
      print("Failed to load cities: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Method to submit the request
  Future<void> _submitRequest() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true; // Start loading
      });

      // Create a request object with the entered data
      final request = {
        'patientName': patientNameController.text,
        'phone': phoneController.text,
        'bloodType': selectedBloodType,
        'city': selectedCity,
        'hospitalName': hospitalNameController.text,
        'requestDate': requestDate,
        'createdAt': FieldValue.serverTimestamp(), // Save the timestamp
      };

      try {
        // Save the request to Firestore
        await FirebaseFirestore.instance.collection('requests').add(request);

        // Show a success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request Submitted Successfully!')),
        );

        // Navigate back after submission
        Navigator.pop(context); // Go back to the previous screen
      } catch (e) {
        print("Failed to submit request: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit request: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false; // Stop loading
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Request'),
        backgroundColor: const Color(0xffb51837),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Patient Name
              TextFormField(
                controller: patientNameController,
                decoration: const InputDecoration(
                  labelText: 'Patient Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the patient name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone Number
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Blood Type Selection
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Blood Type',
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedBloodType,
                items: bloodTypes.map((bloodType) {
                  return DropdownMenuItem(
                    value: bloodType,
                    child: Text(bloodType),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBloodType = value;
                  });
                },
                validator: (value) => value == null ? 'Please select a blood type' : null,
              ),
              const SizedBox(height: 16),

              // City Selection (using existing cities)
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'City',
                        border: OutlineInputBorder(),
                      ),
                      initialValue: selectedCity,
                      items: cities.map((city) {
                        return DropdownMenuItem(
                          value: city.name,
                          child: Text(city.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCity = value;
                        });
                      },
                      validator: (value) => value == null ? 'Please select a city' : null,
                    ),
              const SizedBox(height: 16),

              // Hospital Name
              TextFormField(
                controller: hospitalNameController,
                decoration: const InputDecoration(
                  labelText: 'Hospital Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the hospital name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Request Date
              TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  hintText: requestDate != null ? requestDate!.toLocal().toString().split(' ')[0] : "Select Date",
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                ),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      requestDate = pickedDate;
                    });
                  }
                },
                validator: (value) {
                  if (requestDate == null) {
                    return 'Please select a request date';
                  }
                  if (requestDate!.isAfter(DateTime.now())) {
                    return 'Request date cannot be greater than today';
                  }
                  return null; // No error if date is valid
                },
              ),
              const SizedBox(height: 16),

              // Submit Button
              ElevatedButton(
                onPressed: _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor: const Color(0xffb51837),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "SUBMIT REQUEST",
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
