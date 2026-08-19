import 'package:blood_bank/models/city.dart';
import 'package:blood_bank/models/donor.dart';
import 'package:blood_bank/pages/ThankYouScreen.dart';
import 'package:blood_bank/services/DonorService.dart';
import 'package:blood_bank/services/city_services.dart';
import 'package:blood_bank/utils/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Import url_launcher

class DonorScreen extends StatefulWidget {
  const DonorScreen({super.key});

  @override
  State<DonorScreen> createState() => _DonorScreenState();
}

class _DonorScreenState extends State<DonorScreen> {
  final CityService _cityService = CityService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  DateTime? lastDonationDate;
  bool availability = false;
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

  void _loadCities() async {
    setState(() => _isLoading = true);
    try {
      cities = await _cityService.getAllCities();
      selectedCity = cities.isNotEmpty ? cities.first.name : null;
    } catch (e) {
      print("Failed to load cities: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> registerDonor() async {
    try {
      final donorService = DonorService();
      final newDonor = Donor(
        name: nameController.text,
        bloodType: selectedBloodType!,
        phone: phoneController.text,
        email: emailController.text,
        city: selectedCity!,
        address: addressController.text,
        lastDonationDate: lastDonationDate,
        availability: availability,
      );

      await donorService.registerDonor(newDonor);

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Donor Registration Successful!'),
        backgroundColor: Colors.green,
      ));

      // Navigate to ThankYouScreen after successful registration
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ThankYouScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'),
        backgroundColor: Colors.red,
      ));
    } finally {
      setState(() {
        _isLoading = false; // Stop loading
      });
    }
  }

  // Method to launch phone dialer
  void _launchPhone(String phone) async {
    final Uri phoneUrl = Uri(scheme: 'tel', path: phone);
    if (await canLaunch(phoneUrl.toString())) {
      await launch(phoneUrl.toString());
    } else {
      throw 'Could not launch phone number $phone';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingIndicator(
      isLoading: _isLoading,
      child: Scaffold(
        body: Container(
          padding: const EdgeInsets.only(top: 50),
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffb51837), Color(0xff661c3a), Color(0xff301939)],
              begin: Alignment.topLeft,
              end: Alignment.topRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 30),
                child: Text(
                  "Donor Registration",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                  width: MediaQuery.of(context).size.width,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        const Text(
                          "Full Name",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person),
                            hintText: "Enter Full Name",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Please enter donor name' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Phone Number",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: phoneController,
                          decoration: const InputDecoration(
                            hintText: "Enter Phone Number",
                            prefixIcon: Icon(Icons.call),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty
                              ? 'Please enter phone number'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Email",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            hintText: "Enter Email",
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Please enter email' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Address",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            hintText: "Enter Address",
                            prefixIcon: Icon(Icons.home),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Please enter address' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "City",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCity,
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedCity = newValue;
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Please select a city' : null,
                          items:
                              cities.map<DropdownMenuItem<String>>((City city) {
                            return DropdownMenuItem<String>(
                              value: city.name,
                              child: Text(city.name),
                            );
                          }).toList(),
                          decoration: const InputDecoration(
                            labelText: 'City',
                            prefixIcon: Icon(Icons.location_city),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Blood Type",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedBloodType,
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedBloodType = newValue;
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Please select blood type' : null,
                          items: bloodTypes.map<DropdownMenuItem<String>>(
                              (String bloodType) {
                            return DropdownMenuItem<String>(
                              value: bloodType,
                              child: Text(bloodType),
                            );
                          }).toList(),
                          decoration: const InputDecoration(
                            labelText: 'Blood Type',
                            prefixIcon: Icon(Icons.bloodtype),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Last Donation Date",
                          style:
                              TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          readOnly: true,
                          decoration: InputDecoration(
                            hintText: lastDonationDate != null
                                ? lastDonationDate!
                                    .toLocal()
                                    .toString()
                                    .split(' ')[0]
                                : "Select Date",
                            prefixIcon: const Icon(Icons.punch_clock),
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
                                lastDonationDate = pickedDate;
                              });
                            }
                          },
                          validator: (value) {
                            if (lastDonationDate == null) {
                              return 'Please select a donation date';
                            }
                            if (lastDonationDate!.isAfter(DateTime.now())) {
                              return 'Donation date cannot be greater than today';
                            }
                            final now = DateTime.now();
                            final difference =
                                now.difference(lastDonationDate!).inDays;

                            if (difference < 90) {
                              return 'You must wait at least 3 months between donations';
                            }

                            return null; // No error if date is valid
                          },
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: const Text('Available for Donation'),
                          value: availability,
                          onChanged: (value) {
                            setState(() {
                              availability = value;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            if (!_formKey.currentState!.validate()) return;

                            setState(() {
                              _isLoading = true;
                            });

                            _formKey.currentState!.save();
                            registerDonor();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            backgroundColor: const Color(0xffb51837),
                          ),
                          child: const Text(
                            "REGISTER",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }
}
