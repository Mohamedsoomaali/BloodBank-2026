import 'package:flutter/material.dart';

class DonorScreen extends StatefulWidget {
  @override
  _DonorScreenState createState() => _DonorScreenState();
}

class _DonorScreenState extends State<DonorScreen> {
  final _formKey = GlobalKey<FormState>();

  String? donorId;
  String? name;
  String? bloodType;
  String? phone;
  String? email;
  String? address;
  String? selectedRegion;
  String? selectedCity;
  DateTime? lastDonationDate;
  bool availability = false;

  final List<String> bloodTypes = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];

  final Map<String, List<String>> regions = {
    'Bari': [
      'Bosaso',
      'Carma',
      'Qandala',
      'Iskushuban',
      'Caluula',
      'Bargaal'
    ],
    'Nugaal': [
      'Garoowe',
      'Eyl',
      'Burtinle',
      'Dangorayo',
      'Godobjiran'
    ],
    'Mudug': [
      'Galkacyo',
      'Jariban',
      'Bacaadweyn',
      'Towfiiq',
      'Hobyo'
    ],
    'Sool': [
      'Las Anod',
      'Taleh',
      'Hudun',
      'Xudun',
      'Kalabaydh'
    ],
    'Sanaag': [
      'Badhan',
      'Dhahar',
      'Ceerigaabo',
      'Xingalool',
      'Laasqoray'
    ],
    'Karkaar': [
      'Qardho',
      'Rako',
      'Ufeyn',
      'Bayla',
      'Murcanyo'
    ],
    'Haylaan': [
      'Dahar',
      'Hadaaftimo',
      'Ceelbuh',
      'Xudun'
    ],
  };

  List<String> cities = [];

  void updateCities(String region) {
    setState(() {
      selectedRegion = region;
      cities = regions[region] ?? [];
      selectedCity = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.bloodtype, size: 40, color: Colors.red),
                    SizedBox(height: 5),
                    Text(
                      'Register as a Blood Donor',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      height: 4,
                      width: double.infinity,
                    ),
                    Text(
                      'Join us to save lives by donating blood. '
                      'Please fill out the form below with accurate details.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Donor ID',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.numbers, color: Colors.grey),
                ),
                onSaved: (value) => donorId = value,
              ),

              const SizedBox(height: 16),
              TextFormField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.call, color: Colors.grey),
                ),
                onSaved: (value) => donorId = value,
              ),
              const SizedBox(height: 16),
              TextFormField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person, color: Colors.grey),
                ),
                onSaved: (value) => name = value,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Blood Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.bloodtype, color: Colors.grey),
                ),
                items: bloodTypes
                    .map((type) => DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    bloodType = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Region',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.map, color: Colors.grey),
                ),
                items: regions.keys
                    .map((region) => DropdownMenuItem<String>(
                          value: region,
                          child: Text(region),
                        ))
                    .toList(),
                onChanged: (value) => updateCities(value!),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.location_city, color: Colors.grey),
                ),
                items: cities
                    .map((city) => DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCity = value;
                  });
                },
                value: selectedCity,
              ),
              const SizedBox(height: 16),

              TextFormField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.home, color: Colors.grey),
                ),
                onSaved: (value) => address = value,
              ),
              const SizedBox(height: 16),

              TextFormField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Last Donation Date',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.punch_clock, color: Colors.grey),
                ),
                readOnly: true,
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      lastDonationDate = pickedDate;
                    });
                  }
                },
                controller: TextEditingController(text: lastDonationDate?.toLocal().toString().split(' ')[0]),
              ),

              SwitchListTile(
                title: const Text('Available for Donation'),
                value: availability,
                onChanged: (value) {
                  setState(() {
                    availability = value;
                  });
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                    }
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save, size: 25),
                      SizedBox(
                        width: 20,
                        height: 20,
                      ),
                      Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
