import 'package:blood_bank/pages/home_screen.dart';
import 'package:blood_bank/pages/list_donor_screen.dart';
import 'package:blood_bank/pages/request_list_screen%20.dart';
import 'package:blood_bank/services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NavScreen extends StatefulWidget {
  const NavScreen({super.key});

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {
  final UserService _userService = UserService();
  String? userName = ''; // Variable to hold the user's name or email
  bool _isLoading = true; // Loading state to show while fetching user data

  @override
  void initState() {
    super.initState();
    _loadUserProfile(); // Load the user profile when the screen is initialized
  }

  // Method to load the user profile (full name or email)
  void _loadUserProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // Fetch user data from Firestore
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          var userData = doc.data() as Map<String, dynamic>;
          setState(() {
            // Check if fullName is available; otherwise, fallback to email
            userName = userData['fullName'] ?? user.email;
            _isLoading = false; // Stop loading after user data is fetched
          });
        }
      } catch (e) {
        setState(() {
          userName = user.email; // Fallback to email if fetching fullName fails
          _isLoading = false;
        });
      }
    }
  }

  int _selectedIndex = 0;

  final List<String> _titles = [
    'Home', // Title for HomeScreen
    'Donor List', // Title for ListDonorScreen
    'Request Blood', // Title for RequestScreen
  ];

  final List<Widget> _pages = [
    const HomeScreen(),
    const ListDonorScreen(),
    const RequestListScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateTo(String route) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
        title: Text(_titles[
            _selectedIndex]), // Set title dynamically based on selected screen
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xffb51837),
                    Color(0xff301939),
                  ],
                ),
              ),
              child: Text(
                'Admin Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            // Display the current user's name or email in the drawer header
            if (_isLoading)
              const Center(
                  child:
                      CircularProgressIndicator()) // Show loading while fetching user info
            else
              ListTile(
                title: Text(
                    userName ?? 'Loading...'), // Display user name or email
                subtitle: const Text('Logged in'),
                leading: const Icon(Icons.account_circle),
              ),
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text('Register City'),
              onTap: () => _navigateTo('/register-city'),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Update Profile'),
              onTap: () => _navigateTo('/update-profile'),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              onTap: () => _navigateTo('/change-password'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/welcome', (route) => false);
              },
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xffb51837),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Donors'),
          BottomNavigationBarItem(
              icon: Icon(Icons.bloodtype), label: 'Request'),
        ],
      ),
    );
  }
}
