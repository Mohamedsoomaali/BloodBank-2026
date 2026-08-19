import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RequestListScreen extends StatefulWidget {
  const RequestListScreen({super.key});

  @override
  _RequestListScreenState createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> {
  bool _isLoading = false;
  List<DocumentSnapshot> _requests = [];
  List<DocumentSnapshot> _filteredRequests = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  // Load Requests from Firestore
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

  // Filter the requests by the search query
  void _filterRequests(String query) {
    setState(() {
      _searchQuery = query;
      _filteredRequests = _requests.where((request) {
        var patientName = (request.data() as Map<String, dynamic>)['patientName'] ?? '';
        return patientName.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    });
  }

  // Navigate to view the donors for a particular request
  void _viewDonors(String requestId) async {
    var request = _filteredRequests.firstWhere((request) => request.id == requestId).data() as Map<String, dynamic>;
    List donators = request['donators'] ?? [];

    // Show the list of donors in a dialog or navigate to another screen
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Donors List"),
          content: donators.isEmpty
              ? const Text("No donors yet.")
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: donators.length,
                    itemBuilder: (context, index) {
                      var donor = donators[index];
                      return ListTile(
                        title: Text(donor['name']),
                        subtitle: Text('Phone: ${donor['phone']}, Blood Type: ${donor['bloodType']}'),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: TextFormField(
                decoration: InputDecoration(
                  labelText: 'Search by patient name',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (query) => _filterRequests(query),
              ),
            ),

            // Loading indicator or request list
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRequests.isEmpty
                    ? const Center(child: Text('No requests found'))
                    : Expanded(
                        child: Scrollbar(
                          child: ListView.builder(
                            itemCount: _filteredRequests.length,
                            itemBuilder: (context, index) {
                              var request = _filteredRequests[index].data() as Map<String, dynamic>;
                              var requestDate = request['requestDate']?.toDate() ?? DateTime.now();
                              List donators = request['donators'] ?? [];

                              return Card(
                                color: Colors.white,
                                elevation: 5,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        request['patientName'] ?? 'No Name',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const Divider(),
                                      Text('Blood Type: ${request['bloodType'] ?? 'Unknown'}'),
                                      Text('City: ${request['city'] ?? 'Unknown'}'),
                                      Text('Request Date: ${requestDate.toLocal().toString().split(' ')[0]}'),
                                      const Divider(),
                                      Text('Total Donors: ${donators.length}', style: const TextStyle(fontWeight: FontWeight.w500)),
                                      const Divider(),
                                      // View Donors Button - bottom right of the card
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            _viewDonors(_filteredRequests[index].id); // Show donors when clicked
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('View Donors'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/request').then((v) => _loadRequests()); // Open the request form
        },
        backgroundColor: const Color(0xffb51837),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
