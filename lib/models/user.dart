class AppUser {
  final String id;
  final String fullName;
  final String mobile;
  final String email;
  final String city;
  final String hospitalName;
  final String contacts;
  final String address;

  AppUser({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.email,
    required this.city,
    required this.hospitalName,
    required this.contacts,
    required this.address,
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String documentId) {
    return AppUser(
      id: documentId,
      fullName: data['fullName'] ?? '',
      mobile: data['mobile'] ?? '',
      email: data['email'] ?? '',
      city: data['city'] ?? '',
      hospitalName: data['hospitalName'] ?? '',
      contacts: data['contacts'] ?? '',
      address: data['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'city': city,
      'hospitalName': hospitalName,
      'contacts': contacts,
      'address': address,
    };
  }
}
