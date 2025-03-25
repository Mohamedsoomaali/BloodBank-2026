class Donor {
  final String name;
  final String phone;
  final String city;
  final String bloodType;
  final String email;
  final String address;
  final bool availability;
  final DateTime? lastDonationDate;

  Donor({
    required this.name,
    required this.phone,
    required this.city,
    required this.bloodType,
    required this.email,
    required this.address,
    required this.availability,
    this.lastDonationDate,
  });

  // Convert Donor object to map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'city': city,
      'bloodType': bloodType,
      'email': email,
      'address': address,
      'availability': availability,
      'lastDonationDate': lastDonationDate?.toIso8601String(),
    };
  }

  // Create Donor from Firestore document
  factory Donor.fromMap(Map<String, dynamic> map) {
    return Donor(
      name: map['name'] ?? 'Unknown', // Default value if null
      phone: map['phone'] ?? 'Unknown', // Default value if null
      city: map['city'] ?? 'Unknown', // Default value if null
      bloodType: map['bloodType'] ?? 'Unknown', // Default value if null
      email: map['email'] ?? 'Unknown', // Default value if null
      address: map['address'] ?? 'Unknown', // Default value if null
      availability: map['availability'] ?? false, // Default value if null
      lastDonationDate: map['lastDonationDate'] != null ? DateTime.parse(map['lastDonationDate']) : null, // Handle null DateTime
    );
  }
}
