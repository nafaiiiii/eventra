import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'exhibition_preview_page.dart';
import 'create_exhibitions.dart';
import 'appbar.dart'; 
import 'colors.dart';

class ManageExhibitionsPage extends StatelessWidget {
  const ManageExhibitionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference exhibitionsRef =
        FirebaseFirestore.instance.collection('exhibitions');

    return OrganizerScaffold(
      title: 'Manage Exhibitions',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Exhibitions Management',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage all exhibitions in the system',
              style: TextStyle(fontSize: 14, color: secondaryColor),
            ),
            const SizedBox(height: 20),

            /// CREATE EXHIBITION
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateExhibitionsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Exhibitions'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            /// LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: exhibitionsRef.orderBy('startDate').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No exhibitions found.'));
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final id = docs[index].id;

                      return ExhibitionCard(
                        id: id,
                        title: data['title'] ?? '',
                        description: data['description'] ?? '',
                        location: data['location'] ?? '',
                        date:
                            '${(data['startDate'] as Timestamp).toDate().day}/'
                            '${(data['startDate'] as Timestamp).toDate().month}/'
                            '${(data['startDate'] as Timestamp).toDate().year}'
                            ' - '
                            '${(data['endDate'] as Timestamp).toDate().day}/'
                            '${(data['endDate'] as Timestamp).toDate().month}/'
                            '${(data['endDate'] as Timestamp).toDate().year}',
                        status: EventStatus.upcoming,
                        published: data['isPublished'] ?? false,
                        coverImageUrl: data['coverImageUrl'],
                        onPreview: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ExhibitionPreviewPage(exhibitionId: id),
                            ),
                          );
                        },
                        onTogglePublish: () async {
                          await exhibitionsRef.doc(id).update({
                            'isPublished': !(data['isPublished'] ?? false)
                          });
                        },
                        onDelete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Exhibition'),
                              content: const Text(
                                  'Are you sure you want to delete this exhibition?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text('Cancel')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    child: const Text('Delete')),
                              ],
                            ),
                          );

                          if (confirm ?? false) {
                            await exhibitionsRef.doc(id).delete();
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// =======================
/// CARD
/// =======================
enum EventStatus { ongoing, upcoming }

class ExhibitionCard extends StatefulWidget {
  final String id;
  final String title;
  final String description;
  final String location;
  final String date;
  final EventStatus status;
  final bool published;
  final String? coverImageUrl;
  final VoidCallback onPreview;
  final VoidCallback onTogglePublish;
  final VoidCallback onDelete;

  const ExhibitionCard({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.status,
    required this.published,
    this.coverImageUrl,
    required this.onPreview,
    required this.onTogglePublish,
    required this.onDelete,
  });

  @override
  State<ExhibitionCard> createState() => _ExhibitionCardState();
}

class _ExhibitionCardState extends State<ExhibitionCard>
    with TickerProviderStateMixin {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// IMAGE
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: widget.coverImageUrl != null &&
                          widget.coverImageUrl!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(widget.coverImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  color: Colors.grey.shade300,
                ),
              ),
              const SizedBox(width: 12),

              /// DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),

                    /// DESCRIPTION + READ MORE
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.description,
                            maxLines: _expanded ? null : 2,
                            overflow: _expanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                          ),
                          if (widget.description.length > 100)
                            InkWell(
                              onTap: () =>
                                  setState(() => _expanded = !_expanded),
                              child: Text(
                                _expanded ? 'Read less' : 'Read more',
                                style: const TextStyle(
                                    color: primaryColor, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 6),
                    Text(widget.location),
                    Text(widget.date),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          /// ACTIONS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: widget.onPreview,
                icon: const Icon(Icons.remove_red_eye, size: 16, color: Colors.white,),
                label: const Text('Preview', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: widget.onTogglePublish,
                icon: Icon(widget.published
                    ? Icons.visibility
                    : Icons.visibility_off),
                label: Text(widget.published ? 'Published' : 'Publish'),
                style: ElevatedButton.styleFrom(
                    backgroundColor:
                        widget.published ? Colors.green : Colors.grey),
              ),
              const SizedBox(width: 8),

              /// DELETE
              IconButton(
                onPressed: widget.onDelete,
                icon: const Icon(Icons.delete),
                color: Colors.red,
                tooltip: 'Delete',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
