import 'package:flutter/material.dart';
import 'package:location/location.dart';
import '../widgets/drawer_menu.dart'; // Import the DrawerMenu

class ReportSymptomsScreen extends StatefulWidget {
  const ReportSymptomsScreen({super.key});

  @override
  State<ReportSymptomsScreen> createState() => _ReportSymptomsScreenState();
}

class _ReportSymptomsScreenState extends State<ReportSymptomsScreen> {
  // Symptoms options
  final Map<String, bool> _symptoms = {
    'Fever': false,
    'Cough': false,
    'Diarrhea': false,
    'Vomiting': false,
    'Fatigue': false,
    'Abdominal Pain': false,
  };

  String? _severity;
  final TextEditingController _durationController = TextEditingController(text: '1');
  double? _latitude;
  double? _longitude;
  final Location _location = Location();
  bool _gettingLocation = false;

  Future<void> _getCurrentLocation() async {
    setState(() => _gettingLocation = true);

    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        setState(() => _gettingLocation = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled.')),
        );
        return;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        setState(() => _gettingLocation = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied.')),
        );
        return;
      }
    }

    try {
      final locData = await _location.getLocation();
      setState(() {
        _latitude = locData.latitude;
        _longitude = locData.longitude;
        _gettingLocation = false;
      });
    } catch (e) {
      setState(() => _gettingLocation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    }
  }

  void _submitReport() {
    final selectedSymptoms =
    _symptoms.entries.where((e) => e.value).map((e) => e.key).toList();
    if (selectedSymptoms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one symptom.')),
      );
      return;
    }
    if (_severity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select severity.')),
      );
      return;
    }
    final duration = int.tryParse(_durationController.text);
    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid duration in days.')),
      );
      return;
    }
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please get your current location.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Submitted'),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text('Symptoms: ${selectedSymptoms.join(', ')}'),
              Text('Severity: $_severity'),
              Text('Duration: $duration day(s)'),
              Text('Location: ($_latitude, $_longitude)'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );

    setState(() {
      _symptoms.updateAll((key, value) => false);
      _severity = null;
      _durationController.text = '1';
      _latitude = null;
      _longitude = null;
    });
  }

  Widget _buildSymptomsCheckboxes() {
    return Wrap(
      spacing: 20,
      runSpacing: 5,
      children: _symptoms.keys.map((key) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: _symptoms[key],
              onChanged: (val) => setState(() => _symptoms[key] = val ?? false),
            ),
            Text(key),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSeverityRadios() {
    const severities = ['Mild', 'Moderate', 'Severe'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: severities.map((sev) {
        return Row(
          children: [
            Radio<String>(
              value: sev,
              groupValue: _severity,
              onChanged: (val) => setState(() => _severity = val),
            ),
            Text(sev),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Symptoms'),
        backgroundColor: Colors.teal[400],
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(), // Open Drawer
          ),
        ),
      ),
      drawer: const DrawerMenu(), // <-- ADDED DRAWER HERE
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Symptoms',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Fill out the form below to report health symptoms. This information is crucial for early outbreak detection.',
                ),
                const SizedBox(height: 20),
                const Text('Symptoms', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Select all symptoms that apply.',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                _buildSymptomsCheckboxes(),
                const SizedBox(height: 20),
                const Text('Severity', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildSeverityRadios(),
                const SizedBox(height: 20),
                const Text('Duration (in days)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: _durationController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 20),
                const Text('GPS Location', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _gettingLocation ? null : _getCurrentLocation,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(_gettingLocation
                      ? 'Getting Location...'
                      : 'Get Current Location'),
                  style: ElevatedButton.styleFrom(
                    padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          hintText: _latitude?.toStringAsFixed(6) ?? '',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                          hintText: _longitude?.toStringAsFixed(6) ?? '',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Automatically capture the location of this health report.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitReport,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      backgroundColor: Colors.teal[400],
                    ),
                    child: const Text(
                      'Submit Report',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
