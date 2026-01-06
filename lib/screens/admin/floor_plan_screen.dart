import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dashboard_screen.dart';
import 'app_colors.dart';

class FloorPlanScreen extends StatefulWidget {
  const FloorPlanScreen({super.key});

  @override
  State<FloorPlanScreen> createState() => _FloorPlanScreenState();
}

class _FloorPlanScreenState extends State<FloorPlanScreen> {
  List<Map<String, dynamic>> exhibitions = [];
  bool loading = true;
  Map<String, bool> expandedCards = {};
  Map<String, double> scaleMap = {};

  @override
  void initState() {
    super.initState();
    fetchExhibitions();
  }

  Future<void> fetchExhibitions() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('exhibitions').get();

    List<Map<String, dynamic>> temp = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      temp.add(data);
      expandedCards[data['id']] = false;
      scaleMap[data['id']] = 1.0;
    }

    setState(() {
      exhibitions = temp;
      loading = false;
    });
  }

  void zoomIn(String exhibitionId) {
    setState(() {
      scaleMap[exhibitionId] =
          (scaleMap[exhibitionId]! + 0.2).clamp(0.5, 3.0);
    });
  }

  void zoomOut(String exhibitionId) {
    setState(() {
      scaleMap[exhibitionId] =
          (scaleMap[exhibitionId]! - 0.2).clamp(0.5, 3.0);
    });
  }

  String formatDate(Timestamp ts) =>
      DateFormat('dd/MM/yyyy').format(ts.toDate());

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: Scaffold(
        drawer: const AdminDrawer(),
        appBar: AppBar(
          title: const Text('Exhibitions Floor Plan'),
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
        ),
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: exhibitions.map((exhibition) {
              final booths = exhibition['booths'] ?? [];
              final exhibitionId = exhibition['id'];
              final isExpanded = expandedCards[exhibitionId] ?? false;
              final scale = scaleMap[exhibitionId] ?? 1.0;

              double minX = double.infinity,
                  minY = double.infinity,
                  maxX = double.negativeInfinity,
                  maxY = double.negativeInfinity;

              for (var booth in booths) {
                final x = (booth['x'] ?? 0).toDouble();
                final y = (booth['y'] ?? 0).toDouble();
                minX = x < minX ? x : minX;
                minY = y < minY ? y : minY;
                maxX = x > maxX ? x : maxX;
                maxY = y > maxY ? y : maxY;
              }

              const double canvasWidth = 800;
              const double canvasHeight = 400;
              final scaleX =
                  maxX - minX != 0 ? canvasWidth / (maxX - minX) : 1;
              final scaleY =
                  maxY - minY != 0 ? canvasHeight / (maxY - minY) : 1;
              final baseScale = scaleX < scaleY ? scaleX : scaleY;
              const double padding = 20;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// HEADER
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              exhibition['title'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                expandedCards[exhibitionId] = !isExpanded;
                              });
                            },
                            child: Text(
                              isExpanded
                                  ? 'Hide Floor Plan'
                                  : 'View Floor Plan',
                              style: const TextStyle(
                                  color: AppColors.primaryGreen),
                            ),
                          ),
                        ],
                      ),

                      if (isExpanded) ...[
                        const SizedBox(height: 16),

                        /// ZOOM
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              onPressed: () => zoomOut(exhibitionId),
                              icon: const Icon(Icons.remove),
                            ),
                            IconButton(
                              onPressed: () => zoomIn(exhibitionId),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),

                        /// FLOOR PLAN
                        Container(
                          width: canvasWidth + padding * 2,
                          height: canvasHeight + padding * 2,
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InteractiveViewer(
                            panEnabled: true,
                            scaleEnabled: false,
                            child: Stack(
                              children: booths.map<Widget>((booth) {
                                final x = (booth['x'] ?? 0).toDouble();
                                final y = (booth['y'] ?? 0).toDouble();
                                final isBooked =
                                    booth['isBooked'] == true;
                                final name = booth['name'] ?? '';

                                final left = padding +
                                    (x - minX) * baseScale * scale;
                                final top = padding +
                                    (y - minY) * baseScale * scale;

                                return Positioned(
                                  left: left,
                                  top: top,
                                  child: FloorBoothBox(
                                    label: name,
                                    isBooked: isBooked,
                                    scale: scale,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        /// BOOTH INFO
                        ...booths.map<Widget>((booth) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Booth Name : ${booth['name']}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text('Type : ${booth['type']}'),
                                Text('Price : RM ${booth['price']}'),
                                Text(
                                  'Description : \n${booth['description']}',
                                ),
                                const Divider(height: 24),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// ================= BOOTH BOX =================
class FloorBoothBox extends StatelessWidget {
  final String label;
  final bool isBooked;
  final double scale;

  const FloorBoothBox({
    super.key,
    required this.label,
    this.isBooked = false,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isBooked ? Colors.red.shade300 : Colors.green.shade300;

    return Container(
      width: 120 * scale,
      height: 60 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primaryDark),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis, // <<< FIX HERE
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14 * scale,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
