import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/data_service.dart';
import '../services/cloudinary_service.dart';

class ManageBooksScreen extends StatefulWidget {
  const ManageBooksScreen({super.key});

  @override
  State<ManageBooksScreen> createState() => _ManageBooksScreenState();
}

class _ManageBooksScreenState extends State<ManageBooksScreen> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  File? _imageFile;
  bool _uploading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _addBook() async {
    if (_titleCtrl.text.trim().isEmpty || _authorCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tiêu đề và tác giả')),
      );
      return;
    }
    setState(() => _uploading = true);
    try {
      String? coverUrl;
      if (_imageFile != null) {
        coverUrl = await CloudinaryService.uploadImage(_imageFile!);
      }
      final dataService = context.read<DataService>();
      await dataService.addBook({
        'title': _titleCtrl.text.trim(),
        'author': _authorCtrl.text.trim(),
        'description': _descriptionCtrl.text.trim(),
        'coverUrl': coverUrl,
        'available': true,
      });
      _titleCtrl.clear();
      _authorCtrl.clear();
      _descriptionCtrl.clear();
      setState(() => _imageFile = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thêm sách thành công!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    } finally {
      setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý sách'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Tiêu đề sách'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _authorCtrl,
              decoration: const InputDecoration(labelText: 'Tác giả'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionCtrl,
              decoration: const InputDecoration(labelText: 'Mô tả'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _pickImage,
                  child: const Text('Chọn ảnh bìa'),
                ),
                const SizedBox(width: 16),
                if (_imageFile != null)
                  Image.file(_imageFile!, width: 50, height: 70, fit: BoxFit.cover),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _uploading ? null : _addBook,
                child: _uploading
                    ? const CircularProgressIndicator()
                    : const Text('Thêm sách'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}