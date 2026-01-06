import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dashboard_screen.dart';
import 'app_colors.dart';
import '../../sessions/user_session.dart';

class Booth {
  final String id;
  String name;
  double x;
  double y;
  double price;
  String type;
  String? description;
  double? size;

  Booth({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.price = 0,
    this.type = 'Standard',
    this.description,
    this.size,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'x': x,
      'y': y,
      'price': price,
      'type': type,
      'description': description ?? '',
      'size': size ?? 0,
    };
  }

  static Booth fromMap(Map<String, dynamic> map) {
    return Booth(
      id: map['id'],
      name: map['name'],
      x: (map['x'] ?? 0).toDouble(),
      y: (map['y'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      type: map['type'] ?? 'Standard',
      description: map['description'],
      size: (map['size'] ?? 0).toDouble(),
    );
  }
}

class Exhibition {
  final String id;
  String title;
  String description;
  DateTime startDate;
  DateTime endDate;
  String location;
  String? coverImageUrl;
  String? company; // New field for Admin
  List<Booth> booths;
  String? createdBy;

  Exhibition({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.coverImageUrl,
    this.company,
    this.booths = const [],
    this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'location': location,
      'coverImageUrl': coverImageUrl ?? '',
      'company': company ?? '',
      'booths': booths.map((b) => b.toMap()).toList(),
      'createdBy': createdBy ?? UserSession.userId,
      'createdAt': DateTime.now(),
    };
  }

  static Exhibition fromMap(Map<String, dynamic> map) {
    return Exhibition(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      location: map['location'],
      coverImageUrl: map['coverImageUrl'],
      company: map['company'],
      booths: (map['booths'] as List<dynamic>? ?? [])
          .map((b) => Booth.fromMap(b))
          .toList(),
      createdBy: map['createdBy'],
    );
  }
}

class CreateExhibitionsScreenAdmin extends StatefulWidget {
  final Exhibition? draftExhibition;
  final int initialTab;

  const CreateExhibitionsScreenAdmin({
    Key? key,
    this.draftExhibition,
    this.initialTab = 0,
  }) : super(key: key);

  @override
  State<CreateExhibitionsScreenAdmin> createState() =>
      _CreateExhibitionsScreenAdminState();
}

class _CreateExhibitionsScreenAdminState
    extends State<CreateExhibitionsScreenAdmin> {
  int _currentTab = 0;
  double _canvasScale = 1.0;

  // Booth state
  int _boothCounter = 1;
  Booth? _selectedBooth;

  // Draft exhibition state
  Exhibition? _draftExhibition;

  // Controllers
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  XFile? _coverImage;
  String? _coverImagePath;

  TextEditingController? _nameController;
  TextEditingController? _priceController;
  TextEditingController? _descriptionController;
  TextEditingController? _sizeController;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    if (widget.draftExhibition != null) {
      _draftExhibition = widget.draftExhibition;
      _titleCtrl.text = _draftExhibition!.title;
      _descCtrl.text = _draftExhibition!.description;
      _locationCtrl.text = _draftExhibition!.location;
      _companyCtrl.text = _draftExhibition!.company ?? '';
      _startDate = _draftExhibition!.startDate;
      _endDate = _draftExhibition!.endDate;
      _coverImagePath = _draftExhibition!.coverImageUrl;
      _boothCounter = _draftExhibition!.booths.length + 1;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _companyCtrl.dispose();
    _nameController?.dispose();
    _priceController?.dispose();
    _descriptionController?.dispose();
    _sizeController?.dispose();
    super.dispose();
  }

  void _updateControllers() {
    if (_selectedBooth != null) {
      _nameController = TextEditingController(text: _selectedBooth!.name);
      _priceController =
          TextEditingController(text: _selectedBooth!.price.toInt().toString());
      _descriptionController =
          TextEditingController(text: _selectedBooth!.description ?? '');
      _sizeController =
          TextEditingController(text: _selectedBooth!.size?.toInt().toString() ?? '');
    } else {
      _nameController = null;
      _priceController = null;
      _descriptionController = null;
      _sizeController = null;
    }
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        drawer: const AdminDrawer(),
      appBar: AppBar(
        title: const Text(
          'Create Exhibition',
          style: TextStyle(color: Colors.white), // <-- white title
        ),
        backgroundColor: AppColors.primaryDark, // <-- your brown color
        iconTheme: const IconThemeData(color: Colors.white), // back arrow also white
      ),
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBackButton(),
              const SizedBox(height: 16),
              _buildMainContainer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        const Text('Back to Exhibitions', style: TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _buildMainContainer() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create New Exhibition',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildTabSelector(),
          const SizedBox(height: 24),
          if (_currentTab == 0)
            _buildExhibitionDetailsTab()
          else if (_currentTab == 1 && _draftExhibition == null)
            _buildFloorPlanLockedState()
          else
            _buildFloorPlanTab(),
        ],
      ),
    );
  }

