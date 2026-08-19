import 'package:blood_bank/pages/change_password_screen.dart';
import 'package:blood_bank/pages/donor_screen.dart';
import 'package:blood_bank/pages/forgot_password_screen.dart';
import 'package:blood_bank/pages/list_city_screen.dart';
import 'package:blood_bank/pages/navscreen.dart';
import 'package:blood_bank/pages/request_list_screen%20.dart';
import 'package:blood_bank/pages/signup_screen.dart';

import 'package:blood_bank/pages/update_profile_screen.dart';
import 'package:blood_bank/pages/welcome.screen.dart';
import 'package:blood_bank/pages/add_request_form_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await Firebase.initializeApp();
  } else {
    await Firebase.initializeApp(
      options: const FirebaseOptions(apiKey: "AIzaSyCpGrQjkVktKt1NWhm5c7PvvN6aTAH6Vxw", authDomain: "bloodbank-56c65.firebaseapp.com", projectId: "bloodbank-56c65", storageBucket: "bloodbank-56c65.firebasestorage.app", messagingSenderId: "197113538561", appId: "1:197113538561:web:4d799d1464d266eeab7800", measurementId: "G-TR0MBBTXC0"),
    );
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        theme: ThemeData(
          primaryColor: Colors.red,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xff661c3a),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            labelStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            prefixIconColor: Colors.grey,
          ),
          scaffoldBackgroundColor: Colors.white,
        ),
        debugShowCheckedModeBanner: false,
        // 👇 Set the initial route dynamically
        initialRoute: FirebaseAuth.instance.currentUser != null ? '/nav' : '/welcome',
        routes: {
          '/welcome': (context) => const Welcomescreen(),
          '/signup': (context) => const SignUpScreen(),
          '/login': (context) => const SignUpScreen(),
          '/nav': (context) => const NavScreen(),
          '/donors': (context) => const DonorScreen(),
          '/request': (context) => const AddRequestFormScreen(),
          '/list-request': (context) => const RequestListScreen(),
          '/cities': (context) => const ListCityScreen(),
          '/register-city': (context) => const ListCityScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/change-password': (context) => const ChangePasswordScreen(),
          '/update-profile': (context) => const UpdateProfileScreen(),
        });
  }
}
