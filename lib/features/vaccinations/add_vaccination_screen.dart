import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/notification_service.dart'; // ⭐ ADDED

class AddVaccinationScreen extends StatefulWidget {
  final String petId;

  const AddVaccinationScreen({super.key, required this.petId});

  @override
  State<AddVaccinationScreen> createState() => _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _intervalController = TextEditingController();

  DateTime? _lastVaccinationDate;
  DateTime? _petDob;
  bool _isSaving = false;
  bool _isLoadingPet = true;

  @override
  void initState() {
    super.initState();
    _loadPetDob();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _loadPetDob() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('pets')
        .doc(widget.petId)
        .get();

    final data = doc.data();

    _petDob = (data!['dob'] as Timestamp).toDate();

    setState(() {
      _isLoadingPet = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPet) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Add Vaccination")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Vaccination Details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Vaccine Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Enter vaccine name" : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Interval (months)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Enter interval";
                  final m = int.tryParse(v);
                  if (m == null || m <= 0) return "Invalid number";
                  return null;
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickLastDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Last Vaccination Date",
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _lastVaccinationDate == null
                        ? "Select date"
                        : _lastVaccinationDate!.toLocal().toString().split(
                            ' ',
                          )[0],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveVaccination,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Save Vaccination"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickLastDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: _petDob!,
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _lastVaccinationDate = picked;
      });
    }
  }

  Future<void> _saveVaccination() async {
    if (!_formKey.currentState!.validate()) return;

    if (_lastVaccinationDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Select vaccination date")));
      return;
    }

    if (_lastVaccinationDate!.isBefore(_petDob!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vaccination date cannot be before pet birth"),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final interval = int.parse(_intervalController.text);

      final nextDueDate = DateTime(
        _lastVaccinationDate!.year,
        _lastVaccinationDate!.month + interval,
        _lastVaccinationDate!.day,
      );

      final user = FirebaseAuth.instance.currentUser!;
      final uid = user.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('pets')
          .doc(widget.petId)
          .collection('vaccinations')
          .add({
            "name": _nameController.text.trim(),
            "intervalMonths": interval,
            "lastDate": Timestamp.fromDate(_lastVaccinationDate!),
            "nextDueDate": Timestamp.fromDate(nextDueDate),
            "petId": widget.petId,
            "userId": uid,
            "createdAt": FieldValue.serverTimestamp(),
          });

      // ⭐⭐⭐⭐⭐ NOTIFICATION ADDED HERE ⭐⭐⭐⭐⭐
      await NotificationService.scheduleVaccinationReminder(
        title: "Vaccination Reminder",
        body: "${_nameController.text.trim()} vaccine due tomorrow",
        date: nextDueDate.subtract(const Duration(days: 1)),
      );
      // ⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Vaccination Added")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
