import 'package:blood_bank/models/donor.dart';
import 'package:blood_bank/services/DonorService.dart';
import 'package:blood_bank/utils/loading_indicator.dart';
import 'package:flutter/material.dart';

class ListDonorScreen extends StatefulWidget {
  const ListDonorScreen({super.key});

  @override
  _ListDonorScreenState createState() => _ListDonorScreenState();
}

class _ListDonorScreenState extends State<ListDonorScreen> {
  final DonorService _donorService = DonorService();
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedBloodType = '';
  List<Donor> _donors = [];
  List<Donor> _filteredDonors = [];

  // Blood types for filter buttons
  final List<String> _bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-'
  ];

  @override
  void initState() {
    super.initState();
    _loadDonors();
  }

  // Load donors from the service
  void _loadDonors() async {
    setState(() {
      _isLoading = true;
    });
    try {
      _donors = await _donorService.getAllDonors();
      _filteredDonors = _donors; // Initially show all donors
    } catch (e) {
      print('Error loading donors: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Filter donors based on search query and selected blood type
  void _filterDonors() {
    setState(() {
      _filteredDonors = _donors.where((donor) {
        final matchesBloodType = _selectedBloodType.isEmpty || donor.bloodType == _selectedBloodType;
        final matchesSearchQuery = _searchQuery.isEmpty || donor.name.toLowerCase().contains(_searchQuery.toLowerCase()) || donor.phone.contains(_searchQuery);
        return matchesBloodType && matchesSearchQuery;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoadingIndicator(
        isLoading: _isLoading,
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (query) {
                  setState(() {
                    _searchQuery = query;
                  });
                  _filterDonors();
                },
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ),

            // Blood Type Tabs
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _bloodTypes.map((bloodType) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedBloodType = _selectedBloodType == bloodType ? '' : bloodType;
                          });
                          _filterDonors();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedBloodType == bloodType ? Colors.red : Colors.red.shade100, // Highlight selected blood type
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          bloodType,
                          style: TextStyle(
                            color: _selectedBloodType == bloodType ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // ListView of Donors
            Expanded(
              child: ListView.separated(
                itemCount: _filteredDonors.length,
                separatorBuilder: (context, index) => const Divider(
                  color: Colors.grey,
                  height: 1,
                  thickness: 1,
                ),
                itemBuilder: (context, index) {
                  var donor = _filteredDonors[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    leading: const CircleAvatar(
                      backgroundImage: NetworkImage(
                        'https://via.placeholder.com/150', // Replace with donor's actual image URL
                      ),
                      radius: 30,
                    ),
                    title: Text(
                      donor.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.phone, color: Colors.green),
                            const SizedBox(width: 5),
                            Text(donor.phone, style: TextStyle(color: Colors.grey[700])),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.red),
                            const SizedBox(width: 5),
                            Text(donor.address, style: TextStyle(color: Colors.grey[700])),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      // Navigate to donor details screen if needed
                    },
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
