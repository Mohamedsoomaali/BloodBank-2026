import 'package:blood_bank/services/city_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;

  // Variables to hold data from Firestore
  int totalDonors = 0;
  int totalRequests = 0;
  int totalCities = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // Method to fetch data from Firestore
  void _fetchData() async {
    setState(() {
      _isLoading = true; // Show the loading indicator
    });

    try {
      // Fetch Total Donors
      var donorsSnapshot = await FirebaseFirestore.instance.collection('donors').get();
      setState(() {
        totalDonors = donorsSnapshot.docs.length; // Get the number of documents
      });

      // Fetch Total Requests
      var requestsSnapshot = await FirebaseFirestore.instance.collection('requests').get();
      setState(() {
        totalRequests = requestsSnapshot.docs.length; // Get the number of documents
      });

      // Fetch Total Cities
      var citiesSnapshot = await FirebaseFirestore.instance.collection('cities').get();
      setState(() {
        totalCities = citiesSnapshot.docs.length; // Get the number of documents
      });
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() {
        _isLoading = false; // Hide the loading indicator
      });
    }
  }

  // Widget to build a simple stat card
  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 40, color: iconColor),
        title: Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          '$value',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: iconColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Banner Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Icon(Icons.home, size: 40, color: Colors.red),
                  SizedBox(height: 5),
                  Text(
                    'Welcome to Blood Bank',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'This is your dashboard. Here are the statistics of the system.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Total Donors, Requests, and Cities Section
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      // Total Donors Card
                      _buildStatCard(
                        title: 'Total Donors',
                        value: totalDonors,
                        icon: Icons.person,
                        iconColor: Colors.green,
                      ),

                      // Total Requests Card
                      _buildStatCard(
                        title: 'Total Requests',
                        value: totalRequests,
                        icon: Icons.assignment,
                        iconColor: Colors.orange,
                      ),

                      // Total Cities Card
                      _buildStatCard(
                        title: 'Total Cities',
                        value: totalCities,
                        icon: Icons.location_city,
                        iconColor: Colors.blue,
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
