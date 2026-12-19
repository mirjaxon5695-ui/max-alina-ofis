import 'package:flutter/material.dart';

import 'chat_screen.dart';

class _PersonaItem {
  final String key;
  final String title;
  final IconData icon;
  final Color color;
  const _PersonaItem(this.key, this.title, this.icon, this.color);
}

class DashboardScreen extends StatefulWidget {
  final String userId;
  const DashboardScreen({super.key, required this.userId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _personas = [
    _PersonaItem('secretary', 'Kotib', Icons.calendar_today, Color(0xFF3B82F6)),
    _PersonaItem('advisor', 'Maslahatchi', Icons.lightbulb_outline, Color(0xFF8B5CF6)),
    _PersonaItem('learning', "O'qituvchi", Icons.school_outlined, Color(0xFF10B981)),
  ];

  String _selected = 'secretary';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'MYOFFICE AI',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFF1E232B),
                    child: Icon(Icons.person_outline, color: Colors.white, size: 30),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Xush kelibsiz,', style: TextStyle(color: Colors.white54, fontSize: 14)),
                        Text(
                          'Bugun sizga qanday yordam bera olaman?',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'Tezkor rejimlar',
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < _personas.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _buildPersonaCard(_personas[i])),
                  ],
                ],
              ),
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(userId: widget.userId, persona: _selected),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  label: const Text('Suhbatni boshlash', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersonaCard(_PersonaItem item) {
    final selected = item.key == _selected;
    return GestureDetector(
      onTap: () => setState(() => _selected = item.key),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF1E232B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? item.color : item.color.withAlpha(77),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 28),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