  Widget _buildTabSelector() {
    return Row(
      children: [
        Expanded(child: _buildTab('Exhibition Details', 0)),
        Expanded(child: _buildTab('Floor Plan & Booth', 1)),
      ],
    );
  }

  Widget _buildTab(String text, int index) {
    final isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primaryDark : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.black, // <- tulisan ikut selected
          ),
        ),
      ),
    );
  }

  Widget _buildExhibitionDetailsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _whiteTextField(controller: _titleCtrl, label: 'Exhibition Title'),
        const SizedBox(height: 12),
        _whiteTextField(controller: _descCtrl, label: 'Description', maxLines: 3),
        const SizedBox(height: 12),
        _whiteTextField(controller: _companyCtrl, label: 'Company Name (Optional)'),
        const SizedBox(height: 12),
        _buildDatePicker('Start Date', _startDate, (date) => setState(() => _startDate = date)),
        const SizedBox(height: 12),
        _buildDatePicker('End Date', _endDate, (date) => setState(() => _endDate = date)),
        const SizedBox(height: 12),
        _whiteTextField(controller: _locationCtrl, label: 'Location'),
        const SizedBox(height: 24),
        _buildCoverImagePicker(),
        Center(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark, // <- save button brown
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.check),
            label: const Text('Save'),
            onPressed: _saveDraftExhibition,
          ),
        ),
      ],
    );
  }

  Widget _whiteTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label *',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.white)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(String label, DateTime? value, Function(DateTime) onSelect) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
            initialDate: value ?? DateTime.now(),
          );
          if (picked != null) onSelect(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Text(
            value == null ? 'Select date' : '${value.day}/${value.month}/${value.year}',
          ),
        ),
      ),
    );
  }

  Widget _buildCoverImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Cover Image', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.white)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _pickCoverImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade400),
            ),
            alignment: Alignment.center,
            child: _coverImagePath == null
                ? const Text('Tap to select cover image')
                : Image.file(File(_coverImagePath!), fit: BoxFit.cover, width: double.infinity),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _pickCoverImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _coverImage = pickedFile;
        _coverImagePath = pickedFile.path;
      });
    }
  }

  void _saveDraftExhibition() async {
    if (_titleCtrl.text.isEmpty ||
        _descCtrl.text.isEmpty ||
        _locationCtrl.text.isEmpty ||
        _startDate == null ||
        _endDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please fill all required fields')));
      return;
    }

    String? coverImageUrl;
    if (_coverImage != null) {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('exhibition_covers')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      final uploadTask = await storageRef.putFile(File(_coverImage!.path));
      coverImageUrl = await storageRef.getDownloadURL();
    }

    if (_draftExhibition == null) {
      final docRef = FirebaseFirestore.instance.collection('exhibitions').doc();
      _draftExhibition = Exhibition(
        id: docRef.id,
        title: _titleCtrl.text,
        description: _descCtrl.text,
        startDate: _startDate!,
        endDate: _endDate!,
        location: _locationCtrl.text,
        company: _companyCtrl.text.isEmpty ? null : _companyCtrl.text,
        coverImageUrl: coverImageUrl ?? _coverImagePath,
        booths: [],
        createdBy: UserSession.userId,
      );
      await docRef.set(_draftExhibition!.toMap());
    } else {
      _draftExhibition!
        ..title = _titleCtrl.text
        ..description = _descCtrl.text
        ..startDate = _startDate!
        ..endDate = _endDate!
        ..location = _locationCtrl.text
        ..company = _companyCtrl.text.isEmpty ? null : _companyCtrl.text
        ..coverImageUrl = coverImageUrl ?? _coverImagePath
        ..createdBy = _draftExhibition!.createdBy ?? UserSession.userId;

      await FirebaseFirestore.instance
          .collection('exhibitions')
          .doc(_draftExhibition!.id)
          .update(_draftExhibition!.toMap());
    }

    setState(() {
      _currentTab = 1;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Draft saved!')));
  }

  Widget _buildFloorPlanLockedState() {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: const [
          Icon(Icons.lock_outline, size: 48),
          SizedBox(height: 12),
          Text('Please create Exhibition Details first', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildFloorPlanTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFloorPlanHeader(),
        const SizedBox(height: 16),
        _buildFloorPlanCanvas(),
        const SizedBox(height: 16),
        if (_selectedBooth != null) _buildBoothPropertiesPanel(),
        const SizedBox(height: 24),
        _buildSaveSubmitButtons(),
      ],
    );
  }

  Widget _buildFloorPlanHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Floor Plan Canvas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.white)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _addBooth,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Booth'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
            if (_selectedBooth != null)
              ElevatedButton.icon(
                onPressed: _deleteSelectedBooth,
                icon: const Icon(Icons.delete, size: 16),
                label: const Text('Delete'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ],
    );
  }

  void _addBooth() {
    if (_draftExhibition == null) return;
    setState(() {
      _draftExhibition!.booths.add(
        Booth(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'Booth $_boothCounter',
          x: 600,
          y: 400,
        ),
      );
      _boothCounter++;
    });
  }

  void _deleteSelectedBooth() {
    if (_selectedBooth == null || _draftExhibition == null) return;
    setState(() {
      _draftExhibition!.booths.remove(_selectedBooth);
      _selectedBooth = null;
      _updateControllers();
    });
  }

  Widget _buildFloorPlanCanvas() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: InteractiveViewer(
              panEnabled: true,
              scaleEnabled: true,
              constrained: false,
              minScale: 0.5,
              maxScale: 2.0,
              child: Transform.scale(
                scale: _canvasScale,
                child: SizedBox(
                  width: 1200,
                  height: 800,
                  child: Stack(
                    children: [
                      Positioned.fill(child: CustomPaint(painter: GridPainter(gridSize: 40))),
                      ..._draftExhibition!.booths.map((booth) => Positioned(
                            left: booth.x,
                            top: booth.y,
                            child: _buildBoothWidget(booth),
                          )),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Column(
              children: [
                IconButton(icon: const Icon(Icons.add), onPressed: _zoomIn),
                IconButton(icon: const Icon(Icons.remove), onPressed: _zoomOut),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoothWidget(Booth booth) {
    final bool isSelected = _selectedBooth == booth;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedBooth = booth;
          _updateControllers();
        });
      },
      onPanUpdate: (details) {
        setState(() {
          booth.x += details.delta.dx;
          booth.y += details.delta.dy;
        });
      },
      child: Container(
        width: 80,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD0EBFF) : const Color(0xFFE8E8E8),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.black,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            booth.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildBoothPropertiesPanel() {
    if (_selectedBooth == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Booth Properties', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Booth Name'),
            onChanged: (val) => _selectedBooth!.name = val,
          ),
          TextField(
            controller: _priceController,
            decoration: const InputDecoration(labelText: 'Price (RM)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (val) => _selectedBooth!.price = double.tryParse(val) ?? 0,
          ),
          DropdownButton<String>(
            value: _selectedBooth!.type,
            items: ['Standard', 'Premium']
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(),
            onChanged: (val) => setState(() => _selectedBooth!.type = val!),
          ),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 2,
            onChanged: (val) => _selectedBooth!.description = val,
          ),
          TextField(
            controller: _sizeController,
            decoration: const InputDecoration(labelText: 'Size (m²)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (val) => _selectedBooth!.size = double.tryParse(val),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveSubmitButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Booth saved!')));
          },
          icon: const Icon(Icons.save),
          label: const Text('Save'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          ),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: _submitExhibition,
          icon: const Icon(Icons.check),
          label: const Text('Submit'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _submitExhibition() async {
    if (_draftExhibition == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('exhibitions')
          .doc(_draftExhibition!.id)
          .set(_draftExhibition!.toMap());
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Exhibition submitted!')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  void _zoomIn() => setState(() => _canvasScale = (_canvasScale + 0.1).clamp(0.5, 2.0));
  void _zoomOut() => setState(() => _canvasScale = (_canvasScale - 0.1).clamp(0.5, 2.0));
}

// =========================================================
// GRID PAINTER
// =========================================================
class GridPainter extends CustomPainter {
  final double gridSize;
  final Color gridColor;
  GridPainter({this.gridSize = 40, this.gridColor = const Color(0xFFE0E0E0)});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = gridColor..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
