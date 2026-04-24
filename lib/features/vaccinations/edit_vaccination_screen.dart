import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'vaccination_model.dart';
import 'vaccination_service.dart';

class EditVaccinationScreen extends StatefulWidget {
  final String petId;
  final Vaccination vaccination;

  const EditVaccinationScreen({
    super.key,
    required this.petId,
    required this.vaccination,
  });

  @override
  State<EditVaccinationScreen> createState() => _EditVaccinationScreenState();
}

class _EditVaccinationScreenState extends State<EditVaccinationScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _intervalController;

  DateTime? _lastDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.vaccination.name);
    _intervalController = TextEditingController(
      text: widget.vaccination.intervalMonths.toString(),
    );
    _lastDate = widget.vaccination.lastDate;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Vaccination')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Vaccination Details'),

              // 💉 Vaccine Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Vaccine Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter vaccine name'
                    : null,
              ),

              const SizedBox(height: 16),

              // 🔁 Interval
              TextFormField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Interval (months)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final m = int.tryParse(value ?? '');
                  if (m == null || m <= 0) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // 📅 Last Vaccination Date
              InkWell(
                onTap: _pickLastDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Last Vaccination Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _lastDate == null ? 'Select date' : _formatDate(_lastDate!),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // 💾 Save Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── HELPERS ─────────────────────────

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
      initialDate: _lastDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _lastDate = picked;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate() || _lastDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final intervalMonths = int.parse(_intervalController.text.trim());

    final nextDueDate = DateTime(
      _lastDate!.year,
      _lastDate!.month + intervalMonths,
      _lastDate!.day,
    );

    final updatedVaccination = Vaccination(
      id: widget.vaccination.id,
      petId: widget.petId,
      name: _nameController.text.trim(),
      lastDate: _lastDate!,
      intervalMonths: intervalMonths,
      nextDueDate: nextDueDate,
    );

    await VaccinationService().updateVaccination(
      widget.petId,
      updatedVaccination,
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
