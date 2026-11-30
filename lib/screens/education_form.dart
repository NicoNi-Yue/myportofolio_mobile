
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _logoController = TextEditingController();

  String _category = 'SD';
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isLoading = false;

  final List<String> _categories = ['SD', 'SMP', 'SMA', 'Kuliah'];

  Future<void> _selectDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart
          ? _startedAt ?? DateTime.now()
          : _endedAt ?? _startedAt ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    setState(() {
      if (isStart) {
        _startedAt = date;
      } else {
        _endedAt = date;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startedAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a start date.')),
      );
      return;
    }

    if (_endedAt != null && _endedAt!.isBefore(_startedAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date cannot precede start date.')),
      );
      return;
    }

    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isLoading = true);

    try {
      final education = Education(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        logo: _logoController.text.trim().isEmpty
            ? null
            : _logoController.text.trim(),
        startedAt: _startedAt!,
        endedAt: _endedAt,
      );

      await context.read<ApiClient>().createEducation(
            education,
            token: token,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Education added successfully!')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add education: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Education')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Title is required'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 4,
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Description is required'
                      : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _logoController,
              decoration: const InputDecoration(
                labelText: 'Logo URL (optional)',
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                _startedAt == null
                    ? 'Select start date'
                    : 'Started: ${_startedAt!.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(true),
            ),
            ListTile(
              title: Text(
                _endedAt == null
                    ? 'End date (leave empty if ongoing)'
                    : 'Ended: ${_endedAt!.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(false),
            ),
            if (_endedAt != null)
              TextButton(
                onPressed: () => setState(() => _endedAt = null),
                child: const Text('Clear end date'),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Save Education'),
            ),
          ],
        ),
      ),
    );
  }
}
