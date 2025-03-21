import 'package:blood_bank/models/city.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<City>> getAllCities() async {
    final snapshot = await _firestore.collection('cities').orderBy('name').get();
    return snapshot.docs.map((doc) => City.fromFirestore(doc.data() as Map<String, dynamic>, doc.id)).toList();
  }

  Future<void> addCity(String cityName) async {
    await _firestore.collection('cities').add({
      'name': cityName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCity(String docId) async {
    await _firestore.collection('cities').doc(docId).delete();
  }
}
