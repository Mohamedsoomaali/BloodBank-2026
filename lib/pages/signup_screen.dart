import 'package:blood_bank/models/city.dart';
import 'package:blood_bank/models/user.dart';
import 'package:blood_bank/services/city_services.dart';
import 'package:blood_bank/services/user_service.dart';
import 'package:blood_bank/utils/loading_indicator.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final CityService _cityService = CityService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  TextEditingController fullNameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController hospitalNameController = TextEditingController();
  TextEditingController contactsController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  String? cityName = '';
  List<City> cities = [];

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  void _loadCities() async {
    setState(() => _isLoading = true);
    try {
      cities = await _cityService.getAllCities();
      cityName = cities.isNotEmpty ? cities.first.name : null;
      print(cityName);
    } catch (e) {
      print("Failed to load cities: $e");
      // Optionally show error to user
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> registerUser() async {
    try {
      final userService = UserService();
      final newUser = AppUser(
        id: '',
        fullName: fullNameController.text,
        mobile: mobileController.text,
        email: emailController.text,
        city: cityName!,
        hospitalName: hospitalNameController.text,
        contacts: contactsController.text,
        address: addressController.text,
      );

      await userService.registerUser(newUser, passwordController.text);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Registration Successful!'),
        backgroundColor: Colors.green,
      ));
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
              colors: [
                Color(0xffb51837),
                Color(0xff661c3a),
                Color(0xff301939)
              ],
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
                  "Admin Registeration  ",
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
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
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
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: fullNameController,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person),
                            hintText: "Enter Full Name",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter your full name' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Mobile",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: mobileController,
                          decoration: const InputDecoration(
                            hintText: "Enter Mobile Number",
                            prefixIcon: Icon(Icons.call),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter your mobile' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Email",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            hintText: "Enter Email",
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter your email' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Password",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            hintText: "Enter Password",
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter your password' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "City",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: cityName,
                          onChanged: (String? newValue) {
                            setState(() {
                              cityName = newValue;
                            });
                          },
                          validator: (value) => value == null ? 'Please select a city' : null,
                          items: cities.map<DropdownMenuItem<String>>((City city) {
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
                          "Hospital Name",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: hospitalNameController,
                          decoration: const InputDecoration(
                            hintText: "Enter Hospital Name",
                            prefixIcon: Icon(Icons.local_hospital_rounded),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter hospital name' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Contacts",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: contactsController,
                          decoration: const InputDecoration(
                            hintText: "Enter Additional Contacts",
                            prefixIcon: Icon(Icons.contact_emergency),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter hospital contacts' : null,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Address",
                          style: TextStyle(color: Color(0xffb51837), fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            hintText: "Enter Address",
                            prefixIcon: Icon(Icons.home),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value!.isEmpty ? 'Please enter hostpital address' : null,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            if (!_formKey.currentState!.validate()) return;

                            setState(() {
                              _isLoading = true; // Start loading
                            });

                            _formKey.currentState!.save();
                            registerUser(); // Call Firebase register method
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            backgroundColor: const Color(0xffb51837),
                          ),
                          child: const Text(
                            "SIGN UP",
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
    // Clean up the controller when the widget is disposed.
    fullNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    hospitalNameController.dispose();
    contactsController.dispose();
    addressController.dispose();
    super.dispose();
  }
}
