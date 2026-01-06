import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'colors.dart';

class ExhibitionPreviewPage extends StatefulWidget {
  final String exhibitionId;

  const ExhibitionPreviewPage({super.key, required this.exhibitionId});

  @override
  State<ExhibitionPreviewPage> createState() => _ExhibitionPreviewPageState();
}

class _ExhibitionPreviewPageState extends State<ExhibitionPreviewPage> {
  Map<String, dynamic>? exhibitionData;
  List<dynamic> booths = [];
  bool loading = true;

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
      final data = doc.data()!;
      setState(() {
        exhibitionData = data;
        booths = data['booths'] ?? [];
        loading = false;
      });
    }
  }

  void zoomIn() {
    setState(() {
      scale = (scale + 0.2).clamp(0.5, 3.0);
    });
  }

  void zoomOut() {
    setState(() {
      scale = (scale - 0.2).clamp(0.5, 3.0);
    });
  }

  String formatDate(Timestamp ts) {
    return DateFormat('dd/MM/yyyy').format(ts.toDate());
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Exhibition Preview'),
          backgroundColor: primaryColorDark,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final coverImageUrl = exhibitionData!['coverImageUrl'] ?? '';

    double minX = double.infinity, minY = double.infinity;
    double maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    for (var booth in booths) {
      double x = (booth['x'] ?? 0).toDouble();
      double y = (booth['y'] ?? 0).toDouble();
      if (x < minX) minX = x;
      if (y < minY) minY = y;
      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
    }

    const double canvasWidth = 800;
    const double canvasHeight = 600;

    double scaleX = maxX - minX != 0 ? canvasWidth / (maxX - minX) : 1;
    double scaleY = maxY - minY != 0 ? canvasHeight / (maxY - minY) : 1;
    double baseScale = scaleX < scaleY ? scaleX : scaleY;

    const double padding = 20;

    return Scaffold(
      appBar: AppBar(
        title: Text(exhibitionData!['title'] ?? 'Exhibition Preview'),
        backgroundColor: primaryColorDark,
        foregroundColor: Colors.white,
      ),
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// BACK NAVIGATION
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: const [
                    Icon(Icons.arrow_back, color: textPrimary),
                    SizedBox(width: 8),
                    Text(
                      'Back to Exhibitions Management',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// COVER IMAGE
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                  image: coverImageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(coverImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: coverImageUrl.isEmpty
                    ? const Center(
                        child: Text(
                          'No Cover Page',
                          style: TextStyle(
                            fontSize: 16,
                            color: textPrimary,
                          ),
                        ),
                      )
                    : null,
              ),

              const SizedBox(height: 16),

              /// EXHIBITION INFO
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exhibitionData!['description'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (exhibitionData!['startDate'] != null)
                      Text(
                        'Start: ${formatDate(exhibitionData!['startDate'])}',
                        style: const TextStyle(
                            fontSize: 14, color: textPrimary),
                      ),
                    if (exhibitionData!['endDate'] != null)
                      Text(
                        'End: ${formatDate(exhibitionData!['endDate'])}',
                        style: const TextStyle(
                            fontSize: 14, color: textPrimary),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ZOOM CONTROLS
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: zoomOut,
                    icon: const Icon(Icons.remove),
                    color: primaryColorDark,
                  ),
                  IconButton(
                    onPressed: zoomIn,
                    icon: const Icon(Icons.add),
                    color: primaryColorDark,
                  ),
                ],
              ),

              /// FLOOR PLAN
              Container(
                width: canvasWidth + padding * 2,
                height: canvasHeight + padding * 2,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: false,
                  child: Stack(
                    children: booths.map((booth) {
                      double x = (booth['x'] ?? 0).toDouble();
                      double y = (booth['y'] ?? 0).toDouble();
                      double left =
                          padding + (x - minX) * baseScale * scale;
                      double top =
                          padding + (y - minY) * baseScale * scale;

                      return Positioned(
                        left: left,
                        top: top,
                        child: Container(
                          width: 100 * scale,
                          height: 60 * scale,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            border:
                                Border.all(color: primaryColorDark),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              booth['name'] ?? '',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14 * scale,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
