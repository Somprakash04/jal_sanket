import 'package:flutter/material.dart';
import '../widgets/drawer_menu.dart';
import '../screens/report_symptoms_screen.dart';
import '../screens/report_water_source_screen.dart';
import '../screens/education_screen.dart';

// This file replaces and improves the previous dashboard implementation.
// It contains the DashboardScreen and minimal working placeholder screens
// (Notification, SystemReports, SymptomReports, WaterSourceReports,
// ActiveAdvisories, CommunityHealthScore and Education). Replace these placeholders
// with your existing screen implementations if you already have them in separate files.

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  // Theme colors for this screen
  static const Color primaryGreen = Color(0xFF2CA58D);
  static const Color mutedText = Color(0xFF667F7B);
  static const double borderRadiusValue = 14.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6F5),
      drawer: const DrawerMenu(),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header with gradient background
            _HeaderSection(),
            // White rounded content area overlapping header
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // System Status row (cards)
                        const Text(
                          'System Status',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: isWide ? (width - 64) / 3 : double.infinity,
                              child: _StatusCard(
                                title: 'System Reports',
                                value: '0',
                                indicatorColor: Colors.green,
                                icon: Icons.folder_open,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const SystemReportsScreen()),
                                  );
                                },
                              ),
                            ),
                            SizedBox(
                              width: isWide ? (width - 64) / 3 : double.infinity,
                              child: _StatusCard(
                                title: 'Water Source Reports',
                                value: '0',
                                indicatorColor: Colors.blue,
                                icon: Icons.water_drop,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const WaterSourceReportsScreen()),
                                  );
                                },
                              ),
                            ),
                            SizedBox(
                              width: isWide ? (width - 64) / 3 : double.infinity,
                              child: _StatusCard(
                                title: 'Active Advisories',
                                value: '2',
                                indicatorColor: Colors.orange,
                                icon: Icons.notifications_active,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const ActiveAdvisoriesScreen()),
                                  );
                                },
                              ),
                            ),
                            SizedBox(
                              width: isWide ? (width - 64) / 3 : double.infinity,
                              child: _StatusCard(
                                title: 'Community Health Score',
                                value: '8.2/10',
                                indicatorColor: Colors.green,
                                icon: Icons.show_chart,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const CommunityHealthScoreScreen()),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Quick Actions


                        const SizedBox(height: 20),

                        // Stats Cards (long form cards like original)

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({Key? key}) : super(key: key);

  String _formattedDate() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')} ${_monthName(now.month)}, ${now.year}';
  }

  String _monthName(int m) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return names[m - 1];
  }

  // A quick heuristic: consider day hours as clear weather, night as cloudy.
  // Replace this with your actual weather data when available.
  bool _isWeatherClear() {
    final hour = DateTime.now().hour;
    return hour >= 6 && hour < 18;
  }

  @override
  Widget build(BuildContext context) {
    final isClear = _isWeatherClear();
    final weatherIcon = isClear ? Icons.wb_sunny : Icons.cloud;

    return Container(
      height: 220,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF184A52), Color(0xFF224F5B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles for depth
          Positioned(
            right: -40,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Top bar: menu and notification
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Menu icon that opens the drawer using a Builder to get a context
              Builder(builder: (ctx) {
                return InkWell(
                  onTap: () {
                    Scaffold.of(ctx).openDrawer();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.menu, color: Colors.white, size: 22),
                  ),
                );
              }),

              // Notification icon (tappable -> navigates to notifications screen)
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.notifications_none, size: 22, color: Colors.white),
                ),
              ),
            ],
          ),

          // Header content: Welcome text slightly lower than top bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              const SizedBox(height: 25),

              const Text(
                'Welcome to Sanket!',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _formattedDate(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(weatherIcon, color: isClear ? Colors.yellowAccent : Colors.white70, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    isClear ? '21°C' : '21°C',
                    // Temperature is placeholder. Replace with actual data.
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              const Spacer(),
              const Text(
                'Your Community Health & Water Monitoring',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final Color indicatorColor;
  final IconData icon;
  final VoidCallback? onTap;

  const _StatusCard({
    Key? key,
    required this.title,
    required this.value,
    required this.indicatorColor,
    required this.icon,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DashboardScreen.borderRadiusValue),
      child: Card(
        elevation: 4,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(DashboardScreen.borderRadiusValue)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: indicatorColor.withOpacity(0.12),
                    child: Icon(icon, color: indicatorColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    value,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: indicatorColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _statusSubText(),
                      style: const TextStyle(color: DashboardScreen.mutedText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusSubText() {
    // placeholder subtext - can be replaced with dynamic data
    return '';
  }
}




/* ----------------------------
   Placeholder/Support Screens
   Replace these with your actual screens if you already have them
   ---------------------------- */

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  // Minimal notifications screen example
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: DashboardScreen.primaryGreen,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No notifications yet.\n\nThis is a placeholder. Replace NotificationScreen with your real notifications implementation.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class SystemReportsScreen extends StatelessWidget {
  const SystemReportsScreen({Key? key}) : super(key: key);

  // Minimal system reports screen example
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Reports'),
        backgroundColor: DashboardScreen.primaryGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.speed),
            title: Text('TDS Readings'),
            subtitle: Text('Details and history for TDS sensors'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.thermostat),
            title: Text('Temperature'),
            subtitle: Text('Sensor readings and trends'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('System Logs'),
            subtitle: Text('Recent device/system messages'),
          ),
        ],
      ),
    );
  }
}



class WaterSourceReportsScreen extends StatelessWidget {
  const WaterSourceReportsScreen({Key? key}) : super(key: key);

  // Minimal water source reports example
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Source Reports'),
        backgroundColor: DashboardScreen.primaryGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.water_drop, color: Colors.blue),
            title: Text('Contaminated well #12'),
            subtitle: Text('Reported 2 hours ago'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.opacity),
            title: Text('Low water level - reservoir A'),
            subtitle: Text('Reported yesterday'),
          ),
        ],
      ),
    );
  }
}

