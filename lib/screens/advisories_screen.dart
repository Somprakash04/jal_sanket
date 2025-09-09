// advisories.dart
// Modified to prevent UI overflow on narrow screens while preserving original functionality.
// Drop this file into your lib/ folder and import it from your main.dart to preview.
// Example: runApp(MaterialApp(home: AdvisoriesPage()));

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import '../widgets/drawer_menu.dart';

enum AdvisorySeverity { safe, urgent }

class Advisory {
  final String id;
  String title;
  String description;
  String affectedArea;
  List<String> recommendedActions;
  AdvisorySeverity severity;
  DateTime createdAt;
  bool isActive;
  bool isExpanded;

  Advisory({
    required this.id,
    required this.title,
    required this.description,
    required this.affectedArea,
    required this.recommendedActions,
    this.severity = AdvisorySeverity.safe,
    DateTime? createdAt,
    this.isActive = true,
    this.isExpanded = false,
  }) : createdAt = createdAt ?? DateTime.now();
}

class AdvisoriesPage extends StatefulWidget {
  const AdvisoriesPage({super.key});

  @override
  _AdvisoriesPageState createState() => _AdvisoriesPageState();
}

class _AdvisoriesPageState extends State<AdvisoriesPage> {
  final List<Advisory> _advisories = [];
  String _searchQuery = '';
  bool _showOnlyActive = true;

  @override
  void initState() {
    super.initState();
    _loadSampleAdvisories();
  }

  void _loadSampleAdvisories() {
    _advisories.addAll([
      Advisory(
        id: _randomId(),
        title: 'Boil Water Advisory for Sector 15',
        description:
        'Due to potential contamination, all residents in Sector 15 are advised to boil tap water before consumption or use. Water samples have shown elevated levels of E. coli bacteria.',
        affectedArea: 'Sector 15, Township Area',
        recommendedActions: [
          'Boil all drinking water for at least 1 minute.',
          'Use bottled water for drinking, cooking, and brushing teeth.',
          'Disinfect all food preparation surfaces and utensils.',
        ],
        severity: AdvisorySeverity.safe,
        isActive: true,
      ),
      Advisory(
        id: _randomId(),
        title: 'Cholera Outbreak Warning in Riverside Communities',
        description:
        'An increasing number of cholera cases have been reported in communities along the river. The primary source is suspected to be contaminated river water used for drinking and bathing.',
        affectedArea:
        'All communities along the Great River bank, from Elm Bridge to Pine Ford.',
        recommendedActions: [
          'Drink and use safe water (boiled or treated).',
          'Wash your hands often with soap and safe water.',
          'Cook food well, especially seafood, and eat it while it\'s hot.',
          'Clean up safely — in the kitchen and when caring for sick family members.',
        ],
        severity: AdvisorySeverity.urgent,
        isActive: true,
      ),
    ]);
  }

  static String _randomId() {
    final r = Random();
    return '${DateTime.now().millisecondsSinceEpoch}_${r.nextInt(10000)}';
  }

