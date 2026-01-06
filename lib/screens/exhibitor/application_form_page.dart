import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'colors.dart';
import 'booking_success_page.dart';

class ApplicationFormPage extends StatefulWidget {
  final String exhibitionId;
  final String exhibitionTitle;
  final String boothId;
  final String boothName;
  final double boothPrice; // pass price from previous page

  const ApplicationFormPage({
    super.key,
    required this.exhibitionId,
    required this.exhibitionTitle,
    required this.boothId,
    required this.boothName,
    required this.boothPrice,
  });

  @override
  State<ApplicationFormPage> createState() => _ApplicationFormPageState();
}

class _ApplicationFormPageState extends State<ApplicationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _businessDescController = TextEditingController();
  final _exhibitDescController = TextEditingController();
  final _requirementsController = TextEditingController();

  // Addons
  final Map<String, bool> addons = {
    'Additional Furniture': false,
    'Promotional Spot': false,
    'Extended WiFi': false,
    'Extra Power Supply': false,
  };

  static const double addonPrice = 50.0; // RM50 per addon

  bool loading = false;

  @override
  void dispose() {
    _companyController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _businessDescController.dispose();
    _exhibitDescController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  /// ================= SUBMIT =================
  Future<void> submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => loading = true);

    try {
      final firestore = FirebaseFirestore.instance;

      // Selected addons
      final selectedAddons =
          addons.entries.where((e) => e.value).map((e) => e.key).toList();

      // Total price = boothPrice + (number of addons × 50)
      double totalPrice =
          widget.boothPrice + (selectedAddons.length * addonPrice);

      // ================= CREATE BOOKING =================
      final bookingRef = firestore.collection('bookings').doc();
      await bookingRef.set({
        'bookingId': bookingRef.id,
        'exhibitionId': widget.exhibitionId,
        'exhibitionTitle': widget.exhibitionTitle,
        'boothId': widget.boothId,
        'boothName': widget.boothName,

        // USER
        'exhibitorId': user.uid,
        'exhibitorEmail': user.email,

        // FORM DATA
        'companyName': _companyController.text.trim(),
        'contactPerson': _contactController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'businessDescription': _businessDescController.text.trim(),
        'exhibitDescription': _exhibitDescController.text.trim(),
        'specialRequirements': _requirementsController.text.trim(),
        'addons': selectedAddons,

        //PRICE
        'boothPrice': widget.boothPrice,
        'addonPrice': selectedAddons.length * addonPrice,
        'totalPrice': totalPrice,

        // STATUS
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // ================= LOCK BOOTH =================
      final exhibitionRef =
          firestore.collection('exhibitions').doc(widget.exhibitionId);
      final snap = await exhibitionRef.get();
      if (snap.exists) {
        final List booths =
            List<Map<String, dynamic>>.from(snap.data()?['booths'] ?? []);

        final updatedBooths = booths.map((b) {
          if (b['id'] == widget.boothId) {
            return {...b, 'isBooked': true};
          }
          return b;
        }).toList();

        await exhibitionRef.update({'booths': updatedBooths});
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BookingSuccessPage()),
      );
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    }
  }

  /// ================= INPUT FIELD =================
  Widget inputField(
    String label,
    TextEditingController controller, {
    String? hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: cardSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calculate total price live for display
    final selectedAddons =
        addons.entries.where((e) => e.value).map((e) => e.key).toList();
    final liveTotalPrice =
        widget.boothPrice + (selectedAddons.length * addonPrice);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: textPrimary,
        title: const Text('Booth Application'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context), // back to floor plan
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booth Application – ${widget.boothName}',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: textPrimary),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    inputField('Company Name', _companyController),
                    inputField('Contact Person', _contactController),
                    inputField('Email', _emailController),
                    inputField('Phone', _phoneController),
                    inputField(
                      'Business Description',
                      _businessDescController,
                      maxLines: 3,
                    ),
                    inputField(
                      'Exhibit Description (What will you showcase?)',
                      _exhibitDescController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Additional Items (RM50 each)',
                        style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...addons.keys.map(
                      (k) => CheckboxListTile(
                        title: Text(k, style: const TextStyle(color: textPrimary)),
                        value: addons[k],
                        onChanged: (v) => setState(() => addons[k] = v ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ),

                    inputField(
                      'Special Requirements',
                      _requirementsController,
                      hint: 'Optional',
                      maxLines: 2,
                    ),

                    const SizedBox(height: 16),
                    Text(
                      'Booth Price: RM${widget.boothPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total Price: RM${liveTotalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold, color: successColor),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: loading ? null : submitApplication,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Submit Application',
                                style: TextStyle(color: Color.fromARGB(255, 255, 255, 255)),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
