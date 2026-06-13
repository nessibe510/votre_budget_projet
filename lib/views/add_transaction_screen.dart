import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../localization/app_localizations.dart';
import '../models/transaction.dart' as model;
import '../models/categorie.dart';

class AddTransactionScreen extends StatefulWidget {
  final model.Transaction? existant;

  const AddTransactionScreen({super.key, this.existant});

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TextEditingController _titre;
  late TextEditingController _montant;
  late TextEditingController _note;

  String? _categorieKey;
  DateTime _date = DateTime.now();

  bool get isEdit => widget.existant != null;

  @override
  void initState() {
    super.initState();

    final e = widget.existant;

    _titre = TextEditingController(text: e?.titre ?? '');
    _montant = TextEditingController(
      text: e != null ? e.montant.toString() : '',
    );
    _note = TextEditingController(text: e?.note ?? '');
    _categorieKey = e?.categorieKey;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titre.dispose();
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  // ================= SAVE =================
  Future<void> _save() async {
    final loc = AppLocalizations.of(context);

    final titre = _titre.text.trim();
    final montant =
        double.tryParse(_montant.text.replaceAll(',', '.'));

    if (titre.isEmpty ||
        montant == null ||
        montant <= 0 ||
        _categorieKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.t('fill_all_fields')),
          backgroundColor: AppColors.expense,
        ),
      );
      return;
    }

    final c = context.read<TransactionController>();

    if (isEdit) {
      final updated = widget.existant!.copyWith(
        titre: titre,
        montant: montant,
        categorieKey: _categorieKey,
        date: _date,
        note: _note.text.trim(),
      );

      await c.modifier(widget.existant!.id, updated);
    } else {
      final newTx = model.Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        titre: titre,
        montant: montant,
        categorieKey: _categorieKey!,
        date: _date,
        note: _note.text.trim(),
      );

      await c.ajouter(newTx);
    }

    if (mounted) Navigator.pop(context);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final c = context.read<TransactionController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEdit ? loc.t('edit_expense') : loc.t('add_expense'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field(_titre, loc.t('title')),
            const SizedBox(height: 12),

            _field(_montant, loc.t('amount'),
                keyboard: TextInputType.number,
                suffix: c.devise),

            const SizedBox(height: 12),

            _categoryPicker(loc),
            const SizedBox(height: 12),

            _datePicker(),
            const SizedBox(height: 12),

            _field(_note, loc.t('note_optional'),
                maxLines: 3),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(
                  isEdit
                      ? loc.t('save_changes')
                      : loc.t('save_expense'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FIELD =================
  Widget _field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    String? suffix,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ================= CATEGORY =================
  Widget _categoryPicker(AppLocalizations loc) {
    return DropdownButtonFormField<String>(
      value: _categorieKey,
      items: Categories.all.map((cat) {
        return DropdownMenuItem(
          value: cat.key,
          child: Text(loc.categoryName(cat.key)),
        );
      }).toList(),
      onChanged: (v) => setState(() => _categorieKey = v),
      decoration: InputDecoration(
        hintText: loc.t('choose_category'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ================= DATE =================
  Widget _datePicker() {
    return ListTile(
      title: Text(
        '${_date.day}/${_date.month}/${_date.year}',
      ),
      trailing: const Icon(Icons.calendar_today),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );

        if (picked != null) {
          setState(() => _date = picked);
        }
      },
    );
  }
}