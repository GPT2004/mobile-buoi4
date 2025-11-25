import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  final _studentCodeCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final dataService = context.read<DataService>();
      await dataService.addStudent({
        'name': _nameCtrl.text.trim(),
        'class': _classCtrl.text.trim(),
        'studentCode': _studentCodeCtrl.text.trim(),
        'createdAt': DateTime.now(),
      });
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm học sinh')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên học sinh'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập tên học sinh' : null,
              ),
              TextFormField(
                controller: _classCtrl,
                decoration: const InputDecoration(labelText: 'Lớp'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập lớp' : null,
              ),
              TextFormField(
                controller: _studentCodeCtrl,
                decoration: const InputDecoration(labelText: 'Mã học sinh'),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhập mã học sinh' : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading ? const CircularProgressIndicator() : const Text('Thêm học sinh'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}