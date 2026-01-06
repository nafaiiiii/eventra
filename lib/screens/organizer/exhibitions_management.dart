import 'package:flutter/material.dart';
//import 'organizer_home_screen.dart';

/// ================= ENUM =================
enum EventStatus { ongoing, upcoming }
enum PublishStatus { published, unpublished }

/// ================= MAIN PAGE =================
class ExhibitionsManagementPage extends StatelessWidget {
  const ExhibitionsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.grey.shade200,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Exhibitions Management",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              "Manage all exhibitions in the system",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            /// CREATE EXHIBITION BUTTON
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text("Create Exhibitions"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// LIST OF EXHIBITIONS
            Expanded(
              child: ListView(
                children: const [
                  ExhibitionCard(
                    title: "Tech Innovation Expo 2025",
                    description: "The largest technology exhibition...",
                    venue: "KLCC Convention Center",
                    date: "12/1/2025 - 12/5/2025",
                    eventStatus: EventStatus.ongoing,
                    publishStatus: PublishStatus.published,
                  ),
                  ExhibitionCard(
                    title: "Green Energy Summit",
                    description: "Discover the future of green energy...",
                    venue: "TNB Headquarters",
                    date: "1/1/2026 - 5/1/2026",
                    eventStatus: EventStatus.upcoming,
                    publishStatus: PublishStatus.published,
                  ),
                  ExhibitionCard(
                    title: "Let's Go Kuih Fest",
                    description: "Welcome all kuih lovers...",
                    venue: "Quill City Mall",
                    date: "25/6/2026 - 30/6/2026",
                    eventStatus: EventStatus.upcoming,
                    publishStatus: PublishStatus.unpublished,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= EXHIBITION CARD =================
class ExhibitionCard extends StatelessWidget {
  final String title;
  final String description;
  final String venue;
  final String date;
  final EventStatus eventStatus;
  final PublishStatus publishStatus;

  const ExhibitionCard({
    super.key,
    required this.title,
    required this.description,
    required this.venue,
    required this.date,
    required this.eventStatus,
    required this.publishStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// EVENT BANNER
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey.shade500,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "Event\nBanner",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              /// EVENT INFO
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusChip(
                          label: eventStatus == EventStatus.ongoing
                              ? "Ongoing"
                              : "Upcoming",
                          color: eventStatus == EventStatus.ongoing
                              ? Colors.green
                              : Colors.blue,
                        ),
                        const SizedBox(width: 6),
                        StatusChip(
                          label: publishStatus == PublishStatus.published
                              ? "Published"
                              : "Unpublished",
                          color: publishStatus == PublishStatus.published
                              ? Colors.indigo
                              : Colors.grey,
                          icon: publishStatus == PublishStatus.published
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(description),
                    const SizedBox(height: 4),
                    Text(venue),
                    Text(date),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// ACTION BUTTONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ActionButton(icon: Icons.edit, label: "Edit"),
              ActionButton(icon: Icons.map, label: "Floor Plan"),
              ActionButton(
                icon: publishStatus == PublishStatus.published
                    ? Icons.cancel
                    : Icons.publish,
                label: publishStatus == PublishStatus.published
                    ? "Unpublish"
                    : "Publish",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ================= STATUS CHIP =================
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

/// ================= ACTION BUTTON =================
class ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
