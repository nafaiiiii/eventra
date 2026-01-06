import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'application_form_page.dart';
import 'colors.dart'; // <-- import colors.dart

class FloorPlanPage extends StatefulWidget {
  final String exhibitionId;
  final String exhibitionTitle;

  const FloorPlanPage({
    super.key,
    required this.exhibitionId,
    required this.exhibitionTitle,
  });

  @override
  State<FloorPlanPage> createState() => _FloorPlanPageState();
}

class _FloorPlanPageState extends State<FloorPlanPage> {
  List<Map<String, dynamic>> booths = [];
  Map<String, dynamic>? selectedBooth;
  bool loading = true;

  double scale = 1.0;

  @override
  void initState() {
    super.initState();
    fetchBooths();
  }

  Future<void> fetchBooths() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('exhibitions')
          .doc(widget.exhibitionId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          booths = List<Map<String, dynamic>>.from(data['booths'] ?? []);
          loading = false;
        });
      }
    } catch (e) {
      print('Error fetching booths: $e');
      setState(() => loading = false);
    }
  }

  void zoomIn() => setState(() => scale = (scale + 0.2).clamp(0.5, 3.0));
  void zoomOut() => setState(() => scale = (scale - 0.2).clamp(0.5, 3.0));

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Calculate bounds for scaling
    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;
    for (var booth in booths) {
      final x = (booth['x'] ?? 0).toDouble();
      final y = (booth['y'] ?? 0).toDouble();
      minX = x < minX ? x : minX;
      minY = y < minY ? y : minY;
      maxX = x > maxX ? x : maxX;
      maxY = y > maxY ? y : maxY;
    }

    const double canvasWidth = 800;
    const double canvasHeight = 600;
    const double padding = 20;

    final baseScale = [
      canvasWidth / (maxX - minX == 0 ? 1 : maxX - minX),
      canvasHeight / (maxY - minY == 0 ? 1 : maxY - minY),
    ].reduce((a, b) => a < b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exhibitionTitle),
        backgroundColor: primaryColor,
      ),
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          // Zoom controls
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: zoomOut,
                icon: const Icon(Icons.remove, color: textPrimary),
              ),
              Text(
                '${(scale * 100).round()}%',
                style: TextStyle(color: textPrimary),
              ),
              IconButton(
                onPressed: zoomIn,
                icon: const Icon(Icons.add, color: textPrimary),
              ),
            ],
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // ================= FLOOR MAP =================
                        Container(
                          width: canvasWidth + padding * 2,
                          height: canvasHeight + padding * 2,
                          decoration: BoxDecoration(
                            color: cardSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InteractiveViewer(
                            panEnabled: true,
                            scaleEnabled: false,
                            child: Stack(
                              children: booths.map((booth) {
                                final isBooked = booth['isBooked'] == true;
                                final isSelected =
                                    selectedBooth?['id'] == booth['id'];

                                Color boothColor = isBooked
                                    ? errorColor
                                    : isSelected
                                        ? primaryColor
                                        : successColor;

                                final left = padding +
                                    ((booth['x'] ?? 0) - minX) *
                                        baseScale *
                                        scale;
                                final top = padding +
                                    ((booth['y'] ?? 0) - minY) *
                                        baseScale *
                                        scale;

                                return Positioned(
                                  left: left,
                                  top: top,
                                  child: GestureDetector(
                                    onTap: isBooked
                                        ? null
                                        : () {
                                            setState(() {
                                              selectedBooth = booth;
                                            });
                                          },
                                    child: Opacity(
                                      opacity: isBooked ? 0.6 : 1,
                                      child: Container(
                                        width: 100 * scale,
                                        height: 60 * scale,
                                        decoration: BoxDecoration(
                                          color: boothColor,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            booth['name'] ?? '',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14 * scale,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),

                        // ================= LEGEND =================
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              _LegendItem(
                                color: successColor,
                                label: 'Available',
                              ),
                              _LegendItem(
                                color: errorColor,
                                label: 'Booked',
                              ),
                              _LegendItem(
                                color: primaryColor,
                                label: 'Selected by you',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ================= SELECTED BOOTH DETAILS =================
                  if (selectedBooth != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedBooth!['name'],
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Price: RM${selectedBooth!['price']}',
                            style: const TextStyle(color: Color.fromARGB(255, 0, 0, 0)),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor),
                              onPressed: selectedBooth!['isBooked'] == true
                                  ? null
                                  : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ApplicationFormPage(
                                            exhibitionId: widget.exhibitionId,
                                            exhibitionTitle:
                                                widget.exhibitionTitle,
                                            boothId: selectedBooth!['id'],
                                            boothName: selectedBooth!['name'],
                                            boothPrice:
                                                (selectedBooth!['price'] ?? 0)
                                                    .toDouble(),
                                          ),
                                        ),
                                      );
                                    },
                              child: Text(
                                selectedBooth!['isBooked'] == true
                                    ? 'Booth Already Booked'
                                    : 'Book Selected Booth',
                                    style: TextStyle(color: Colors.white), // ✅ text putih
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= LEGEND WIDGET =================
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: textPrimary)),
      ],
    );
  }
}
