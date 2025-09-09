import 'package:flutter/material.dart';
import 'package:location/location.dart';
import '../widgets/drawer_menu.dart'; // Import the DrawerMenu

class ReportWaterSourceScreen extends StatefulWidget {
  const ReportWaterSourceScreen({super.key});

  @override
  State<ReportWaterSourceScreen> createState() => _ReportWaterSourceScreenState();
}

class _ReportWaterSourceScreenState extends State<ReportWaterSourceScreen> {
  // Water source types for dropdown
  final List<String> _waterSourceTypes = [
    'Well',
    'River',
    'Lake',
    'Tap',
    'Spring',
    'Other',
  ];

  String? _selectedWaterSourceType;
  final TextEditingController _visualInspectionController = TextEditingController();
  // For photo upload placeholder (file path or bytes can be stored here)
  String? _photoFileName;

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

  void _pickPhoto() async {
    // This is a placeholder for photo picking logic.
    // In a real app, use image_picker or file_picker package.
    // For now, simulate choosing a file by setting a dummy file name.
    setState(() {
      _photoFileName = 'example_photo.jpg';
    });
  }

  void _submitReport() {
    if (_selectedWaterSourceType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a water source type.')),
      );
      return;
    }

    if (_visualInspectionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter visual inspection notes.')),
      );
      return;
    }

    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please get the current location.')),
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
              Text('Water Source Type: $_selectedWaterSourceType'),
              Text('Visual Inspection Notes: ${_visualInspectionController.text.trim()}'),
              Text('Photo: ${_photoFileName ?? 'No photo uploaded'}'),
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
      _selectedWaterSourceType = null;
      _visualInspectionController.clear();
      _photoFileName = null;
      _latitude = null;
      _longitude = null;
    });
  }

  @override
  void dispose() {
    _visualInspectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Water Source'),
        backgroundColor: Colors.teal[400],
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(), // Open Drawer
          ),
        ),
      ),
      drawer: const DrawerMenu(),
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
                  'Report Water Source',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Submit details about a water source. Your report helps in monitoring water quality and safety.',
                ),
                const SizedBox(height: 20),

                // Water Source Type Dropdown
                const Text('Water Source Type', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedWaterSourceType,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  hint: const Text('Select a source type'),
                  items: _waterSourceTypes
                      .map((type) => DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  ))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedWaterSourceType = val),
                ),
                const SizedBox(height: 20),

                // Visual Inspection Notes
                const Text('Visual Inspection Notes', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: _visualInspectionController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    hintText:
                    "Describe the water's color, smell, clarity, and surrounding environment.\nBe as detailed as possible.",
                    hintMaxLines: 4,
                    isDense: true,
                  ),
                  style: const TextStyle(color: Colors.black87),
                ),
                const SizedBox(height: 20),

                // Upload Photo (simulated)
                const Text('Upload Photo', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Choose File'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        backgroundColor: Colors.grey[200],
                        foregroundColor: Colors.black87,
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _photoFileName ?? 'No file chosen',
                        style: TextStyle(
                          color: _photoFileName == null ? Colors.grey : Colors.black87,
                          fontStyle: _photoFileName == null ? FontStyle.italic : FontStyle.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'A photo can provide valuable context.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // GPS Location
                const Text('GPS Location', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _gettingLocation ? null : _getCurrentLocation,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(_gettingLocation ? 'Getting Location...' : 'Get Current Location'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          hintText: _longitude?.toStringAsFixed(6) ?? '',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Automatically capture the location of this water source.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitReport,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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