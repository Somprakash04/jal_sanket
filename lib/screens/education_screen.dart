import 'package:flutter/material.dart';
import '../widgets/drawer_menu.dart'; // Import the DrawerMenu

class EducationScreen extends StatefulWidget {
  @override
  _EducationScreenState createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final List<EducationItem> _educationItems = [
    EducationItem(
      title: 'The 5 Steps of Proper Handwashing',
      content: [
        '1. Wet your hands with clean, running water (warm or cold), turn off the tap, and apply soap.',
        '2. Lather your hands by rubbing them together with the soap. Be sure to lather the backs of your hands, between your fingers, and under your nails.',
        '3. Scrub your hands for at least 20 seconds.',
        '4. Rinse your hands well under clean, running water.',
        '5. Dry your hands using a clean towel or air dry them.',
      ],
    ),
    EducationItem(
      title: 'How to Make Water Safe for Drinking',
      content: [
        '1. Boil water for at least 1 minute to kill pathogens.',
        '2. Use water purification tablets as per instructions.',
        '3. Filter water using a clean cloth or water filter.',
        '4. Store water in a clean, covered container.',
        '5. Avoid contaminating water by using clean utensils and hands.',
      ],
    ),
    EducationItem(
      title: 'The 4 Core Rules of Food Safety',
      content: [
        '1. Keep clean: Always wash hands and surfaces before handling food.',
        '2. Separate raw and cooked food: Avoid cross-contamination.',
        '3. Cook thoroughly: Ensure food is cooked to safe temperatures.',
        '4. Keep food at safe temperatures: Refrigerate perishable foods promptly.',
      ],
    ),
    EducationItem(
      title: 'Recognizing and Preventing Cholera',
      content: [
        'Recognition:',
        '- Severe watery diarrhea',
        '- Vomiting',
        '- Rapid dehydration',
        'Prevention:',
        '- Use safe drinking water',
        '- Proper sanitation and hygiene',
        '- Cook food thoroughly',
        '- Wash hands with soap regularly',
        '- Use oral cholera vaccines where recommended',
      ],
    ),
    EducationItem(
      title: 'Importance of Vaccination',
      content: [
        '- Protects you and your community from infectious diseases.',
        '- Helps prevent outbreaks and epidemics.',
        '- Saves lives and reduces healthcare costs.',
      ],
    ),
    EducationItem(
      title: 'Sanitation Tips',
      content: [
        '- Dispose of waste properly.',
        '- Keep latrines clean and covered.',
        '- Avoid open defecation.',
        '- Use soap and water after using latrines.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Educational Resources'),
        backgroundColor: Colors.teal[400],
        centerTitle: true,
      ),
      drawer: const DrawerMenu(), // ✅ Drawer integrated here
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and description
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon(Icons.menu_book_outlined, color: Colors.teal[300]),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Educational Resources',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Learn essential hygiene practices and disease prevention strategies. This content is available offline.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            // Education items as ExpansionTiles in Cards
            ..._educationItems.map(
                  (item) => Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  children: item.content
                      .map(
                        (text) => Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          text,
                          style: TextStyle(fontSize: 16, height: 1.4),
                        ),
                      ),
                    ),
                  )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.grey[100],
    );
  }
}

class EducationItem {
  final String title;
  final List<String> content;

  EducationItem({required this.title, required this.content});
}
