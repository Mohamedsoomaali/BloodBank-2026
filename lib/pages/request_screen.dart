import 'package:flutter/material.dart';

class RequestScreen extends StatefulWidget {
  @override
  _RequestScreenState createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedBloodType;
  String? _selectedRegion;
  String? _selectedCity;
  bool _isEmergency = false;
  String _phoneNumber = '';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Form'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Patient Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the patient name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _phoneNumber = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a phone number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Blood Type',
                  border: OutlineInputBorder(),
                ),
                value: _selectedBloodType,
                items: bloodTypes.map((bloodType) {
                  return DropdownMenuItem(
                    value: bloodType,
                    child: Text(bloodType),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBloodType = value;
                  });
                },
                validator: (value) => value == null ? 'Please select the blood type' : null,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Region',
                  border: OutlineInputBorder(),
                ),
                value: _selectedRegion,
                items: regions.keys.map((region) {
                  return DropdownMenuItem(
                    value: region,
                    child: Text(region),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRegion = value;
                    cities = regions[value] ?? [];
                    _selectedCity = null;
                  });
                },
                validator: (value) => value == null ? 'Please select the region' : null,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
                value: _selectedCity,
                items: cities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                  });
                },
                validator: (value) => value == null ? 'Please select the city' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Hospital Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the hospital name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('Emergency: '),
                  Radio<bool>(
                    value: true,
                    groupValue: _isEmergency,
                    onChanged: (value) {
                      setState(() {
                        _isEmergency = value!;
                      });
                    },
                  ),
                  const Text('Yes'),
                  Radio<bool>(
                    value: false,
                    groupValue: _isEmergency,
                    onChanged: (value) {
                      setState(() {
                        _isEmergency = value!;
                      });
                    },
                  ),
                  const Text('No'),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Request ')),
                    );
                  }
                },
                child: const Text(' Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
