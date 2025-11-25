import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  final _codeCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _scoreCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _selectedStudentCode;
  bool _saving = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _subjectCtrl.dispose();
    _scoreCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCode(String userId, String role, DataService dataService) async {
    setState(() => _saving = true);
    try {
      if (role == 'student') {
        await dataService.updateUser(userId, {'studentCode': _codeCtrl.text.trim()});
      } else if (role == 'parent') {
        await dataService.updateUser(userId, {'linkedStudentCode': _codeCtrl.text.trim()});
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lưu mã thành công')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi khi lưu: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _createGrade(String userId, DataService dataService) async {
    if (_selectedStudentCode == null || _selectedStudentCode!.isEmpty || _subjectCtrl.text.isEmpty || _scoreCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn HS, môn học, và điểm')));
      return;
    }
    setState(() => _saving = true);
    try {
      final score = double.tryParse(_scoreCtrl.text.trim());
      if (score == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Điểm phải là số')));
        return;
      }
      await FirebaseFirestore.instance.collection('grades').add({
        'studentCode': _selectedStudentCode,
        'subject': _subjectCtrl.text.trim(),
        'score': score,
        'note': _noteCtrl.text.trim(),
        'createdBy': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _selectedStudentCode = null;
      _subjectCtrl.clear();
      _scoreCtrl.clear();
      _noteCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tạo điểm thành công')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showCreateGradeDialog(String userId, DataService dataService) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tạo điểm'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: dataService.usersStream(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }
                    final students = snapshot.data!.docs
                        .where((doc) {
                          final role = doc.data()['role'];
                          final code = doc.data()['studentCode'];
                          return role == 'student' && code != null && code.toString().isNotEmpty;
                        })
                        .toList();

                    final items = students.map((doc) {
                      final code = doc.data()['studentCode'] ?? '';
                      final name = doc.data()['name'] ?? 'Không có tên';
                      return DropdownMenuItem<String>(
                        value: code.toString(),
                        child: Text('$code - $name'),
                      );
                    }).toList();

                    return DropdownButton<String>(
                      hint: const Text('Chọn học sinh'),
                      value: _selectedStudentCode,
                      isExpanded: true,
                      items: items,
                      onChanged: (value) {
                        setDialogState(() => _selectedStudentCode = value);
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Môn học'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _scoreCtrl,
                  decoration: const InputDecoration(labelText: 'Điểm (0-10)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'Ghi chú (không bắt buộc)'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: _saving ? null : () => _createGrade(userId, dataService),
              child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Tạo'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final dataService = context.read<DataService>();
    final userId = auth.currentUser!.uid;
    final role = auth.userRole;

    // Teachers: show list of grades they created
    if (role == 'teacher') {
      return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: dataService.gradesStream(''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final hasData = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
          final docs = hasData ? snapshot.data!.docs : [];
          
          if (hasData) {
            docs.sort((a, b) {
              final aCode = a.data()['studentCode'] as String? ?? '';
              final bCode = b.data()['studentCode'] as String? ?? '';
              return aCode.compareTo(bCode);
            });
          }

          return Stack(
            children: [
              hasData
                  ? ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Mã HS: ${data['studentCode'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text('Điểm: ${data['score'] ?? 0}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text('Môn: ${data['subject'] ?? ''}'),
                                if ((data['note'] ?? '').isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text('Ghi chú: ${data['note']}', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : const Center(child: Text('Chưa tạo điểm nào')),
              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton(
                  onPressed: () => _showCreateGradeDialog(userId, dataService),
                  tooltip: 'Tạo điểm',
                  child: const Icon(Icons.add),
                ),
              ),
            ],
          );
        },
      );
    }

    // Students/Parents: show their own grades
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: dataService.userStream(userId),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return const Center(child: Text("Không tìm thấy thông tin user"));
        }
        final userData = userSnapshot.data!.data()!;
        final userRole = userData['role'];
        String? studentCode;

        if (userRole == 'student') {
          studentCode = userData['studentCode'];
        } else if (userRole == 'parent') {
          studentCode = userData['linkedStudentCode'];
        }

        if (studentCode == null || studentCode.trim().isEmpty) {
          // Show a small form to allow the user to input (or fix) their student code
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(userRole == 'student' ? 'Bạn chưa có mã học sinh' : 'Bạn chưa liên kết mã học sinh của con', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextField(
                  controller: _codeCtrl,
                  decoration: InputDecoration(labelText: userRole == 'student' ? 'Nhập mã học sinh của bạn' : 'Nhập mã học sinh của con'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : () async => await _saveCode(userId, userRole, dataService),
                    child: _saving ? const CircularProgressIndicator() : const Text('Lưu mã'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Sau khi lưu, màn hình sẽ hiển thị điểm (nếu có).'),
              ],
            ),
          );
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: dataService.gradesStream(studentCode),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text("Không có điểm số"));
            }
            final docs = snapshot.data!.docs;
            final grades = docs.map((doc) => doc.data()).toList();
            // Sort by subject ascending
            grades.sort((a, b) => (a['subject'] as String? ?? '').compareTo(b['subject'] as String? ?? ''));

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Biểu đồ điểm số',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        barGroups: grades.asMap().entries.map((entry) {
                          final index = entry.key;
                          final grade = entry.value;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: (grade['score'] ?? 0).toDouble(),
                                color: Colors.indigo,
                              ),
                            ],
                          );
                        }).toList(),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < grades.length) {
                                  return Text(grades[index]['subject'] ?? '');
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Bảng điểm',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  DataTable(
                    columns: const [
                      DataColumn(label: Text('Môn học')),
                      DataColumn(label: Text('Điểm')),
                      DataColumn(label: Text('Ghi chú')),
                    ],
                    rows: grades.map((grade) {
                      return DataRow(
                        cells: [
                          DataCell(Text(grade['subject'] ?? '')),
                          DataCell(Text((grade['score'] ?? 0).toString())),
                          DataCell(Text(grade['note'] ?? '')),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}