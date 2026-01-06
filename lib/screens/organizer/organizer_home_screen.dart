import 'package:flutter/material.dart';

import 'create_exhibitions.dart';
import 'review_applications.dart';
import 'manage_exhibitions.dart';
import 'colors.dart';
import 'appbar.dart'; // ✅ use OrganizerScaffold

// =========================
// ORGANIZER DASHBOARD
// =========================
class OrganizerDashboard extends StatelessWidget {
  const OrganizerDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OrganizerScaffold(
      title: 'Home',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Organizer Dashboard',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Welcome back! Manage your exhibitions and applications',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),

            // ===== STAT CARDS =====
            Row(
              children: const [
                Expanded(child: _StatCard(label: 'Total Events', value: '4')),
                SizedBox(width: 16),
                Expanded(child: _StatCard(label: 'Applications', value: '10')),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: const [
                Expanded(child: _StatCard(label: 'Pending Review', value: '6')),
                SizedBox(width: 16),
                Expanded(child: _StatCard(label: 'Active Events', value: '3')),
              ],
            ),

            const SizedBox(height: 24),
            const Divider(thickness: 1),
            const SizedBox(height: 24),

            // ===== ACTION CARDS =====
            _ActionCard(
              icon: Icons.calendar_today,
              title: 'Create Exhibitions',
              subtitle: 'Setup new exhibition event',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateExhibitionsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.list_alt,
              title: 'Review Applications',
              subtitle: 'Approve or reject booth applications',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReviewApplicationsPage(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.event,
              title: 'Manage Events',
              subtitle: 'View and edit your exhibitions',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManageExhibitionsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =====================
// STAT CARD
// =====================
class _StatCard extends StatefulWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: _hovering
            ? (Matrix4.identity()..scale(1.05))
            : Matrix4.identity(),
        child: Material(
          color: secondaryColor,
          elevation: _hovering ? 12 : 6,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(widget.label),
                const SizedBox(height: 8),
                Text(
                  widget.value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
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

// =====================
// ACTION CARD
// =====================
class _ActionCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: _hovering
            ? (Matrix4.identity()..scale(1.03))
            : Matrix4.identity(),
        child: Material(
          color: primaryColor,
          elevation: _hovering ? 12 : 6,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
