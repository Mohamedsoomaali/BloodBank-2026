import 'package:blood_bank/models/donor.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DonorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all donors
  Future<List<Donor>> getAllDonors() async {
    try {
      final querySnapshot = await _firestore.collection('donors').get();
      print(querySnapshot.docs.map((doc) => doc.data()).toList());
      return querySnapshot.docs.map((doc) => Donor.fromMap(doc.data())).toList();
    } catch (e) {
      print("Error fetching donors: $e");
      throw e;
    }
  }

  // Register new donor
  Future<void> registerDonor(Donor donor) async {
    try {
      // Check if the email already exists in the Firestore 'donors' collection
      final querySnapshot = await _firestore.collection('donors').where('email', isEqualTo: donor.email).get();

      if (querySnapshot.docs.isNotEmpty) {
        // If the email already exists, throw an error
        throw Exception('Email is already registered');
      }

      // Save donor info directly in Firestore
      await _firestore.collection('donors').add(donor.toMap());
    } catch (e) {
      print("Error registering donor: $e");
      throw e;
    }
  }

  // Find donor by phone
  Future<Donor?> findByPhone(String phone) async {
    try {
      final querySnapshot = await _firestore.collection('donors').where('phone', isEqualTo: phone).get();

      if (querySnapshot.docs.isNotEmpty) {
        // If a donor with the phone exists, return the Donor object
        var donorData = querySnapshot.docs.first.data();
        return Donor.fromMap(donorData);
      } else {
        // If no donor with that phone exists, return null
        return null;
      }
    } catch (e) {
      print("Error finding donor by phone: $e");
      throw e;
    }
  }
}
