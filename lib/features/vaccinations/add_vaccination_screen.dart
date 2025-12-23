import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddVaccinationScreen extends StatefulWidget {
  final String petId;

  const AddVaccinationScreen({super.key, required this.petId});

  @override
  State<AddVaccinationScreen> createState() => _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _intervalController = TextEditingController();

  DateTime? _lastVaccinationDate;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Vaccination')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Vaccination Details'),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Vaccine Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter vaccine name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Interval (months)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g. 12',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter interval';
                  }
                  final months = int.tryParse(value);
                  if (months == null || months <= 0) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickLastDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Last Vaccination Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _lastVaccinationDate == null
                        ? 'Select date'
                        : _lastVaccinationDate!.toLocal().toString().split(
                            ' ',
                          )[0],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveVaccination,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Vaccination'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _pickLastDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _lastVaccinationDate = picked;
      });
    }
  }

  Future<void> _saveVaccination() async {
    if (!_formKey.currentState!.validate() || _lastVaccinationDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final intervalMonths = int.parse(_intervalController.text.trim());

      final nextDueDate = DateTime(
        _lastVaccinationDate!.year,
        _lastVaccinationDate!.month + intervalMonths,
        _lastVaccinationDate!.day,
      );

      // 🔑 THIS IS THE IMPORTANT PART
      final user = FirebaseAuth.instance.currentUser!;
      final uid = user.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('pets')
          .doc(widget.petId)
          .collection('vaccinations')
          .add({
            'name': _nameController.text.trim(),
            'intervalMonths': intervalMonths,
            'lastDate': Timestamp.fromDate(_lastVaccinationDate!),
            'nextDueDate': Timestamp.fromDate(nextDueDate),
            'userId': uid, // ✅ REQUIRED for dashboard
            'petId': widget.petId, // ✅ REQUIRED for future features
            'createdAt': FieldValue.serverTimestamp(),
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vaccination added successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving vaccination: $e')));
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }
}
