import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';

class StudentFormPage extends ConsumerStatefulWidget {
  final Student? student;
  const StudentFormPage({super.key, this.student});

  @override
  ConsumerState<StudentFormPage> createState() => _StudentFormPageState();
}

class _StudentFormPageState extends ConsumerState<StudentFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cneCtrl;
  late final TextEditingController _nomCtrl;
  late final TextEditingController _prenomCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _dateCtrl;
  String _statut = 'INSCRIT';
  bool _saving = false;

  bool get _isEdit => widget.student != null;

  static const _statuts = ['INSCRIT', 'DIPLOME', 'EXCLU'];

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _cneCtrl = TextEditingController(text: s?.cne ?? '');
    _nomCtrl = TextEditingController(text: s?.nom ?? '');
    _prenomCtrl = TextEditingController(text: s?.prenom ?? '');
    _emailCtrl = TextEditingController(text: s?.email ?? '');
    _dateCtrl = TextEditingController(text: s?.dateNaissance ?? '');
    _statut = s?.statut ?? 'INSCRIT';
  }

  @override
  void dispose() {
    _cneCtrl.dispose();
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _field(_prenomCtrl, 'First Name', Icons.person_outline),
                    _field(_nomCtrl, 'Last Name', Icons.person_outline),
                    _field(_cneCtrl, 'CNE', Icons.badge_outlined),
                    _field(_emailCtrl, 'Email', Icons.email_outlined,
                        keyboard: TextInputType.emailAddress),
                    _dateField(),
                    const SizedBox(height: 16),
                    _statutSelector(),
                    const SizedBox(height: 32),
                    _saveButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close,
                    size: 20, color: AppColors.white70),
              ),
            ),
            const Spacer(),
            Text(
              _isEdit ? 'Edit Student' : 'New Student',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppColors.white50, fontSize: 14),
          prefixIcon: Icon(icon, size: 20, color: AppColors.white30),
          filled: true,
          fillColor: AppColors.card.withValues(alpha: 0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.primaryCyan, width: 1),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  Widget _dateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: _dateCtrl,
        readOnly: true,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          labelStyle: const TextStyle(color: AppColors.white50, fontSize: 14),
          prefixIcon: const Icon(Icons.calendar_today_outlined,
              size: 20, color: AppColors.white30),
          filled: true,
          fillColor: AppColors.card.withValues(alpha: 0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.primaryCyan, width: 1),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime(2000),
            firstDate: DateTime(1960),
            lastDate: DateTime.now(),
            initialEntryMode: DatePickerEntryMode.calendar,
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: AppColors.primaryCyan,
                    surface: AppColors.surface,
                    onSurface: AppColors.white,
                  ),
                  datePickerTheme: DatePickerThemeData(
                    backgroundColor: AppColors.surface,
                    headerBackgroundColor: AppColors.card,
                    headerForegroundColor: AppColors.white,
                    headerHeadlineStyle: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                    headerHelpStyle: const TextStyle(
                      fontSize: 12,
                      color: AppColors.white70,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            _dateCtrl.text =
                '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
          }
        },
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  Widget _statutSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Status',
            style: TextStyle(fontSize: 14, color: AppColors.white50)),
        const SizedBox(height: 10),
        Row(
          children: _statuts.map((s) {
            final selected = s == _statut;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _statut = s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? AppColors.centerButtonGradient
                        : null,
                    color: selected
                        ? null
                        : AppColors.card.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: selected
                        ? null
                        : Border.all(
                            color:
                                AppColors.white.withValues(alpha: 0.05)),
                  ),
                  child: Center(
                    child: Text(
                      s,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color:
                            selected ? AppColors.white : AppColors.white50,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _saveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _saving ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryCyan,
          foregroundColor: AppColors.background,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: _saving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.background),
              )
            : Text(
                _isEdit ? 'Update Student' : 'Create Student',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final student = Student(
      cne: _cneCtrl.text.trim(),
      nom: _nomCtrl.text.trim(),
      prenom: _prenomCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      dateNaissance: _dateCtrl.text.trim(),
      statut: _statut,
    );

    try {
      if (_isEdit) {
        await ref
            .read(studentsProvider.notifier)
            .updateStudent(widget.student!.id!, student);
      } else {
        await ref.read(studentsProvider.notifier).create(student);
      }
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Student updated' : 'Student created'),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}