  void _generateNewAdvisory() {
    // Open a modal form to collect advisory data
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) {
          return Padding(
            padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: AdvisoryForm(onSubmit: (advisory) {
              setState(() {
                _advisories.insert(0, advisory);
              });
              Navigator.of(ctx).pop();
            }),
          );
        });
  }

  void _toggleResolved(Advisory adv) {
    setState(() {
      adv.isActive = !adv.isActive;
    });
  }

  void _removeAdvisory(Advisory adv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Advisory'),
        content: const Text('Are you sure you want to delete this advisory?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
              onPressed: () {
                setState(() {
                  _advisories.removeWhere((a) => a.id == adv.id);
                });
                Navigator.of(ctx).pop();
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              )),
        ],
      ),
    );
  }

  void _shareAdvisory(Advisory adv) async {
    // Very simple share: copy summary text to clipboard and show a snackbar.
    final buffer = StringBuffer();
    buffer.writeln(adv.title);
    buffer.writeln();
    buffer.writeln(adv.description);
    buffer.writeln();
    buffer.writeln('Affected area: ${adv.affectedArea}');
    buffer.writeln('Recommended Actions:');
    for (var act in adv.recommendedActions) {
      buffer.writeln('- $act');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Advisory copied to clipboard')),
    );
  }

  List<Advisory> get _filteredAdvisories {
    return _advisories.where((a) {
      if (_showOnlyActive && !a.isActive) return false;
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return a.title.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q) ||
          a.affectedArea.toLowerCase().contains(q);
    }).toList();
  }

  // Responsive header: on narrow screens stack button above search field
  Widget _buildHeader(double maxWidth) {
    final isNarrow = maxWidth < 480;
    final generateButton = ElevatedButton.icon(
      onPressed: _generateNewAdvisory,
      icon: const Icon(Icons.add),
      label: const Text('Generate New Advisory'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.teal[400],
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );

    final searchField = TextField(
      decoration: InputDecoration(
        hintText: 'Search advisories',
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onChanged: (s) {
        setState(() {
          _searchQuery = s;
        });
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        const Text(
          'Health Advisories',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Stay informed about active health and water safety advisories in your area.',
          style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.3),
        ),
        const SizedBox(height: 16),
        if (isNarrow)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              generateButton,
              const SizedBox(height: 12),
              searchField,
            ],
          )
        else
          Row(
            children: [
              generateButton,
              const SizedBox(width: 12),
              Expanded(child: searchField),
            ],
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            FilterChip(
              label: const Text('Active only'),
              selected: _showOnlyActive,
              onSelected: (v) {
                setState(() {
                  _showOnlyActive = v;
                });
              },
            ),
            const SizedBox(width: 8),
            ActionChip(
              avatar: const Icon(Icons.filter_list, size: 18),
              label: const Text('Severity: All'),
              onPressed: () {
                // Could be expanded to a dialog for severity filtering.
                showModalBottomSheet(
                    context: context,
                    builder: (ctx) {
                      AdvisorySeverity? selected;
                      return StatefulBuilder(
                        builder: (ctx2, setState2) => Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Filter by severity',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              RadioListTile<AdvisorySeverity?>(title: const Text('All'), value: null, groupValue: selected, onChanged: (v) {
                                setState(() {
                                  // stub: not implemented full filter in this sample
                                });
                                Navigator.of(ctx).pop();
                              }),
                              RadioListTile<AdvisorySeverity>(title: const Text('Safe / Advisory'), value: AdvisorySeverity.safe, groupValue: selected, onChanged: (v) {
                                Navigator.of(ctx).pop();
                              }),
                              RadioListTile<AdvisorySeverity>(title: const Text('Urgent'), value: AdvisorySeverity.urgent, groupValue: selected, onChanged: (v) {
                                Navigator.of(ctx).pop();
                              }),
                            ],
                          ),
                        ),
                      );
                    });
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  // Build a responsive advisory card that avoids horizontal overflow on narrow screens
  Widget _buildAdvisoryCard(Advisory adv, double maxWidth) {
    final isUrgent = adv.severity == AdvisorySeverity.urgent;
    final borderColor = isUrgent ? Colors.red[300] : Colors.green[100];
    final accentColor = isUrgent ? Colors.red : Colors.teal;
    final icon = isUrgent ? Icons.warning_rounded : Icons.health_and_safety;

    // constrain trailing column width so it doesn't push content off-screen
    final trailingMaxWidth = 96.0;

    // small badge rendered in trailing column (placed under status)
    final urgentBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('Urgent',
          style: TextStyle(color: Colors.white, fontSize: 12)),
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor ?? Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 3))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // Use InkWell-like behaviour so tapping anywhere toggles expansion
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  adv.isExpanded = !adv.isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: (isUrgent ? Colors.red[50] : Colors.teal[50]),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Icon(icon, color: accentColor, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title row: keep badge out of this row so title can use full width
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  adv.title,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                                  softWrap: true,
                                ),
                              ),
                              // removed the badge from here to avoid taking title space
                            ],
                          ),
                          if (adv.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              adv.description,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: trailingMaxWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            adv.isActive ? 'Active' : 'Resolved',
                            style: TextStyle(color: adv.isActive ? Colors.green : Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          // place the urgent badge here so it appears below the status text
                          if (isUrgent) urgentBadge,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (adv.isExpanded) const Divider(height: 0),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: ConstrainedBox(
                  // limit the width of the expanded content on very wide screens for readability
                  constraints: BoxConstraints(maxWidth: maxWidth > 900 ? 900 : maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on_outlined, color: Colors.teal, size: 18),
                          const SizedBox(width: 8),
                          const Text('Affected Area:',
                              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              adv.affectedArea,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text('Recommended Actions:',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 8),
                      ...adv.recommendedActions.map((act) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                act,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      )),
                      const SizedBox(height: 12),
                      // Use Wrap for action buttons to avoid overflow on narrow screens
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => _shareAdvisory(adv),
                              icon: const Icon(Icons.share, size: 18),
                              label: const Text('Share'),
                            ),
                            TextButton.icon(
                              onPressed: () => _toggleResolved(adv),
                              icon: Icon(
                                adv.isActive ? Icons.check_circle_outline : Icons.refresh,
                                size: 18,
                              ),
                              label: Text(adv.isActive ? 'Mark Resolved' : 'Re-activate'),
                            ),
                            TextButton.icon(
                              onPressed: () => _removeAdvisory(adv),
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              crossFadeState: adv.isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredAdvisories;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advisories'),
        backgroundColor: Colors.teal[400],
        elevation: 0,
      ),
      drawer: const DrawerMenu(),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          // Constrain the body for very wide screens to keep readable line length.
          final maxBodyWidth = constraints.maxWidth > 1000 ? 900.0 : constraints.maxWidth;
          return Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBodyWidth),
              child: ListView(
                children: [
                  _buildHeader(maxBodyWidth),
                  if (items.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Text('No advisories found',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            const SizedBox(height: 8),
                            Text(
                              'Try creating a new advisory or adjust your filters.',
                              style: TextStyle(color: Colors.grey[700]),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(onPressed: _generateNewAdvisory, icon: const Icon(Icons.add), label: const Text('Create Advisory'))
                          ],
                        ),
                      ),
                    )
                  else
                    ...items.map((a) => _buildAdvisoryCard(a, maxBodyWidth)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generateNewAdvisory,
        icon: const Icon(Icons.add),
        label: const Text('New Advisory'),
        backgroundColor: Colors.teal[400],
      ),
    );
  }
}

