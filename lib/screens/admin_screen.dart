import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For Clipboard
import '../widgets/drawer_menu.dart';
// import 'package:country_state_city_pro/country_state_city_pro.dart';
// import 'package:indian_state_picker/indian_state_picker.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // Sample summary stats
  final int totalReports = 411;
  final int highRiskAreas = 9;
  final String mostAffected = 'Kamrup, Assam';
  final String lastUpdate = 'Live Data';

  // Sample hotspot data
  final List<Hotspot> hotspots = [
    Hotspot(
      name: 'Sitapur',
      district: 'West Siang, Arunachal Pradesh',
      risk: RiskLevel.high,
      reports: 28,
    ),
    Hotspot(
      name: 'Aizawl',
      district: 'Aizawl, Mizoram',
      risk: RiskLevel.low,
      reports: 5,
    ),
    Hotspot(
      name: 'Rampur',
      district: 'Kamrup, Assam',
      risk: RiskLevel.medium,
      reports: 42,
    ),
  ];

  // Worker management
  final List<Worker> workers = [
    Worker(name: 'Sunita Devi', location: 'Kamrup, Assam', reportsFiled: 120),
    Worker(name: 'Priya Sharma', location: 'West Siang, Arunachal Pradesh', reportsFiled: 35),
  ];

  // Download filters
  String? selectedState = 'Mizoram';
  String? selectedDistrict = 'West Siang';
  String? selectedWard = 'Ward 2';

  // Form controllers for adding worker
  final _workerNameController = TextEditingController();
  final _workerLocController = TextEditingController();

  @override
  void dispose() {
    _workerNameController.dispose();
    _workerLocController.dispose();
    super.dispose();
  }

  // Generate CSV from filters or hotspot data (demo)
  String generateCsv({String? state, String? district, String? ward}) {
    // In real app, fetch and generate CSV server-side or from local DB.
    final rows = <List<String>>[
      ['name', 'district', 'state', 'ward', 'report_count', 'risk_level'],
      ['Rampur', 'Kamrup', state ?? 'Unknown', ward ?? 'Ward 1', '42', 'Medium'],
      ['Sitapur', district ?? 'Unknown', state ?? 'Unknown', ward ?? 'Ward 2', '28', 'High'],
      ['Aizawl', 'Aizawl', state ?? 'Mizoram', ward ?? 'Ward 3', '5', 'Low'],
    ];

    final csv = rows.map((r) => r.map((c) {
      if (c.contains(',') || c.contains('"')) {
        return '"${c.replaceAll('"', '""')}"';
      } else {
        return c;
      }
    }).join(',')).join('\n');

    return csv;
  }

  Future<void> _showCsvDialog(String csv) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('CSV Preview'),
          content: SingleChildScrollView(
            child: SelectableText(csv),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: csv));
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('CSV copied to clipboard')),
                );
              },
              child: const Text('Copy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _downloadCsv() {
    final csv = generateCsv(state: selectedState, district: selectedDistrict, ward: selectedWard);
    _showCsvDialog(csv);
  }

  void _addWorker() {
    final name = _workerNameController.text.trim();
    final loc = _workerLocController.text.trim();

    if (name.isEmpty || loc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter worker name and location')),
      );
      return;
    }

    setState(() {
      workers.insert(0, Worker(name: name, location: loc, reportsFiled: 0));
      _workerNameController.clear();
      _workerLocController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Worker "$name" added')),
    );
  }

  void _removeWorker(int index) {
    final removed = workers.removeAt(index);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed ${removed.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F6F5),
      appBar: AppBar(
        title: const Text('Admin'),
        backgroundColor: Colors.teal[400],
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black54),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: const [
          SizedBox(width: 8),
        ],
      ),
      drawer: const DrawerMenu(),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildSummaryCards(theme),
          const SizedBox(height: 18),
          _sectionTitle('High-Risk Hotspots', 'Villages and areas with the highest risk levels based on recent reports.'),
          const SizedBox(height: 8),
          for (var h in hotspots) _hotspotCard(h),
          const SizedBox(height: 16),
          _sectionTitle('Regional Risk Map of Northeast India', 'A geographic overview of reports — replace with an interactive map if available.'),
          const SizedBox(height: 8),
          _mapCard(),
          const SizedBox(height: 16),
          _sectionTitle('Download Reports', 'Filter by region to download reports.'),
          const SizedBox(height: 8),
          _downloadCard(),
          const SizedBox(height: 16),
          _sectionTitle('Data Analysis: Reports by District', 'A breakdown of total reports from high-risk areas by district.'),
          const SizedBox(height: 8),
          _chartPlaceholder(),
          const SizedBox(height: 16),
          _sectionTitle('Manage ASHA Workers', 'View, add, or remove ASHA workers from the directory.'),
          const SizedBox(height: 8),
          _manageWorkersCard(),
          const SizedBox(height: 12),
          for (int i = 0; i < workers.length; i++) _workerTile(workers[i], i),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Admin Dashboard',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 6),
        Text(
          'Manage reports and monitor community health data',
          style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(ThemeData theme) {
    return Column(
      children: [
        _statCard(
          title: 'High-Risk Areas',
          value: '$highRiskAreas',
          subtitle: 'Villages with active advisories',
          icon: Icons.shield,
          accentColor: Colors.red.shade200,
        ),
        const SizedBox(height: 12),
        _statCard(
          title: 'Most Affected District',
          value: mostAffected,
          subtitle: 'Highest number of reports',
          icon: Icons.map,
          accentColor: Colors.teal.shade100,
        ),
        const SizedBox(height: 12),
        _statCard(
          title: 'Total Reports (All Time)',
          value: '$totalReports',
          subtitle: 'From high-risk areas',
          icon: Icons.bar_chart,
          accentColor: Colors.teal.shade200,
        ),
        const SizedBox(height: 12),
        _statCard(
          title: 'Last Update',
          value: lastUpdate,
          subtitle: 'Fetched on page load',
          icon: Icons.update,
          accentColor: Colors.grey.shade200,
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 22, color: Colors.black54),
            )
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
    ]);
  }

  Widget _hotspotCard(Hotspot data) {
    final riskColor = _riskColor(data.risk);
    final riskText = _riskText(data.risk);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 6),
          Text(data.district, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Risk Level', style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(riskText, style: TextStyle(color: riskColor, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('Reports', style: TextStyle(color: Colors.black87)),
                Text('${data.reports}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                // Navigate to details or open modal
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('${data.name} details'),
                    content: Text('Reports: ${data.reports}\nRisk: $riskText\nLocation: ${data.district}'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
                    ],
                  ),
                );
              },
              child: const Text('View Details' ),
            ),
          )
        ]),
      ),
    );
  }

  Color _riskColor(RiskLevel r) {
    switch (r) {
      case RiskLevel.high:
        return Colors.red.shade700;
      case RiskLevel.medium:
        return Colors.orange.shade700;
      case RiskLevel.low:
        return Colors.green.shade700;
      default:
        return Colors.grey;
    }
  }

  String _riskText(RiskLevel r) {
    switch (r) {
      case RiskLevel.high:
        return 'High';
      case RiskLevel.medium:
        return 'Medium';
      case RiskLevel.low:
        return 'Low';
      default:
        return 'Unknown';
    }
  }

  Widget _mapCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            color: Colors.grey.shade200,
            height: 160,
            child: const Center(child: Text('Map placeholder - integrate map widget here')),
          ),
        ),
      ),
    );
  }

  Widget _downloadCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0.8,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: selectedState,
            decoration: _inputDecoration('State'),
            items: ['Mizoram', 'Assam', 'Arunachal Pradesh', 'Nagaland']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => selectedState = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedDistrict,
            decoration: _inputDecoration('District'),
            items: ['West Siang', 'Kamrup', 'Bishnupur', 'Kohima']
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) => setState(() => selectedDistrict = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedWard,
            decoration: _inputDecoration('Ward'),
            items: ['Ward 1', 'Ward 2', 'Ward 3'].map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
            onChanged: (v) => setState(() => selectedWard = v),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _downloadCsv,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Download CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2CA58D),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }

  Widget _chartPlaceholder() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SizedBox(
          height: 240,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.bar_chart, size: 36, color: Colors.teal),
                SizedBox(height: 8),
                Text('Chart placeholder', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Integrate a chart library for interactive charts', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _manageWorkersCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Add ASHA Worker', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _workerNameController,
            decoration: _inputDecoration('Worker Name (e.g., Geeta Devi)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _workerLocController,
            decoration: _inputDecoration('Location (e.g., Rampur, Kamrup)'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addWorker,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Worker'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2CA58D),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _workerTile(Worker w, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(w.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(w.location, style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          Text('Reports Filed: ${w.reportsFiled}', style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        trailing: IconButton(
          onPressed: () => _removeWorker(index),
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
        ),
      ),
    );
  }
}

enum RiskLevel { high, medium, low }

class Hotspot {
  final String name;
  final String district;
  final RiskLevel risk;
  final int reports;

  Hotspot({
    required this.name,
    required this.district,
    required this.risk,
    required this.reports,
  });
}

class Worker {
  final String name;
  final String location;
  final int reportsFiled;

  Worker({required this.name, required this.location, required this.reportsFiled});
}