class ActiveAdvisoriesScreen extends StatelessWidget {
  const ActiveAdvisoriesScreen({Key? key}) : super(key: key);

  // Minimal active advisories example
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Advisories'),
        backgroundColor: DashboardScreen.primaryGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.warning, color: Colors.orange),
            title: Text('Boil water advisory'),
            subtitle: Text('Issued for neighborhood X'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.info_outline, color: Colors.orange),
            title: Text('Avoid well #5 until tests complete'),
            subtitle: Text('Sampling in progress'),
          ),
        ],
      ),
    );
  }
}

/// New: Community Health Score Screen
class CommunityHealthScoreScreen extends StatelessWidget {
  const CommunityHealthScoreScreen({Key? key}) : super(key: key);

  // Replace placeholders with actual dynamic data when available.
  final double score = 8.2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Health Score'),
        backgroundColor: DashboardScreen.primaryGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Large card showing the score and short description
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DashboardScreen.borderRadiusValue),
            ),
            elevation: 3,
            shadowColor: Colors.black12,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Community Health Score',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Icon(Icons.trending_up, color: Colors.green.shade700),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Big score
                  Text(
                    '${score.toStringAsFixed(1)}/10',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Stable trend this month',
                    style: TextStyle(color: DashboardScreen.mutedText),
                  ),
                  const SizedBox(height: 18),

                  // Simple visual representation: progress bar for score
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Score visualization', style: TextStyle(color: DashboardScreen.mutedText)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: score / 10.0,
                          minHeight: 10,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Trend / History placeholder
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DashboardScreen.borderRadiusValue),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Trend (last 30 days)', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  // Placeholder for a chart. Replace with your chart widget (charts_flutter / fl_chart) later.
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: const Center(
                      child: Text('Trend chart placeholder', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Factors affecting score
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DashboardScreen.borderRadiusValue),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Factors affecting score', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ListTile(
                    dense: true,
                    leading: const CircleAvatar(radius: 16, backgroundColor: Colors.blueAccent, child: Icon(Icons.water_drop, color: Colors.white, size: 18)),
                    title: const Text('Water Quality Reports'),
                    subtitle: const Text('Contamination events lower the score'),
                    trailing: Text('Moderate', style: TextStyle(color: Colors.orange.shade700)),
                  ),
                  const Divider(),
                  ListTile(
                    dense: true,
                    leading: const CircleAvatar(radius: 16, backgroundColor: Colors.pinkAccent, child: Icon(Icons.favorite, color: Colors.white, size: 18)),
                    title: const Text('Symptom Reports'),
                    subtitle: const Text('Reported symptoms in community'),
                    trailing: Text('Low', style: TextStyle(color: Colors.green.shade700)),
                  ),
                  const Divider(),
                  ListTile(
                    dense: true,
                    leading: const CircleAvatar(radius: 16, backgroundColor: Colors.grey, child: Icon(Icons.shield, color: Colors.white, size: 18)),
                    title: const Text('Sanitation & Hygiene'),
                    subtitle: const Text('Local hygiene measures and outreach'),
                    trailing: Text('Good', style: TextStyle(color: Colors.green.shade700)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
