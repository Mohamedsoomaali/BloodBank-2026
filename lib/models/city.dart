class City {
  final String id;
  final String name;
  City({required this.id, required this.name});
  factory City.fromFirestore(Map<String, dynamic> firestoreData, String documentId) {
    return City(
      id: documentId,
      name: firestoreData['name'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'name': name,
    };
  }
}
