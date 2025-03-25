import 'package:blood_bank/models/user.dart';
import 'package:blood_bank/pages/donor_screen.dart';
import 'package:blood_bank/pages/home_screen.dart';
import 'package:blood_bank/pages/list_donor_screen.dart';
import 'package:blood_bank/pages/request_screen.dart';
import 'package:blood_bank/services/user_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NavScreen extends StatefulWidget {
  const NavScreen({super.key});

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
  }

  int _selectedIndex = 0;

  final List<String> _titles = [
    'Home', // Title for HomeScreen
    'Donor List', // Title for ListDonorScreen
    'Request Blood', // Title for RequestScreen
  ];

  final List<Widget> _pages = [
    HomeScreen(),
    ListDonorScreen(),
    RequestScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _navigateTo(String route) {
    Navigator.pop(context); // close drawer
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
        title: Text(_titles[_selectedIndex]), // Set title dynamically based on selected screen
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
            ListTile(
              leading: Icon(Icons.location_city),
              title: Text('Register City'),
              onTap: () => _navigateTo('/register-city'),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Update Profile'),
              onTap: () => _navigateTo('/update-profile'),
            ),
            ListTile(
              leading: Icon(Icons.lock),
              title: Text('Change Password'),
              onTap: () => _navigateTo('/change-password'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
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
          BottomNavigationBarItem(icon: Icon(Icons.bloodtype), label: 'Request'),
        ],
      ),
    );
  }
}
