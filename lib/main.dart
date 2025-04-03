import 'package:blood_bank/pages/change_password_screen.dart';
import 'package:blood_bank/pages/donor_screen.dart';
import 'package:blood_bank/pages/forgot_password_screen.dart';
import 'package:blood_bank/pages/list_city_screen.dart';
import 'package:blood_bank/pages/navscreen.dart';
import 'package:blood_bank/pages/signup_screen.dart';

import 'package:blood_bank/pages/update_profile_screen.dart';
import 'package:blood_bank/pages/welcome.screen.dart';
import 'package:blood_bank/pages/request_screen.dart';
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
      options: const FirebaseOptions(apiKey: "AIzaSyBGeCtYeh4sAVb0TCFoNiPesfrfcthxXnc", authDomain: "bloodbank-a0669.firebaseapp.com", projectId: "bloodbank-a0669", storageBucket: "bloodbank-a0669.firebasestorage.app", messagingSenderId: "133183340308", appId: "1:133183340308:web:e972f4a6905aab180ecc01", measurementId: "G-22TD4X8V99"),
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
          '/donors': (context) => DonorScreen(),
          '/request': (context) => RequestScreen(),
          '/cities': (context) => ListCityScreen(),
          '/register-city': (context) => ListCityScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/change-password': (context) => const ChangePasswordScreen(),
          '/update-profile': (context) => const UpdateProfileScreen(),
        });
  }
}
