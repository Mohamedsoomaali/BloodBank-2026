import 'package:blood_bank/models/donor.dart';
import 'package:blood_bank/services/DonorService.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PublicRequestScreen extends StatefulWidget {
  const PublicRequestScreen({super.key});

  @override
  _PublicRequestScreenState createState() => _PublicRequestScreenState();
}

class _PublicRequestScreenState extends State<PublicRequestScreen> {
  bool _isLoading = false;
  List<DocumentSnapshot> _requests = [];
  List<DocumentSnapshot> _filteredRequests = [];
  String _searchQuery = '';
  String _donorPhone = '';

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  // Load requests from Firestore
  void _loadRequests() async {
    setState(() {
      _isLoading = true;
    });
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('requests').get();
      setState(() {
        _requests = querySnapshot.docs;
        _filteredRequests = _requests; // Initially show all requests
      });
    } catch (e) {
      print("Failed to load requests: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Filter requests by search query (patient name, city, hospital, and request date)
  void _filterRequests(String query) {
    setState(() {
      _searchQuery = query;
      _filteredRequests = _requests.where((request) {
        var data = request.data() as Map<String, dynamic>;
        var patientName = data['patientName'].toLowerCase();
        var city = data['city'].toLowerCase();
        var hospital = data['hospitalName'].toLowerCase();
        var requestDate = data['requestDate'].toString().toLowerCase(); // Convert request date to string

        // Check if any of the fields match the search query
        return patientName.contains(_searchQuery.toLowerCase()) || city.contains(_searchQuery.toLowerCase()) || hospital.contains(_searchQuery.toLowerCase()) || requestDate.contains(_searchQuery.toLowerCase());
      }).toList();
    });
  }

  // Method to update the request with the donor
  Future<void> _addDonorToRequest(String requestId) async {
    DonorService donorService = DonorService();

    // Find donor by phone
    Donor? donor = await donorService.findByPhone(_donorPhone);
    if (donor == null) {
      // If donor not found, show a message to register
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You are not registered. Please register first.')),
      );
      return;
    }

    var request = _filteredRequests.firstWhere((request) => request.id == requestId).data() as Map<String, dynamic>;
    List donators = request['donators'] ?? [];

    // Check if the donor has already donated to the request
    bool alreadyDonated = false;

    // Loop through the donators array
    for (var donorRef in donators) {
      if (donorRef is DocumentReference) {
        // If the item is a DocumentReference, fetch the donor document
        DocumentSnapshot donorSnapshot = await donorRef.get();

        // Check if the donor's phone matches
        if (donorSnapshot.exists && donorSnapshot['phone'] == _donorPhone) {
          alreadyDonated = true;
          break;
        }
      } else if (donorRef['phone'] == _donorPhone) {
        // If the item is the actual donor data
        alreadyDonated = true;
        break;
      }
    }

    // If the donor has already donated, show an error
    if (alreadyDonated) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You have already donated to this request.')));
      return;
    }

    // Proceed with donation
    try {
      setState(() {
        _isLoading = true;
      });

      // Add the donor's full data to the request's donators array
      await FirebaseFirestore.instance.collection('requests').doc(requestId).update({
        'donators': FieldValue.arrayUnion([
          {
            'name': donor.name,
            'phone': donor.phone,
            'city': donor.city,
            'bloodType': donor.bloodType,
            'email': donor.email,
            'address': donor.address,
            'availability': donor.availability,
            'lastDonationDate': donor.lastDonationDate
          }
        ]), // Save the entire donor data in the donators array
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Successfully donated!')));
    } catch (e) {
      print("Error adding donor: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to donate: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Prompt user for their name and phone number before donating
  Future<void> _promptDonorDetails(String requestId) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Enter Your Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Your Phone'),
                onChanged: (value) {
                  _donorPhone = value;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (_donorPhone.isNotEmpty) {
                  _addDonorToRequest(requestId).then((v) => Navigator.pop(context));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in both fields.')));
                }
              },
              child: const Text('Donate'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: TextFormField(
          decoration: const InputDecoration(
            labelText: 'Search to filter ...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (query) => _filterRequests(query),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Loading indicator or request list
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRequests.isEmpty
                    ? const Center(child: Text('No requests found'))
                    : Expanded(
                        child: ListView.builder(
                          itemCount: _filteredRequests.length,
                          itemBuilder: (context, index) {
                            var request = _filteredRequests[index].data() as Map<String, dynamic>;
                            var requestDate = request['requestDate']?.toDate() ?? DateTime.now(); // Convert Firestore timestamp to DateTime
                            int totalDonors = (request['donators'] ?? []).length; // Count the total number of donors

                            return Card(
                              color: Colors.white,
                              elevation: 5,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(request['patientName']),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Hospital: ${request['hospitalName']}'),
                                    const Divider(),
                                    Text('City: ${request['city']}'),
                                    const Divider(),
                                    Text('Request Date: ${requestDate.toLocal().toString().split(' ')[0]}'),
                                    const Divider(),
                                    Text('Total Donors: $totalDonors'), // Display total donors here
                                    const Divider(),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () {
                                            _promptDonorDetails(_filteredRequests[index].id);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('Donate'),
                                        )
                                      ],
                                    )
                                  ],
                                ),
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
