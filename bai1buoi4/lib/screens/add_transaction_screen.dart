
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/transaction_service.dart';
import '../models/expense.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  double _amount = 0;
  String _category = 'Food';
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _loading = false;

  final categories = ['Food','Transport','Shopping','Bills','Other'];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              validator: (v) => (v==null||double.tryParse(v)==null) ? 'Enter amount' : null,
              onSaved: (v) => _amount = double.parse(v!),
            ),
            DropdownButtonFormField<String>(
              value: _category,
              items: categories.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),
              onChanged: (v)=>setState(()=>_category=v!),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            TextFormField(decoration: const InputDecoration(labelText: 'Note'), controller: _noteCtrl),
            Row(children: [
              Text('Date: ${DateFormat.yMd().format(_date)}'),
              TextButton(onPressed: () async {
                final dt = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                if (dt!=null) setState(()=>_date=dt);
              }, child: const Text('Change')),
            ]),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loading?null:() async {
              if (!_formKey.currentState!.validate()) return;
              _formKey.currentState!.save();
              setState(()=>_loading=true);
              final user = auth.currentUser;
              if (user==null) return;
              final e = Expense(amount: _amount, category: _category, note: _noteCtrl.text, date: _date);
              await TransactionService().addTransaction(user.uid, e);
              setState(()=>_loading=false);
              if (mounted) Navigator.pop(context);
            }, child: _loading ? const CircularProgressIndicator() : const Text('Save')),
          ]),
        ),
      ),
    );
  }
}
