import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class GuestFloorPlanPage extends StatefulWidget {
  final String exhibitionId; // ✅ REQUIRED

  const GuestFloorPlanPage({
    super.key,
    required this.exhibitionId,
  });

  @override
  State<GuestFloorPlanPage> createState() => _GuestFloorPlanPageState();
}

class _GuestFloorPlanPageState extends State<GuestFloorPlanPage> {
  bool loading = true;
  Map<String, dynamic>? exhibition;
  bool expanded = true;
  double scale = 1.0;

  @override
  void initState() {
    super.initState();
    fetchExhibition();
  }

  Future<void> fetchExhibition() async {
    final doc = await FirebaseFirestore.instance
        .collection('exhibitions')
        .doc(widget.exhibitionId)
        .get();

    if (doc.exists) {
      setState(() {
        exhibition = doc.data();
        loading = false;
      });
    }
  }

  String formatDate(Timestamp ts) =>
      DateFormat('dd/MM/yyyy').format(ts.toDate());

  void zoomIn() {
    setState(() {
      scale = (scale + 0.2).clamp(0.6, 3.0);
    });
  }

  void zoomOut() {
    setState(() {
      scale = (scale - 0.2).clamp(0.6, 3.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading || exhibition == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final booths = exhibition!['booths'] ?? [];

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

    const canvasWidth = 800.0;
    const canvasHeight = 400.0;
    const padding = 20.0;

    final scaleX =
        maxX - minX != 0 ? canvasWidth / (maxX - minX) : 1;
    final scaleY =
        maxY - minY != 0 ? canvasHeight / (maxY - minY) : 1;
    final baseScale = scaleX < scaleY ? scaleX : scaleY;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Floor Plan'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exhibition!['title'] ?? '',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDate(exhibition!['startDate'])} - ${formatDate(exhibition!['endDate'])}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),

                const SizedBox(height: 16),

                /// ZOOM CONTROLS
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: zoomOut,
                      icon: const Icon(Icons.remove),
                    ),
                    IconButton(
                      onPressed: zoomIn,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),

                /// FLOOR PLAN
                Container(
                  width: canvasWidth + padding * 2,
                  height: canvasHeight + padding * 2,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InteractiveViewer(
                    panEnabled: true,
                    scaleEnabled: false,
                    child: Stack(
                      children: booths.map<Widget>((booth) {
                        final x = (booth['x'] ?? 0).toDouble();
                        final y = (booth['y'] ?? 0).toDouble();

                        final left =
                            padding + (x - minX) * baseScale * scale;
                        final top =
                            padding + (y - minY) * baseScale * scale;

                        return Positioned(
                          left: left,
                          top: top,
                          child: GuestBoothBox(
                            label: booth['name'] ?? '',
                            isBooked: booth['isBooked'] == true,
                            scale: scale,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// LEGEND
                Row(
                  children: [
                    _legend(Colors.green.shade400, 'Available'),
                    const SizedBox(width: 16),
                    _legend(Colors.red.shade400, 'Booked'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

/// ================= BOOTH (VIEW ONLY) =================
class GuestBoothBox extends StatelessWidget {
  final String label;
  final bool isBooked;
  final double scale;

  const GuestBoothBox({
    super.key,
    required this.label,
    required this.isBooked,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isBooked ? Colors.red.shade400 : Colors.green.shade400;

    return Container(
      width: 120 * scale,
      height: 60 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black54),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14 * scale,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
