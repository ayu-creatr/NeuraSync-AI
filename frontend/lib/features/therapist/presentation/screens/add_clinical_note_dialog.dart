import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/therapist_models.dart';
import '../../data/therapist_service.dart';

class AddClinicalNoteDialog extends StatefulWidget {
  final String patientId;
  final Function(ClinicalNote) onNoteSaved;

  const AddClinicalNoteDialog({
    super.key,
    required this.patientId,
    required this.onNoteSaved,
  });

  @override
  State<AddClinicalNoteDialog> createState() => _AddClinicalNoteDialogState();
}

class _AddClinicalNoteDialogState extends State<AddClinicalNoteDialog> {
  final TherapistService _therapistService = TherapistService();

  final TextEditingController _sController = TextEditingController();
  final TextEditingController _oController = TextEditingController();
  final TextEditingController _aController = TextEditingController();
  final TextEditingController _pController = TextEditingController();

  bool _isSaving = false;

  Future<void> _handleSave() async {
    if (_sController.text.isEmpty || _oController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill out Subjective and Objective findings.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final note = await _therapistService.createClinicalNote(
        patientId: widget.patientId,
        subjective: _sController.text,
        objective: _oController.text,
        assessment: _aController.text,
        plan: _pController.text,
      );

      widget.onNoteSaved(note);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: const [
          Icon(Icons.edit_note_rounded, color: AppColors.primary),
          SizedBox(width: 8),
          Text('Record Clinical Visit Note (SOAP)', style: TextStyle(fontSize: 16)),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField('S - Subjective', 'Patient reported symptoms, fatigue, or feedback...', _sController, 2),
              const SizedBox(height: 12),
              _buildField('O - Objective', 'Clinician ROM angles, VAS pain, session adherence...', _oController, 2),
              const SizedBox(height: 12),
              _buildField('A - Assessment', 'Clinical assessment of progress, plateaus, asymmetry...', _aController, 2),
              const SizedBox(height: 12),
              _buildField('P - Plan', 'Home therapy directives, protocol changes, next visit date...', _pController, 2),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: _isSaving ? null : _handleSave,
          child: _isSaving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Save Note', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildField(String title, String hint, TextEditingController controller, int maxLines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            contentPadding: const EdgeInsets.all(10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
          ),
        ),
      ],
    );
  }
}