typedef AdvisorySubmitCallback = void Function(Advisory advisory);

class AdvisoryForm extends StatefulWidget {
  final AdvisorySubmitCallback onSubmit;
  const AdvisoryForm({super.key, required this.onSubmit});

  @override
  _AdvisoryFormState createState() => _AdvisoryFormState();
}

class _AdvisoryFormState extends State<AdvisoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();
  final List<String> _actions = [];
  AdvisorySeverity _severity = AdvisorySeverity.safe;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _areaCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  void _addAction() {
    final text = _actionCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _actions.add(text);
      _actionCtrl.clear();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final adv = Advisory(
      id: _AdvisoryFormState._genIdStatic(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      affectedArea: _areaCtrl.text.trim(),
      recommendedActions:
      _actions.isNotEmpty ? List<String>.from(_actions) : ['Follow official guidance.'],
      severity: _severity,
      isActive: true,
    );
    widget.onSubmit(adv);
  }

  static String _genIdStatic() => DateTime.now().millisecondsSinceEpoch.toString();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
        child: SingleChildScrollView(
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                    ),
                    const SizedBox(height: 12),
                    const Text('Create New Advisory', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Headline', border: OutlineInputBorder()),
                      validator: (s) => s == null || s.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _areaCtrl,
                      decoration: const InputDecoration(labelText: 'Affected Area', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _actionCtrl,
                            decoration: const InputDecoration(labelText: 'Add recommended action', border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addAction,
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16), backgroundColor: Colors.teal[400]),
                          child: const Icon(Icons.add),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_actions.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _actions
                              .map((a) => Chip(
                            label: Text(a),
                            onDeleted: () {
                              setState(() {
                                _actions.remove(a);
                              });
                            },
                          ))
                              .toList(),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Severity:', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('Safe / Advisory'),
                          selected: _severity == AdvisorySeverity.safe,
                          onSelected: (s) {
                            setState(() {
                              _severity = AdvisorySeverity.safe;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Urgent'),
                          selected: _severity == AdvisorySeverity.urgent,
                          onSelected: (s) {
                            setState(() {
                              _severity = AdvisorySeverity.urgent;
                            });
                          },
                        )
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                              onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: Colors.teal[400]), child: const Text('Create Advisory')),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}